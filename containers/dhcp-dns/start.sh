#!/bin/sh
# Writable BIND primary for the DHCP forward and reverse zones. It mirrors
# nix-ops roles/dhcp-dns (same zones, TSIG key name, primary address and
# replicas), so the DNS VMs need no change when the NixOS gateway takes over.
# The TSIG key arrives as a rendered include (kea-ddns.key.tmpl) so the secret
# stays out of the VyOS configuration.
set -eu

primary=10.5.0.53
domain=dhcp.cbannister.casa
replicas="10.254.53.0 10.254.53.2 10.254.53.4"
networks="0.1.10 1.1.10 2.1.10 3.1.10 4.1.10 31.1.10 50.1.10 2.168.192"
data=/var/lib/bind

list() {
  for item in "$@"; do printf '%s; ' "$item"; done
}

install -d -o bind -g bind -m 0750 "$data"
install -m 0640 -o root -g bind /run/key/kea-ddns.key /etc/bind/kea-ddns.key

seed() {
  # Seed once: overwriting a live zone would discard its leases and journal.
  [ -e "$data/$1" ] && return
  {
    printf '$ORIGIN %s.\n$TTL 300\n' "$1"
    printf '@ IN SOA primary.%s. hostmaster.cbannister.casa. ( 1 300 60 2592000 60 )\n' "$domain"
    printf '@ IN NS dns1.cbannister.casa.\n@ IN NS dns2.cbannister.casa.\n@ IN NS dns3.cbannister.casa.\n'
    [ "$1" = "$domain" ] && printf 'primary IN A %s\n' "$primary"
  } >"$data/$1"
  chown bind:bind "$data/$1"
}

# A unix-time serial keeps this primary's serial ahead of any other primary's
# for the same zones, so replicas follow whichever primary served them last.
zone_block() {
  cat <<ZONE
zone "$1" {
  type master;
  file "$data/$1";
  notify explicit;
  also-notify { $(list $replicas) };
  allow-transfer { $(list $replicas) };
  serial-update-method unixtime;
  update-policy { grant kea-ddns zonesub $2 DHCID; };
};
ZONE
}

{
  cat <<CONF
include "/etc/bind/kea-ddns.key";
options {
  directory "$data";
  listen-on { $primary; 127.0.0.1; };
  listen-on-v6 { none; };
  recursion no;
  dnssec-validation no;
  notify-source $primary;
  transfer-source $primary;
  allow-query { 127.0.0.1; 10.5.0.0/26; $(list $replicas) };
};
CONF
  seed "$domain"
  zone_block "$domain" A
  for net in $networks; do
    seed "$net.in-addr.arpa"
    zone_block "$net.in-addr.arpa" PTR
  done
} >/etc/bind/named.conf
chmod 0640 /etc/bind/named.conf
chown root:bind /etc/bind/named.conf

named-checkconf /etc/bind/named.conf
exec named -g -u bind -c /etc/bind/named.conf
