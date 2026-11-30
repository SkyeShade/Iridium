# Desktop app

`Iridium.Desktop/` is an Electron shell for Windows. It loads the web client from `https://iridiumonline.net` by
default; click the Node's address in the title bar to switch Nodes. Web client changes ship with the Node. Electron,
the installer and the audio helper ship with desktop releases.

- Iridium has its own screen-share picker with Applications and Screens tabs. With "Share sound" on, a small native
  helper (`native/AppAudio`, built with Native AOT into `resources/bin/iridium-app-audio.exe`) uses Windows process
  loopback: a window share captures that program and its child processes, and a screen share captures everything
  except Iridium and its child processes. This doesn't depend on the default output device, which Chromium's own
  loopback does. The helper streams 48 kHz float stereo, and `Iridium.Web/wwwroot/js/desktopAppAudio.js` turns it
  into the share's audio track. If the helper can't start, or isn't ready within 3 seconds, the share falls back to
  system loopback.
- Background throttling is off (`backgroundThrottling: false`), so the page isn't slowed while the window is
  minimised.
- Only the selected Node's origin stays in the window and gets device permissions. External `http`, `https` and
  `mailto` links open in their system handlers; other schemes are blocked.
- `window.iridiumDesktop` (`platform`, `version`, `takeAppAudio`) lets the web client detect the app and claim
  per-app sound.

## Updates

The packaged app checks the GitHub releases of SkyeShade/Iridium at launch, then every 30 minutes until it finds an
update, and downloads it in the background. A green download button then appears at the top right. Pressing it
restarts into the new version; quitting normally installs it too.

Each Iridium release needs the desktop files, or the app sees no update for that version. After creating the
GitHub release `v$version` with the server archive, set `$version` to the same version without its leading `v` and
run:

```powershell
./scripts/build-desktop-release.ps1 -Version $version -Upload
```

This uploads `Iridium-Setup-<version>.exe`, its `.blockmap` (for delta updates) and `latest.yml` to
`SkyeShade/Iridium`, replacing any files with the same names.

The installer build doesn't configure code signing, so Windows may show a SmartScreen warning.

## Logs

An installed copy keeps its profile in `%APPDATA%\Iridium` and writes its log to `%APPDATA%\Iridium\logs\main.log`.
Lines containing `app audio:` explain why shared sound fell back to system loopback, and `update error:` or
`update check failed:` lines explain a failed update.

## Development

```powershell
cd Iridium.Desktop
npm ci
npm test
dotnet publish native\AppAudio\AppAudio.csproj -c Release -o native\bin   # needs VS C++ build tools
$env:IRIDIUM_NODE_URL = "http://localhost:5185"   # optional: point at a local Node
npm start
```

`IRIDIUM_USER_DATA_DIR` gives a dev or test run its own profile folder, so it doesn't share logins (or the
single-instance lock) with an installed copy. The log is then at `logs/main.log` in that folder.

To try the update flow without publishing, use a test Windows account or a VM. Build a newer version, serve its
`dist` folder over HTTP on localhost, and start an older packaged build with
`IRIDIUM_UPDATE_URL=http://localhost:<port>/` (or `http://127.0.0.1:<port>/`). Wait for the green button, then click
it to test restart-and-install, or quit to test install-on-quit. Either way the test version really installs.

## Icon

The icon sources are `branding/iridium-icon.svg` (full), `iridium-icon-small.svg` (simplified, for 16 and 32 px) and
`iridium-icon-maskable.svg` (PWA). `node branding/source/gen.cjs` regenerates them from `takes.cjs`. The desktop
installer uses `Iridium.Desktop/build/icon.ico`, which packs the small design at 16 and 32 px and the full one at 48
to 256 px.
