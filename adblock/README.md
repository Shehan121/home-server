# Network ad blocker (Pi-hole)

    ./setup.sh

Blocklists: HaGeZi Multi PRO and Threat Intelligence Feeds (medium).

## Use it

1. In your router, reserve this machine's IP address.
2. Test on one device by setting its DNS server to this machine's IP.
3. Then set it as the local DNS server in the router.

Devices may bypass the blocker through IPv6 DNS, VPNs or encrypted DNS.
DNS blocking cannot remove ads served from the same domain as content, such as most YouTube ads.

## Undo

Restore the router's DNS setting first, then `sudo docker compose down`.
