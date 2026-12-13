# Rathole client

The app connects out from Home Assistant to your rathole server. The server then reaches Home Assistant through that connection.

## Requirements

- Home Assistant on Intel/AMD 64-bit hardware.
- A rathole **v0.5.0** server using the `noise` transport, with a service named **`hass`**:

```toml
[server]
bind_addr = "0.0.0.0:2333"

[server.transport]
type = "noise"

[server.transport.noise]
local_private_key = "<server private key>"

[server.services.hass]
token = "<long random token>"
bind_addr = "127.0.0.1:8123"
```

Keep the service bound to `127.0.0.1` and publish it through a reverse proxy with HTTPS and a login.

## Configuration

| Option | Value |
|---|---|
| `server_address` | Server IP or host name and port, for example `203.0.113.10:2333`. |
| `token` | The `token` of the `hass` service. |
| `server_public_key` | The public key that belongs to the server's private key (`remote_public_key`). |
| `local_address` | Default `127.0.0.1:8123`. Change it only if Home Assistant listens elsewhere. |
| `extra_services` | Optional list of other apps, each with a `name` and a `local_address`. |

### Extra services

```yaml
extra_services:
  - name: jellyfin
    local_address: 127.0.0.1:8096
```

The server needs a service with the same `name` and the same `token` as `hass`, bound to `127.0.0.1` on a free port. Publish it through the reverse proxy under its own name.

Enter values without quotes. Select **Save**, then **Start**. Turn on **Watchdog** so the app restarts if it stops.

The **Log** tab shows `Control channel established` when the tunnel is up.

## Home Assistant settings

Add this to `configuration.yaml` (merge it if you already have an `http:` section), then restart Home Assistant:

```yaml
http:
  use_x_forwarded_for: true
  trusted_proxies:
    - 127.0.0.1
  ip_ban_enabled: true
  login_attempts_threshold: 5
```

`127.0.0.1` is correct because this app uses the host network. If the Home Assistant log reports a request from an untrusted proxy, use the address shown there.

Enable multi-factor authentication (TOTP) for **every** Home Assistant user, in each user's profile.

## Permissions

The app uses the **host network** so it can reach Home Assistant on `127.0.0.1`. It opens no listening ports.

## Troubleshooting

| Log message | What to check |
|---|---|
| `Option '...' is empty or has an unexpected format.` | The named option; remove quotes and spaces. |
| Connection refused or timed out | Server address, server running, and TCP port 2333 allowed by every firewall. |
| Handshake or authentication errors | Public key and token match the server. |

## Updates

Each new rathole release becomes a new app version. To install updates without a click, turn on **Auto update** on the app's **Info** tab.

When an update moves to a new rathole version, the changelog says so. Update your rathole server to the same version.
