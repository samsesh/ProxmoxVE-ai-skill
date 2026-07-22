# Proxmox VE Architecture

## System Overview

Proxmox VE is a complete open-source server management platform for enterprise virtualization. It tightly integrates the KVM hypervisor and Linux Containers (LXC), software-defined storage, and networking functionality, all on a single platform.

**Target Version**: Proxmox VE 9.2.x

## Architecture Components

### Core Daemons

| Daemon | Purpose | Package |
|--------|---------|---------|
| `pvedaemon` | Proxmox VE API Daemon — handles authentication, configuration, and API requests | `pve-manager` |
| `pveproxy` | Proxmox VE API Proxy — serves the web interface and REST API on port 8006 | `pve-manager` |
| `pvestatd` | Proxmox VE Status Daemon — collects and distributes status information across cluster nodes | `pve-manager` |
| `pve-cluster` | Proxmox VE Cluster — manages cluster configuration and pmxcfs | `pve-cluster` |
| `pve-firewall` | Proxmox VE Firewall — host-based firewall for nodes, VMs, and clusters | `pve-firewall` |
| `pve-ha-crm` | Cluster Resource Manager — manages HA resources across the cluster | `pve-manager` |
| `pve-ha-lrm` | Local Resource Manager — runs on each node to manage local HA resources | `pve-manager` |
| `pvescheduler` | Proxmox VE Scheduler — handles scheduled tasks (backups, replications) | `pve-manager` |
| `pmxcfs` | Proxmox Cluster File System — database-backed distributed filesystem using corosync | `pve-cluster` |
| `qmeventd` | QEMU Event Daemon — handles QEMU guest agent events | `pve-manager` |
| `spiceproxy` | SPICE Proxy — proxies SPICE connections for VM console access | `pve-manager` |

### Configuration File System (pmxcfs)

pmxcfs is a virtual filesystem that stores configuration files in a distributed database replicated across all cluster nodes via corosync.

**Key paths**:
- `/etc/pve/` — Main configuration directory (distributed across cluster)
- `/etc/pve/storage.cfg` — Storage configuration
- `/etc/pve/qemu-server/` — VM configurations
- `/etc/pve/lxc/` — Container configurations
- `/etc/pve/cluster.conf` — Cluster configuration
- `/etc/pve/corosync.conf` — Corosync configuration
- `/etc/pve/firewall/` — Firewall rules
- `/etc/pve/ha/` — HA resources and manager config
- `/etc/pve/authkey` — Authentication key
- `/etc/pve/pve-root-ca.pem` — Cluster CA certificate

**Important**: `/etc/pve/` is NOT a regular filesystem. Files are stored in the pmxcfs database and replicated via corosync. Editing files directly outside of `/etc/pve/` will not be replicated.

### Package Architecture

```
proxmox-ve (meta-package)
├── pve-manager          # Core management
├── pve-cluster          # Cluster management + pmxcfs
├── pve-kvm-rl           # KVM/QEMU support
├── pve-container        # LXC container support
├── pve-firewall         # Firewall
├── pve-storage          # Storage libraries
├── corosync             # Cluster communication
├── libpve-storage-perl  # Storage plugin system
└── ...
```

### Web Interface

- Served by `pveproxy` on port **8006** (HTTPS)
- Based on the Ext JS framework
- Provides full management capabilities
- Login at: `https://<node-ip>:8006`

### API

- REST API served by `pveproxy`
- API endpoint: `https://<node-ip>:8006/api2/json/`
- Authentication: ticket-based (PVEAuthCookie) or API tokens
- API documentation: https://pve.proxmox.com/pve-docs/api-viewer/

### CLI Tools

| Tool | Purpose |
|------|---------|
| `pvesh` | Shell interface for the Proxmox VE API |
| `qm` | QEMU/KVM virtual machine management |
| `pct` | LXC container management |
| `pvesm` | Storage management |
| `pvecm` | Cluster management |
| `pveam` | Container/template management |
| `pvenode` | Node management |
| `vzdump` | Backup and restore |
| `ha-manager` | HA manager |
| `pve-firewall` | Firewall management |

## Boot Process

1. System boots, kernel loads
2. `systemd` starts core services:
   - `corosync` — cluster communication
   - `pmxcfs` — distributed filesystem
   - `pvedaemon` — API daemon
   - `pveproxy` — web interface
   - `pvestatd` — status daemon
   - `pve-cluster` — cluster manager
   - `pve-firewall` — firewall
3. `pve-ha-crm` starts on cluster nodes (if HA is configured)
4. Web interface available at `https://<node>:8006`

## Service Management

```bash
# Check service status
systemctl status pvedaemon
systemctl status pveproxy
systemctl status pvestatd
systemctl status pve-cluster
systemctl status pmxcfs
systemctl status corosync

# Restart a service
systemctl restart pvedaemon

# View service logs
journalctl -u pvedaemon -f
```

## Key Configuration Files

| File | Purpose |
|------|---------|
| `/etc/pve/storage.cfg` | Storage pool definitions |
| `/etc/pve/qemu-server/<VMID>.conf` | VM configuration |
| `/etc/pve/lxc/<VMID>.conf` | Container configuration |
| `/etc/pve/datacenter.cfg` | Datacenter-level settings |
| `/etc/pve/corosync.conf` | Corosync cluster config |
| `/etc/pve/cluster.conf` | Cluster membership |
| `/etc/pve/firewall/cluster.fw` | Cluster-wide firewall |
| `/etc/pve/firewall/<node>.fw` | Node-specific firewall |
| `/etc/pve/ha/resources.cfg` | HA resource definitions |
| `/etc/pve/ha/manager.cfg` | HA manager configuration |
| `/etc/network/interfaces` | Network configuration (per-node) |
| `/etc/hostname` | Node hostname |
| `/etc/hosts` | Host resolution |
