#!/command/with-contenv bashio
# Builds client.toml from the app options and runs rathole. Never logs secrets.
set -e

server_address="$(bashio::config 'server_address')"
token="$(bashio::config 'token')"
server_public_key="$(bashio::config 'server_public_key')"
local_address="$(bashio::config 'local_address')"

check() { # option-name value regex
    if ! [[ "$2" =~ $3 ]]; then
        bashio::exit.nok "Option '$1' is empty or has an unexpected format."
    fi
}
check server_address "${server_address}" '^[A-Za-z0-9.-]+:[0-9]{1,5}$'
check token "${token}" '^[A-Za-z0-9]{32,128}$'
check server_public_key "${server_public_key}" '^[A-Za-z0-9+/]{43}=$'
check local_address "${local_address}" '^[A-Za-z0-9.-]+:[0-9]{1,5}$'

umask 077
cat > /tmp/rathole-client.toml <<EOF
[client]
remote_addr = "${server_address}"

[client.transport]
type = "noise"

[client.transport.noise]
remote_public_key = "${server_public_key}"

[client.services.hass]
token = "${token}"
local_addr = "${local_address}"
EOF

bashio::log.info "Connecting to ${server_address}, forwarding to ${local_address}"
export RUST_LOG=info
exec /usr/local/bin/rathole --client /tmp/rathole-client.toml
