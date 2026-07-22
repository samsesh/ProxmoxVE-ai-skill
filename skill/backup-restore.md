# Proxmox VE Backup and Restore

## Overview

Proxmox VE provides built-in backup and restore capabilities via `vzdump`, along with storage replication for disaster recovery.

**Target Version**: Proxmox VE 9.2.x

## Backup (vzdump)

### Backup Types

| Type | Description | Downtime |
|------|-------------|----------|
| `snapshot` | Uses storage snapshots (recommended) | Minimal |
| `suspend` | Pauses VM/CT during backup | Brief |
| `stop` | Stops VM/CT during backup | Full downtime |

### Backup Storage

```bash
# List backup storage
pvesm list <STORAGE_ID> --content backup
```

### Create Backup

**Command**:
```bash
vzdump <VMID> [OPTIONS]
```

**Prerequisites**:
- Storage with `backup` content type available
- Sufficient disk space for backup
- Sufficient time for backup to complete

**Risk level**: medium

**Options**:
```bash
# Backup VM to local storage
vzdump 200 --storage local --mode snapshot

# Backup all VMs
vzdump --all --storage local --mode snapshot

# Backup with exclusion
vzdump --all --storage local --exclude 100 --exclude 101

# Backup with compression
vzdump 200 --storage local --compress zstd

# Backup with retention
vzdump 200 --storage local --prune keep-last=3,keep-daily=7

# Backup specific VMs
vzdump 100 200 300 --storage local
```

### Backup Modes

#### Snapshot Mode (Recommended)
```bash
vzdump <VMID> --storage <STORAGE> --mode snapshot
```
- Uses storage-level snapshots
- Minimal impact on running VM
- Requires storage that supports snapshots

#### Suspend Mode
```bash
vzdump <VMID> --storage <STORAGE> --mode suspend
```
- Pauses VM during backup
- Brief downtime
- Works with any storage

#### Stop Mode
```bash
vzdump <VMID> --storage <STORAGE> --mode stop
```
- Stops VM before backup
- Full downtime
- Works with any storage

### Backup Retention (Pruning)

```bash
# Keep last 3 backups
vzdump <VMID> --prune keep-last=3

# Keep daily backups for 7 days
vzdump <VMID> --prune keep-daily=7

# Combined retention
vzdump <VMID> --prune keep-last=3,keep-daily=7,keep-weekly=4

# Set default retention for storage
pvesm set <STORAGE_ID> --prune-backups keep-last=3
```

### Scheduled Backups

Scheduled via the web interface or CLI:

```bash
# Create backup job
vzdump <VMID> --storage local --schedule "0 2 * * *" --mode snapshot

# Backup all VMs nightly
vzdump --all --storage local --schedule "0 2 * * *" --mode snapshot
```

### Backup Notifications

Configure in `/etc/pve/datacenter.cfg`:

```
email: root@localhost
notification: auto
```

## Restore

### Restore from Backup

**Command**:
```bash
vzdump <VMID> --restore /path/to/backup
```

**Alternative**:
```bash
qmrestore <BACKUP_FILE> <NEW_VMID>
```

**Prerequisites**:
- Backup file exists
- Storage with appropriate content type
- Available VMID

**Risk level**: high

### Restore Examples

```bash
# Restore VM to new ID
qmrestore /mnt/backup/vzdump-qemu-200-*.vma.zst 250

# Restore container
vzdump 300 --restore /mnt/backup/vzdump-lxc-300-*.tar.zst

# Restore to specific storage
qmrestore /mnt/backup/vzdump-qemu-200-*.vma.zst 250 \
  --storage local-lvm
```

### Backup File Formats

| Format | Description |
|--------|-------------|
| `.vma.zst` | VMA with Zstandard compression (recommended) |
| `.vma.gz` | VMA with gzip compression |
| `.vma` | VMA without compression |
| `.tar.zst` | tar with Zstandard (containers) |
| `.tar.gz` | tar with gzip (containers) |

## Storage Replication

Proxmox VE supports asynchronous replication between nodes.

### Configure Replication

```bash
# Add replication job
pvesr add --guest <VMID> --target <TARGET_NODE> --schedule "*/15 * * * *"

# List replication jobs
pvesr list

# Show replication status
pvesr status

# Run replication manually
pvesr run
```

### Replication Schedule

Common schedules:
```bash
# Every 15 minutes
--schedule "*/15 * * * *"

# Every hour
--schedule "0 * * * *"

# Daily at 2 AM
--schedule "0 2 * * *"

# Every Sunday at 3 AM
--schedule "0 3 * * 0"
```

### Replication Options

```bash
# Replicate with specific bandwidth limit
pvesr add --guest <VMID> --target <TARGET_NODE> \
  --schedule "*/15 * * * *" --bandwidth 100

# Replicate only specific items
pvesr add --guest <VMID> --target <TARGET_NODE> \
  --schedule "*/15 * * * *" --remove 1
```

### Replication Pruning

Replicated snapshots are pruned automatically:

```bash
# Set replication retention
pvesr set <JOB_ID> --keep-last 3
pvesr set <JOB_ID> --keep-daily 7
```

## Proxmox Backup Server (PBS) Integration

### Add PBS Storage

```bash
pvesm add pbs <STORAGE_ID> \
  --server <PBS_HOST> \
  --username <USER>@pbs \
  --password <PASSWORD> \
  --datastore <DATASTORE> \
  --fingerprint <FINGERPRINT>
```

### Backup to PBS

```bash
# Backup VM to PBS
vzdump <VMID> --storage <PBS_STORAGE>

# Backup with PBS retention
vzdump <VMID> --storage <PBS_STORAGE> \
  --prune keep-last=3,keep-daily=7
```

### Restore from PBS

```bash
# List PBS snapshots
pvesm list <PBS_STORAGE> --content backup

# Restore from PBS
qmrestore <PBS_STORAGE>:backup/<SNAPSHOT_FILE> <NEW_VMID>
```

## Backup Best Practices

1. **Use snapshot mode** when storage supports it
2. **Enable compression** to save disk space
3. **Set retention policies** to avoid filling storage
4. **Test restores regularly** to verify backup integrity
5. **Use PBS** for enterprise-grade backup
6. **Schedule backups** during low-activity periods
7. **Monitor backup notifications** for failures
8. **Store backups off-site** for disaster recovery

## Troubleshooting

### Check Backup Logs
```bash
# View vzdump logs
journalctl -u vzdump

# View backup task logs
cat /var/log/vzdump.log
```

### Check Backup Storage
```bash
# List backups
pvesm list <STORAGE_ID> --content backup

# Check backup space
pvesm status
```

### Force Kill Stuck Backup
```bash
# Find backup process
ps aux | grep vzdump

# Kill process
kill <PID>
```
