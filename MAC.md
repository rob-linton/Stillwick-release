# Run Stillwick on your Mac

This stage plays [Skygarden](Motion/sky.jpg) in two independent macOS bundles. Both use the included MP4. No Node.js, FFmpeg, account or network access is required to build once the source and Apple developer tools are on your Mac.

## First build

Use an Apple silicon Mac with macOS 15 or later. Install Apple's [Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) with `xcode-select --install` if you do not have a working toolchain.

From the project folder, double-click **Build-Stillwick.command** in Finder or run the following in Terminal.

```sh
bash Build-Stillwick.command
```

This builds and locally signs both bundles, opens the build folder and starts the menu bar app. It leaves installation of the system saver to you. To compile and test without opening the app use `bash Mac/build.sh && bash Mac/test.sh`. Quit any running copy before rebuilding.

## See the animation

1. Connect power. Expose the desktop on the primary display. Click the leaf in the menu bar and choose **Try Motion for 30 Seconds**. This enables the background and temporarily skips the normal idle delay. The desktop is silent unless you select **Desktop Sounds**.
2. To see automatic motion, leave Finder frontmost and the desktop visible for 60 seconds without input. Returning to work pauses playback. **Show Desktop Background** toggles the whole overlay. Quitting restores the normal desktop immediately.
3. Choose **Install Screen Saver…** or double-click **Build/Stillwick.saver**. Follow the macOS installation prompt, select Stillwick in the screen saver settings and run the full saver. The small settings thumbnail is a still. Full playback is silent and works independently of the menu bar app.

Both hosts keep a still image on battery, in Low Power Mode, under serious heat or with Reduce Motion enabled. Only the primary screen animates. The player fits the full artwork without cropping. A very wide display may show side margins.

## Work locally

Check out the development branch in a fresh folder using an account with GitHub access.

```sh
mkdir -p "$HOME/src"
git clone --branch stage-03/mac-playback https://github.com/rob-linton/Stillwick.git "$HOME/src/stillwick"
cd "$HOME/src/stillwick"
```

If that folder already contains this repository, check `git status` for local work first. In a clean checkout run `git fetch origin`, `git switch stage-03/mac-playback` and `git pull --ff-only`. Keep local edits intact. The bundled preview is ordinary Git content. Install Git LFS before adding full-resolution masters.

In the desktop app, attach the checkout as the primary folder for a local project. Start a chat there so it can use the [repository instructions](AGENTS.md) and [design guide](DESIGN.md).

## What has been checked

The [Apple silicon build](https://github.com/rob-linton/Stillwick/actions/runs/52415446570) compiled the app and saver, verified local signatures and media copies, tested desktop admission rules and loaded the saver in a separate test process. It exercised preview, duplicate start, stop and late callbacks.

The next checks need an actual Mac desktop. Test Finder clicks, Spaces, dismissal, sleep, a screen disconnect and energy use on a fanless Air. These development bundles use ad hoc signatures. They are not notarised for public distribution.

The hosts currently share code and artwork. Each has its own playback position. The [planned simulation](PLANS/README.md) will add a common clock, residents, natural resting poses and on-device decisions.

## Where to edit

| Area | Source |
| --- | --- |
| Leaf menu and preferences | [App](Mac/App) |
| Visibility, idle rules and Finder window | [Desktop](Mac/Desktop) |
| macOS saver lifecycle | [Saver](Mac/Saver) |
| Poster, movie, power and idle time | [Shared](Mac/Shared) |
| Build checks | [Tests](Mac/Tests) |
| Editable art, motion and sound | [Motion](Motion/README.md) |

To remove the background, quit Stillwick. To remove an installed saver, select another saver first and remove only the Stillwick bundle from the Screen Savers folder where you installed it.
