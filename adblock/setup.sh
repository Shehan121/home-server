#!/usr/bin/env bash
# Sets up Pi-hole with the HaGeZi blocklists. Run as your normal user.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this without sudo; it asks for sudo when needed." >&2
  exit 1
fi

sudo apt-get update || echo "Warning: some package sources failed to update; continuing."
sudo apt install -y docker.io docker-compose-v2
sudo systemctl enable --now docker

if [ ! -f .env ]; then
  LAN_IP="$(ip -4 route get 9.9.9.9 | sed -n 's/.* src \([0-9.]*\).*/\1/p')"
  [ -n "$LAN_IP" ] || { echo "Could not detect the network address" >&2; exit 1; }
  read -rsp "Choose a Pi-hole admin password: " PW; echo
  if [ -z "$PW" ] || [[ "$PW" == *"'"* ]]; then
    echo "Password must not be empty or contain a single quote" >&2
    exit 1
  fi
  (umask 077; printf "LAN_IP=%s\nPIHOLE_PASSWORD='%s'\n" "$LAN_IP" "$PW" > .env)
fi
LAN_IP="$(sed -n 's/^LAN_IP=//p' .env)"

# Lets Docker bind the address even if Wi-Fi is not up yet at boot
echo "net.ipv4.ip_nonlocal_bind=1" | sudo tee /etc/sysctl.d/90-pihole.conf >/dev/null
sudo sysctl -q -p /etc/sysctl.d/90-pihole.conf

sudo docker compose up -d

echo "Waiting for Pi-hole to start..."
for _ in $(seq 60); do
  sudo docker exec pihole test -s /etc/pihole/gravity.db 2>/dev/null && break
  sleep 2
done
sleep 10

BASE="https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock"
for list in pro.txt tif.medium.txt; do
  sudo docker exec pihole pihole-FTL sqlite3 /etc/pihole/gravity.db \
    "INSERT OR IGNORE INTO adlist (address, enabled, comment) VALUES ('$BASE/$list', 1, 'HaGeZi $list');"
done
sudo docker exec pihole pihole -g

echo
echo "Dashboard:  http://$LAN_IP:8081/admin"
echo "DNS server: $LAN_IP"
