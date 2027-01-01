# Linux Dedicated Server Deployment Template

**Status:** deployment template only. It has not been installed on a host or load-tested.
**Runtime:** Godot 4.7.2 Linux dedicated-server export.
**Default game port:** UDP 47710.

## Package layout

Place the CI-produced server artifact contents in `/opt/ionfall/server/`:

- `ionfall_server.x86_64`
- `ionfall_server.pck`
- `libdaki_native.linux.template_release.x86_64.so`
- generated GDExtension manifest and any other files emitted by the export

Install `daki_server.sh` at `/opt/ionfall/server/daki_server.sh` and the service template at `/etc/systemd/system/ionfall-server@.service`.

The launcher validates map, mode, port, bot count, executable and PCK before starting. It uses argument arrays (no `eval`), starts the existing `server/server_main.gd` runtime headlessly, disables LAN discovery, and translates SIGTERM/SIGINT into the existing `--stop-file` graceful-shutdown mechanism. Each systemd instance receives isolated state and runtime directories (`/var/lib/ionfall-<instance>` and `/run/ionfall-<instance>`).

## One-time host setup

Run as an administrator on a Linux host you control:

```sh
sudo useradd --system --home-dir /var/lib/ionfall --create-home --shell /usr/sbin/nologin ionfall
sudo install -d -o ionfall -g ionfall -m 0750 /opt/ionfall/server /var/lib/ionfall
sudo install -d -o root -g ionfall -m 0750 /etc/ionfall
sudo install -m 0644 ionfall-server@.service /etc/systemd/system/ionfall-server@.service
sudo install -m 0755 daki_server.sh /opt/ionfall/server/daki_server.sh
sudo chown -R root:root /opt/ionfall/server
sudo chmod 0755 /opt/ionfall/server/ionfall_server.x86_64
sudo chmod 0644 /opt/ionfall/server/ionfall_server.pck
sudo chmod 0644 /opt/ionfall/server/libdaki_native.linux.template_release.x86_64.so
```

Copy the exported artifact files into the server directory before enabling the service. The GDExtension manifest and all exported files must retain their relative paths. systemd creates an isolated writable state directory for each instance; Godot's `user://` data is therefore not shared between ports.

## Instance configuration

Create `/etc/ionfall/server-47710.env`:

```ini
IONFALL_PORT=47710
IONFALL_MAP=station
IONFALL_MODE=ffa
IONFALL_BOTS=0
IONFALL_BOT_DIFFICULTY=normal
IONFALL_SERVER_NAME="IONFALL EU West 01"
IONFALL_STATUS_INTERVAL=10
```

Then enable one instance:

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now ionfall-server@47710.service
sudo systemctl status ionfall-server@47710.service
sudo journalctl -u ionfall-server@47710.service -f
```

Open only the configured gameplay port as **UDP** in the host firewall and upstream firewall. Do not expose administrative endpoints or the operating system management port to game clients.

## Graceful stop

```sh
sudo systemctl stop ionfall-server@47710.service
```

systemd signals the launcher; it writes the stop file consumed by `server/server_main.gd`, which notifies clients and closes the transport before exiting. If shutdown does not complete within 10 seconds, systemd's final kill policy applies.

## Important limitations

- This template is for one Linux server process per instance. It does not implement a backend manager, server registration, matchmaking, signed tickets, DTLS provisioning, account identity, cloud progression, remote administration or fleet autoscaling.
- Existing current public online play remains EOS P2P; this template does not switch clients to dedicated servers.
- The server currently uses the existing HELLO admission path. Do not expose it to the public internet as a trusted competitive server until the signed-ticket and DTLS stages in `docs/online-infrastructure/SECURITY_MODEL.md` are implemented and tested.
- No cloud provider, monthly spend, or production deployment is included.
