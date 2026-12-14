# Cluster access VXLAN

VyOS terminates one point-to-point VXLAN for each Kubernetes node on each access
network. The gateway VTEP is `10.254.254.1`, reached over the routed transit.
The node VTEPs are `10.254.1.1`, `10.254.1.3` and `10.254.1.5`. Each VNI is
the physical VLAN ID times 100 plus the node index. All inner interfaces use
a 1500-byte MTU and the underlay supports the additional 50 bytes.

| Network | Bridge | Physical port | VNI range |
| --- | --- | --- | --- |
| IoT | `br40` | `bond0.40` | 4000–4002 |
| OTBR infrastructure | `br1100` | `bond0.1100` | 110000–110002 |
| Matter controllers | `br1101` | `bond0.1101` | 110100–110102 |

Each bridge forwards between three VXLAN ports and one physical VLAN port.
The node interfaces are independent macvlan parents with a single remote
VTEP, so there is no second path between the bridge ports. Keep the physical
VLAN ports to serve existing IoT clients and future wired devices. Do not
bridge connections between the physical and tunnel ports on the nodes.

Addresses, firewall zones, router advertisements, multicast queries and the
mDNS reflector bind to the bridges. The bridges retain the gateway MAC and
link-local identity. The IPv4 firewall permits UDP 4789 between the gateway
loopback and the three VTEP addresses on transit. DHCP addresses and leases are
unchanged. If moving the IoT gateway address on a running router, restart
`isc-dhcp-server.service` to bind its packet socket to `br40`. Confirm that
the service is active and listening on the bridge.

Validate 1500-byte IPv6 packets and neighbor discovery from each node.
Check that the OTBR OMR route is learned on `br1100` with `proto ra` and
the retained OTBR link-local next hop. Verify physical IoT reachability and
Matter discovery before removing the node-facing access VLAN memberships on
the core switch.
