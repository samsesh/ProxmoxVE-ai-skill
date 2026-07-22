# Proxmox VE AI Skill

A production-grade AI Skill that makes AI agents genuine Proxmox VE experts.

## Overview

This is an open-source, modular, and reusable AI Skill designed to be consumed by any AI coding agent. It provides deep, accurate knowledge of Proxmox VE architecture, operations, troubleshooting, automation, and extension.

**Current Target Version**: Proxmox VE 9.2.x

## Principles

- **Correctness over speed** — never hallucinate, never invent commands
- **Source of truth** — always reference official Proxmox VE documentation
- **Safety first** — explain risks before destructive operations
- **Ask for missing information** — never assume versions or configurations
- **Document tradeoffs** — explain reasoning and uncertainty explicitly

## Quick Start

```bash
# For AI agents: load the skill
cat skill/SKILL.md

# For humans: read the documentation
cat docs/README.md
```

## Project Structure

```
proxmoxve-ai-skill/
├── skill/                    # Core AI Skill content (loaded by agents)
│   ├── SKILL.md              # Main skill entry point
│   ├── architecture.md       # Proxmox VE architecture
│   ├── cluster.md            # Cluster, Corosync, quorum, pmxcfs
│   ├── storage.md            # Storage backends (LVM, ZFS, Ceph, NFS, etc.)
│   ├── networking.md         # Networking (bridges, OVS, SDN, VLAN, bonds)
│   ├── virtual-machines.md   # QEMU/KVM, LXC, Cloud-init, lifecycle
│   ├── backup-restore.md     # Backup, restore, replication
│   ├── high-availability.md  # HA manager, failover
│   ├── security.md           # Firewall, RBAC, user management
│   ├── api-cli.md            # API, CLI, pvesh
│   ├── performance.md        # CPU, NUMA, hugepages, passthrough
│   └── troubleshooting.md    # Common issues and diagnostics
├── docs/                     # Detailed documentation
├── examples/                 # Practical usage examples
├── tests/                    # Validation tests
├── scripts/                  # Utility and health check scripts
├── assets/                   # Static assets
└── .github/                  # GitHub workflows and templates
```

## Skill Modules

| Module | Description | Status |
|--------|-------------|--------|
| `architecture.md` | System architecture, daemons, pmxcfs | Stable |
| `cluster.md` | Corosync, quorum, cluster formation | Stable |
| `storage.md` | All storage backends and configuration | Stable |
| `networking.md` | Bridges, OVS, SDN, VLAN, bonds | Stable |
| `virtual-machines.md` | QEMU/KVM, LXC, lifecycle management | Stable |
| `backup-restore.md` | vzdump, restore, replication | Stable |
| `high-availability.md` | HA manager, CRM, LRM | Stable |
| `security.md` | Firewall, RBAC, user management | Stable |
| `api-cli.md` | pvesh, API tokens, CLI reference | Stable |
| `performance.md` | Tuning, NUMA, hugepages, passthrough | Stable |
| `troubleshooting.md` | Diagnostics and common issues | Stable |

## Command Standard

Every command in this skill includes:

- **Purpose**: What the command does
- **Prerequisites**: What must be in place before running it
- **Expected output**: What the output looks like
- **Possible failures**: Common error scenarios
- **Rollback procedure**: How to undo the operation
- **Risk level**: low / medium / high / critical

## Verification

This skill is verified against official Proxmox VE documentation:

- [Proxmox VE Administration Guide](https://pve.proxmox.com/pve-docs/pve-admin-guide.html)
- [Proxmox VE API Documentation](https://pve.proxmox.com/pve-docs/api-viewer/)
- [Proxmox VE Manual Pages](https://pve.proxmox.com/pve-docs/)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT — see [LICENSE](LICENSE).

## References

- [Proxmox VE Official Documentation](https://pve.proxmox.com/pve-docs/)
- [Proxmox VE API Viewer](https://pve.proxmox.com/pve-docs/api-viewer/)
- [Proxmox VE Wiki](https://pve.proxmox.com/wiki/)
