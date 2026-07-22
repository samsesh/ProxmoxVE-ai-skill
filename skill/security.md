# Proxmox VE Security

## Overview

Proxmox VE provides comprehensive security features including firewall, user management, RBAC, and authentication.

**Target Version**: Proxmox VE 9.2.x

## Firewall

### Host-Based Firewall

Proxmox VE includes a host-based firewall for nodes, VMs, and clusters.

**Firewall Daemon**: `pve-firewall`

### Enable Firewall

```bash
# Enable on node
pve-firewall enable

# Check status
pve-firewall status
```

### Firewall Configuration Files

| File | Scope |
|------|-------|
| `/etc/pve/firewall/cluster.fw` | Cluster-wide rules |
| `/etc/pve/firewall/<node>.fw` | Node-specific rules |
| `/etc/pve/firewall/<VMID>.fw` | VM/CT-specific rules |
| `/etc/pve/firewall/group.fw` | Shared rule groups |

### Cluster Firewall

```bash
# Edit cluster firewall
nano /etc/pve/firewall/cluster.fck
```

**Example** (`cluster.fw`):
```
[OPTIONS]
enable: 1
log_rate_limit: 5/1

[RULES]

# Allow SSH from management network
IN ACCEPT -p tcp -dport 22 -s 192.168.1.0/24

# Allow Proxmox web interface
IN ACCEPT -p tcp -dport 8006 -s 192.168.1.0/24

# Allow Corosync
IN ACCEPT -p udp -dport 5405:5412

# Allow ICMP
IN ACCEPT -p icmp

# Drop everything else
IN DROP
```

### Node Firewall

```bash
# Edit node firewall
nano /etc/pve/firewall/<node>.fw
```

### VM/CT Firewall

```bash
# Edit VM firewall
nano /etc/pve/firewall/<VMID>.fw
```

### Firewall Groups

Share rules across multiple VMs:

```bash
# Create firewall group
nano /etc/pve/firewall/group.fw

# Apply to VM
qm set <VMID> --firewall 1
```

**Example** (`group.fw`):
```
[RULES]

# Web server group
IN ACCEPT -p tcp -dport 80
IN ACCEPT -p tcp -dport 443
IN ACCEPT -p tcp -dport 22 -s 192.168.1.0/24
```

### Firewall CLI

```bash
# List firewall rules
pve-firewall list

# Reload firewall
pve-firewall reload

# Check firewall status
pve-firewall status
```

### IPSet

Group IP addresses for rules:

```bash
# Create IPSet
pve-fw add-ipset <IPSET_NAME> --cidr 192.168.1.0/24
pve-fw add-ipset <IPSET_NAME> --cidr 10.0.0.0/8

# Use in rules
# IN ACCEPT -p tcp -dport 22 -ipset <IPSET_NAME>
```

## User Management

### Built-In Users

| User | Description |
|------|-------------|
| `root@pam` | System root user |
| `root@pam` | System administrator |

### Authentication Realms

| Realm | Description |
|-------|-------------|
| `pam` | Linux PAM (system users) |
| `pve` | Proxmox VE (internal users) |
| `ldap` | LDAP authentication |
| `ad` | Active Directory |

### Add User

```bash
# Add Proxmox VE user
pveum user add <USER>@<REALM>

# Add user with comment
pveum user add admin@pve --comment "Admin User"
```

### Manage Users

```bash
# List users
pveum user list

# Show user
pveum user get admin@pve

# Delete user
pveum user delete admin@pve

# Set password
pveum user passwd admin@pve
```

### User Groups

```bash
# Create group
pveum group add <GROUP_NAME>

# Add user to group
pveum user modify admin@pve --groups <GROUP_NAME>

# List groups
pveum group list

# Delete group
pveum group delete <GROUP_NAME>
```

## Role-Based Access Control (RBAC)

### Roles

| Role | Description |
|------|-------------|
| `Administrator` | Full access |
| `PVEAuditor` | Read-only access |
| `PVEVMAdmin` | VM management |
| `PVEVMUser` | VM user (limited) |
| `PVEStorageAdmin` | Storage management |
| `PVENetworkAdmin` | Network management |
| `PVEPoolAdmin` | Pool management |
| `PVEPoolUser` | Pool user (limited) |
| `PVEDatastoreAdmin` | Datastore management |
| `PVEDatastoreUser` | Datastore user (limited) |

### Add Role

```bash
pveum role add <ROLE_NAME> --privs "VM.Allocate,VM.Config"
```

### Manage Roles

```bash
# List roles
pveum role list

# Show role
pveum role get <ROLE_NAME>

# Modify role
pveum role modify <ROLE_NAME> --privs "VM.Allocate,VM.Config,VM.Migrate"

# Delete role
pveum role delete <ROLE_NAME>
```

### Permissions

```bash
# Add permission
pveum acl add / --path / --realm <REALM> --type user --userid <USER>@<REALM> --roleid <ROLE>

# Add permission for group
pveum acl add / --path / --realm <REALM> --type group --groupid <GROUP> --roleid <ROLE>

# List permissions
pveum acl list

# Remove permission
pveum acl remove --path / --realm <REALM> --type user --userid <USER>@<REALM> --roleid <ROLE>
```

### Permission Scopes

| Path | Description |
|------|-------------|
| `/` | Entire datacenter |
| `/nodes/<NODE>` | Specific node |
| `/storage/<STORAGE>` | Specific storage |
| `/qemu/<VMID>` | Specific VM |
| `/lxc/<VMID>` | Specific container |
| `/pool/<POOL>` | Specific pool |

## API Tokens

### Create API Token

```bash
# Generate token for user
pveum user token add <USER>@<REALM> <TOKEN_NAME>

# List tokens
pveum user token list <USER>@<REALM>

# Delete token
pveum user token delete <USER>@<REALM> <TOKEN_NAME>
```

### Token Permissions

```bash
# Set token privileges
pveum acl add / --path / --realm <REALM> --type apitoken --tokenid <TOKEN> --roleid <ROLE>
```

## Two-Factor Authentication (2FA)

### Enable 2FA

```bash
# Create TOTP entry
pveum totp add <USER>@<REALM> --key <SECRET>

# List TOTP entries
pveum totp list <USER>@<REALM>

# Delete TOTP
pveum totp delete <USER>@<REALM> <TOTP_ID>
```

## SSL/TLS Certificates

### Node Certificates

```bash
# View certificate
pvenode cert info

# Update certificate
pvenode cert set --cert /path/to/cert.pem --key /path/to/key.pem

# Get certificate fingerprint
pvenode cert fingerprint
```

### Cluster CA

Proxmox VE uses a cluster CA for certificate management:

```bash
# View cluster CA
cat /etc/pve/pve-root-ca.pem

# Regenerate cluster CA (WARNING: breaks all certificates)
pvecm updatecerts --force
```

## Security Best Practices

1. **Use SSH key authentication** instead of passwords
2. **Enable 2FA** for all administrative users
3. **Restrict firewall rules** to management networks
4. **Use API tokens** instead of passwords for automation
5. **Apply least privilege** — use minimum required roles
6. **Regularly audit** user permissions
7. **Monitor logs** for unauthorized access attempts
8. **Keep Proxmox VE updated** for security patches
9. **Use VPN** for remote access
10. **Disable root login** via SSH (use sudo instead)

## Troubleshooting

### Check Firewall Status
```bash
pve-firewall status
iptables -L -n -v
```

### Check User Permissions
```bash
pveum acl list
pveum user list
```

### Check Authentication Logs
```bash
journalctl -u pvedaemon
journalctl -u pveproxy
```

### Test Firewall Rules
```bash
# Test from another host
nmap -p 22,8006 <NODE_IP>
```
