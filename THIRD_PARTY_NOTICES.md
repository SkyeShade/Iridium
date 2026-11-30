# Third-party notices

## Unicode Emoji 17.0 data

Iridium includes `emoji-test.txt` from the Unicode Emoji 17.0 data files. Unicode data files are
provided under the Unicode License v3 (SPDX: Unicode-3.0). The license is included at
`Iridium.Protocol/UNICODE-LICENSE.txt`.

## Twemoji v17.0.3

Iridium bundles commonly used Twemoji SVG artwork and lazy-loads other standard emoji artwork from
the same pinned release via jsDelivr. The artwork originates from
[jdecked/twemoji](https://github.com/jdecked/twemoji/tree/v17.0.3).

The Twemoji graphics are licensed under the Creative Commons Attribution 4.0 International license
(CC BY 4.0). Copyright 2022-present Jason Sofonia and Justine De Caires; copyright 2014-2021 Twitter.
The complete graphics license is included at
`Iridium.Web/wwwroot/vendor/twemoji/LICENSE-GRAPHICS`.

Twemoji software is licensed under the MIT License. Its license is included at
`Iridium.Web/wwwroot/vendor/twemoji/LICENSE-CODE`.

## web-noise-suppressor 0.4.2 and RNNoise

Iridium bundles the RNNoise worklet and WebAssembly builds from
[sapphi-red/web-noise-suppressor](https://github.com/sapphi-red/web-noise-suppressor) 0.4.2 in
`Iridium.Web/wwwroot/lib/web-noise-suppressor` for enhanced noise suppression in voice.

- web-noise-suppressor is licensed under the MIT License. Copyright (c) 2022 翠 / green. The license is
  included at `Iridium.Web/wwwroot/lib/web-noise-suppressor/LICENSE`.
- Its RNNoise build comes from [shiguredo/rnnoise-wasm](https://github.com/shiguredo/rnnoise-wasm),
  licensed under the Apache License 2.0 (copyright Shiguredo Inc.). The license is included at
  `Iridium.Web/wwwroot/lib/web-noise-suppressor/LICENSE-RNNOISE-WASM`.
- [RNNoise](https://github.com/xiph/rnnoise) is licensed under the BSD 3-Clause License. Copyright (c)
  2007-2017, 2024 Jean-Marc Valin, 2023 Amazon, 2017 Mozilla, 2005-2017 Xiph.Org Foundation and
  2003-2004 Mark Borgerding. The license is included at
  `Iridium.Web/wwwroot/lib/web-noise-suppressor/LICENSE-RNNOISE`.

## LiveKit client SDK 2.22.0

Iridium bundles the [LiveKit JavaScript client SDK](https://github.com/livekit/client-sdk-js) 2.22.0 in
`Iridium.Web/wwwroot/lib/livekit` for voice and screen-share media. It is licensed under the Apache License 2.0
(copyright LiveKit, Inc.). The license is included at `Iridium.Web/wwwroot/lib/livekit/LICENSE`.

## Bootstrap 5.3.3

Iridium bundles [Bootstrap](https://getbootstrap.com/) 5.3.3 in `Iridium.Web/wwwroot/lib/bootstrap`. Bootstrap is
licensed under the MIT License, copyright 2011-2024 The Bootstrap Authors; the notice is kept in the header of each
bundled file.

## Desktop app

The Windows desktop app is built with [Electron](https://www.electronjs.org/) (MIT License, copyright OpenJS
Foundation and Electron contributors), which includes Chromium and other components under their own licenses; the
installed app carries them in `LICENSE.electron.txt` and `LICENSES.chromium.html`. Updates use
[electron-updater](https://github.com/electron-userland/electron-builder) (MIT License, copyright Loopline Systems
and electron-builder contributors).
