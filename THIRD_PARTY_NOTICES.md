# Third-party notices

Iridium is licensed under GPL-3.0-or-later (see `LICENSE`). The components below keep their own licences.

Paths in this file are as they appear in the Linux release archive, `iridium-linux-x64.tar.gz`. `LICENSE`,
this file and `UNICODE-LICENSE.txt` are at the archive root. `web/` is the published web client; in the
source tree it's `Iridium.Web/wwwroot/`, and on an installed Node it's `/opt/iridium/app/web/`. The Windows
desktop app keeps `LICENSE` and this file in its `resources` folder (by default
`%LOCALAPPDATA%\Programs\iridium-desktop\resources`).

## Web client

### Unicode Emoji 17.0 data

Iridium includes `emoji-test.txt` from the Unicode Emoji 17.0 data files, under the Unicode License v3
(SPDX: Unicode-3.0). The licence is in `UNICODE-LICENSE.txt` (`Iridium.Protocol/UNICODE-LICENSE.txt` in the
source tree).

### Twemoji v17.0.3

Iridium bundles commonly used Twemoji SVG artwork and lazy-loads other standard emoji artwork from the same
pinned release via jsDelivr. The artwork comes from
[jdecked/twemoji](https://github.com/jdecked/twemoji/tree/v17.0.3).

The Twemoji graphics are licensed under the Creative Commons Attribution 4.0 International license
(CC BY 4.0). Copyright 2022-present Jason Sofonia and Justine De Caires; copyright 2014-2021 Twitter. The
graphics licence is in `web/vendor/twemoji/LICENSE-GRAPHICS`.

Twemoji software is licensed under the MIT License. Its licence is in `web/vendor/twemoji/LICENSE-CODE`.

### web-noise-suppressor 0.4.2 and RNNoise

Iridium bundles the RNNoise worklet and WebAssembly builds from
[sapphi-red/web-noise-suppressor](https://github.com/sapphi-red/web-noise-suppressor) 0.4.2 in
`web/lib/web-noise-suppressor` for enhanced noise suppression in voice.

- web-noise-suppressor is licensed under the MIT License. Copyright (c) 2022 翠 / green. The licence is in
  `web/lib/web-noise-suppressor/LICENSE`.
- Its RNNoise build comes from [shiguredo/rnnoise-wasm](https://github.com/shiguredo/rnnoise-wasm),
  licensed under the Apache License 2.0 (copyright Shiguredo Inc.). The licence is in
  `web/lib/web-noise-suppressor/LICENSE-RNNOISE-WASM`.
- [RNNoise](https://github.com/xiph/rnnoise) is licensed under the BSD 3-Clause License. Copyright (c)
  2007-2017, 2024 Jean-Marc Valin, 2023 Amazon, 2017 Mozilla, 2005-2017 Xiph.Org Foundation and 2003-2004
  Mark Borgerding. The licence is in `web/lib/web-noise-suppressor/LICENSE-RNNOISE`.

### LiveKit client SDK 2.22.0

Iridium bundles the [LiveKit JavaScript client SDK](https://github.com/livekit/client-sdk-js) 2.22.0 in
`web/lib/livekit` for voice and screen-share media. It is licensed under the Apache License 2.0 (copyright
LiveKit, Inc.). The licence is in `web/lib/livekit/LICENSE`.

### Bootstrap 5.3.3 and Popper

Iridium bundles [Bootstrap](https://getbootstrap.com/) 5.3.3 in `web/lib/bootstrap`, under the MIT License,
copyright 2011-2024 The Bootstrap Authors. The Bootstrap JavaScript and CSS files carry this notice in their
headers. The `bootstrap.bundle.js` files also include [Popper](https://popper.js.org/), under the MIT License,
copyright 2019 Federico Zivolo. The MIT License text is at the end of this file.

## Server release

The Linux release is self-contained, so `server/` also includes the .NET runtime and the server's NuGet
dependencies.

- The .NET runtime and ASP.NET Core, under the MIT License, copyright .NET Foundation and Contributors. The
  components they include are listed in `THIRD-PARTY-NOTICES.TXT` in the `Microsoft.NETCore.App.Runtime.linux-x64`
  and `Microsoft.AspNetCore.App.Runtime.linux-x64` NuGet packages.
- Entity Framework Core, Microsoft.Data.Sqlite and Microsoft.OpenApi, under the MIT License, copyright
  Microsoft Corporation.
- [SQLitePCLRaw](https://github.com/ericsink/SQLitePCL.raw) 2.1.14 (`SQLitePCLRaw.bundle_e_sqlite3`), under
  the Apache License 2.0, copyright 2014-2024 SourceGear, LLC. Its native library (`libe_sqlite3.so`) is a
  build of [SQLite](https://sqlite.org/copyright.html), which is in the public domain. The Apache License 2.0
  text is in `web/lib/livekit/LICENSE`.
- [SkiaSharp](https://github.com/mono/SkiaSharp) 4.151.1 and its native library (`libSkiaSharp.so`, from
  `SkiaSharp.NativeAssets.Linux.NoDependencies`), under the MIT License, copyright 2015-2016 Xamarin, Inc. and
  2017-2018 Microsoft Corporation. The native library includes Skia and other components (among them
  libpng, libjpeg-turbo, libwebp, FreeType, HarfBuzz and zlib) whose notices are in `THIRD-PARTY-NOTICES.txt`
  in that NuGet package.
- [AngleSharp](https://anglesharp.github.io/) 1.7.2, under the MIT License, copyright 2013-2026 AngleSharp,
  and AngleSharp.Css 1.0.2, under the MIT License, copyright AngleSharp.Css.

## Desktop app

The Windows desktop app is built with [Electron](https://www.electronjs.org/) (MIT License, copyright
Electron contributors and 2013-2020 GitHub Inc.), which includes Chromium and other components under their
own licences. The installed app carries them in `LICENSE.electron.txt` and `LICENSES.chromium.html` in its
install folder. Updates use [electron-updater](https://github.com/electron-userland/electron-builder) (MIT
License, copyright 2015 Loopline Systems). The audio helper, `resources\bin\iridium-app-audio.exe`, is
compiled with .NET Native AOT and includes parts of the .NET runtime (MIT License, copyright .NET Foundation
and Contributors).

## MIT License text

The components above that use the MIT License are distributed under this text, with the copyright line
given for each.

```text
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
