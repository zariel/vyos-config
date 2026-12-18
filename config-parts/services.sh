#!/bin/vbash

# Cloudflare dynamic DNS for WireGuard clients (DNS-only A record).
set service dns dynamic interval '300'
set service dns dynamic name cloudflare-ipv4 address interface 'eth3'
set service dns dynamic name cloudflare-ipv4 description 'Public IPv4 for WireGuard'
set service dns dynamic name cloudflare-ipv4 host-name 'ipv4.cbannister.casa'
set service dns dynamic name cloudflare-ipv4 ip-version 'ipv4'
set service dns dynamic name cloudflare-ipv4 protocol 'cloudflare'
set service dns dynamic name cloudflare-ipv4 username 'token'
set service dns dynamic name cloudflare-ipv4 password "${SECRET_CLOUDFLARE_API_TOKEN:?Set SECRET_CLOUDFLARE_API_TOKEN in secrets.sops.env}"
set service dns dynamic name cloudflare-ipv4 zone 'cbannister.casa'

# NTP server
# NTP compatibility for the old device address is handled by destination NAT.
set service ntp listen-address 10.5.0.10
delete service ntp allow-client
set service ntp allow-client address '127.0.0.0/8'
set service ntp allow-client address '10.0.0.0/8'
set service ntp allow-client address '172.16.0.0/12'
set service ntp allow-client address '192.168.0.0/16'
delete service ntp server
# The gateway has no WAN IPv6 route, so these resolve and connect over IPv4. With
# NTS sources configured, chrony selects the unauthenticated pool only while an
# NTS source is usable, so keep several independent NTS operators.
set service ntp server ptbtime1.ptb.de nts
set service ntp server ptbtime2.ptb.de nts
set service ntp server ptbtime3.ptb.de nts
set service ntp server sth1.nts.netnod.se nts
set service ntp server sth2.nts.netnod.se nts
set service ntp server time.cloudflare.com nts
set service ntp server uk.pool.ntp.org pool

# SSH server
set service ssh disable-password-authentication
set service ssh port '22'

# TFTP server
set service tftp-server directory '/config/tftpboot'
set service tftp-server listen-address 10.5.0.9
set service tftp-server listen-address 10.1.1.1
set service tftp-server listen-address 10.254.254.1

# mDNS Repeater
set service mdns repeater interface 'bond0.20'
set service mdns repeater interface 'br40'
set service mdns repeater interface 'bond0.60'
set service mdns repeater allow-service '_hap._tcp.local'
set service mdns repeater allow-service '_hap._udp.local'
set service mdns repeater allow-service '_airplay._tcp.local'
set service mdns repeater allow-service '_raop._tcp.local'
set service mdns repeater allow-service '_ipp._tcp.local'
set service mdns repeater allow-service '_printer._tcp.local'
set service mdns repeater allow-service '_companion-link._tcp.local'
set service mdns repeater allow-service '_meshcop._udp.local'
# The BluOS app finds Bluesound players on ROON through their music controller service.
set service mdns repeater allow-service '_musc._tcp.local'

# set service router-advert interface bond0.20 default-preference 'high'
# set service router-advert interface br40 default-preference 'high'

set service router-advert interface bond0.20 prefix ::/64
# ULA
set service router-advert interface bond0.20 prefix fd74:f571:d3bd:20::/64
set service router-advert interface bond0.20 route fd74:f571:d3bd::/48

set service router-advert interface br40 prefix fd74:f571:d3bd:40::/64
set service router-advert interface br40 route fd74:f571:d3bd::/48

# Public vpn is a DNS-only alias for ipv4. Internal vpn has its own BIND zone.
set service dns dynamic name vpn-internal address interface 'eth3'
set service dns dynamic name vpn-internal host-name 'vpn.cbannister.casa'
set service dns dynamic name vpn-internal ip-version 'ipv4'
set service dns dynamic name vpn-internal protocol 'nsupdate'
set service dns dynamic name vpn-internal server '10.254.53.0'
set service dns dynamic name vpn-internal zone 'vpn.cbannister.casa'
set service dns dynamic name vpn-internal key '/config/auth/vpn-ddns.key'
set service dns dynamic name vpn-internal ttl '300'
