# Proxmox VE AI Skill Documentation

## Overview

This documentation provides detailed guidance for using the Proxmox VE AI Skill.

## For AI Agents

### Loading the Skill

When a user asks about Proxmox VE, load the relevant module:

```bash
# Read the skill entry point
cat skill/SKILL.md

# Then load the relevant module based on the question
cat skill/architecture.md    # For architecture questions
cat skill/cluster.md         # For cluster questions
cat skill/storage.md         # For storage questions
cat skill/networking.md      # For networking questions
cat skill/virtual-machines.md # For VM/CT questions
cat skill/backup-restore.md  # For backup questions
cat skill/high-availability.md # For HA questions
cat skill/security.md        # For security questions
cat skill/api-cli.md         # For API/CLI questions
cat skill/performance.md     # For performance questions
cat skill/troubleshooting.md # For troubleshooting questions
```

### Command Generation

Every command must follow the template in `skill/SKILL.md`:

1. **Purpose**: What the command does
2. **Prerequisites**: What must be in place
3. **Expected output**: What the user should see
4. **Possible failures**: Common errors
5. **Rollback procedure**: How to undo
6. **Risk level**: low/medium/high/critical

### Safety Rules

1. **Never hallucinate** — say "I'm not sure" if uncertain
2. **Never invent commands** — only use verified commands
3. **Never assume versions** — ask or verify
4. **Always explain risks** before destructive operations
5. **Always provide rollback** procedures

## For Contributors

### Module Structure

Each skill module should include:

1. **Overview** — What the module covers
2. **Components** — Detailed explanation of each component
3. **Commands** — With full template (purpose, prereqs, output, failures, rollback, risk)
4. **Examples** — Practical usage examples
5. **Troubleshooting** — Common issues and solutions

### Adding a New Module

1. Create `skill/<module-name>.md`
2. Follow the module structure above
3. Verify all commands against Proxmox VE documentation
4. Add tests in `tests/`
5. Update `skill/SKILL.md` with new module
6. Update `README.md` with module description

### Verification

Before submitting, verify:

- [ ] All commands work on Proxmox VE 9.2.x
- [ ] No hallucinated commands or APIs
- [ ] Risk levels are appropriate
- [ ] Rollback procedures are correct
- [ ] Documentation is clear and accurate

## Reference Architecture

### Small Lab (3 Nodes)

```
Node 1: pve1 (192.168.1.10)
Node 2: pve2 (192.168.1.11)
Node 3: pve3 (192.168.1.12)
Storage: ZFS on each node
Network: vmbr0 for management, vmbr1 for VMs
```

### Production Cluster (3+ Nodes)

```
Nodes: 3-8 nodes
Storage: Ceph or ZFS with replication
Network: Dedicated cluster network
HA: Enabled for critical VMs
Backup: PBS for enterprise backup
```

### Multi-Site

```
Site A: 3-node cluster
Site B: 3-node cluster
Storage: Replication between sites
Network: VPN for cluster communication
```

## Version Support Matrix

| Feature | 9.0 | 9.1 | 9.2 |
|---------|-----|-----|-----|
| Core | Yes | Yes | Yes |
| Cluster | Yes | Yes | Yes |
| Storage | Yes | Yes | Yes |
| SDN | Yes | Yes | Yes |
| HA | Yes | Yes | Yes |
| PBS | Yes | Yes | Yes |
| Ceph | Yes | Yes | Yes |

## Additional Resources

- [Proxmox VE Documentation](https://pve.proxmox.com/pve-docs/)
- [Proxmox VE Wiki](https://pve.proxmox.com/wiki/)
- [Proxmox VE API](https://pve.proxmox.com/pve-docs/api-viewer/)
- [Proxmox VE Forum](https://forum.proxmox.com/)
- [Proxmox VE Bug Tracker](https://bugzilla.proxmox.com/)
