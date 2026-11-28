# iOS port

The recompiled developer build (`lmrecomp`, docs/RECOMPILER.md) runs as an iPhone and iPad app: the
game is recompiled from your own `main.dol` at build time on a Mac and linked into the app, since iOS
runs no code an app compiles on the device. Aurora renders with Dawn's Metal backend (its prebuilt iOS
package), SDL3 drives the window, input and audio, and nod (built from source for iOS) reads the disc.

The app holds code made from your disc: it is for your own devices only.

## Building

On a Mac with Xcode, cmake, ninja and rustup (`rustup target add aarch64-apple-ios`):

```
cmake --preset macos-clang && cmake --build build/macos-clang --target lmrecompile
packaging/ios/make_ipa.sh "/path/to/sys/main.dol"          # GLME01; add GLMP01 or GLMJ01 for the others
```

The `ios` preset cross-builds for arm64 (iOS 16 and later). The game is recompiled by the macOS
build's `lmrecompile` (`LM_HOST_RECOMPILE`), since the one built for iOS cannot run on the Mac.
`make_ipa.sh` writes `build/ios/LMRecompiled-<version>.ipa`, ad-hoc signed for a sideloading tool
(SideStore, AltStore), which signs it with your Apple ID. `LM_IOS_ICON=<image>` gives the app an icon
from an image of your own instead of `packaging/ios/icon`.

## Playing

Install the .ipa, then put your disc image (`.iso`, `.rvz` or `.gcm`) in the app's Documents folder,
from the Files app or Finder, or with
`xcrun devicectl device copy to --domain-type appDataContainer --domain-identifier <bundle ID> --source <disc> --destination Documents/<disc>`.
The app takes `<game ID>.iso` / `.rvz` if present, else the first disc image there.

Controllers work through SDL3 and Apple's GameController framework (Xbox, PlayStation, Switch Pro and
MFi controllers). There are no touch controls for the game. The settings menu (F1 on a computer) opens
with Back / View and Start pressed together or with a three-finger tap; a finger or the controller
(A chooses, B goes back) moves through it.

The data folder is the app's Documents folder, seen in the Files app beside the disc: the memory cards
(`USA/Card A`, Dolphin-compatible `.gci` files) and `texture_packs` (docs/TEXTURE_PACKS.md). Settings
and the shader cache stay in the app's own storage (`Library/Application Support` and
`Library/Caches`). All of it survives updates of the app and goes when the app is deleted.

## Differences from macOS

| Area | macOS | iOS |
|------|-------|-----|
| Game code | `module.dylib` built by setup, or linked in (`lmrecomp`) | linked in (`lmrecomp` only) |
| Disc | `--disc`, `orig/<game ID>.iso` | the app's Documents folder |
| Saves, texture packs | `~/Library/Application Support/Luigi's Mansion Recompiled` | the app's Documents folder |
| Window | windowed or fullscreen | fullscreen (no status bar), home indicator hidden while playing |
| Updater | GitHub releases | none: the sideloading tool installs updates |
| Settings menu | F1 | Back + Start, or a three-finger tap |
