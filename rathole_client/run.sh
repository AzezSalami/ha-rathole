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

# Extra services, for example another add-on. The server must have a service
# with the same name and token.
used=" hass "
if bashio::config.has_value 'extra_services'; then
    for i in $(bashio::config 'extra_services|keys'); do
        name="$(bashio::config "extra_services[${i}].name")"
        address="$(bashio::config "extra_services[${i}].local_address")"
        check "extra_services name" "${name}" '^[a-z0-9]([a-z0-9-]*[a-z0-9])?$'
        check "extra_services local_address" "${address}" '^[A-Za-z0-9.-]+:[0-9]{1,5}$'
        if [[ "${used}" == *" ${name} "* ]]; then
            bashio::exit.nok "Service name '${name}' is used twice ('hass' is Home Assistant itself)."
        fi
        used="${used}${name} "
        printf '\n[client.services.%s]\ntoken = "%s"\nlocal_addr = "%s"\n' \
            "${name}" "${token}" "${address}" >> /tmp/rathole-client.toml
        bashio::log.info "Also forwarding '${name}' to ${address}"
    done
fi

bashio::log.info "Connecting to ${server_address}, forwarding to ${local_address}"
export RUST_LOG=info
exec /usr/local/bin/rathole --client /tmp/rathole-client.toml
