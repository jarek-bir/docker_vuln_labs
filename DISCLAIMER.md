# 🚨 SECURITY DISCLAIMER

**⚠️ FOR EDUCATIONAL USE ONLY ⚠️**

This repository contains a Docker-based laboratory environment designed for learning purposes. **DO NOT USE IN PRODUCTION ENVIRONMENTS.**

## 🔒 Security Warnings

### Critical Security Notice:
- **EDUCATIONAL PURPOSE ONLY** - This lab contains intentionally vulnerable configurations for learning
- **DEFAULT CREDENTIALS** - All services use weak/default passwords for demonstration
- **SELF-SIGNED CERTIFICATES** - SSL certificates are for testing only
- **NO SECURITY HARDENING** - Services are configured for ease of use, not security
- **EXPOSED SERVICES** - Multiple services exposed on localhost for lab access

### � Never Use These Credentials in Production:
```
MySQL root password:     rootpass123
WordPress DB password:   wppass123  
PostgreSQL password:     labpass123
Redis password:          redispass123
MongoDB password:        mongopass123
Grafana admin password:  grafana123
```

### 🎯 Intended Learning Objectives:
- Docker Compose multi-service orchestration
- Nginx reverse proxy and virtual hosts configuration
- SSL/TLS certificate implementation
- Database integration (MySQL, PostgreSQL, MongoDB, Redis)
- WordPress deployment and configuration
- Monitoring stack setup (Prometheus + Grafana)
- Network isolation and container networking

### 📋 Lab Environment:
- **18 Docker containers** in isolated network
- **Complete SSL setup** with self-signed certificates
- **Database backends** for different services
- **Monitoring and metrics** collection
- **WordPress CMS** with database integration

## ⚖️ Legal Disclaimer

**NO WARRANTY** - This software is provided "as is" without warranty of any kind.

**USE AT YOUR OWN RISK** - The authors are not responsible for any damages, security breaches, or misuse of this laboratory environment.

**EDUCATIONAL USE** - This repository is intended solely for educational and research purposes in controlled environments.

## 📜 License

MIT License - See LICENSE file for complete terms
