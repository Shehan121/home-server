# home-server

File storage and web hosting for a Linux Mint laptop on a home network.

| Service | Tool | Address |
|---|---|---|
| File storage | Samba | `smb://<server-ip>/files` |
| Static sites | Caddy (Docker) | `http://<server-ip>:8080` |
| Remote shell | OpenSSH | `ssh <user>@<server-ip>` |

## Setup

    ./setup.sh

Override defaults if needed:

    DRIVE="/media/you/Disk" LAN="192.168.1.0/24" ./setup.sh

## Hosting a site

Copy files into `sites/<name>/`; open `http://<server-ip>:8080/<name>/`.

## Hosting an app

Add a service to `compose.yaml`, then run `sudo docker compose up -d`.

## Notes

- Do not forward these ports on your router. Use Tailscale for access away from home.
- Anyone on the home network can view the sites on port 8080.
- The data drive is mounted when you log in, so the file share needs a login after reboot.
- Keep a second copy of important files elsewhere.
