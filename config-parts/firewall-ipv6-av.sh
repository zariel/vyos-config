#!/bin/vbash

# From AV to WAN
set firewall ipv6 name av-wan default-action 'accept'

# From AV to LOCAL
set firewall ipv6 name av-local default-action 'drop'
set firewall ipv6 name av-local default-log
set firewall ipv6 name av-local rule 110 action 'accept'
set firewall ipv6 name av-local rule 110 description 'Rule: accept_mdns'
set firewall ipv6 name av-local rule 110 destination port 'mdns'
set firewall ipv6 name av-local rule 110 destination address 'ff02::fb'
set firewall ipv6 name av-local rule 110 protocol 'udp'

# From AV to TRANSIT
set firewall ipv6 name av-transit default-action 'drop'
