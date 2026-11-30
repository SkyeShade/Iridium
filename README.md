<p align="center">
  <img src="branding/iridium-icon.svg" alt="Iridium icon" width="112" height="112">
</p>

# Iridium

Iridium is a chat app in the style of Discord that runs on community-hosted servers, called Nodes,
instead of one central service. Anyone can host a Node. Accounts belong to the Node they were created on
and are written as `username@node`, for example `name@iridiumonline.net`. Inside a Node, people create
communities (shown as "Servers" in the app) with text, voice and forum channels, message each other
directly, and talk in voice channels and DM calls with screen sharing.

**Status: alpha.** Iridium is in active development. Expect rough edges and changes between versions.

- Public Node: <https://iridiumonline.net>
- Latest release and Windows desktop installer: <https://github.com/SkyeShade/Iridium/releases/latest>

## Contents

- [Features](#features)
- [Using Iridium](#using-iridium)
- [Hosting a Node](#hosting-a-node)
- [Architecture](#architecture)
- [Development](#development)
- [Releasing](#releasing)
- [Documentation](#documentation)
- [Licence](#licence)

## Features

### Accounts and profiles

- Accounts on a Node, with optional password recovery by email (when the Node has SMTP configured).
  Registration can be closed per Node.
- Several saved accounts in one client, with quick account switching.
- Profiles with display name, pronouns, a Markdown bio, avatars (including animated GIF and WebP) and
  banners, each with a crop editor and a set of saved presets. Members can use a different display name
  and avatar in each community.
- Presence: online, idle, do not disturb, invisible.
- Friends (requests by username or full `user@node` identity) and blocking.

### Communities

- Create and join communities through invite links with optional expiry and use limits. Invites render
  as cards in chat.
- Text, voice and forum channels, organised in nested categories that can be reordered by dragging.
- Roles with colours and fine-grained permissions, plus per-category and per-channel permission
  overwrites for everyone, a role or a single member. Private channels and categories.
- Kick and ban members, member list sidebar, unread and mention indicators.
- Community icon, banner and custom emoji (static and animated).
- A channel can embed a published Google Doc or Google Sheet.

### Messages

- Direct messages and community channels with replies, editing, deletion and forwarding.
- Markdown: bold, italic, underline, strikethrough, spoilers, inline and fenced code, quotes, headings,
  subtext, lists and masked links, with a live preview in the composer.
- Mentions of users, roles and `@everyone` (permission-gated).
- Reactions with standard and custom emoji, an emoji picker with search and recents, and emoji
  autocomplete.
- File attachments with image previews and video playback. The size and count limits are set by the
  Node.
- YouTube embeds and Google Docs/Sheets embeds.
- Message search with filters such as `from:`, `mentions:`, `in:`, `has:`, `before:`, `after:` and
  `during:`.
- Typing indicators, per-conversation drafts, and a local message history cache in the browser.
- Dice rolls with `/roll XdY`, for example `/roll 2d20`.

### Threads and forums

- Public and private threads with locking, slow mode, automatic archiving and per-thread notification
  settings.
- Forum channels with posts, tags, pinned posts and follow/unfollow.

### Voice and screen sharing

- Voice channels in communities, and one-to-one voice calls in DMs.
- Screen sharing with sound, in voice channels and DM calls. Viewers can watch fullscreen or in a
  floating viewer that can be moved around the window.
- Noise suppression (RNNoise-based "enhanced" mode, the browser's standard mode, or off), automatic or
  manual input sensitivity, and input device selection.
- Mute, deafen, and per-person volume (10 to 300 percent) and local mute.
- In the desktop app, sharing a window sends only that program's sound, and sharing a screen sends
  everything except Iridium.

There is no camera video at the moment; video is screen sharing only.

### Apps and layout

- Web client that installs as a Progressive Web App.
- Mobile layout with swipe navigation, a long-press message action sheet and a compact call bar.
- Appearance settings for accent, background and surface colours.
- Windows desktop app with automatic updates.

## Using Iridium

### In the browser

Open the address of a Node, for example <https://iridiumonline.net>, and create an account or sign in.
The web client is served by the Node itself, so it is always the version that Node runs. To use a
different Node, open that Node's address. You can keep several accounts on the same Node and switch
between them.

### Desktop app (Windows)

Download `Iridium-Setup-<version>.exe` from the
[latest release](https://github.com/SkyeShade/Iridium/releases/latest) and run it.

- The installer is not code-signed yet, so Windows SmartScreen shows a warning the first time. Choose
  "More info", then "Run anyway".
- The app loads the web client from a Node, by default `https://iridiumonline.net`. Click the Node name
  in the title bar to use a different Node.
- The app checks for updates at launch and every 30 minutes and downloads them in the background. When
  an update is ready, a green download button appears at the top right of the title bar. Click it to
  restart into the new version; an update that is ready also installs when you quit the app.

Compared with the browser, the desktop app adds a screen-share picker for applications and screens,
per-application sound when sharing, and calls that keep running at full speed while the window is
minimised. See [docs/desktop-app.md](docs/desktop-app.md).

## Hosting a Node

A Node is one Linux server running:

- **Iridium.Server**, a self-contained Linux x64 build, so no .NET runtime is needed on the server. It runs
  as a systemd service and listens on `127.0.0.1:5080`. Data (the SQLite database and uploaded media)
  and configuration live outside the application folder.
- **nginx**, which serves the web client files directly, proxies `/api/` and `/hubs/` to the server,
  and terminates TLS.
- **LiveKit**, a self-hosted WebRTC SFU on its own hostname, which carries voice and screen-share
  media. It is optional; without it, set `Media:Provider` to `Disabled` for a text-only Node.

Each release has one archive, `iridium-linux-x64.tar.gz`, containing the server and the web client.
`scripts/update-iridium.sh` installs or updates a Node from that archive. It backs up the application
and the database, swaps in the new version, waits for `/health`, and rolls the application back if the
new version doesn't start.

Templates are in [`deploy/`](deploy): the systemd unit, the nginx site, an example
`appsettings.Production.json`, and a Docker Compose file and config for LiveKit.

- [docs/vps-deployment.md](docs/vps-deployment.md): first install, configuration, updates and logs.
- [docs/voice-calls.md](docs/voice-calls.md): LiveKit setup and the `Media` settings.

Node settings (registration, limits, email, media) are ordinary ASP.NET Core configuration. The defaults
are in [`Iridium.Server/appsettings.json`](Iridium.Server/appsettings.json). Override them in the
external config folder or with environment variables such as `Node__AllowRegistrations=false`.

## Architecture

| Project | Purpose |
| --- | --- |
| `Iridium.Protocol` | Contracts shared by server and client: DTOs, hub event names, identity format, emoji data. |
| `Iridium.Server` | ASP.NET Core Node: REST endpoints under `/api`, the SignalR hub at `/hubs/chat`, EF Core with SQLite, local media storage and image processing, embed fetching, LiveKit token issuing. |
| `Iridium.Client.Core` | UI-independent client logic: Node sessions, saved accounts, the realtime connection, messaging, voice session coordination. |
| `Iridium.UI` | Razor class library with shared components (app shell, sidebars, avatars, voice menus). |
| `Iridium.Web` | The Blazor WebAssembly client: pages, components and the JavaScript for media and browser APIs. |
| `Iridium.Desktop` | Electron shell for Windows, with GitHub auto-updates and a Native AOT helper (`native/AppAudio`) for per-application sound capture. |
| `Iridium.Tests` | xUnit tests (unit, UI contract and end-to-end flows against a real server process) and Node.js tests in `Iridium.Tests/JavaScript`. |
| `scripts/MediaBuildVerifier` | Small tool the Linux release script uses to check the media build ID in the published client. |

How the pieces talk:

- The web client is a static Blazor WebAssembly app. It calls the Node's REST API for most reads and
  writes, and keeps one SignalR connection to `/hubs/chat` for realtime events: new messages, typing,
  presence, and call and voice-channel state.
- Voice and screen-share media never pass through Iridium.Server. For a call or voice channel, the
  server checks permissions and issues a short-lived LiveKit join token. The browser then connects to
  LiveKit over WebRTC. SignalR stays the control channel for joining, muting and starting or watching
  streams.
- The server stores everything in one SQLite database and keeps uploaded files on disk. The schema is
  created and upgraded at startup.
- The desktop app is a thin shell around the web client served by the chosen Node, so most changes
  ship with a Node update rather than a desktop release.

Stack: .NET 10 (ASP.NET Core, SignalR, EF Core, Blazor WebAssembly), SQLite, SkiaSharp, AngleSharp,
the LiveKit client SDK, RNNoise (via web-noise-suppressor), Twemoji, and Electron with electron-updater.

## Development

### Prerequisites

- .NET 10 SDK.
- Node.js, for the JavaScript tests and the desktop app.
- Optional: a local LiveKit server, to test the production media path (see below).
- Optional, for the desktop app's audio helper: Visual Studio C++ build tools (Native AOT needs them).

### Run a local Node

Start the server and the web client together:

- **Rider:** run the shared **Iridium Development** run configuration in `.run/`. It starts the `http`
  launch profiles of both projects.
- **Command line**, in two terminals:

  ```powershell
  dotnet run --project Iridium.Server --launch-profile http
  dotnet run --project Iridium.Web --launch-profile http
  ```

The server listens on <http://localhost:5159> and the web client on <http://localhost:5185>. Open
the web client; in Development it connects to the local server by default. The `https` profiles use
<https://localhost:7008> (server) and <https://localhost:7027> (web) instead. Registration is open, and
the database (`iridium.db`) and uploads (`data/`) are created in `Iridium.Server/`.

### Voice in development

In Development, DM calls and voice channels connect browser to browser (peer-to-peer) by default, so
you don't need LiveKit to try voice or screen sharing locally. To test the LiveKit path that production
uses, run a local LiveKit server, start the server with the LiveKit settings, and create
`Iridium.Web/wwwroot/appsettings.Development.json` (ignored by Git) with:

```json
{ "Media": { "UseLiveKit": "true" } }
```

The full steps are in [docs/voice-calls.md](docs/voice-calls.md#local-development).

### Desktop app

```powershell
cd Iridium.Desktop
npm ci
dotnet publish native\AppAudio\AppAudio.csproj -c Release -o native\bin   # optional: per-app audio helper
$env:IRIDIUM_NODE_URL = "http://localhost:5185"                # optional: use your local Node
$env:IRIDIUM_USER_DATA_DIR = "$env:TEMP\iridium-desktop-dev"   # optional: separate profile from an installed app
npm start
```

Without the audio helper, shared sound falls back to system loopback. Auto-update is disabled when the
app is not packaged. See [docs/desktop-app.md](docs/desktop-app.md)
for testing the update flow.

### Tests

Run every suite from the repository root:

```powershell
./scripts/test-all.ps1
```

It builds the solution (Debug, plus a Release build of Iridium.Server, which some flow tests start),
runs `dotnet test`, runs every file in `Iridium.Tests/JavaScript` with `node --test`, and runs the
desktop app's tests in `Iridium.Desktop` (they only need Node.js). It exits non-zero if any suite fails.

To run one suite on its own:

```powershell
dotnet build Iridium.sln
dotnet build Iridium.Server -c Release
dotnet test Iridium.Tests/Iridium.Tests.csproj
node --test Iridium.Tests/JavaScript/*.mjs
cd Iridium.Desktop; npm test
```

## Releasing

Releases are tagged `v<version>`, for example `v0.2.12-alpha`. Every release carries both the Linux
Node archive and the desktop installer; the desktop app only sees an update if the release has its
installer assets.

1. Build the Node archive on Windows:
   `./scripts/build-linux-release.ps1 -Version 0.2.12-alpha`. This writes
   `release/iridium-linux-x64.tar.gz`.
2. Create the GitHub release `v0.2.12-alpha` and attach that archive.
3. Build and upload the desktop installer to the same release:
   `./scripts/build-desktop-release.ps1 -Version 0.2.12-alpha -Upload`. This runs the desktop tests,
   builds the audio helper and the installer, and uploads `Iridium-Setup-<version>.exe`, its
   `.blockmap` and `latest.yml` with the GitHub CLI (`gh`).
4. Update each Node:
   `sudo /opt/iridium/scripts/update-iridium.sh https://github.com/SkyeShade/Iridium/releases/download/v0.2.12-alpha/iridium-linux-x64.tar.gz`.

Details: [docs/vps-deployment.md](docs/vps-deployment.md) and [docs/desktop-app.md](docs/desktop-app.md).

## Documentation

- [docs/vps-deployment.md](docs/vps-deployment.md): installing and updating a Node on a Linux VPS.
- [docs/voice-calls.md](docs/voice-calls.md): LiveKit media, its configuration, and voice in local development.
- [docs/desktop-app.md](docs/desktop-app.md): the Electron app, its updates, development and icon sources.
- [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md): bundled third-party data and artwork, and their licences.

## Licence

Iridium is free software under the [GNU General Public License v3.0](LICENSE) or (at your option) any
later version. You can use, change and share it, and anything you distribute that's built on it must stay
under the GPL with its source available. Third-party components keep their own licences; see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
