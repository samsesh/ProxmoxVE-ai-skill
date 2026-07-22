# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability within this project, please send an email to the maintainers. All security vulnerabilities will be promptly addressed.

Please do **not** report security vulnerabilities through public GitHub issues.

## Security Considerations for Proxmox VE

This AI Skill provides guidance for Proxmox VE administration. Users should be aware:

- **Never share API tokens, root passwords, or certificates** in issues, discussions, or any public channel.
- **Always use the principle of least privilege** when configuring API access.
- **Validate all commands** before executing them on production systems.
- **Keep Proxmox VE updated** to the latest stable version for security patches.
- **Use the Proxmox VE firewall** to restrict access to management interfaces.

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 9.x     | :white_check_mark: |
| < 9.0   | :x:                |

## Best Practices

- Use SSH key authentication instead of passwords
- Enable two-factor authentication on the Proxmox VE web interface
- Restrict API access to specific networks
- Regular audit of user permissions and roles
- Monitor system logs for unauthorized access attempts
