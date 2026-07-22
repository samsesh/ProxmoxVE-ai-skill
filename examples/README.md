# Proxmox VE Examples

## Example: Create a Web Server VM

### Requirements
- Debian 12 VM
- 4GB RAM, 2 CPU cores
- 32GB disk
- Web server (nginx)

### Commands

```bash
# Download Debian 12 ISO
pveam update
pveam download local debian-12-amd64-netinst.iso

# Create VM
qm create 200 \
  --name webserver \
  --memory 4096 \
  --cores 2 \
  --cpu host \
  --scsi0 local-lvm:32,format=qcow2 \
  --net0 virtio,bridge=vmbr0 \
  --ide2 local:iso/debian-12-amd64-netinst.iso,media=cdrom \
  --boot order=scsi0;ide2 \
  --ostype l26 \
  --scsihw virtio-scsi-pci

# Start VM and install OS
qm start 200
```

### Expected Output
```
Starting VM 200...
```

### Risk Level
medium

---

## Example: Create a Container with Cloud-Init

### Requirements
- Ubuntu 22.04 container
- 2GB RAM, 2 CPU cores
- 8GB rootfs
- Static IP: 10.0.0.100/24

### Commands

```bash
# Download Ubuntu template
pveam update
pveam download local ubuntu-22.04-standard_22.04.1_amd64.tar.zst

# Create container
pct create 300 \
  --hostname webapp \
  --memory 2048 \
  --swap 2048 \
  --cores 2 \
  --rootfs local-lvm:8 \
  --net0 name=eth0,bridge=vmbr0,ip=10.0.0.100/24,gw=10.0.0.1 \
  --ostype ubuntu \
  --password <password>

# Start container
pct start 300
```

### Expected Output
```
Creating container 300...
Container 300 created
```

### Risk Level
medium

---

## Example: Backup All VMs

### Requirements
- Backup all VMs to NFS storage
- Use snapshot mode
- Keep last 7 backups

### Commands

```bash
# Backup all VMs
vzdump --all --storage nfs-backup --mode snapshot --compress zstd --prune keep-last=7
```

### Expected Output
```
INFO: Starting Backup of VM 200 (qemu)
INFO: Backup finished successfully
INFO: Starting Backup of VM 300 (lxc)
INFO: Backup finished successfully
```

### Risk Level
low

---

## Example: Live Migration

### Requirements
- Migrate running VM from node1 to node2
- No downtime

### Commands

```bash
# Live migrate VM
qm migrate 200 node2 --online
```

### Expected Output
```
Migration 200: starting online migration
```

### Prerequisites
- Same CPU vendor on both nodes
- Shared storage or replication configured
- Both nodes in same cluster

### Risk Level
high

---

## Example: Add NFS Storage

### Requirements
- Add NFS share from 10.0.0.10
- Export path: /exports/proxmox
- Store ISOs and backups

### Commands

```bash
# Add NFS storage
pvesm add nfs nfs-storage \
  --server 10.0.0.10 \
  --export /exports/proxmox \
  --content iso,backup,vztmpl \
  --options vers=3,soft
```

### Expected Output
```
Successfully added storage: nfs-storage
```

### Risk Level
medium

---

## Example: Configure Firewall

### Requirements
- Allow SSH from management network
- Allow Proxmox web interface
- Allow Corosync
- Block everything else

### Commands

```bash
# Edit cluster firewall
cat > /etc/pve/firewall/cluster.fw << 'EOF'
[OPTIONS]
enable: 1

[RULES]

# Allow SSH from management
IN ACCEPT -p tcp -dport 22 -s 192.168.1.0/24

# Allow Proxmox web interface
IN ACCEPT -p tcp -dport 8006 -s 192.168.1.0/24

# Allow Corosync
IN ACCEPT -p udp -dport 5405:5412

# Allow ICMP
IN ACCEPT -p icmp

# Drop everything else
IN DROP
EOF

# Reload firewall
pve-firewall reload
```

### Expected Output
```
Firewall reloaded
```

### Risk Level
medium

---

## Example: Create HA Resource

### Requirements
- Make VM 200 highly available
- Restart on failure (max 3 times)
- Migrate if needed (max 2 times)

### Commands

```bash
# Add HA resource
ha-manager add vm:200 --node node1 --max_restart 3 --max_relocate 2
```

### Expected Output
```
HA resource vm:200 created
```

### Risk Level
medium

---

## Example: Create VM Template

### Requirements
- Convert existing VM to template
- Clone template for new VMs

### Commands

```bash
# Convert VM to template
qm template 200

# Clone template
qm clone 200 201 --name webserver-clone --full
```

### Expected Output
```
Template 200 created
Clone 201 created
```

### Risk Level
low

---

## Example: Resize VM Disk

### Requirements
- Add 20GB to VM 200's disk

### Commands

```bash
# Resize disk
qm resize 200 scsi0 +20G
```

### Expected Output
```
Disk resized successfully
```

### Risk Level
medium

---

## Example: ZFS Pool Management

### Requirements
- Create ZFS pool with 2 disks
- Create dataset for VMs

### Commands

```bash
# Create ZFS pool
zpool create -f rpool mirror /dev/sda /dev/sdb

# Create dataset
zfs create rpool/data

# Verify
zpool status
zfs list
```

### Expected Output
```
  NAME       SIZE  ALLOC   FREE  CKPOINT  EXPANDFRAG  FRAG  DEDUP  HEALTH  ALTROOT
rpool       500G   100G   400G        -            0     -    1.00x  ONLINE  -
rpool/data  500G    50G   450G        -            0     -    1.00x  ONLINE  -
```

### Risk Level
high

---

## Example: Ceph Cluster Setup

### Requirements
- Deploy 3-node Ceph cluster
- 3 OSDs per node

### Commands

```bash
# Initialize Ceph on each node
pveceph init --network 10.0.0.0/24

# Create monitors
pveceph mon create

# Create managers
pveceph mgr create

# Create OSDs
pveceph osd create /dev/sdb
pveceph osd create /dev/sdc
pveceph osd create /dev/sdd

# Create pool
pveceph pool create ceph-pool --pg_num 128
```

### Expected Output
```
Monitors created
Managers created
OSDs created
Pool created
```

### Risk level
critical

---

## Example: SNMP Monitoring Setup

### Requirements
- Enable SNMP on Proxmox node
- Configure community string

### Commands

```bash
# Install SNMP agent
apt install snmpd

# Configure SNMP
cat > /etc/snmp/snmpd.conf << 'EOF'
agentAddress udp:161
rocommunity <COMMUNITY_STRING>
sysLocation "Data Center"
sysContact "admin@example.com"
EOF

# Restart SNMP
systemctl restart snmpd
```

### Risk Level
low
