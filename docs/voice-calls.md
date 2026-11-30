# Node media deployment (LiveKit SFU)

SignalR carries call state, voice-channel membership, mute and speaking updates, and screen-share controls. In
production, clients send call audio and screen shares to a self-hosted LiveKit SFU over WebRTC; neither SignalR
nor ASP.NET request bodies carry media.

Outside Development, the server registers only the LiveKit adapters and rejects direct peer signalling, with no
fallback to peer-to-peer. Development runs peer-to-peer by default (see [Local development](#local-development)).

## Iridium.Server configuration

Keep these values in external production configuration (for example
`/opt/iridium/config/appsettings.Production.json` or environment variables), never in source control. Add the
`Media` property inside the file's top-level JSON object:

```json
{
  "Media": {
    "Provider": "LiveKit",
    "PublicUrl": "wss://media.example.net",
    "ApiKey": "replace-with-livekit-api-key",
    "ApiSecret": "replace-with-livekit-api-secret",
    "JoinTokenLifetimeSeconds": 300,
    "Voice": {
      "Bitrate": 96000
    },
    "RingTimeoutSeconds": 30,
    "SignalingLossTimeoutSeconds": 45
  }
}
```

The environment variables are `Media__Provider`, `Media__PublicUrl`, `Media__ApiKey`, `Media__ApiSecret`,
`Media__JoinTokenLifetimeSeconds`, `Media__Voice__Bitrate`, `Media__RingTimeoutSeconds` and
`Media__SignalingLossTimeoutSeconds`. Voice bitrate defaults to 96000 bps and is clamped to 64000 to 128000 bps.
Join-token lifetime is clamped to 60 to 900 seconds.

The API key and secret must match LiveKit's `keys` configuration. `ApiSecret` stays on the server. Iridium issues
short-lived HS256 participant JWTs whose subject is the account ID and whose video grant names the room and allows
publishing and subscribing.

Set `Provider` to `Disabled` to run a text-only Node; `/api/server-info` then reports voice and screen sharing as
unavailable. With `Provider` set to `LiveKit`, a `PublicUrl` that isn't an absolute `ws://` or `wss://` URL, or a
missing key or secret, also disables media and logs an error at startup (without the secret). Text chat still
works. Startup can't detect a secret that doesn't match LiveKit's, an unreachable host or a bad certificate; see
[Troubleshooting](#troubleshooting).

## Rooms and tracks

- DM call room: `iridium-direct-{CallId}`. Media access is issued only once the call is accepted, and only to the
  connection selected for that participant.
- Server voice room: `iridium-community-{CommunityId}-voice-{ChannelId}`. Iridium's channel permission and
  joined-room checks run before a token is issued.
- IDs in room names, and the participant identity (the account ID, never the display name), are GUIDs written as
  32 hexadecimal digits without hyphens.
- The Iridium client subscribes to microphone tracks automatically. When you choose Watch, it subscribes to that
  screen share's video and audio. The LiveKit token itself allows subscribing to anything in the room.

LiveKit handles reconnects and the ICE transport between each client and the SFU. Iridium allows one active voice
session per account, and its disconnect cleanup removes call, voice and stream state. Per-user volume (10 to 300
percent), local mute and deafen use the browser's Web Audio gain graph.

## VPS deployment

Use a separate hostname such as `media.example.net`; no Iridium domain is hardcoded. The templates in
`deploy/livekit` run LiveKit beside Iridium with host networking and read `/opt/iridium/config/livekit.yaml` and
`/opt/iridium/config/livekit-certs/` read-only. Generate long random API key and secret values and put the same
pair in the Iridium configuration.

1. Point the media hostname's A record at the VPS. Add an AAAA record only if LiveKit is reachable over IPv6.
2. LiveKit's official `livekit/generate` VM configuration (with Caddy and TURN/TLS) is the most complete option.
   For the smaller repository template, copy `deploy/livekit/livekit.example.yaml` to
   `/opt/iridium/config/livekit.yaml`, replace its example key, secret and domain, put the hostname's trusted
   `fullchain.pem` and `privkey.pem` in `/opt/iridium/config/livekit-certs`, and restrict their permissions.
3. Install the Compose file and start LiveKit. Docker's `restart: unless-stopped` restarts it after a failure.

   ```bash
   sudo mkdir -p /opt/iridium/livekit
   sudo install -m 0644 deploy/livekit/docker-compose.yml /opt/iridium/livekit/docker-compose.yml
   sudo docker compose -f /opt/iridium/livekit/docker-compose.yml up -d
   ```

4. Terminate TLS for `media.example.net` and proxy HTTPS and WebSocket upgrade requests to LiveKit on local port
   7880. The repository's nginx site only covers the chat hostname, so this needs its own server block (or Caddy
   from the official configuration). Set `Media:PublicUrl` to `wss://media.example.net`.
5. Open TCP 7881 for ICE over TCP and UDP 50000 to 60000 for WebRTC media (or configure LiveKit's UDP mux port
   instead). With the template's TURN settings, also open UDP 3478 and TCP 5349. Allow HTTPS on 443 for the media
   hostname.
6. Test a DM call and a voice channel with people on two different networks. Check screen sharing, reconnecting,
   switching accounts and leaving the call.

Monitor LiveKit's capacity, and upgrade the pinned browser SDK and the server image together after testing them.

## Troubleshooting

When text chat works but voice or screen sharing doesn't:

1. Check `curl -s https://iridium.example.com/api/server-info`. If `voiceEnabled` and `screenShareEnabled` are
   `false`, the Node has media disabled or its LiveKit settings are invalid; look for "LiveKit media is enabled
   but its configuration is unusable" in `journalctl -u iridium-server.service`.
2. If they're `true` but joining fails, read LiveKit's log with
   `sudo docker compose -f /opt/iridium/livekit/docker-compose.yml logs -f livekit`. Check that the key and secret
   match on both sides, that `wss://media.example.net` has a valid certificate, and that the ports above are open.

## Safe diagnostics

Development builds log the provider, room kind and LiveKit connection and reconnect state without logging join
tokens, API secrets, SDP, candidate addresses or authentication tokens. The Development P2P adapters also log ICE
candidate types. The LiveKit client reads selected candidate-pair statistics for round-trip time and available
bitrate. LiveKit's own server and browser logs are the authoritative transport diagnostics.

## Local development

In Development, `Iridium.Server/appsettings.Development.json` sets `Media:Provider` to `DevelopmentPeerToPeer` with
`Media:EnableDevelopmentCommunityPeerMesh` on, and a Development build of the web client uses its P2P adapters
unless `Media:UseLiveKit` is `"true"`. DM calls then connect browser to browser, and voice channels use a peer mesh
limited by `Media:DevelopmentCommunityPeerLimit` (default 6, clamped to 2 to 12 participants). That P2P code
(`WebRtcCallMediaService`, `BrowserCommunityVoiceMediaClient`, `voiceCall.js`, `communityVoiceMedia.js`, the peer
SDP/ICE hub methods and contracts, and the TURN REST credential settings used only by direct P2P) isn't used in
production.

1. Run a local LiveKit server, for example `livekit-server --dev`, which listens on `ws://localhost:7880` with the
   API key `devkey` and secret `secret`.
2. In a PowerShell terminal, start Iridium.Server with the local LiveKit settings:

   ```powershell
   $env:Media__Provider = "LiveKit"
   $env:Media__PublicUrl = "ws://localhost:7880"
   $env:Media__ApiKey = "devkey"
   $env:Media__ApiSecret = "secret"
   $env:Media__EnableDevelopmentCommunityPeerMesh = "false"
   dotnet run --project Iridium.Server --launch-profile http
   ```

3. Create `Iridium.Web/wwwroot/appsettings.Development.json` (ignored by Git) so the web client uses the LiveKit
   adapters, then start Iridium.Web as usual:

   ```json
   { "Media": { "UseLiveKit": "true" } }
   ```
