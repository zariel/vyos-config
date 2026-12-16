#!/bin/vbash

# Global options
# matchbox
set service dhcp-server global-parameters 'option system-arch code 93 = unsigned integer 16;'

# Dynamic DNS into the dhcp-dns container, mirroring the Kea D2 setup in
# nix-ops roles/dhcp-dns: names live under <zone>.dhcp.cbannister.casa, static
# mappings are published too, and clients never update DNS themselves.
# Updates are off globally and enabled per subnet below.
# The key is rendered from containers/dhcp-dns/kea-ddns.key.tmpl, readable by
# the vyattacfg group dhcpd runs as. The standard update style writes DHCID
# ownership records, as Kea does; VyOS's interim style would write TXT.
set service dhcp-server dynamic-dns-update
set service dhcp-server host-decl-name
set service dhcp-server global-parameters 'ddns-update-style standard;'
set service dhcp-server global-parameters 'ddns-updates off;'
set service dhcp-server global-parameters 'ignore client-updates;'
set service dhcp-server global-parameters 'update-static-leases on;'
set service dhcp-server global-parameters 'include &quot;/config/containers/dhcp-dns/kea-ddns.key&quot;;'
for ddns_zone in dhcp.cbannister.casa 0.1.10.in-addr.arpa 1.1.10.in-addr.arpa 2.1.10.in-addr.arpa 3.1.10.in-addr.arpa 4.1.10.in-addr.arpa 31.1.10.in-addr.arpa 50.1.10.in-addr.arpa 2.168.192.in-addr.arpa; do
    set service dhcp-server global-parameters "zone ${ddns_zone}. { primary 10.5.0.53; key kea-ddns; }"
done
unset ddns_zone
# Reservation name first, then the client's own name, then host-<ip>, as Kea does.
set service dhcp-server global-parameters 'ddns-hostname = pick-first-value(host-decl-name, option host-name, concat(&quot;host-&quot;, binary-to-ascii(10, 8, &quot;-&quot;, leased-address)));'

# Guest VLAN
set service dhcp-server shared-network-name GUEST authoritative
set service dhcp-server shared-network-name GUEST ping-check
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 default-router '192.168.2.1'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 lease '3600'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 range 0 start '192.168.2.200'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 range 0 stop '192.168.2.254'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 subnet-parameters 'ddns-domainname &quot;guest.dhcp.cbannister.casa.&quot;;'

set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 static-mapping chris-ably-laptop-eth ip-address '192.168.2.11'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 static-mapping chris-ably-laptop-eth mac-address '64:4b:f0:37:f6:78'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 static-mapping chris-ably-laptop-wifi ip-address '192.168.2.12'
set service dhcp-server shared-network-name GUEST subnet 192.168.2.0/24 static-mapping chris-ably-laptop-wifi mac-address 'f8:4d:89:6c:71:db'

# IoT VLAN
set service dhcp-server shared-network-name IOT authoritative
set service dhcp-server shared-network-name IOT ping-check
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 default-router '10.1.3.1'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 domain-name 'cbannister.casa'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 lease '28800'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 range 0 start '10.1.3.200'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 range 0 stop '10.1.3.254'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 subnet-parameters 'ddns-domainname &quot;iot.dhcp.cbannister.casa.&quot;;'

set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping bluray-player ip-address '10.1.3.12'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping bluray-player mac-address 'b4:6c:47:de:91:b9'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping sky-stream ip-address '10.1.3.13'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping sky-stream mac-address '04:b8:6a:4a:e5:47'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping lounge-tv ip-address '10.1.3.14'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping lounge-tv mac-address '58:fd:b1:69:d2:1b'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping lounge-shield ip-address '10.1.3.16'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping lounge-shield mac-address '48:b0:2d:2b:14:03'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping xbox-series-x ip-address '10.1.3.17'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping xbox-series-x mac-address '4c:3b:df:27:f4:00'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping lounge-harmony-hub ip-address '10.1.3.18'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping lounge-harmony-hub mac-address 'c8:db:26:10:c4:a7'
# Keep the existing lease available until the wireless cutover.
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping levoit-purifier ip-address '10.1.3.19'
set service dhcp-server shared-network-name IOT subnet 10.1.3.0/24 static-mapping levoit-purifier mac-address '04:83:08:1e:5b:98'

set service dhcp-server shared-network-name UNTRUSTED authoritative
set service dhcp-server shared-network-name UNTRUSTED ping-check
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 default-router '10.1.31.1'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 domain-name 'cbannister.casa'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 lease '28800'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 ntp-server '10.5.0.10'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 range 0 start '10.1.31.200'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 range 0 stop '10.1.31.249'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 subnet-parameters 'ddns-domainname &quot;untrusted.dhcp.cbannister.casa.&quot;;'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 static-mapping dyson-fan-office ip-address '10.1.31.11'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 static-mapping dyson-fan-office mac-address 'c8:ff:77:e2:0f:98'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 static-mapping fridge ip-address '10.1.31.15'
set service dhcp-server shared-network-name UNTRUSTED subnet 10.1.31.0/24 static-mapping fridge mac-address 'ac:f1:08:0d:d6:bd'

set service dhcp-server shared-network-name AUTOMATION authoritative
set service dhcp-server shared-network-name AUTOMATION ping-check
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 default-router '10.1.50.1'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 domain-name 'cbannister.casa'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 lease '28800'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 ntp-server '10.5.0.10'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 range 0 start '10.1.50.200'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 range 0 stop '10.1.50.249'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 subnet-parameters 'ddns-domainname &quot;automation.dhcp.cbannister.casa.&quot;;'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 static-mapping levoit-purifier ip-address '10.1.50.19'
set service dhcp-server shared-network-name AUTOMATION subnet 10.1.50.0/24 static-mapping levoit-purifier mac-address '04:83:08:1e:5b:98'

# ROON
set service dhcp-server shared-network-name ROON authoritative
set service dhcp-server shared-network-name ROON ping-check
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 default-router '10.1.4.1'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 domain-name 'cbannister.casa'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 lease '28800'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 ntp-server '10.5.0.10'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 range 0 start '10.1.4.200'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 range 0 stop '10.1.4.239'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 subnet-parameters 'ddns-domainname &quot;roon.dhcp.cbannister.casa.&quot;;'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping rock ip-address '10.1.4.10'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping rock mac-address '7e:7d:c6:c7:26:ac'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping ropiee ip-address '10.1.4.11'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping ropiee mac-address 'dc:a6:32:e9:d2:4b'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping ropiee-remote ip-address '10.1.4.12'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping ropiee-remote mac-address 'dc:a6:32:d1:3b:22'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping bluesound-node2i ip-address '10.1.4.13'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping bluesound-node2i mac-address '90:56:82:41:62:8e'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping blusound-flex-mini-office ip-address '10.1.4.14'
set service dhcp-server shared-network-name ROON subnet 10.1.4.0/24 static-mapping blusound-flex-mini-office mac-address '90:56:82:61:1a:fb'

# LAN
set service dhcp-server shared-network-name LAN authoritative
set service dhcp-server shared-network-name LAN ping-check
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 default-router '10.1.0.1'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 lease '28800'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 ntp-server '10.5.0.10'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 range 0 start '10.1.0.200'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 range 0 stop '10.1.0.254'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 subnet-parameters 'ddns-domainname &quot;lan.dhcp.cbannister.casa.&quot;;'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 subnet-parameters 'option ubnt.unifi-controller 10.1.0.23;'

set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 static-mapping switch-lounge ip-address '10.1.0.12'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 static-mapping switch-lounge mac-address '68:d7:9a:3e:4e:55'

set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 static-mapping ap02 ip-address '10.1.0.22'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 static-mapping ap02 mac-address '0c:ea:14:e6:16:d5'

set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 static-mapping unifi-os ip-address '10.1.0.23'
set service dhcp-server shared-network-name LAN subnet 10.1.0.0/24 static-mapping unifi-os mac-address 'bc:24:11:b4:9c:2c'

# Servers VLAN
set service dhcp-server shared-network-name SERVERS authoritative
set service dhcp-server shared-network-name SERVERS ping-check
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 default-router '10.1.1.1'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 domain-name 'cbannister.casa'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 lease '28800'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 ntp-server '10.5.0.10'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 range 0 start '10.1.1.200'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 range 0 stop '10.1.1.254'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'ddns-domainname &quot;servers.dhcp.cbannister.casa.&quot;;'

set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'allow bootp;'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'allow booting;'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'next-server 10.5.0.9;'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'if exists user-class and option user-class = &quot;iPXE&quot; {'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'filename &quot;http://10.5.0.8/boot.ipxe&quot;;'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters '} else {'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters 'filename &quot;ipxe.efi&quot;;'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 subnet-parameters '}'

set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping k8s-0 ip-address '10.1.1.10'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping k8s-0 mac-address '58:47:ca:78:d2:44'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping k8s-1 ip-address '10.1.1.11'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping k8s-1 mac-address '58:47:ca:78:d7:fc'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping k8s-2 ip-address '10.1.1.12'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping k8s-2 mac-address '58:47:ca:78:d8:44'

set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping matchbox ip-address '10.1.1.20'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping matchbox mac-address 'bc:24:11:92:32:57'

set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping pbj-ipmi ip-address '10.1.1.30'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping pbj-ipmi mac-address 'ac:1f:6b:e5:bb:5e'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping pve ip-address '10.1.1.31'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping pve mac-address 'ac:1f:6b:e5:be:42' # bond
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping pbs ip-address '10.1.1.32'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping pbs mac-address 'c4:65:16:19:a0:94'

# vms
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping nas ip-address '10.1.1.40'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping nas mac-address 'b8:59:9f:cf:ff:b3'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping postgres ip-address '10.1.1.41'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping postgres mac-address '52:f0:87:82:1f:2c'

set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping ash-vm ip-address '10.1.1.55'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping ash-vm mac-address 'BC:24:11:56:D2:B7'

set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping katl-0 ip-address '10.1.1.110'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping katl-0 mac-address 'BC:24:11:06:D2:30'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping katl-1 ip-address '10.1.1.111'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping katl-1 mac-address 'BC:24:11:E9:26:7C'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping katl-2 ip-address '10.1.1.112'
set service dhcp-server shared-network-name SERVERS subnet 10.1.1.0/24 static-mapping katl-2 mac-address 'BC:24:11:AF:13:13'

# Trusted VLAN
set service dhcp-server shared-network-name TRUSTED authoritative
set service dhcp-server shared-network-name TRUSTED ping-check
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 default-router '10.1.2.1'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 domain-name 'cbannister.casa'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 lease '28800'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 name-server '10.254.253.53'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 ntp-server '10.5.0.10'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 range 0 start '10.1.2.200'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 range 0 stop '10.1.2.254'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 subnet-parameters 'ddns-updates on;'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 subnet-parameters 'ddns-domainname &quot;trusted.dhcp.cbannister.casa.&quot;;'

set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-iphone ip-address '10.1.2.10'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-iphone mac-address '6c:3a:ff:28:09:e1'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-macbook ip-address '10.1.2.11'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-macbook mac-address '5e:9f:ff:59:24:0e'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-watch ip-address '10.1.2.12'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-watch mac-address 'e8:81:52:3d:f7:cd'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-steam-deck ip-address '10.1.2.13'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-steam-deck mac-address '14:D4:24:AE:D7:49'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-macbook-lounge-dock ip-address '10.1.2.14'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping chris-macbook-lounge-dock mac-address '64:4b:f0:13:15:0c'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping gamingvm ip-address '10.1.2.15'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping gamingvm mac-address 'BC:24:11:76:51:F4'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping katl-test ip-address '10.1.2.199'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping katl-test mac-address 'BC:24:11:96:33:04'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping thinliz ip-address '10.1.2.102'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping thinliz mac-address '48:21:0b:60:1a:3f'

set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-iphone ip-address '10.1.2.20'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-iphone mac-address '88:a4:79:ec:70:56'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-macbook ip-address '10.1.2.21'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-macbook mac-address 'bc:d0:74:32:06:e6'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-watch ip-address '10.1.2.22'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-watch mac-address 'd2:42:bf:f2:c5:26'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-ipad ip-address '10.1.2.23'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping rocio-ipad mac-address 'b6:64:b5:1f:d4:a9'

set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping lounge-homepod ip-address '10.1.2.30'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping lounge-homepod mac-address 'd4:a3:3d:61:d4:76'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping office-homepod ip-address '10.1.2.31'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping office-homepod mac-address 'd4:a3:3d:6d:78:a2'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping bedroom-homepod ip-address '10.1.2.32'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping bedroom-homepod mac-address '58:d3:49:34:6c:6b'

set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping nvidia-shield ip-address '10.1.2.50'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping nvidia-shield mac-address '48:b0:2d:2b:14:03'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping mrx740 ip-address '10.1.2.53'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping mrx740 mac-address '50:1e:2d:3e:39:48'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping coreelec ip-address '10.1.2.54'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping coreelec mac-address '90:0e:b3:fd:a1:46'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping bc250-lounge ip-address '10.1.2.57'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping bc250-lounge mac-address 'a8:a1:59:b2:81:90'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping ufc-dock ip-address '10.1.2.55'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping ufc-dock mac-address '80:b5:4e:8f:29:03'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping ufc-remote ip-address '10.1.2.56'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping ufc-remote mac-address '34:90:ea:c9:0d:6e'

set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping office-printer ip-address '10.1.2.70'
set service dhcp-server shared-network-name TRUSTED subnet 10.1.2.0/24 static-mapping office-printer mac-address '94:dd:f8:6c:f5:6a'
