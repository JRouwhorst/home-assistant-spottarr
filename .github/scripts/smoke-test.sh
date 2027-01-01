#!/usr/bin/env bash
# Starts the image the way Home Assistant does, imports a few made-up spots and searches them.
set -euo pipefail
image=$1
here=$(cd "$(dirname "$0")" && pwd)
url=http://127.0.0.1:8383
username="user@example.test"
password="p\$w 'quote' \"double\" \\ \`x\` #1"
data=$(mktemp -d)

python3 "$here/fake_usenet.py" "$username" "$password" 120 &
usenet=$!
cleanup() {
  docker logs spottarr-smoke || true
  docker rm -f spottarr-smoke > /dev/null 2>&1 || true
  kill "$usenet"
}
trap cleanup EXIT

jq -n --arg username "$username" --arg password "$password" '{
  usenet_hostname: "usenet.test", usenet_port: 1119, usenet_tls: false,
  usenet_username: $username, usenet_password: $password, usenet_connections: 2,
  history_days: 30, import_batch_size: 100, import_adult_content: false,
  api_key: "test key", log_level: "Information"
}' > "$data/options.json"
sudo chown root:root "$data" "$data/options.json"
sudo chmod 600 "$data/options.json"

docker run -d --init --name spottarr-smoke -e TZ=Europe/Amsterdam \
  -e 'SPOTNET__IMPORTSPOTSSCHEDULE=*/5 * * * * ? *' \
  --add-host usenet.test:host-gateway \
  -p 127.0.0.1:8383:8383 -v "$data:/data" "$image" > /dev/null

for _ in $(seq 60); do
  curl -fsS -o /dev/null "$url/healthz" 2> /dev/null && break
  sleep 1
done
curl -fsS "$url/healthz"
echo

# Spottarr itself must not run as root.
test "$(docker exec spottarr-smoke sh -c 'for p in /proc/[0-9]*; do
  if tr "\0" " " < $p/cmdline | grep -q "^dotnet Spottarr"; then stat -c %u $p; fi; done')" = 1654

search() { curl -fsS -G "$url/newznab/api" -d t=search -d q=Example --data-urlencode "apikey=$1"; }

# A wrong key is refused.
search wrong | grep -q "Incorrect user credentials"

# The import normally runs every five minutes. The schedule above makes it every five seconds.
for _ in $(seq 60); do
  search "test key" | grep "Example.Show.S01E120" > /dev/null && break
  sleep 1
done
search "test key" | grep "Example.Show.S01E120" > /dev/null
# The first batch has no spot with a category. The import must get past it.
category() { curl -fsS -G "$url/newznab/api" -d t=search -d cat=5000 --data-urlencode "apikey=test key"; }
for _ in $(seq 60); do
  category | grep "Example.Show.S01E120" > /dev/null && break
  sleep 1
done
category | grep "Example.Show.S01E120" > /dev/null

curl -fsS "$url/newznab/api?t=caps" | grep "<caps" > /dev/null

# The password must not end up in the log, and the app must stop by itself.
if docker logs spottarr-smoke 2>&1 | grep -qF "$password"; then exit 1; fi
docker stop --time 60 spottarr-smoke > /dev/null
test "$(docker inspect -f '{{.State.ExitCode}}' spottarr-smoke)" != 137

# After a restart the spots are still there.
docker start spottarr-smoke > /dev/null
for _ in $(seq 60); do
  curl -fsS -o /dev/null "$url/healthz" 2> /dev/null && break
  sleep 1
done
search "test key" | grep "Example.Show.S01E120" > /dev/null
echo "Smoke test passed"
