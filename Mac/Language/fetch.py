"""Install just the pinned local model data, or verify an installation offline."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path.home() / "Library/Application Support/StillwickModels"


def verify(path, expected):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"Expected a regular model file at {path}")
    with path.open("rb") as stream:
        actual = hashlib.file_digest(stream, "sha256").hexdigest()
    if actual != expected:
        raise ValueError(f"SHA-256 mismatch for {path}. Existing files were left untouched.")
    print(f"Verified {path.name}", flush=True)


def download(url, path, expected, source):
    # A failed or interrupted transfer never publishes an unchecked weight.
    with tempfile.TemporaryDirectory(dir=ROOT) as temporary:
        pending = Path(temporary) / path.name
        if source is not None:
            original = source / path.name
            if original.is_symlink() or not original.is_file():
                raise ValueError(f"Expected a regular model file at {original}")
            subprocess.run(["/bin/cp", "-c", str(original), str(pending)], check=True)
        else:
            subprocess.run([
                "/usr/bin/curl", "--disable", "--fail", "--location", "--max-redirs", "8",
                "--proto", "=https", "--proto-redir", "=https", "--connect-timeout", "30",
                "--speed-time", "120", "--speed-limit", "1024", "--retry", "3",
                "--progress-bar", "--output", str(pending), url,
            ], check=True)
        verify(pending, expected)
        pending.replace(path)


def install(size, verify_only, source):
    manifest = json.loads(Path(__file__).with_name("Models.json").read_text())
    model = manifest[size]
    repo, revision, files = model["repo"], model["revision"], model["files"]
    if (repo != f"mlx-community/Qwen3-{size}B-4bit"
            or not re.fullmatch("[0-9a-f]{40}", revision) or not files):
        raise ValueError("Invalid model revision or repository")
    for name, digest in files.items():
        if (not re.fullmatch(r"[A-Za-z0-9_-]+\.(?:safetensors(?:\.index\.json)?|json|txt)", name)
                or not re.fullmatch("[0-9a-f]{64}", digest)):
            raise ValueError(f"Invalid model file or digest for {name}")

    final = ROOT / Path(repo).name
    if source is not None:
        source = source.resolve() / final.name
        if source.is_symlink() or not source.is_dir():
            raise ValueError(f"Expected a model directory at {source}")
    staging = ROOT / f".{final.name}-{revision}.partial"
    target = final if verify_only or final.exists() or final.is_symlink() else staging
    if target.is_symlink():
        raise ValueError(f"Unexpected symlink at {target}")
    if target == staging:
        staging.mkdir(parents=True, mode=0o700, exist_ok=True)
    if any(entry.name not in files for entry in target.iterdir()):
        raise ValueError(f"Unexpected files in {target}. Check the model directory.")

    # A retry reuses previously verified shards. An existing installation
    # is checked in place and never overwritten, even on a mismatch.
    for name, expected in files.items():
        path = target / name
        if target == staging and not path.exists() and not path.is_symlink():
            print("Copying" if source is not None else "Downloading", name, flush=True)
            download(f"https://huggingface.co/{repo}/resolve/{revision}/{name}", path, expected, source)
        else:
            verify(path, expected)
    if target == staging:
        staging.rename(final)
    print(f"Verified {repo} at {final}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("size", choices=("8", "14"))
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--source", type=Path, help="read a local model kit only, without downloads")
    mode.add_argument("--verify", action="store_true", help="check local files only, without downloads")
    args = parser.parse_args()
    try:
        install(args.size, args.verify, args.source)
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Model setup failed. {error}\n")
