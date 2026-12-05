#!/usr/bin/env bash
# Sets up file storage (Samba) and web hosting (Caddy in Docker).
# Run as your normal user: ./setup.sh
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this without sudo; it asks for sudo when needed." >&2
  exit 1
fi

DRIVE="${DRIVE:-/media/$USER/New Volume1}"
SHARE="$DRIVE/server-files"
# Home LAN and Tailscale addresses allowed to use the file share
LAN="${LAN:-192.168.178.0/24}"

if ! mountpoint -q "$DRIVE"; then
  echo "Drive not mounted: $DRIVE (open it in the file manager, then retry)" >&2
  exit 1
fi

sudo apt-get update || echo "Warning: some package sources failed to update; continuing."
sudo apt install -y openssh-server samba docker.io docker-compose-v2
sudo systemctl enable --now ssh docker smbd

mkdir -p "$SHARE"

if ! grep -q '^\[files\]' /etc/samba/smb.conf; then
  sudo cp /etc/samba/smb.conf "/etc/samba/smb.conf.bak.$(date +%s)"
  sudo tee -a /etc/samba/smb.conf >/dev/null <<CONF

[files]
   path = $SHARE
   read only = no
   guest ok = no
   valid users = $USER
   force user = $USER
   hosts allow = 127.0.0.1 $LAN 100.64.0.0/10
   hosts deny = 0.0.0.0/0
CONF
fi
testparm -s >/dev/null

echo "Choose a password for the file share:"
sudo smbpasswd -a "$USER"
sudo systemctl restart smbd

sudo docker compose up -d

IP=$(hostname -I | awk '{print $1}')
echo
echo "Files:   smb://$IP/files   (Mac: Finder > Go > Connect to Server)"
echo "Website: http://$IP:8080"
echo "SSH:     ssh $USER@$IP"
