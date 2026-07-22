# Proxmox VE Troubleshooting

## Overview

Common issues and diagnostic procedures for Proxmox VE 9.2.x.

## General Diagnostics

### Check System Status

```bash
# Node status
pvesh get /nodes/$(hostname)/status

# Cluster status
pvecm status

# Storage status
pvesm status

# Service status
systemctl status pvedaemon pveproxy pvestatd corosync pmxcfs
```

### Check Logs

```bash
# System logs
journalctl -xe

# PVE daemon logs
journalctl -u pvedaemon -f
journalctl -u pveproxy -f
journalctl -u pvestatd -f

# Corosync logs
journalctl -u corosync -f

# Firewall logs
journalctl -u pve-firewall -f
```

## Cluster Issues

### Node Offline

**Symptoms**: Node shows as offline in cluster.

**Diagnosis**:
```bash
# Check node connectivity
pvecm ping

# Check corosync
corosync-cfgtool -s
corosync-cmapctl | grep nodes

# Check network
ping <NODE_IP>
```

**Resolution**:
```bash
# Restart corosync
systemctl restart corosync

# Force node online
ha-manager node online <NODE>
```

### Split-Brain

**Symptoms**: Cluster has two partitions that can't communicate.

**Diagnosis**:
```bash
# Check quorum
pvecm status

# Check ring status
corosync-cfgtool -s
```

**Resolution**:
```bash
# Reboot one partition
# Or force remove node
pvecm delnode <NODE> --force
```

### Quorum Lost

**Symptoms**: Cluster is inquorate.

**Diagnosis**:
```bash
pvecm status
# Check "Quorate: No"
```

**Resolution**:
```bash
# Start missing nodes
# Or for 2-node: setup QDevice
pve-qdevice setup --ip <QDEVICE_IP>
```

## Storage Issues

### Storage Offline

**Symptoms**: Storage shows as offline or unavailable.

**Diagnosis**:
```bash
# Check storage status
pvesm status

# Check mount points
mount | grep <STORAGE>

# Check NFS
showmount -e <NFS_SERVER>

# Check iSCSI
iscsiadm -m session
```

**Resolution**:
```bash
# Remount NFS
mount -a

# Restart iSCSI
systemctl restart open-iscsi

# Reconnect storage
pvesm set <STORAGE_ID> --disable 0
```

### Storage Full

**Symptoms**: Cannot create VMs/CTs, IO errors.

**Diagnosis**:
```bash
# Check disk usage
df -h

# Check storage usage
pvesh get /nodes/<NODE>/storage --output-format json
```

**Resolution**:
```bash
# Delete old backups
vzdump --prune

# Remove unused ISOs
pvesm remove <ISO_FILE>

# Resize storage
# (depends on storage type)
```

### LVM Issues

**Symptoms**: LVM volume group not found.

**Diagnosis**:
```bash
# Check LVM
lvs
vgs
pvs

# Check physical volumes
pvdisplay
```

**Resolution**:
```bash
# Rescan physical volumes
pvscan

# Activate volume group
vgchange -ay <VG_NAME>
```

### ZFS Issues

**Symptoms**: ZFS pool degraded or offline.

**Diagnosis**:
```bash
# Check pool status
zpool status
zpool list
zfs list
```

**Resolution**:
```bash
# Import pool
zpool import <POOL_NAME>

# Replace failed disk
zpool replace <POOL_NAME> <FAILED_DISK> <NEW_DISK>

# Clear errors
zpool clear <POOL_NAME>
```

## Network Issues

### Bridge Not Working

**Symptoms**: VMs cannot communicate.

**Diagnosis**:
```bash
# Check bridge
brctl show
ip link show

# Check interfaces
cat /etc/network/interfaces
```

**Resolution**:
```bash
# Restart networking
systemctl restart networking

# Reconfigure bridge
ifreload -a
```

### VLAN Not Working

**Symptoms**: VLAN traffic not passing.

**Diagnosis**:
```bash
# Check VLAN configuration
cat /proc/net/vlan/config

# Check switch configuration
# Verify trunk port on physical switch
```

**Resolution**:
```bash
# Reconfigure VLAN
# Ensure VLAN tagging on both ends
```

### Firewall Blocking Traffic

**Symptoms**: Legitimate traffic being blocked.

**Diagnosis**:
```bash
# Check firewall rules
iptables -L -n -v
iptables -t nat -L -n -v

# Check PVE firewall
pve-firewall status
```

**Resolution**:
```bash
# Add rule to allow traffic
# Edit /etc/pve/firewall/cluster.fw

# Reload firewall
pve-firewall reload
```

## VM/CT Issues

### VM Won't Start

**Symptoms**: VM fails to start.

**Diagnosis**:
```bash
# Check VM config
qm config <VMID>

# Check VM status
qm status <VMID>

# Check logs
journalctl -u pvedaemon | grep <VMID>
```

**Common Causes**:
- Storage unavailable
- Insufficient resources
- Invalid configuration
- Another VM using same name

**Resolution**:
```bash
# Check storage
pvesm status

# Verify config
qm config <VMID>

# Fix config
qm set <VMID> --scsi0 <STORAGE>:32
```

### Container Won't Start

**Symptoms**: LXC container fails to start.

**Diagnosis**:
```bash
# Check container config
pct config <VMID>

# Check container status
pct status <VMID>

# Check logs
journalctl -u pvedaemon | grep <VMID>
```

**Common Causes**:
- Rootfs storage unavailable
- Network bridge missing
- Insufficient resources

**Resolution**:
```bash
# Check storage
pvesm status

# Verify rootfs
pct config <VMID> | grep rootfs

# Fix network
pct set <VMID> --net0 name=eth0,bridge=vmbr0,ip=dhcp
```

### VM Performance Issues

**Symptoms**: VM is slow or unresponsive.

**Diagnosis**:
```bash
# Check VM resources
qm config <VMID>

# Check host resources
top
free -h
iostat

# Check CPU usage
qm status <VMID>
```

**Resolution**:
```bash
# Increase resources
qm set <VMID> --memory 8192 --cores 4

# Check CPU model
qm set <VMID> --cpu host

# Check disk IO
qm set <VMID> --scsi0 <STORAGE>:32,iothread=1
```

## API/CLI Issues

### API Authentication Failing

**Symptoms**: Cannot authenticate to API.

**Diagnosis**:
```bash
# Check ticket
curl -k -X POST https://<NODE>:8006/api2/json/access/ticket \
  -d "username=root@pam&password=<PASSWORD>"

# Check API token
curl -k -H "Authorization: PVEAPIToken=<TOKEN>" \
  https://<NODE>:8006/api2/json/nodes
```

**Resolution**:
```bash
# Regenerate API token
pveum user token delete <USER>@<REALM> <TOKEN_NAME>
pveum user token add <USER>@<REALM> <TOKEN_NAME>
```

### CLI Command Failing

**Symptoms**: CLI commands return errors.

**Diagnosis**:
```bash
# Check PVE version
pveversion

# Check service status
systemctl status pvedaemon

# Check permissions
pveum acl list
```

**Resolution**:
```bash
# Restart pvedaemon
systemctl restart pvedaemon

# Update certificates
pvecm updatecerts
```

## Recovery Procedures

### Recover from Failed Node

```bash
# On another node
pvecm delnode <FAILED_NODE>

# If node returns
pvecm add <EXISTING_NODE_IP>
```

### Recover from Backup

```bash
# List backups
pvesm list <STORAGE> --content backup

# Restore VM
qmrestore <BACKUP_FILE> <NEW_VMID>

# Restore container
vzdump <VMID> --restore <BACKUP_FILE>
```

### Reset Root Password

```bash
# Boot from recovery media
# Mount root filesystem
mount /dev/sda1 /mnt

# Change password
chroot /mnt
passwd root

# Reboot
```

## Useful Commands Reference

```bash
# System info
pveversion
uname -a
cat /etc/os-release

# Resource usage
top
htop
free -h
df -h

# Network
ip addr show
brctl show
ip route

# Storage
lvs
vgs
pvs
zpool status
zfs list

# Cluster
pvecm status
pvecm nodes
corosync-cfgtool -s

# Services
systemctl list-units --type=service | grep pve
```
