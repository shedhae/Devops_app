# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Reporting a Vulnerability

If you discover a security vulnerability, please report it by emailing security@example.com

Please include:

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

We will respond within 48 hours and provide a timeline for a fix.

## Security Measures

1. **SAST**: Static analysis with Bandit and Semgrep
2. **DAST**: Dynamic scanning with OWASP ZAP
3. **Dependencies**: Regular updates and vulnerability scanning
4. **Container**: Non-root user, minimal base image
5. **API**: Input validation, rate limiting (planned)
