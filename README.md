# Slide Puzzle for reMarkable (AppLoad)

A sliding-tile puzzle for the reMarkable Paper Pro Move (and other devices running [AppLoad](https://github.com/asivery/rm-appload)). It downloads a random public photo and cuts it into a 3x3, 4x4 or 5x5 puzzle.

Tested on a reMarkable Paper Pro Move running OS 3.28.

## Features

- A fresh random photo every time (from [Lorem Picsum](https://picsum.photos))
- 3x3, 4x4 and 5x5 boards; every shuffle is guaranteed solvable
- Tap a tile in the same row or column as the gap to slide it (and any tiles in between)
- **Photo** loads a new picture, **Shuffle** reshuffles the current one
- **Peek** shows the full picture, **123** shows tile numbers
- No animations, so it behaves well on e-ink

## Requirements

- [xovi](https://github.com/asivery/xovi) with [AppLoad](https://github.com/asivery/rm-appload) installed on the tablet
- Wi-Fi, to download photos

## Install

1. Download `slidepuzzle-v1.0.0.zip` from the [Releases](../../releases) page and unzip it. You get a `slidepuzzle` folder.
2. Copy that folder to the tablet at `/home/root/xovi/exthome/appload/`. For example, with the tablet connected by USB and SSH enabled (replace the address if yours differs):

   ```
   scp -r slidepuzzle root@10.11.99.1:/home/root/xovi/exthome/appload/
   ```

3. On the tablet, open AppLoad and tap **Reload**. Slide Puzzle appears in the list.

To update, delete the old `slidepuzzle` folder on the tablet, copy the new one, and tap **Reload**.

## Build from source

The app is a single QML file, `src/main.qml`. AppLoad loads it from a compiled Qt resource file, `slidepuzzle/resources.rcc`. After editing the QML, rebuild that file with Qt 6's `rcc` (for example, install `qt6-base-dev-tools` on Debian/Ubuntu):

```
sh src/build.sh
```

Then copy the `slidepuzzle` folder to the tablet as described above.

## Repository layout

```
slidepuzzle/        The app folder to copy to the tablet
  manifest.json       AppLoad manifest
  icon.png            Launcher icon
  resources.rcc       Compiled resources (contains main.qml)
src/
  main.qml            App source
  application.qrc     Resource list used by build.sh
  build.sh            Rebuilds slidepuzzle/resources.rcc
```

## Photos

Photos are fetched at runtime from Lorem Picsum, which serves images from Unsplash contributors. No images are bundled with this repository. See [picsum.photos](https://picsum.photos) for their terms.

## License

MIT. See [LICENSE](LICENSE).
