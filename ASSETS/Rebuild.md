# Rebuild Stillwick’s artwork, motion and sound

[Origins and credits](../CREDITS.md) · [Master paintings](../Backgrounds/Market/Masters.md) · [Animation layers](../Motion/README.md) · [Mac build](../MAC.md)

## Play the checked-in media

Keep the extracted folders together. The browser studies need no server, package install or Git LFS.

- Open [Stillwick.html](../Stillwick.html), select Morning or Dusk and press **Listen**. It loads the two market PNGs and the two 45-second MP3s from [ASSETS](README.md).
- Open [Motion/index.html](../Motion/index.html) and press **Play**. Keep [player.js](../Motion/player.js), `sky.jpg` and `Skygarden.mp4` beside it. Check that switching tabs pauses playback and returning waits for Play. The outer streets are separate silent films. Live residents, calendar changes and the village simulation run in the Mac hosts.

The native build also uses prepared media from ordinary Git. Use the following procedures when changing a source or auditing how an export was made.

## Make a disposable copy

Start in the folder containing `Stillwick.html`. For a clean Git checkout, install Git LFS and run `git lfs pull` first. The verified source snapshot tar already contains the full masters. After extracting it, skip the Git commands and run the block below directly. An ordinary repository ZIP may contain small LFS pointers in place of the masters.

Some drawing and audio tools rewrite their outputs in place. This copies just the media trees and browser study to a fresh working directory. Run the later blocks in the same shell. Build the Mac hosts from the original source folder.

```sh
root="$PWD"
work="$(mktemp -d)"
out="$work/out"
mkdir -p "$out" "$work/source"
rsync -a --exclude=node_modules ASSETS Backgrounds Masters Motion Stillwick.html "$work/source/"
cd "$work/source"
npm --prefix Motion ci --ignore-scripts --no-audit --no-fund
npm --prefix Motion test
```

Install [Node 22.16.0](https://nodejs.org/dist/v22.16.0/) with npm and [FFmpeg 8.1](https://ffmpeg.org/releases/) before running the checks. This Mac used npm 11.4.2 and the [locked canvas dependency](../Motion/package-lock.json). Install FFmpeg with libx264, AAC, libmp3lame and ffprobe. Keep npm’s platform-specific optional dependencies enabled. The test reads **all four** LFS masters. A PNG size error can mean a pointer file is still present. The package install and Python setup below need access to packages or a populated cache. Rendering and playback can run offline.

## Paint and export the streets

[Guide assembly](../Motion/build/street/guides.cjs) reads the two market layouts and their PNG sections plus the East and West reference PNGs. [Registration and assembly](../Motion/build/street/assemble.cjs) use the 65 numbered paintings and 17 object paintings in [Paint](../Masters/Street/Paint/). These images are the editable inputs. No image generation service or earlier build folder is required. The optional OpenRaster export uses macOS zip and unzip.

```sh
for panel in Skygarden East West Morning; do
  node Motion/build/street/assemble.cjs "$panel" "$out" --layers
  cmp "$out/$panel.png" "Masters/Street/$panel.png"
  node Motion/test/layers.cjs "$out/$panel.ora"
done
node Motion/build/street/depth-preview.cjs "$out"
node Motion/build/render.cjs --still 0 "$out/sky.jpg"
for panel in East West; do
  node Motion/build/render.cjs --panel "$panel" --still 0 "$out/$panel.jpg"
done
for poster in sky East West; do cmp "$out/$poster.jpg" "Motion/$poster.jpg"; done
```

For independent checks of the original alignment guides, install [ImageMagick 7](https://imagemagick.org/script/download.php) (tested with 7.1.2-8) and run `bash Backgrounds/build.sh Backgrounds/Market/Morning "$out/Morning-guide.png"` and the same command with both occurrences of Morning changed to Skygarden. The production renderer reads the assembled PNGs in `Masters/Street/`. Copy a deliberately changed master there **in the disposable copy** before making posters or movies.

```sh
node Motion/build/render.cjs "$out/Skygarden.mp4"
node Motion/build/render.cjs --panel East "$out/East.mp4"
node Motion/build/render.cjs --panel West "$out/West.mp4"
for movie in "$out"/*.mp4; do
  ffprobe -v error -show_entries stream=duration,codec_name,width,height,r_frame_rate,sample_rate,channels -of compact "$movie"
done
```

Use fresh movie paths. [The renderer](../Motion/build/render.cjs) writes H.264. Check the size, duration, frame rate, loop boundary and audio streams against the supplied movies. Different encoders can yield different bytes.

| Film | Pixels | Seconds | Frames per second | Audio |
| --- | --- | ---: | ---: | --- |
| Skygarden | 3168 × 1984 | 45 | 24 | 48 kHz stereo AAC |
| East | 3440 × 1440 | 90 | 25 | Silent |
| West | 3440 × 1440 | 45 | 24 | Silent |

The fourth master, Morning, is a still study. [Season registration](../Motion/seasons/README.md) reads the three films and posters **in Motion**. Place revised pairs there in the disposable copy before refreshing the twelve seasonal overlays.

```sh
node Motion/seasons/register.cjs "$out/Registration"
node Motion/seasons/paint.cjs "$out/Registration" "$out/plates" "$out/Scenes"
diff -rq "$out/plates" Motion/seasons/plates
```

## Redraw residents and props

Run sequentially. The [apprentice exporter](../Motion/residents/README.md) can use several GiB while drawing the largest sheets. Each builder reads its own drawings plus shared rigs, then writes PNG sheets, masks and timing or placement data under Motion. The families step also rebuilds the successor’s bakery pages and neck anchors. The hall silhouette has its own export.

```sh
for source in residents/bake villagers/smith/bake villagers/calico/atlas \
  neighbours/bake neighbours/social/bake neighbours/teaTime/bake families/bake \
  cart/bake production/bake stories/bake stories/hall post/bake places/bake; do
  node "Motion/$source.cjs" || break
done
npm --prefix Motion test
for suite in stories post places; do node "Motion/$suite/check.cjs"; done
```

Compare generated PNG and JSON files with the original checkout using `diff -rq -x node_modules "$root/Motion" Motion`. [Mac/build.sh](../Mac/build.sh) packs the resting poses and motion pages from the reviewed files. It also typesets the saver scroll from [ScrollPaper.png](../Mac/Resources/ScrollPaper.png) and [ScrollText.swift](../Mac/Tools/ScrollText.swift). The [native scene modules](../Mac/Scenes/) supply the lighting, routes, props and overlay animation at playback.

## Rebuild the sound

The [mixer](../Motion/audio/mix.cjs) reads the Morning or Dusk MP3 plus `workshop.mp3`, `wind-bells.mp3` and `splash.mp3`. The first four MP3s are the earliest available mix inputs in this checkout. Original uncompressed ambience takes and the workshop and bell creation sessions are unavailable here. Preserve these MP3s. The three splash edits share [landing times](../Motion/effects/splashes.cjs) with the animation.

Install [Python 3.10](https://www.python.org/downloads/macos/) with pip and use a separate environment for the [splash edit](../Motion/audio/splash.py) and [night edit](../Motion/seasons/night.py). These versions reproduced the checked-in audio during the rebuild check.

```sh
python3.10 -m venv "$work/audio"
py="$work/audio/bin/python3"
"$py" -m pip install --only-binary=:all: numpy==1.24.4 scipy==1.10.1
"$py" Motion/audio/splash.py "$out/Splash.wav"
ffmpeg -nostdin -n -i "$out/Splash.wav" -c:a libmp3lame -b:a 192k "$out/splash.mp3"
cmp "$out/splash.mp3" Motion/audio/splash.mp3
ffmpeg -nostdin -n -i Masters/Night/CicadasFull.wav \
  -af 'atrim=start_sample=26400:end_sample=1034400' -bitexact -c:a pcm_s16le "$out/Cicadas.wav"
cmp "$out/Cicadas.wav" Masters/Night/Cicadas.wav
"$py" Motion/seasons/night.py
for insect in Cicadas Crickets; do
  cmp "Motion/seasons/Night$insect.wav" "$root/Motion/seasons/Night$insect.wav"
done
node Motion/audio/mix.cjs "$out/Morning.wav"
node Motion/audio/mix.cjs "$out/NightWater.wav" --night
cmp "$out/NightWater.wav" Motion/seasons/NightWater.wav
node Motion/foley/bake.cjs --check
```

The [4.5-second splash take](../Masters/Foley/Splash.wav) yields a 2.53-second effect. The cicada excerpt covers 21 seconds beginning 0.55 seconds into the [52-second take](../Masters/Night/CicadasFull.wav). The [cricket master](../Masters/Night/Crickets.wav) is the full 25-second recording. The night editor reads the trimmed cicada and full cricket files. Replace changed inputs in the working copy before running downstream steps. To regenerate the separate 49-second mono [event bank](../Motion/foley/README.md), run `node Motion/foley/bake.cjs` without `--check`.

Review changes under `$work` before copying approved exports back. Keep the source edits and their matching outputs together. Rebuild and test both hosts after changing any bundled resource.
