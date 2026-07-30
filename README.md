<p align="center">
  <img src="assets/pathcopy-icon.png" width="180" alt="Pathcopy icon: a stylized trail along Breakneck Ridge">
</p>

# Pathcopy

Pathcopy is a tiny macOS droplet: drag a file or folder onto its Dock icon and
its full POSIX path is copied to the clipboard. Drop several items to copy one
path per line.

Everything is built locally with tools included in macOS. Pathcopy does not
send files, paths, or clipboard contents anywhere.

## Install

Pathcopy requires macOS and Git:

```sh
git clone https://github.com/alexandriax/pathcopy.git
cd pathcopy
./scripts/install.sh
```

This installs:

- `~/Applications/Pathcopy.app`, the Dock droplet
- `~/.local/bin/pathcopy`, an optional terminal command

Drag `Pathcopy.app` from `~/Applications` to the Applications side of the
Dock. Then drag any file or folder onto its icon.

If macOS does not immediately refresh an older Dock icon, remove the item from
the Dock and add it again.

### Call it “Path”

To build and install the app with the shorter Dock name:

```sh
./scripts/install.sh --name Path
```

That creates `~/Applications/Path.app`. Alternatively, select
`Pathcopy.app` in Finder, choose **File → Make Alias** (`⌘L`), rename the alias
to `Path`, and drag the alias to the Dock.

## Terminal command

If `~/.local/bin` is on your `PATH`, the companion command works anywhere:

```sh
pathcopy "./a file with spaces.txt"
pathcopy file-one.txt another-folder
```

Arguments are converted to absolute paths and copied one per line.

## Build without installing

```sh
./scripts/build-app.sh
```

The app is written to `dist/Pathcopy.app`. A custom app name and output path
can be supplied without editing the source:

```sh
./scripts/build-app.sh --name Path --output "$PWD/dist/Path.app"
```

The bundle version is read from [`VERSION`](VERSION), keeping release tags and
compiled app metadata aligned.

Build requirements are all part of macOS: `osacompile`, `sips`, `iconutil`,
`codesign`, and `pbcopy`. No package manager, runtime download, or
machine-specific path is required.

## Verify

```sh
make test
```

The verification script performs a clean build and checks the app bundle,
custom icon, document-drop registration, AppleScript handler, and code
signature.

## License

[MIT](LICENSE)
