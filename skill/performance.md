# Proxmox VE Performance Tuning

## Overview

Proxmox VE provides various performance tuning options for CPU, memory, storage, and network.

**Target Version**: Proxmox VE 9.2.x

## CPU

### CPU Models

```bash
# List available CPU models
cat /etc/pve/cpu-models.conf

# Use host CPU passthrough (recommended)
qm set <VMID> --cpu host

# Use specific CPU model
qm set <VMID> --cpu Skylake-Client

# Use custom CPU model
qm set <VMID> --cpu host,hidden=1,flags=+pcid
```

### CPU Flags

| Flag | Description |
|------|-------------|
| `+pcid` | Process Context ID (reduces Meltdown impact) |
| `+ssbd` | Speculative Store Bypass Disable |
| `+mds` | Microcode Data Store mitigation |
| `+aes` | AES instruction support |
| `+avx` | Advanced Vector Extensions |
| `+avx2` | AVX2 support |

### CPU Pinning

Pin VM vCPUs to specific physical CPUs:

```bash
# Pin to specific CPUs
qm set <VMID> --cpu host,affinity=0-3

# Pin to specific cores
qm set <VMID> --cpu host,affinity=0,2,4,6
```

### CPU Hotplug

```bash
# Enable CPU hotplug
qm set <VMID> --cpu host,hotplug=1

# Add CPUs at runtime
qm set <VMID> --cores 4
```

## Memory

### Memory Configuration

```bash
# Set memory
qm set <VMID> --memory 8192

# Set memory with hugepages
qm set <VMID> --memory 8192 --hugepages 1

# Enable memory ballooning
qm set <VMID> --memory 8192 --balloon 1
```

### Hugepages

Large memory pages improve performance for memory-intensive workloads.

#### 2MB Hugepages
```bash
# Allocate at boot (kernel parameter)
# Add to /etc/default/grub: hugepagesz=2M hugepages=4096

# Allocate at runtime
echo 2048 > /proc/sys/vm/nr_hugepages

# Verify
cat /proc/meminfo | grep Huge
```

#### 1GB Hugepages
```bash
# Allocate at boot
# Add to /etc/default/grub: hugepagesz=1G hugepages=16

# Reserve in GRUB
# GRUB_CMDLINE_LINUX_DEFAULT="quiet hugepagesz=1G hugepages=16"
```

### NUMA (Non-Uniform Memory Access)

For multi-socket systems:

```bash
# Enable NUMA in VM
qm set <VMID> --numa 1

# Set NUMA nodes
qm set <VMID> --numanodes 1,hostnodes=0

# Memory binding
qm set <VMID> --memory 16384 --numa 1
```

### Memory Ballooning

Dynamic memory allocation:

```bash
# Enable ballooning (default)
qm set <VMID> --memory 8192 --balloon 1

# Set memory limits
qm set <VMID> --memory 8192 --balloon 1 --balloonminimum 4096
```

## Storage Performance

### Disk Types

| Type | Best For |
|------|----------|
| `virtio` | Best performance (recommended) |
| `scsi` | Good performance, more features |
| `ide` | Legacy, lowest performance |
| `sata` | Good for CD-ROM |

### Disk Options

```bash
# Use VirtIO with IO thread
qm set <VMID> --scsi0 <STORAGE>:32,iothread=1

# Use VirtIO SCSI controller
qm set <VMID> --scsihw virtio-scsi-pci

# Enable discard (TRIM) for SSDs
qm set <VMID> --scsi0 <STORAGE>:32,discard=on

# Set cache mode
qm set <VMID> --scsi0 <STORAGE>:32,cache=writeback

# Set IO thread
qm set <VMID> --scsi0 <STORAGE>:32,iothread=1
```

### Storage Cache Modes

| Mode | Description |
|------|-------------|
| `none` | No caching (safest, best for RAID) |
| `writethrough` | Cache reads, write-through writes |
| `writeback` | Cache reads and writes (faster, less safe) |
| `direct` | Direct I/O |
| `unsafe` | Ignore sync requests (dangerous) |

### TRIM/Discard

For SSD-backed storage:

```bash
# Enable TRIM
qm set <VMID> --scsi0 <STORAGE>:32,discard=on

# Run TRIM in guest
fstrim -av
```

### IO Threads

Enable IO threads for better I/O performance:

```bash
# Enable IO thread
qm set <VMID> --scsi0 <STORAGE>:32,iothread=1

# With VirtIO SCSI
qm set <VMID> --scsihw virtio-scsi-single
qm set <VMID> --scsi0 <STORAGE>:32,iothread=1
```

## Network Performance

### VirtIO Network

```bash
# Use VirtIO network adapter
qm set <VMID> --net0 virtio,bridge=vmbr0

# With multiqueue
qm set <VMID> --net0 virtio,bridge=vmbr0,queues=4
```

### Network Multiqueue

Enable multiple queues for better network performance:

```bash
# Enable in VM
qm set <VMID> --net0 virtio,bridge=vmbr0,queues=4

# Set in guest (Linux)
ethtool -L eth0 combined 4
```

### Offloading

Enable network offloading in guest:

```bash
# Check offloading
ethtool -k eth0

# Enable TSO
ethtool -K eth0 tso on

# Enable GRO
ethtool -K eth0 gro on

# Enable GSO
ethtool -K eth0 gso on
```

## Kernel Tuning

### Sysctl Settings

```bash
# Increase network buffer sizes
echo "net.core.rmem_max = 16777216" >> /etc/sysctl.conf
echo "net.core.wmem_max = 16777216" >> /etc/sysctl.conf

# Increase connection tracking
echo "net.netfilter.nf_conntrack_max = 131072" >> /etc/sysctl.conf

# Apply changes
sysctl -p
```

### I/O Scheduler

```bash
# Check current scheduler
cat /sys/block/sda/queue/scheduler

# Set scheduler
echo mq-deadline > /sys/block/sda/queue/scheduler

# For NVMe
echo none > /sys/block/nvme0n1/queue/scheduler
```

### Transparent Hugepages

```bash
# Check status
cat /sys/kernel/mm/transparent_hugepage/enabled

# Disable (recommended for databases)
echo never > /sys/kernel/mm/transparent_hugepage/enabled
echo never > /sys/kernel/mm/transparent_hugepage/defrag

# Make persistent
echo 'GRUB_CMDLINE_LINUX_DEFAULT="transparent_hugepage=never"' >> /etc/default/grub
update-grub
```

## VM Optimization Checklist

- [ ] Use `--cpu host` for best CPU performance
- [ ] Use VirtIO disks and network
- [ ] Enable `iothread=1` for disk
- [ ] Use `virtio-scsi-pci` controller
- [ ] Enable `discard=on` for SSDs
- [ ] Use `cache=writeback` for better write performance
- [ ] Enable hugepages for memory-intensive workloads
- [ ] Use NUMA for multi-socket systems
- [ ] Enable memory ballooning for overcommitment
- [ ] Use `queues=N` for network multiqueue
- [ ] Pin CPUs for latency-sensitive workloads
- [ ] Disable transparent hugepages for databases

## Monitoring

### Check VM Performance

```bash
# CPU usage
qm status <VMID>

# Memory usage
qm status <VMID>

# Disk usage
qm status <VMID>
```

### Host Performance

```bash
# CPU usage
top
htop

# Memory usage
free -h

# Disk usage
df -h
iostat

# Network usage
iftop
nethogs
```

### Proxmox VE Performance Tools

```bash
# Run Proxmox VE benchmark
pveperf

# Check node status
pvesh get /nodes/<NODE>/status
```
