# Proxmox VE Storage

## Overview

Proxmox VE provides a flexible storage model supporting multiple backend types. Storage pools are configured in `/etc/pve/storage.cfg` and distributed across all cluster nodes.

**Target Version**: Proxmox VE 9.2.x

## Storage Types Reference

| Type | Plugin | Level | Shared | Snapshots | Notes |
|------|--------|-------|--------|-----------|-------|
| ZFS (local) | `zfspool` | both | no | yes | Recommended for local storage |
| Directory | `dir` | file | no | yes¹ | Most flexible |
| BTRFS | `btrfs` | file | no | yes | Technology preview |
| NFS | `nfs` | file | yes | yes¹ | Network file storage |
| CIFS | `cifs` | file | yes | yes¹ | SMB network storage |
| Proxmox Backup | `pbs` | both | yes | n/a | Integrated backup |
| CephFS | `cephfs` | file | yes | yes | Distributed filesystem |
| LVM | `lvm` | block | no² | yes³ | Logical Volume Manager |
| LVM-thin | `lvmthin` | block | no | yes | Thin-provisioned LVM |
| iSCSI (kernel) | `iscsi` | block | yes² | yes³ | Block storage over network |
| iSCSI (libiscsi) | `iscsidirect` | block | yes² | yes³ | Direct iSCSI |
| Ceph/RBD | `rbd` | block | yes | yes | Distributed block storage |
| ZFS over iSCSI | `zfs` | block | yes | yes | ZFS via iSCSI |

¹ Snapshots use qcow2 internal snapshots on file-based storage
² With iSCSI/FC, LVM splits LUNs into virtual disks
³ Snapshots as volume chain available since Proxmox VE 9

## Content Types

| Type | Description |
|------|-------------|
| `images` | QEMU/KVM VM disk images |
| `rootdir` | Container root directories |
| `vztmpl` | Container templates |
| `backup` | Backup files (vzdump) |
| `iso` | ISO images |
| `snippets` | Snippet files (hook scripts) |
| `import` | OVAs and importable disk images |

## Storage Configuration

### Configuration File
`/etc/pve/storage.cfg` — shared across all cluster nodes.

### Adding Storage

**Command**:
```bash
pvesm add <TYPE> <STORAGE_ID> <OPTIONS>
```

**Risk level**: medium

#### Directory Storage
```bash
pvesm add dir <STORAGE_ID> --path <PATH> --content <CONTENT_TYPES>
```

**Example**:
```bash
pvesm add dir local-storage --path /mnt/data --content images,rootdir,backup
```

#### NFS Storage
```bash
pvesm add nfs <STORAGE_ID> --server <SERVER_IP> --export <EXPORT_PATH> --content <CONTENT_TYPES>
```

**Example**:
```bash
pvesm add nfs nfs-storage --server 10.0.0.10 --export /share/proxmox --content iso,vztmpl,backup
```

#### CIFS Storage
```bash
pvesm add cifs <STORAGE_ID> --server <SERVER_IP> --share <SHARE_PATH> --content <CONTENT_TYPES>
```

#### LVM Storage
```bash
pvesm add lvm <STORAGE_ID> --vgname <VG_NAME> --content <CONTENT_TYPES>
```

#### LVM-thin Storage
```bash
pvesm add lvmthin <STORAGE_ID> --vgname <VG_NAME> --thinpool <THIN_POOL> --content <CONTENT_TYPES>
```

#### ZFS Storage
```bash
pvesm add zfspool <STORAGE_ID> --pool <ZFS_POOL> --content <CONTENT_TYPES>
```

**Example**:
```bash
pvesm add zfspool local-zfs --pool rpool/data --content images,rootdir --sparse
```

#### Ceph/RBD Storage
```bash
pvesm add rbd <STORAGE_ID> --pool <POOL_NAME> --content <CONTENT_TYPES>
```

#### iSCSI Storage
```bash
pvesm add iscsi <STORAGE_ID> --portal <HOST[:PORT]> --target <TARGET_IQN> --content images
```

### Managing Storage

```bash
# List storage status
pvesm status

# List storage contents
pvesm list <STORAGE_ID>
pvesm list <STORAGE_ID> --vmid <VMID>
pvesm list <STORAGE_ID> --content iso

# Disable storage
pvesm set <STORAGE_ID> --disable 1

# Enable storage
pvesm set <STORAGE_ID> --disable 0

# Remove storage (does NOT delete data)
pvesm remove <STORAGE_ID>

# Get volume path
pvesm path <VOLUME_ID>

# Allocate volume
pvesm alloc <STORAGE_ID> <VMID> <name> <size> [--format raw|qcow2]

# Free volume (DESTRUCTIVE)
pvesm free <VOLUME_ID>
```

## Volume Naming

### File-Level Storage
```
vm-<VMID>-<NAME>.<FORMAT>
```
- `<VMID>`: Owner VM ID
- `<NAME>`: Disk name (disk-0, disk-1, etc.)
- `<FORMAT>`: raw, qcow2, or vmdk

### Template Images
```
base-<VMID>-<NAME>.<FORMAT>
```
- Read-only base images for cloning
- Access mode set to 0444 with immutable flag

### Volume IDs (Volid)
```
<STORAGE_ID>:<TYPE>/<VMID>/vm-<VMID>-disk-<N>.<FORMAT>
```
Example: `local-zfs:100/vm-100-disk-0.raw`

## Thin Provisioning

Thin provisioning allocates storage on-demand:
- VM reports full disk size
- Only used blocks consume actual storage
- Risk: over-provisioning can lead to data loss

**Warning**: If a thin-provisioned storage runs full, all guests using that storage may receive IO errors.

## Default Storage Layout

After installation, Proxmox VE creates:

```
# LVM-based installation
dir: local
    path /var/lib/vz
    content iso,vztmpl,backup

lvmthin: local-lvm
    thinpool data
    vgname pve
    content rootdir,images

# ZFS-based installation
dir: local
    path /var/lib/vz
    content iso,vztmpl,backup

zfspool: local-zfs
    pool rpool/data
    sparse
    content images,rootdir
```

## Directory Layout

File-level storage uses this layout:

| Content Type | Subdirectory |
|-------------|-------------|
| VM images | `images/<VMID>/` |
| ISO images | `template/iso/` |
| Container templates | `template/cache/` |
| Backup files | `dump/` |
| Snippets | `snippets/` |
| Import | `import/` |

## Storage Features by Backend

| Backend | Images | rootdir | vztmpl | iso | backup | Snapshots | Clones |
|---------|--------|---------|--------|-----|--------|-----------|--------|
| dir (qcow2) | yes | yes | yes | yes | yes | yes | yes |
| dir (raw) | yes | yes | yes | yes | yes | no | no |
| nfs | yes | yes | yes | yes | yes | qcow2 | qcow2 |
| zfspool | yes | yes | no | no | no | yes | yes |
| lvm | yes | yes | no | no | no | yes³ | no |
| lvmthin | yes | yes | no | no | no | yes | yes |
| rbd | yes | yes | no | no | no | yes | yes |
| cephfs | yes | yes | yes | yes | yes | yes | yes |

## Storage Redundancy

### Replication
Proxmox VE supports storage-level replication between nodes:
```bash
# See backup-restore.md for replication details
```

### Snapshots
Create point-in-time snapshots of VM disks:
```bash
# File-level (qcow2 internal)
qm snapshot <VMID> <SNAPNAME>

# ZFS/ZFS-thin
qm snapshot <VMID> <SNAPNAME>

# LVM-thin
qm snapshot <VMID> <SNAPNAME>
```

## Common Operations

### Create and Attach Disk
```bash
# Allocate and attach to VM
qm set <VMID> --scsi0 <STORAGE_ID>:10,format=qcow2
qm set <VMID> --virtio0 <STORAGE_ID>:20
qm set <VMID> --ide0 <STORAGE_ID>:8,media=cdrom,iso=<ISO_FILE>
```

### Move Disk
```bash
qm disk move <VMID> <DISK> <TARGET_STORAGE>
```

### Resize Disk
```bash
qm resize <VMID> <DISK> +10G
```

### Import OVA
```bash
qm importovf <VMID> <FILE.ova> <STORAGE_ID>
```
