#!/bin/sh
# Start Spottarr with the options set in Home Assistant.
set -eu

options=/data/options.json

# jq quotes every value for the shell, so passwords may contain any character.
# Empty options stay unset, so that Spottarr uses its own defaults.
settings=$(jq -r '
  {
    USENET__HOSTNAME: .usenet_hostname,
    USENET__PORT: .usenet_port,
    USENET__USETLS: .usenet_tls,
    USENET__USERNAME: .usenet_username,
    USENET__PASSWORD: .usenet_password,
    USENET__MAXCONNECTIONS: .usenet_connections,
    SPOTNET__RETENTIONDAYS: .history_days,
    SPOTNET__IMPORTBATCHSIZE: .import_batch_size,
    SPOTNET__IMPORTADULTCONTENT: .import_adult_content,
    NEWZNAB__APIKEY: .api_key,
    ADMIN__APIKEY: .admin_api_key,
    LOGGING__LOGLEVEL__DEFAULT: .log_level
  }
  | to_entries[]
  | select(.value != null and .value != "")
  | "export \(.key)=\(.value | tostring | @sh)"
' "$options")
eval "$settings"

if [ -z "${USENET__HOSTNAME:-}" ] || [ -z "${USENET__USERNAME:-}" ] || [ -z "${USENET__PASSWORD:-}" ]; then
  echo "Fill in the Usenet server, username and password on the Configuration tab." >&2
  exit 1
fi

# Spottarr collects spots from this date on and removes them after the same number of days.
SPOTNET__RETRIEVEAFTER=$(date -u -d "@$(($(date +%s) - ${SPOTNET__RETENTIONDAYS:-365} * 86400))" +%Y-%m-%dT%H:%M:%SZ)
export SPOTNET__RETRIEVEAFTER

echo "Spottarr uses ${USENET__HOSTNAME} and keeps spots from ${SPOTNET__RETRIEVEAFTER} on."
if [ -z "${NEWZNAB__APIKEY:-}" ]; then
  echo "No API key is set. Everyone who can reach this port can search."
fi

chown app:app /data
for file in /data/spottarr.db*; do
  if [ -e "$file" ]; then chown app:app "$file"; fi
done

cd /app
exec su -s /bin/sh app -c 'exec dotnet Spottarr.Web.dll'
