#!/bin/vbash

# From IOT to WAN
set firewall ipv4 name iot-wan default-action 'accept'
set firewall ipv4 name iot-wan rule 100 action 'drop'
set firewall ipv4 name iot-wan rule 100 description 'block DoT'
set firewall ipv4 name iot-wan rule 100 protocol 'tcp_udp'
set firewall ipv4 name iot-wan rule 100 destination port 853

# From IOT to GUEST
set firewall ipv4 name iot-guest default-action 'drop'
set firewall ipv4 name iot-guest default-log

# From IOT to LAN
set firewall ipv4 name iot-lan default-action 'drop'
set firewall ipv4 name iot-lan default-log

# From IOT to LOCAL
set firewall ipv4 name iot-local default-action 'drop'
set firewall ipv4 name iot-local default-log
set firewall ipv4 name iot-local rule 50 action 'accept'
set firewall ipv4 name iot-local rule 50 description 'Rule: accept_dhcp'
set firewall ipv4 name iot-local rule 50 destination port '67,68'
set firewall ipv4 name iot-local rule 50 protocol 'udp'
set firewall ipv4 name iot-local rule 50 source port '67,68'
set firewall ipv4 name iot-local rule 60 action 'accept'
set firewall ipv4 name iot-local rule 60 description 'Rule: accept_ntp'
set firewall ipv4 name iot-local rule 60 destination port 'ntp'
set firewall ipv4 name iot-local rule 60 destination group address-group 'gateway_ntp'
set firewall ipv4 name iot-local rule 60 protocol 'udp'
set firewall ipv4 name iot-local rule 100 action 'accept'
set firewall ipv4 name iot-local rule 100 description 'Rule: accept_igmp'
set firewall ipv4 name iot-local rule 100 protocol 'igmp'
set firewall ipv4 name iot-local rule 110 action 'accept'
set firewall ipv4 name iot-local rule 110 description 'Rule: accept_mdns'
set firewall ipv4 name iot-local rule 110 destination port 'mdns'
set firewall ipv4 name iot-local rule 110 destination address '224.0.0.251'
set firewall ipv4 name iot-local rule 110 protocol 'udp'

# From IOT to SERVERS
set firewall ipv4 name iot-servers default-action 'drop'
set firewall ipv4 name iot-servers default-log

# From IOT to TRUSTED
set firewall ipv4 name iot-trusted default-action 'drop'
set firewall ipv4 name iot-trusted default-log
set firewall ipv4 name iot-trusted rule 200 action 'accept'
set firewall ipv4 name iot-trusted rule 200 description 'Rule: accept_apple_services_ports'
set firewall ipv4 name iot-trusted rule 200 destination group port-group 'apple_services_ports'
set firewall ipv4 name iot-trusted rule 200 destination group address-group 'airplay_sources'
set firewall ipv4 name iot-trusted rule 200 source group address-group 'airplay_targets'
set firewall ipv4 name iot-trusted rule 200 protocol 'tcp_udp'

set firewall ipv4 name iot-trusted rule 210 action 'accept'
set firewall ipv4 name iot-trusted rule 210 description 'Unfolded Circle Anthem control'
set firewall ipv4 name iot-trusted rule 210 protocol 'tcp'
set firewall ipv4 name iot-trusted rule 210 source address '10.1.3.56'
set firewall ipv4 name iot-trusted rule 210 destination address '10.1.2.53'
set firewall ipv4 name iot-trusted rule 210 destination port '14999'

# From IOT to TRANSIT
set firewall ipv4 name iot-transit rule 10 action accept
set firewall ipv4 name iot-transit rule 10 description 'Allow access to DNS'
set firewall ipv4 name iot-transit rule 10 destination port '53'
set firewall ipv4 name iot-transit rule 10 destination group address-group 'DNS_VIPS'
set firewall ipv4 name iot-transit rule 10 protocol 'tcp_udp'

set firewall ipv4 name iot-transit rule 70 action 'accept'
set firewall ipv4 name iot-transit rule 70 description 'Rule: accept_k8s_ingress'
set firewall ipv4 name iot-transit rule 70 destination group address-group 'k8s_ingress'
set firewall ipv4 name iot-transit rule 70 destination group port-group 'k8s_ingress'
set firewall ipv4 name iot-transit rule 70 protocol 'tcp'
set firewall ipv4 name iot-transit rule 70 source group address-group 'k8s_ingress_clients'

set firewall ipv4 name iot-transit rule 80 action 'accept'
set firewall ipv4 name iot-transit rule 80 description 'Unfolded Circle Home Assistant ingress'
set firewall ipv4 name iot-transit rule 80 protocol 'tcp'
set firewall ipv4 name iot-transit rule 80 source address '10.1.3.56'
set firewall ipv4 name iot-transit rule 80 destination address '10.45.0.10'
set firewall ipv4 name iot-transit rule 80 destination port '443'

set firewall ipv4 name iot-transit rule 100 action 'accept'
set firewall ipv4 name iot-transit rule 100 description 'Rule: accept_plex_clients_to_plex'
set firewall ipv4 name iot-transit rule 100 destination group address-group 'k8s_plex'
set firewall ipv4 name iot-transit rule 100 destination port '32400'
set firewall ipv4 name iot-transit rule 100 protocol tcp
set firewall ipv4 name iot-transit rule 100 source group address-group 'plex_clients'

set firewall ipv4 name iot-roon rule 110 action 'accept'
set firewall ipv4 name iot-roon rule 110 description 'Unfolded Circle Roon Core API'
set firewall ipv4 name iot-roon rule 110 protocol 'tcp'
set firewall ipv4 name iot-roon rule 110 source address '10.1.3.56'
set firewall ipv4 name iot-roon rule 110 destination address '10.1.4.10'
set firewall ipv4 name iot-roon rule 110 destination port '9330'
