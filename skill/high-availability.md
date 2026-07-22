# Proxmox VE High Availability

## Overview

Proxmox VE provides integrated High Availability (HA) via the HA Manager. It automatically restarts failed VMs/CTs on other cluster nodes.

**Target Version**: Proxmox VE 9.2.x

## Architecture

### Components

| Component | Description |
|-----------|-------------|
| `pve-ha-crm` | Cluster Resource Manager — runs on one node, manages HA state |
| `pve-ha-lrm` | Local Resource Manager — runs on each node, executes HA actions |
| `ha-manager` | CLI tool for HA management |

### HA Workflow

1. CRM detects node/resource failure
2. CRM determines best target node
3. CRM instructs LRM on target node
4. LRM starts the resource
5. Resource is running on new node

## Requirements

- Minimum **3 nodes** for reliable quorum
- All nodes should have same Proxmox VE version
- Shared storage recommended (for live migration)
- Proper network connectivity between nodes
- QDevice can be used for 2-node clusters

## HA Resources

### Add HA Resource

**Command**:
```bash
ha-manager add <SERVICE_ID> --type <TYPE> --node <NODE> [OPTIONS]
```

**Prerequisites**:
- Cluster with quorum
- HA manager running
- Target node available

**Risk level**: medium

### Resource Types

#### Virtual Machine
```bash
ha-manager add vm:200 --type vm --node node1 --max_restart 3 --max_relocate 2
```

#### Container
```bash
ha-manager add ct:300 --type ct --node node1 --max_restart 3 --max_relocate 2
```

### Resource Options

| Option | Description | Default |
|--------|-------------|---------|
| `--node` | Preferred node | (required) |
| `--max_restart` | Max restart attempts | 3 |
| `--max_relocate` | Max relocate attempts | 1 |
| `--state` | Initial state (started/stopped) | started |
| `--group` | HA group name | none |
| `--comment` | Description | none |

### Manage HA Resources

```bash
# List HA resources
ha-manager status

# Show HA config
cat /etc/pve/ha/resources.cfg

# Remove HA resource
ha-manager remove <SERVICE_ID>

# Disable HA resource
ha-manager set <SERVICE_ID> --state stopped

# Enable HA resource
ha-manager set <SERVICE_ID> --state started

# Migrate HA resource
ha-manager migrate <SERVICE_ID> <TARGET_NODE>
```

## HA Groups

Groups define which nodes can host HA resources.

### Create HA Group

```bash
ha-manager group add <GROUP_NAME> --nodes <NODE1>,<NODE2>
```

### Group Options

```bash
# Create group with restrictions
ha-manager group add <GROUP_NAME> \
  --nodes node1,node2,node3 \
  --no-failback

# Group with specific restrictions
ha-manager group add <GROUP_NAME> \
  --nodes node1,node2 \
  --comment "Production VMs"
```

### Group Properties

| Property | Description |
|----------|-------------|
| `nodes` | List of allowed nodes |
| `no-failback` | Disable automatic failback |
| `comment` | Description |

## HA Manager Configuration

### Manager Config
Located at `/etc/pve/ha/manager.cfg`

```
ha: default
    groups production
    # Fencing enabled by default
    # Watchdog timeout: 60s
```

### Fencing

Fencing isolates failed nodes to prevent data corruption.

**Watchdog**: Proxmox VE uses the Linux watchdog for fencing.

```bash
# Check watchdog status
wdctl

# Test watchdog
echo V > /dev/watchdog
```

### Watchdog Configuration

Located at `/etc/pve/ha/manager.cfg`:

```
ha: default
    watchdog 60
    # Fencing timeout in seconds
```

## HA Scenarios

### Automatic Restart
When a node fails:
1. CRM detects failure (watchdog timeout)
2. CRM marks node as offline
3. CRM selects target node (based on group rules)
4. LRM on target starts the resource
5. Resource is running on new node

### Failback
When the original node recovers:
1. Node rejoins cluster
2. CRM detects node is back
3. CRM may migrate resources back (if failback enabled)
4. Resources run on preferred node

### Manual Failover
```bash
# Manually migrate resource
ha-manager migrate <SERVICE_ID> <TARGET_NODE>

# Force migration
ha-manager migrate <SERVICE_ID> <TARGET_NODE> --force
```

## Best Practices

1. **Use shared storage** for easy migration
2. **Minimum 3 nodes** for reliable quorum
3. **Set appropriate max_restart** (default 3 is usually good)
4. **Use HA groups** to control resource placement
5. **Test failover regularly** to verify HA configuration
6. **Monitor HA status** for issues
7. **Keep nodes updated** to same version
8. **Use watchdog** for reliable fencing

## Troubleshooting

### Check HA Status
```bash
ha-manager status
```

### Check HA Logs
```bash
journalctl -u pve-ha-crm
journalctl -u pve-ha-lrm
```

### Check HA Resources
```bash
cat /etc/pve/ha/resources.cfg
```

### Force Node Online
```bash
# If node is falsely marked offline
ha-manager node online <NODE>
```

### Manual Resource Start
```bash
# Force start resource
ha-manager start <SERVICE_ID>
```

### Check Watchdog
```bash
# Check if watchdog is working
wdctl
dmesg | grep watchdog
```
