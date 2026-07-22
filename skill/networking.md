# Proxmox VE Networking

## Overview

Proxmox VE networking is based on Linux networking capabilities and provides bridged, routed, NAT, and SDN configurations. Network configuration is per-node (NOT distributed via pmxcfs).

**Target Version**: Proxmox VE 9.2.x

## Network Configuration

### Configuration File
`/etc/network/interfaces` — per-node configuration (NOT shared across cluster).

### Web Interface
Navigate to: `<node> → System → Network`

## Network Types

### Linux Bridge (Default)
Standard Linux bridge for VM/CT networking.

**Configuration** (`/etc/network/interfaces`):
```
auto vmbr0
iface vmbr0 inet static
    address 192.168.1.10/24
    gateway 192.168.1.1
    bridge-ports eno1
    bridge-stp off
    bridge-fd 0
```

**Properties**:
- `bridge-ports`: Physical interfaces attached to bridge
- `bridge-stp`: Spanning Tree Protocol (off recommended)
- `bridge-fd`: Forward delay (0 for no delay)
- `bridge-vlan-aware`: Enable VLAN filtering (optional)

### Open vSwitch (OVS)
Advanced virtual switch with more features than Linux bridges.

**Prerequisites**: Install `openvswitch-switch` package.

**Configuration**:
```
auto vmbr0
iface vmbr0 inet static
    address 192.168.1.10/24
    gateway 192.168.1.1
    ovs_type OVSBridge
    ovs_ports eno1
    ovs_bridge vmbr0
```

**OVS Bond**:
```
auto bond0
iface bond0 inet manual
    ovs_bond_ports eno1 eno2
    ovs_type OVSBond
    ovs_bridge vmbr0
```

**OVS Patch Port**:
```
auto patch0
iface patch0 inet manual
    ovs_type OVSIntPort
    ovs_bridge vmbr0
    ovs_options tag=100
```

### VLAN

#### VLAN on Linux Bridge
```
auto vmbr0.100
iface vmbr0.100 inet static
    address 10.0.100.1/24
```

#### VLAN on OVS
```
auto vlan100
iface vlan100 inet static
    address 10.0.100.1/24
    ovs_type OVSIntPort
    ovs_bridge vmbr0
    ovs_options tag=100
```

#### VLAN-Aware Bridge
```
auto vmbr0
iface vmbr0 inet static
    address 192.168.1.10/24
    bridge-ports eno1
    bridge-vlan-aware yes
    bridge-vids 100 200 300
```

### Bonding (LACP, etc.)

#### Linux Bond
```
auto bond0
iface bond0 inet manual
    bond-slaves eno1 eno2
    bond-miimon 100
    bond-mode 802.3ad
    bond-xmit-hash-policy layer3+4
```

**Common Bond Modes**:
- `balance-rr`: Round-robin (active-backup)
- `balance-xor`: XOR hash
- `802.3ad`: LACP (requires switch support)
- `balance-tlb`: Adaptive transmit load balancing
- `balance-alb`: Adaptive load balancing

#### OVS Bond
```
auto bond0
iface bond0 inet manual
    ovs_bond_ports eno1 eno2
    ovs_type OVSBond
    ovs_bridge vmbr0
    ovs_bond_mode lacp
```

### NAT (Network Address Translation)

#### Source NAT (Masquerade)
```
auto vmbr0
iface vmbr0 inet static
    address 10.0.0.1/24
    bridge-ports none
    post-up iptables -t nat -A POSTROUTING -s 10.0.0.0/24 -o eno1 -j MASQUERADE
    post-down iptables -t nat -D POSTROUTING -s 10.0.0.0/24 -o eno1 -j MASQUERADE
```

#### Port Forwarding (DNAT)
```
post-up iptables -t nat -A PREROUTING -i eno1 -p tcp --dport 8080 -j DNAT --to-destination 10.0.0.100:80
post-down iptables -t nat -D PREROUTING -i eno1 -p tcp --dport 8080 -j DNAT --to-destination 10.0.0.100:80
```

### Routing

#### Static Routes
```
auto vmbr0
iface vmbr0 inet static
    address 192.168.1.10/24
    gateway 192.168.1.1
    up ip route add 10.0.0.0/16 via 192.168.1.254
    down ip route del 10.0.0.0/16 via 192.168.1.254
```

#### IPv6
```
auto vmbr0
iface vmbr0 inet6 static
    address fd00::10/64
    gateway fd00::1
```

## Software-Defined Network (SDN)

Proxmox VE 9 includes SDN for zone-based network management.

### Zone Types

| Zone Type | Description |
|-----------|-------------|
| `simple` | Basic isolated zones |
| `vlan` | VLAN-based zones |
| `vxlan` | VXLAN overlay networks |
| `qinq` | QinQ (802.1ad) zones |

### VNETs (Virtual Networks)
VNETs are virtual networks within SDN zones.

### Configuration
```
# /etc/pve/sdn/zones.cfg
simple: zone1
    vnet1
    vnet2

# /etc/pve/sdn/vnets.cfg
vnet: vnet1
    zone zone1
    alias Production

vnet: vnet2
    zone zone1
    alias Development
```

### SDN CLI
```bash
# Apply SDN configuration
pvesh set /cluster/sdn

# List zones
pvesh get /cluster/sdn/zones

# List VNETs
pvesh get /cluster/sdn/vnets
```

## Network Best Practices

### Cluster Network
- Use a **dedicated NIC** for Corosync cluster traffic
- Do not use the same network for cluster and VM traffic
- Corosync requires low latency, not high bandwidth
- A dedicated 1 Gbit NIC is sufficient for most clusters

### Management Network
- Keep management access on a separate network
- Restrict web interface access (port 8006) to management network
- Use VPN for remote access

### VM/CT Network
- Use VLANs for network segmentation
- Consider SDN for complex multi-tenant environments
- Use OVS for advanced features (port mirroring, tunneling)

## Applying Network Changes

```bash
# Apply changes (WARNING: may disrupt connectivity)
ifreload -a

# Restart networking
systemctl restart networking

# Check bridge status
brctl show

# Check OVS status
ovs-vsctl show

# Check VLAN configuration
cat /proc/net/vlan/config
```

## Troubleshooting

### Check Interface Status
```bash
ip link show
ip addr show
brctl show
```

### Check Firewall Rules
```bash
iptables -L -n -v
iptables -t nat -L -n -v
```

### Check Bridge Connectivity
```bash
bridge link show
```

### Check OVS
```bash
ovs-vsctl show
ovs-vsctl list-br
ovs-vsctl list-ports <bridge>
```
