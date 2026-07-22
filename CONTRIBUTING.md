# Contributing to Proxmox VE AI Skill

Thank you for your interest in contributing! This document provides guidelines and information for contributors.

## How to Contribute

### Reporting Issues

- Use the GitHub issue tracker
- Include the Proxmox VE version (e.g., 9.2.3)
- Describe the problem clearly
- Provide steps to reproduce
- Include any error messages

### Submitting Changes

1. Fork the repository
2. Create a feature branch from `main`
3. Make your changes
4. Add or update tests
5. Run the test suite
6. Commit with a clear message following Conventional Commits
7. Open a Pull Request

### Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add Ceph storage configuration examples
fix: correct LVM thin provisioning command syntax
docs: update cluster formation guide for 3-node setups
test: add validation for storage type configurations
```

### Code Style

- Use Markdown for documentation
- Keep skill modules focused and independent
- Verify all commands against official Proxmox VE documentation
- Include prerequisites, expected output, and failure modes for every command

### What to Contribute

- **Skill modules**: New or improved modules for Proxmox VE subsystems
- **Examples**: Practical, production-ready examples
- **Tests**: Validation tests for skill correctness
- **Documentation**: Improvements to existing documentation
- **Bug fixes**: Corrections to commands, configurations, or explanations

### Quality Standards

Before submitting, ensure:

- [ ] All commands are verified against Proxmox VE 9.x documentation
- [ ] No hallucinated or invented commands/APIs
- [ ] Tests pass
- [ ] Documentation is accurate and clear
- [ ] Changes follow existing code style

## Development Setup

```bash
# Clone the repository
git clone https://github.com/<your-username>/proxmoxve-ai-skill.git
cd proxmoxve-ai-skill

# Run tests
./scripts/validate.sh
```

## Questions?

Open an issue with the label `question` if you need help.
