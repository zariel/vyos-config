# WireGuard endpoint

Use `vpn.cbannister.casa:51820`. Publicly, a DNS-only Cloudflare CNAME
points to the existing `ipv4.cbannister.casa` A record. Keep that record
while the alias exists. Internally the static parent delegates the VPN
zone to the three DNS VMs. Both answers follow the IPv4 address on eth3.

VyOS checks eth3 every five minutes. The Cloudflare API token updates the
public record. A separate TSIG key authorizes only the VPN apex A record
on dns1. Updates go from 10.254.0.0 to 10.254.53.0 on port 53. Clients
continue using the DNS VIP. The gateway never serves this zone.

## Installation and rotation

On a fresh router, install the encrypted key with the other config files.
Run `bash /config/scripts/install-vpn-ddns-key.sh` before the first dry run.
The commit path also installs the key. Keep the plaintext file under
`/config/auth` out of Git. Rotate the encrypted copies together in
`config-parts/vpn-ddns.sops.yaml` and `../nix-ops/secrets/vpn-ddns.yaml`.
Deploy dns1, reinstall the VyOS key and restart ddclient after rotation.

## Verification

Check the current WAN address, signed update logs, and replicated answers.

```sh
ip -4 -br address show eth3
sudo journalctl -u ddclient -n 20
for server in 10.254.53.0 10.254.53.2 10.254.53.4 10.254.253.53; do
  dig @"$server" +short vpn.cbannister.casa SOA
  dig @"$server" +short vpn.cbannister.casa A
done
```

Run the DNS queries from a trusted client. The router's direct DNS rule
permits only dns1. Check the public alias separately through an external
resolver. Preserve the primary zone and journal together across restores.
