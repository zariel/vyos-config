#!/bin/vbash

for zone in automation untrusted; do
    set firewall ipv4 name ${zone}-local rule 50 action 'accept'
    set firewall ipv4 name ${zone}-local rule 50 description 'DHCP requests'
    set firewall ipv4 name ${zone}-local rule 50 protocol 'udp'
    set firewall ipv4 name ${zone}-local rule 50 source port '68'
    set firewall ipv4 name ${zone}-local rule 50 destination port '67'
    set firewall ipv4 name local-${zone} rule 50 action 'accept'
    set firewall ipv4 name local-${zone} rule 50 description 'DHCP replies'
    set firewall ipv4 name local-${zone} rule 50 protocol 'udp'
    set firewall ipv4 name local-${zone} rule 50 source port '67'
    set firewall ipv4 name local-${zone} rule 50 destination port '68'

    set firewall ipv4 name ${zone}-local rule 60 action 'accept'
    set firewall ipv4 name ${zone}-local rule 60 description 'Gateway NTP'
    set firewall ipv4 name ${zone}-local rule 60 protocol 'udp'
    set firewall ipv4 name ${zone}-local rule 60 destination address '10.5.0.10'
    set firewall ipv4 name ${zone}-local rule 60 destination port '123'
    set firewall ipv4 name ${zone}-transit rule 10 action 'accept'
    set firewall ipv4 name ${zone}-transit rule 10 description 'Internal DNS'
    set firewall ipv4 name ${zone}-transit rule 10 protocol 'tcp_udp'
    set firewall ipv4 name ${zone}-transit rule 10 destination address '10.254.253.53'
    set firewall ipv4 name ${zone}-transit rule 10 destination port '53'
done

set firewall ipv4 name untrusted-wan default-action 'accept'

# Cilium restricts Home Assistant egress before the gateway sees the routed pod address.
set firewall ipv4 name transit-automation rule 100 action 'accept'
set firewall ipv4 name transit-automation rule 100 description 'ESPHome API on the Levoit'
set firewall ipv4 name transit-automation rule 100 protocol 'tcp'
set firewall ipv4 name transit-automation rule 100 source group network-group 'POD_NETS'
set firewall ipv4 name transit-automation rule 100 destination address '10.1.50.19'
set firewall ipv4 name transit-automation rule 100 destination port '6053'
