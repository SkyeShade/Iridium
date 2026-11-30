# Manual VPS deployment

Iridium ships as one `iridium-linux-x64.tar.gz` archive per release. It contains a self-contained Linux x64
server under `server/`, the Blazor WebAssembly client under `web/`, an informational `release.json`, and the
licence files (`LICENSE`, `THIRD_PARTY_NOTICES.md`, `UNICODE-LICENSE.txt`). The VPS doesn't need a
system-wide .NET runtime.

```text
/opt/iridium/
  app/
    server/       # replaced by an update
    web/          # replaced by an update
  data/           # SQLite database and uploaded media
  config/         # local configuration and secrets
  backups/        # application and database backups made by the updater
  scripts/
    update-iridium.sh
```

## Build a release on Windows

From the repository root in PowerShell, with `$version` set to the release version without its leading `v`:

```powershell
./scripts/build-linux-release.ps1 -Version $version
```

The archive is written to `release/iridium-linux-x64.tar.gz` (`release/` is ignored by Git). Upload it to the
GitHub release `v$version`. Release maintainers also attach the desktop installer, its `.blockmap` and
`latest.yml` to the same release (see [Desktop app](desktop-app.md#updates)); Node operators only need the
Linux archive.

## First install

The examples assume Debian or Ubuntu, nginx, systemd and the hostname `iridium.example.com`, and run from a
checkout of this repository on the VPS (they install files from `scripts/` and `deploy/`).

```bash
sudo useradd --system --home /opt/iridium --shell /usr/sbin/nologin iridium
sudo mkdir -p /opt/iridium/{app,data,config,backups,scripts}
sudo install -m 0755 scripts/update-iridium.sh /opt/iridium/scripts/update-iridium.sh
sudo install -m 0644 deploy/iridium-server.service /etc/systemd/system/iridium-server.service
sudo install -m 0644 deploy/nginx-iridium.conf /etc/nginx/sites-available/iridium
sudo ln -s /etc/nginx/sites-available/iridium /etc/nginx/sites-enabled/iridium
sudo systemctl daemon-reload
sudo systemctl enable iridium-server.service
```

Edit `/etc/nginx/sites-available/iridium` before enabling it publicly: set `server_name` to your hostname and
add TLS for it (for example with certbot). nginx serves `/opt/iridium/app/web` directly and proxies `/api/`
and `/hubs/` to Kestrel on `127.0.0.1:5080`; there's no separate web service. The template sets
`client_max_body_size 201m`, which covers the default 200 MiB attachment limit plus 1 MiB of request
overhead. Without it, nginx rejects anything over 1 MiB with HTTP 413. If you raise `Node:MaxAttachmentBytes`,
raise this to match. Then check and reload nginx:

```bash
sudo nginx -t && sudo systemctl reload nginx
```

### Configuration

Copy `deploy/appsettings.Production.example.json` to `/opt/iridium/config/appsettings.Production.json` and
set `Node:PublicAuthority` to your public HTTPS URL.

Set `AllowedHosts` to your public hostname plus `localhost;127.0.0.1`, for example
`iridium.example.com;localhost;127.0.0.1`. **If `AllowedHosts` lists only the public hostname, the updater's
health check on `127.0.0.1` gets HTTP 400 and it rolls back a working release.**

The example closes registration. To create the first accounts, add `Node__AllowRegistrations=true` to
`/opt/iridium/config/iridium.env` and restart the service with `sudo systemctl restart iridium-server.service`.
Remove the line and restart again when registration should close.

Put secrets (SMTP password, LiveKit key and secret) in `iridium.env` or the JSON file, and make both owned by
root and readable only by root and the `iridium` group (`chown root:iridium` and `chmod 0640`). Never commit
them. Nested settings in environment variables use double underscores, for example
`Node__AllowRegistrations=false`.

The systemd unit sets these two variables:

```text
IRIDIUM_DATA_DIR=/opt/iridium/data
IRIDIUM_CONFIG_DIR=/opt/iridium/config
```

`IRIDIUM_CONFIG_DIR` loads `appsettings.json` and `appsettings.<Environment>.json` from that folder if they
exist; environment variables override them. `IRIDIUM_DATA_DIR` then places the database at `iridium.db` and
uploads in `attachments/` inside that folder, whatever the JSON files say. Without it, the
application-relative development defaults apply.

### Install the first release

Set `release_url` to the archive URL of the version you want, then run the updater:

```bash
release_url="https://github.com/SkyeShade/Iridium/releases/download/v<version>/iridium-linux-x64.tar.gz"
sudo /opt/iridium/scripts/update-iridium.sh "$release_url"
```

The updater has no private GitHub release lookup. To deploy from a private repository, download the archive
with authenticated tooling, for example
`gh release download v<version> -R <owner>/<repository> -p iridium-linux-x64.tar.gz -D /tmp/iridium`, and pass
a `file:///tmp/iridium/iridium-linux-x64.tar.gz` URL. Leave `GITHUB_TOKEN` unset: if it's set, the updater
sends it as a bearer token to whatever URL you give it.

Voice channels, DM calls and screen sharing need a LiveKit server; see [Node media deployment](voice-calls.md).
Without it, set `Media:Provider` to `Disabled` for a text-only Node.

## Update

```bash
release_url="https://github.com/SkyeShade/Iridium/releases/download/v<version>/iridium-linux-x64.tar.gz"
sudo /opt/iridium/scripts/update-iridium.sh "$release_url"
```

Use an archive from a source you trust. While the service is still running, the updater downloads the
archive, rejects absolute or `..` paths, and checks that it contains `server/Iridium.Server` and
`web/index.html`. It doesn't verify a signature or checksum.

It then stops the service, archives the current `app/server` and `app/web`, archives `iridium.db` with any
`-wal` and `-shm` files, swaps in the new application directories and starts the service. `data/`, `config/`
and `backups/` are never replaced. It checks that the service is active and `/health` answers, up to
`HEALTH_ATTEMPTS` times (default 30, about a second apart).

If the start or health check fails, it puts the previous application back and checks it again. It leaves
the database as it is, because the old application can't safely undo a schema upgrade; see
[Backups and restore](#backups-and-restore) to restore it by hand. On a first install there is nothing to
restore, so it leaves the failed release in place for diagnosis.

These variables change the updater's defaults for a nonstandard installation:

```bash
sudo IRIDIUM_ROOT=/srv/iridium SERVICE_USER=iridium SERVICE_GROUP=iridium \
  SERVICE_NAME=iridium-server.service HEALTH_URL=http://127.0.0.1:5080/health HEALTH_ATTEMPTS=30 \
  SQLITE_DB=/srv/iridium/data/iridium.db \
  /srv/iridium/scripts/update-iridium.sh "$release_url"
```

`IRIDIUM_ROOT` only changes where the updater works. If you move the installation, also change the paths in
the systemd unit, the nginx site and the LiveKit Compose file.

## Backups and restore

Each update leaves two archives in `/opt/iridium/backups/` with the same timestamp:
`app-<timestamp>.tar.gz` (the previous `server/` and `web/`) and `iridium-db-<timestamp>.tar.gz` (the
database as it was before the update). They stay on the same machine and aren't pruned. They don't include
uploaded media (`data/attachments/`), `config/`, or LiveKit's configuration and certificates.

For a backup you can restore elsewhere, stop the service so the database is consistent, archive the
application, data and configuration together, and copy the archive off the machine:

```bash
sudo systemctl stop iridium-server.service
sudo tar -czf /root/iridium-node-backup.tar.gz -C /opt/iridium app data config
sudo systemctl start iridium-server.service
```

`config/` holds secrets, so store the archive somewhere protected. With the repository's LiveKit template,
`config/` also holds `livekit.yaml` and `livekit-certs/`.

To return to the state before an update, use the two updater archives with the same timestamp. This
discards everything written to the database since that update. The failed database and application are
moved aside rather than deleted:

```bash
sudo systemctl stop iridium-server.service
cd /opt/iridium
failed="backups/failed-$(date -u +%Y%m%d-%H%M%S)"
sudo mkdir "$failed"
sudo mv data/iridium.db* app/server app/web "$failed/"
sudo tar -xzf backups/iridium-db-<timestamp>.tar.gz -C data
sudo tar -xzf backups/app-<timestamp>.tar.gz -C app
sudo chown -R iridium:iridium app/server app/web data
sudo systemctl start iridium-server.service
curl --fail http://127.0.0.1:5080/health
```

To restore a full backup on a new server, do the [first install](#first-install) steps up to the release
install, extract the backup into `/opt/iridium` (`sudo tar -xzf iridium-node-backup.tar.gz -C /opt/iridium`),
run `sudo chown -R iridium:iridium /opt/iridium/app /opt/iridium/data`, and start the service.

## Status and logs

```bash
systemctl status iridium-server.service
journalctl -u iridium-server.service -f
curl --fail http://127.0.0.1:5080/health
```

Message and profile media are stored under stable object keys, not absolute paths, so moving `data/` to a new
location keeps them working. Keep `data/attachments/` with the database when you move a Node.

## Troubleshooting

- The updater rolls back a release that looks fine, and `curl -i http://127.0.0.1:5080/health` returns
  HTTP 400: `AllowedHosts` doesn't include `127.0.0.1`. See [Configuration](#configuration).
- Uploads over 1 MiB fail with HTTP 413: the nginx site is missing `client_max_body_size`, or it's smaller
  than the Node's attachment limit.
- Text chat works but voice and screen sharing don't: see
  [Troubleshooting in the media guide](voice-calls.md#troubleshooting).
