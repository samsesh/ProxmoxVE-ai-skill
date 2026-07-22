# Proxmox VE Cluster Management

## Overview

Proxmox VE cluster manager (`pvecm`) creates and manages groups of physical servers called clusters. It uses the Corosync Cluster Engine for reliable group communication and pmxcfs for distributed configuration.

**Target Version**: Proxmox VE 9.2.x

## Cluster Requirements

### Network Requirements
- All nodes must communicate via UDP ports **5405-5412** (Corosync)
- SSH access between nodes on TCP port **22**
- Date and time must be synchronized (NTP)
- Dedicated physical NIC recommended for cluster traffic
- Corosync supports up to **8 links** for redundancy

### Node Requirements
- Proxmox VE installed on all nodes
- Unique hostnames and IP addresses
- Same CPU vendor for live migration support
- Root password for adding nodes

### Quorum Requirements
- Minimum **3 nodes** for reliable quorum
- 2-node clusters require QDevice for third vote
- Quorum based on Corosync votequorum

## Corosync

Corosync is the cluster communication layer used by Proxmox VE.

### Corosync Configuration
Located at `/etc/pve/corosync.conf` (distributed via pmxcfs).

### Corosync Links
- Link 0: Primary cluster network
- Links 1-7: Redundancy links
- Supports up to 8 total links

### Corosync over Bonds
**Warning**: A single link backed by a bond can be problematic. If the bond fails over, Corosync may see split interfaces. Use multiple separate links instead of bonding for cluster traffic.

### Corosync Transport
- Default: `knet` (Kronosnet) — encrypted, supports multiple links
- Legacy: `udp` — unencrypted, single link

## Quorum

Quorum ensures the cluster operates as a single entity.

### Quorum States
- **Quorate**: Cluster has enough votes to operate (quorum met)
- **Inquorate**: Cluster cannot operate safely (quorum lost)

### Votequorum
- Each node gets 1 vote by default
- Expected votes = number of nodes
- Quorum = (expected votes / 2) + 1

### QDevice (2-Node Clusters)
External quorum device providing a third vote:
```bash
# Initialize QDevice
pve-qdevice setup --ip <qdevice-ip>
```

## Cluster Operations

### Create a Cluster

**Command**:
```bash
pvecm create <CLUSTERNAME>
```

**Prerequisites**:
- Fresh Proxmox VE installation on the first node
- Network connectivity between nodes
- Root access

**Expected output**:
```
Beginning cluster establishment
Cluster created successfully
```

**Risk level**: medium

### Add Node to Cluster

**Command**:
```bash
pvecm add <IP-ADDRESS-OF-EXISTING-NODE>
```

**Prerequisites**:
- Fresh Proxmox VE installation on the joining node
- Network connectivity to existing cluster node
- Root password of existing node

**Warning**: All existing configuration in `/etc/pve` is overwritten when joining.

**Expected output**:
```
Joining cluster, please wait...
```

**Risk level**: high

### Remove Node from Cluster

**Command**:
```bash
pvecm delnode <NODENAME>
```

**Prerequisites**:
- Node must be offline or decommissioned
- All VMs/CTs migrated or backed up
- If using Ceph: remove from Ceph first

**Risk level**: critical

### Check Cluster Status

**Command**:
```bash
pvecm status
```

**Expected output**:
```
Cluster information
~~~~~~~~~~~~~~~~~~~
Name:             CLUSTERNAME
Config Version:   N
Transport:        knet

Quorum information
~~~~~~~~~~~~~~~~~~
Quorate:          Yes

Membership information
~~~~~~~~~~~~~~~~~~~~~~
    Nodeid      Votes Name
0x00000001          1 192.168.1.10
0x00000002          1 192.168.1.11 (local)
```

**Risk level**: low

### List Cluster Nodes

**Command**:
```bash
pvecm nodes
```

**Expected output**:
```
Membership information
~~~~~~~~~~~~~~~~~~~~~~
    Nodeid      Votes Name
         1          1 node1
         2          1 node2 (local)
         3          1 node3
```

**Risk level**: low

## pmxcfs (Proxmox Cluster File System)

pmxcfs is a database-backed virtual filesystem distributed across cluster nodes.

### Key Features
- Real-time configuration replication
- Transactional updates
- Automatic conflict resolution
- Supports up to 32 nodes (practical limit)

### Accessing pmxcfs
```bash
# Files are directly accessible
ls /etc/pve/
cat /etc/pve/storage.cfg

# Use pvesh for API access
pvesh get /nodes
pvesh get /cluster/resources
```

### File Locking
pmxcfs uses advisory file locking. Use `flock` for critical operations:
```bash
flock /etc/pve/cluster.conf -c "command"
```

## Network Redundancy

### Multiple Corosync Links
```bash
# Create cluster with multiple links
pvecm create CLUSTERNAME --link0 192.168.1.10 --link1 10.0.0.10

# Add node with multiple links
pvecm add 192.168.1.10 --link0 192.168.1.11 --link1 10.0.0.11
```

### Link Address Types
- **IPv4**: `192.168.1.10`
- **IPv6**: `fd00::1`
- **DNS names**: Not recommended for cluster links (use IPs)

## Troubleshooting Clusters

### Check Corosync Status
```bash
corosync-cfgtool -s
corosync-cmapctl | grep nodes
systemctl status corosync
```

### Check Cluster Connectivity
```bash
# Ping all nodes
pvecm ping

# Test network between nodes
corosync-ping -c 10 -i 1000 <node-ip>
```

### Force Remove a Node
```bash
# If node is completely dead
pvecm delnode <NODENAME> --force
```

### Rebuild Corosync Configuration
```bash
# Regenerate corosync.conf
pvecm updatecerts --force
```
