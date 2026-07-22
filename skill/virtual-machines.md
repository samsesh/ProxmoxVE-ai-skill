# Proxmox VE Virtual Machines and Containers

## Overview

Proxmox VE supports two types of virtualization:
- **QEMU/KVM**: Full hardware virtualization for complete OS environments
- **LXC**: OS-level virtualization using Linux containers

**Target Version**: Proxmox VE 9.2.x

## QEMU/KVM Virtual Machines

### VM Configuration Files
Located at `/etc/pve/qemu-server/<VMID>.conf`

### Creating a VM

**Command**:
```bash
qm create <VMID> [OPTIONS]
```

**Prerequisites**:
- Available VMID (unique across cluster)
- Storage with `images` content type
- Network bridge available

**Risk level**: medium

**Common Options**:
```bash
qm create 200 \
  --name myvm \
  --memory 4096 \
  --cores 2 \
  --sockets 1 \
  --cpu host \
  --scsi0 local-lvm:32,format=qcow2 \
  --net0 virtio,bridge=vmbr0 \
  --ide2 local:iso/debian-12-amd64-netinst.iso,media=cdrom \
  --boot order=scsi0;ide2 \
  --ostype l26 \
  --scsihw virtio-scsi-pci
```

### Managing VMs

```bash
# Start VM
qm start <VMID>

# Stop VM
qm stop <VMID>

# Shutdown VM (graceful)
qm shutdown <VMID>

# Reset VM
qm reset <VMID>

# Suspend VM
qm suspend <VMID>

# Resume VM
qm resume <VMID>

# Destroy VM (DESTRUCTIVE)
qm destroy <VMID>

# List VMs
qm list

# Show VM config
qm config <VMID>
```

### VM Disk Management

```bash
# Add disk
qm set <VMID> --scsi0 <STORAGE>:10,format=qcow2

# Add cloud-init drive
qm set <VMID> --ide2 <STORAGE>:cloudinit

# Resize disk
qm resize <VMID> scsi0 +10G

# Move disk
qm disk move <VMID> scsi0 <TARGET_STORAGE>

# Detach disk
qm set <VMID> --delete scsi0

# Import disk
qm disk import <VMID> <FILE> <STORAGE>
```

### VM Snapshots

```bash
# Create snapshot
qm snapshot <VMID> <SNAPNAME>

# List snapshots
qm listsnapshot <VMID>

# Restore snapshot
qm rollback <VMID> <SNAPNAME>

# Delete snapshot
qm delsnapshot <VMID> <SNAPNAME>

# Snapshot with RAM state
qm snapshot <VMID> <SNAPNAME> --ram 1
```

### Cloud-Init

Cloud-init enables automated VM configuration at first boot.

```bash
# Set cloud-init parameters
qm set <VMID> --ciuser root
qm set <VMID> --cipassword <password>
qm set <VMID> --ipconfig0 ip=192.168.1.200/24,gw=192.168.1.1
qm set <VMID> --nameserver 8.8.8.8
qm set <VMID> --searchdomain local
qm set <VMID> --sshkeys /path/to/ssh-keys.pub

# Generate cloud-init drive
qm cloudinit dump <VMID>

# Regenerate cloud-init drive
qm resize <VMID> ide2 4G
```

### VM Templates

```bash
# Convert VM to template
qm template <VMID>

# Clone from template
qm clone <VMID> <NEW_VMID> --name <NAME> --full

# Clone (linked, uses less space)
qm clone <VMID> <NEW_VMID> --name <NAME>
```

### Live Migration

```bash
# Migrate running VM to another node
qm migrate <VMID> <TARGET_NODE> [OPTIONS]

# Options:
#   --online    Live migration (no downtime)
#   --force     Force migration (even if not optimal)
```

**Prerequisites for live migration**:
- Same CPU vendor on source and target nodes
- Shared storage or replication configured
- Network connectivity between nodes
- Both nodes in same cluster

**Risk level**: high

### QEMU Guest Agent

The QEMU Guest Agent enables host-guest communication.

```bash
# Enable guest agent in VM config
qm set <VMID> --agent enabled=1

# Execute command via guest agent
qm agent <VMID> exec --cmdline "uptime"

# Get guest info
qm agent <VMID> get-host-name
qm agent <VMID> get-networks
qm agent <VMID> get-osinfo
```

### PCI Passthrough

Passthrough physical PCI devices to VMs.

**Prerequisites**:
- IOMMU enabled in BIOS (Intel VT-d or AMD-Vi)
- IOMMU enabled in kernel: `intel_iommu=on` or `amd_iommu=on`
- Device not in use by host

```bash
# Find device
lspci -nn

# Pass through device
qm set <VMID> --hostpci0 01:00.0,pcie=1,x-vga=1

# Update initramfs after IOMMU changes
update-initramfs -u
```

### SR-IOV

Single Root I/O Virtualization for hardware-level virtualization.

```bash
# Enable SR-IOV in kernel
echo "options ixgbe max_vfs=8" > /etc/modprobe.d/ixgbe.conf

# Create virtual functions
echo 8 > /sys/class/net/eno1/device/sriov_numvfs

# Pass VF to VM
qm set <VMID> --hostpci0 01:10.0
```

### GPU Passthrough

```bash
# Bind VFIO-PCI driver
echo "vfio-pci" > /etc/modules
echo "options vfio-pci ids=10de:1b80" > /etc/modprobe.d/vfio.conf

# Update initramfs
update-initramfs -u

# Pass GPU to VM
qm set <VMID> --hostpci0 01:00.0,pcie=1,x-vga=1
```

### NUMA Configuration

Non-Uniform Memory Access for multi-socket systems.

```bash
# Enable NUMA
qm set <VMID> --numa 1

# Set NUMA node memory
qm set <VMID> --numanodes 1,hostnodes=0
```

### Hugepages

Large memory pages for improved performance.

```bash
# Enable hugepages (kernel parameter)
# Add to /etc/default/grub: hugepagesz=1G hugepages=16

# Or allocate at runtime
echo 8192 > /proc/sys/vm/nr_hugepages

# Set in VM config
qm set <VMID> --memory 8192
```

## LXC Containers

### Container Configuration Files
Located at `/etc/pve/lxc/<VMID>.conf`

### Creating a Container

**Command**:
```bash
pct create <VMID> <TEMPLATE> [OPTIONS]
```

**Prerequisites**:
- Container template downloaded
- Storage with `rootdir` content type
- Network bridge available

**Risk level**: medium

**Common Options**:
```bash
pct create 300 \
  --hostname mycontainer \
  --memory 1024 \
  --swap 1024 \
  --cores 2 \
  --rootfs local-lvm:8 \
  --net0 name=eth0,bridge=vmbr0,ip=dhcp \
  --ostype debian \
  --password <password>
```

### Managing Containers

```bash
# Start container
pct start <VMID>

# Stop container
pct stop <VMID>

# Shutdown container (graceful)
pct shutdown <VMID>

# Enter container console
pct enter <VMID>

# Execute command in container
pct exec <VMID> -- <COMMAND>

# Destroy container
pct destroy <VMID>

# List containers
pct list

# Show container config
pct config <VMID>
```

### Container Templates

```bash
# List available templates
pveam available

# Update template list
pveam update

# Download template
pveam download local debian-12-standard_12.7-1_amd64.tar.zst

# List downloaded templates
pveam list local
```

### Container Snapshots

```bash
# Create snapshot
pct snapshot <VMID> <SNAPNAME>

# List snapshots
pct listsnapshot <VMID>

# Restore snapshot
pct rollback <VMID> <SNAPNAME>

# Delete snapshot
pct delsnapshot <VMID> <SNAPNAME>
```

### Container Migration

```bash
# Migrate container
pct migrate <VMID> <TARGET_NODE>

# With live migration
pct migrate <VMID> <TARGET_NODE> --online
```

### Container Features

```bash
# Enable nesting (for containers inside containers)
pct set <VMID> --features nesting=1

# Enable NFS mounting
pct set <VMID> --features nfs=1

# Enable FUSE mounting
pct set <VMID> --features fuse=1
```

### Container Network

```bash
# Set static IP
pct set <VMID> --net0 name=eth0,bridge=vmbr0,ip=192.168.1.30/24,gw=192.168.1.1

# Set DHCP
pct set <VMID> --net0 name=eth0,bridge=vmbr0,ip=dhcp

# Add second interface
pct set <VMID> --net1 name=eth1,bridge=vmbr1,ip=10.0.0.30/24
```

## Backup and Restore

See `backup-restore.md` for detailed backup and restore procedures.

## Performance Considerations

### CPU Models
```bash
# Use host CPU for best performance
qm set <VMID> --cpu host

# Use specific CPU model
qm set <VMID> --cpu Skylake-Client

# List available CPU models
cat /etc/pve/cpu-models.conf
```

### VirtIO Drivers
Always use VirtIO for best performance:
- `virtio` network adapters
- `virtio-scsi` storage controllers
- `virtio` disks

### Discard (TRIM)
Enable TRIM for SSD-backed storage:
```bash
qm set <VMID> --scsi0 <STORAGE>:32,discard=on
```

### IO Threads
Enable IO threading for better I/O performance:
```bash
qm set <VMID> --scsi0 <STORAGE>:32,iothread=1
```
