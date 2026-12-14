#!/bin/vbash

set firewall group address-group access-vxlan-vteps address '10.254.1.1'
set firewall group address-group access-vxlan-vteps address '10.254.1.3'
set firewall group address-group access-vxlan-vteps address '10.254.1.5'
set firewall ipv4 name transit-local rule 25 action 'accept'
set firewall ipv4 name transit-local rule 25 description 'Allow cluster access VXLAN'
set firewall ipv4 name transit-local rule 25 destination address '10.254.254.1'
set firewall ipv4 name transit-local rule 25 destination port '4789'
set firewall ipv4 name transit-local rule 25 protocol 'udp'
set firewall ipv4 name transit-local rule 25 source group address-group 'access-vxlan-vteps'
set firewall ipv4 name local-transit rule 25 action 'accept'
set firewall ipv4 name local-transit rule 25 description 'Allow gateway access VXLAN'
set firewall ipv4 name local-transit rule 25 source address '10.254.254.1'
set firewall ipv4 name local-transit rule 25 destination port '4789'
set firewall ipv4 name local-transit rule 25 protocol 'udp'
set firewall ipv4 name local-transit rule 25 destination group address-group 'access-vxlan-vteps'
# Each spoke uses its own VNI so the bridge can forward between node ports.
for vlan in 40 1100 1101; do
    # Keep the physical segment and its existing gateway identity.
    set interfaces bonding bond0 vif "${vlan}" mtu '1500'
    set interfaces bridge "br${vlan}" mac '08:c0:eb:0f:e4:30'
    set interfaces bridge "br${vlan}" member interface "bond0.${vlan}"
    for node in 0 1 2; do
        vni=$((vlan * 100 + node))
        set interfaces vxlan "vxlan${vni}" mtu '1500'
        set interfaces vxlan "vxlan${vni}" port '4789'
        set interfaces vxlan "vxlan${vni}" remote "10.254.1.$((2 * node + 1))"
        set interfaces vxlan "vxlan${vni}" source-address '10.254.254.1'
        set interfaces vxlan "vxlan${vni}" vni "${vni}"
        set interfaces bridge "br${vlan}" member interface "vxlan${vni}"
    done
done
