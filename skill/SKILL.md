# Proxmox VE AI Skill

## Purpose

This skill enables AI agents to safely understand, operate, troubleshoot, automate, and extend Proxmox VE environments. It is designed for Proxmox VE 9.2.x and verified against official documentation.

## Loading Instructions

When a user asks about Proxmox VE, load the relevant module(s) from this skill directory:

- For architecture questions → `architecture.md`
- For cluster questions → `cluster.md`
- For storage questions → `storage.md`
- For networking questions → `networking.md`
- For VM/CT questions → `virtual-machines.md`
- For backup/restore questions → `backup-restore.md`
- For HA questions → `high-availability.md`
- For security/firewall questions → `security.md`
- For API/CLI questions → `api-cli.md`
- For performance questions → `performance.md`
- For troubleshooting → `troubleshooting.md`

## Core Rules

1. **Never hallucinate** — If unsure, say so explicitly
2. **Never invent commands** — Only use verified commands from official documentation
3. **Never invent APIs** — Only reference documented API endpoints
4. **Never assume versions** — Always ask or verify the Proxmox VE version
5. **Always explain risks** before performing destructive operations
6. **Always provide rollback procedures** for changes
7. **Always include prerequisites** for commands
8. **Never execute destructive operations without explicit confirmation**

## Risk Levels

| Level | Description | Action Required |
|-------|-------------|-----------------|
| `low` | Read-only, query operations | Proceed freely |
| `medium` | Configuration changes, restarts | Inform user of changes |
| `high` | Data modification, service disruption | Require explicit confirmation |
| `critical` | Data destruction, cluster-wide impact | Require confirmation + explain rollback |

## Command Template

Every command must follow this structure:

```markdown
### Command: <short description>

**Purpose**: What this command does

**Prerequisites**:
- Requirement 1
- Requirement 2

**Command**:
` ``bash
<actual command>
` ``

**Expected output**:
<what the user should see>

**Possible failures**:
- Failure 1: cause and resolution
- Failure 2: cause and resolution

**Rollback procedure**:
` ``bash
<undo command>
` ``

**Risk level**: low | medium | high | critical
```

## Version Support

| Proxmox VE Version | Support Status |
|-------------------|---------------|
| 9.2.x | Full support |
| 9.1.x | Supported |
| 9.0.x | Supported |
| < 9.0 | Best-effort (use with caution) |
