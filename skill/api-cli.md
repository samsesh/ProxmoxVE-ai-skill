# Proxmox VE API and CLI

## Overview

Proxmox VE provides a REST API and CLI tools for automation and management.

**Target Version**: Proxmox VE 9.2.x

## REST API

### API Endpoint
`https://<node-ip>:8006/api2/json/`

### Authentication

#### Ticket-Based Authentication
```bash
# Get authentication ticket
curl -k -X POST https://<NODE>:8006/api2/json/access/ticket \
  -d "username=root@pam&password=<PASSWORD>"

# Response contains PVEAuthCookie ticket
# Use in subsequent requests:
curl -k -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes
```

#### API Token Authentication
```bash
# Use API token in header
curl -k -H "Authorization: PVEAPIToken=<USER>@<REALM>!<TOKEN_NAME>=<TOKEN_SECRET>" \
  https://<NODE>:8006/api2/json/nodes
```

### API Resources

| Resource | Description |
|----------|-------------|
| `/nodes` | Node management |
| `/nodes/<NODE>/qemu` | VM management |
| `/nodes/<NODE>/lxc` | Container management |
| `/nodes/<NODE>/storage` | Storage management |
| `/cluster` | Cluster management |
| `/cluster/ha` | HA resources |
| `/access` | User management |
| `/pools` | Resource pools |
| `/sdn` | Software-defined networking |

### Common API Operations

```bash
# List nodes
curl -k -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes

# List VMs on a node
curl -k -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes/<NODE>/qemu

# Get VM config
curl -k -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes/<NODE>/qemu/<VMID>/config

# Create VM
curl -k -X POST -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes/<NODE>/qemu \
  -d "vmid=200&name=myvm&memory=4096&cores=2"

# Start VM
curl -k -X POST -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes/<NODE>/qemu/<VMID>/status/start

# Stop VM
curl -k -X POST -b "PVEAuthCookie=<TICKET>" \
  https://<NODE>:8006/api2/json/nodes/<NODE>/qemu/<VMID>/status/stop
```

### API Documentation
- Interactive API viewer: `https://<NODE>:8006/pve-docs/api-viewer/`
- Full API reference: https://pve.proxmox.com/pve-docs/api-viewer/

## CLI Tools

### pvesh (Proxmox VE Shell)

pvesh is the primary CLI tool for API interaction.

```bash
# List API resources
pvesh get /

# List nodes
pvesh get /nodes

# List VMs
pvesh get /nodes/<NODE>/qemu

# Get VM config
pvesh get /nodes/<NODE>/qemu/<VMID>/config

# Create VM
pvesh create /nodes/<NODE>/qemu \
  --vmid 200 \
  --name myvm \
  --memory 4096 \
  --cores 2

# Start VM
pvesh create /nodes/<NODE>/qemu/<VMID>/status/start

# Stop VM
pvesh create /nodes/<NODE>/qemu/<VMID>/status/stop
```

### qm (QEMU Manager)

```bash
# Create VM
qm create <VMID> [OPTIONS]

# Start/Stop/Shutdown
qm start <VMID>
qm stop <VMID>
qm shutdown <VMID>

# List VMs
qm list

# Get VM config
qm config <VMID>

# Set VM options
qm set <VMID> --memory 8192 --cores 4

# Snapshot
qm snapshot <VMID> <SNAPNAME>
qm rollback <VMID> <SNAPNAME>

# Clone
qm clone <VMID> <NEW_VMID> --full

# Migrate
qm migrate <VMID> <TARGET_NODE> --online

# Destroy
qm destroy <VMID>
```

### pct (Proxmox Container Toolkit)

```bash
# Create container
pct create <VMID> <TEMPLATE> [OPTIONS]

# Start/Stop/Shutdown
pct start <VMID>
pct stop <VMID>
pct shutdown <VMID>

# Enter container
pct enter <VMID>

# Execute command
pct exec <VMID> -- <COMMAND>

# List containers
pct list

# Get container config
pct config <VMID>

# Set options
pct set <VMID> --memory 2048 --cores 2

# Snapshot
pct snapshot <VMID> <SNAPNAME>
pct rollback <VMID> <SNAPNAME>

# Migrate
pct migrate <VMID> <TARGET_NODE>

# Destroy
pct destroy <VMID>
```

### pvesm (Storage Manager)

```bash
# List storage
pvesm status

# Add storage
pvesm add <TYPE> <ID> [OPTIONS]

# Remove storage
pvesm remove <ID>

# List contents
pvesm list <ID>
pvesm list <ID> --content iso

# Allocate/Free volume
pvesm alloc <ID> <VMID> <name> <size>
pvesm free <VOLID>

# Get volume path
pvesm path <VOLID>
```

### pvecm (Cluster Manager)

```bash
# Create cluster
pvecm create <NAME>

# Join cluster
pvecm add <NODE_IP>

# Cluster status
pvecm status

# List nodes
pvecm nodes

# Remove node
pvecm delnode <NODE>

# Ping cluster
pvecm ping
```

### pveam (Template Manager)

```bash
# Update template list
pveam update

# List available templates
pveam available

# Download template
pveam download <STORAGE> <TEMPLATE>

# List downloaded
pveam list <STORAGE>
```

### vzdump (Backup Tool)

```bash
# Backup VM
vzdump <VMID> --storage <STORAGE> --mode snapshot

# Backup all
vzdump --all --storage <STORAGE>

# Backup with retention
vzdump <VMID> --prune keep-last=3

# Restore
qmrestore <BACKUP_FILE> <NEW_VMID>
```

### ha-manager

```bash
# List HA resources
ha-manager status

# Add HA resource
ha-manager add vm:<VMID> --node <NODE>

# Remove HA resource
ha-manager remove <SERVICE_ID>

# Migrate HA resource
ha-manager migrate <SERVICE_ID> <TARGET_NODE>
```

## Automation Examples

### Create VM via API

```bash
#!/bin/bash
NODE="node1"
VMID="200"
TOKEN="PVEAPIToken=root@pam!mytoken=<SECRET>"

# Create VM
curl -k -X POST \
  -H "Authorization: $TOKEN" \
  "https://$NODE:8006/api2/json/nodes/$NODE/qemu" \
  -d "vmid=$VMID&name=webserver&memory=4096&cores=2&scsi0=local-lvm:32,format=qcow2&net0=virtio,bridge=vmbr0"
```

### Backup Script

```bash
#!/bin/bash
STORAGE="backup-nfs"
MODE="snapshot"

# Backup all VMs
vzdump --all --storage $STORAGE --mode $MODE --compress zstd

# Backup specific VMs
for VMID in 100 200 300; do
  vzdump $VMID --storage $STORAGE --mode $MODE
done
```

### Monitoring Script

```bash
#!/bin/bash
# Check node status
pvesh get /nodes --output-format json | jq '.[].status'

# Check VM status
pvesh get /nodes/node1/qemu --output-format json | jq '.[].status'

# Check storage
pvesh get /nodes/node1/storage --output-format json | jq '.[].status'
```

## Best Practices

1. **Use API tokens** for automation (not passwords)
2. **Use pvesh** for scripting (handles authentication)
3. **Handle errors** in API calls
4. **Use HTTPS** (never HTTP)
5. **Validate input** before sending to API
6. **Use proper authentication** in scripts
7. **Log API operations** for audit trail
8. **Test in non-production** first
