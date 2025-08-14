# 🌐 Enterprise Virtual Hosts Lab with Security Tools

A complete, enterprise-grade laboratory environment for learning and testing virtual hosts, reverse proxy, SSL/TLS, databases, monitoring, WordPress CMS, and **cybersecurity tools**. This lab simulates a real production environment with multiple applications, services, and intentional vulnerabilities for security testing and learning.

## 🚨 SECURITY NOTICE

**⚠️ FOR EDUCATIONAL USE ONLY ⚠️**

This repository contains intentionally vulnerable applications and weak security configurations designed for learning cybersecurity concepts. **DO NOT USE IN PRODUCTION ENVIRONMENTS.**

### Critical Security Warnings:
- **EDUCATIONAL PURPOSE ONLY** - Contains intentional vulnerabilities for learning
- **DEFAULT CREDENTIALS** - All services use weak/default passwords for demonstration
- **SELF-SIGNED CERTIFICATES** - SSL certificates are for testing only
- **NO SECURITY HARDENING** - Services configured for ease of use, not security
- **EXPOSED SERVICES** - Multiple services exposed for lab access

## 📋 Table of Contents

- [🚀 Quick Start](#-quick-start)
- [📁 Project Structure](#-project-structure)
- [🏗️ Architecture](#️-architecture)
- [🌐 Virtual Hosts](#-virtual-hosts)
- [🔐 SSL/HTTPS](#-sslhttps)
- [🗄️ Databases](#️-databases)
- [📊 Monitoring](#-monitoring)
- [🎯 WordPress Setup](#-wordpress-setup)
- [🛡️ Security Labs](#️-security-labs)
- [🔧 Security Tools](#-security-tools)
- [🧪 Testing & Reconnaissance](#-testing--reconnaissance)
- [🔧 Management](#-management)
- [🛠️ Configuration](#️-configuration)
- [📚 Technical Documentation](#-technical-documentation)
- [🔍 Troubleshooting](#-troubleshooting)
- [📝 Changelog](#-changelog)

## 🚀 Quick Start

### Requirements

- Docker Engine 20.10+
- Docker Compose 2.0+
- Minimum 4GB RAM
- Minimum 20GB free disk space

### Installation and Setup

```bash
# Clone the repository
git clone https://github.com/jarek-bir/docker_vuln_labs.git
cd docker_vuln_labs

# Start the entire lab
docker-compose up -d

# Or use the helper script
./scripts/start-lab.sh

# Test all services
./scripts/test-enterprise-lab.sh

# Security reconnaissance
./scripts/scan-network.sh
```

### First Steps

1. **Main page:** http://172.25.0.10 (redirects to HTTPS)
2. **Grafana dashboard:** http://172.25.0.31:3000 (admin/grafana123)
3. **Prometheus metrics:** http://172.25.0.30:9090
4. **WordPress setup:** https://wp.lab.local (setup wizard)
5. **DVWA (Vulnerable App):** https://dvwa.lab.local (admin/password)

### DNS Configuration

Add to `/etc/hosts` for browser access:

```bash
# Core services
172.25.0.10 lab.local www.lab.local
172.25.0.10 site1.lab.local jenkins.lab.local ci.lab.local
172.25.0.10 site2.lab.local api.lab.local gateway.lab.local
172.25.0.10 site3.lab.local admin.lab.local panel.lab.local
172.25.0.10 blog.lab.local
172.25.0.10 shop.lab.local store.lab.local ecommerce.lab.local
172.25.0.10 monitor.lab.local metrics.lab.local
172.25.0.10 wp.lab.local wordpress.lab.local cms.lab.local

# Security labs
172.25.0.10 dvwa.lab.local vulnapp.lab.local hacklab.lab.local
```

## 📁 Project Structure

```
docker_vuln_labs/
├── README.md              # Main documentation
├── DISCLAIMER.md          # Security warnings and legal info
├── LICENSE               # MIT License
├── docker-compose.yml    # Main orchestration file
│
├── scripts/             # Lab management and security scripts
│   ├── start-lab.sh            # Start all services
│   ├── test-enterprise-lab.sh  # Full lab testing
│   ├── test-vhosts.sh          # Virtual hosts testing
│   ├── scan-network.sh         # Network reconnaissance
│   ├── security-scan.sh        # Security assessment
│   └── kali-shell.sh           # Interactive security tools
│
├── docs/                # Additional documentation
│   ├── README-backup.md        # Backup documentation
│   ├── README-ENTERPRISE.md    # Enterprise features
│   ├── README-old.md           # Legacy documentation
│   └── VHOSTS-README.md        # Virtual hosts guide
│
├── database/            # Database initialization
│   ├── init-mysql.sql          # MySQL schema and data
│   ├── init-postgres.sql       # PostgreSQL schema
│   └── init-mongo.js           # MongoDB initialization
│
├── nginx/               # Reverse proxy configuration
│   ├── reverse-proxy.conf      # Main proxy config
│   ├── *.conf                  # Individual vhost configs
│   ├── dvwa.conf               # DVWA virtual host
│   ├── html/                   # Static web content
│   └── ssl/                    # SSL certificates
│
├── dns/                 # DNS configuration
│   ├── named.conf              # BIND configuration
│   └── db.lab.local            # DNS zone file
│
├── monitoring/          # Monitoring stack
│   ├── prometheus.yml          # Prometheus config
│   └── grafana/                # Grafana configuration
│
├── wordpress/           # WordPress configuration
│   └── uploads.ini             # PHP upload settings
│
└── whois/               # Custom whois service
    ├── Dockerfile              # Whois container
    └── whois-server.py         # Python whois server
```

## 🏗️ Architecture

### Network Topology

```text
┌─────────────────────────────────────────────────────────────────┐
│                     Docker Network: 172.25.0.0/24             │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────┐   ┌─────────────┐   ┌─────────────┐           │
│  │    DNS      │   │    WHOIS    │   │ NGINX Proxy │           │
│  │ (.2)        │   │ (.3)        │   │ (.10) :80   │           │
│  │ :53         │   │ :43         │   │       :443  │           │
│  └─────────────┘   └─────────────┘   └─────┬───────┘           │
│                                            │                   │
│  ┌─────────────────────────────────────────┼─────────────────┐ │
│  │              Virtual Hosts               │                 │ │
│  │  ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐ │ │
│  │  │Site1│ │Site2│ │Site3│ │Blog │ │Shop │ │Mon. │ │ WP  │ │ │
│  │  │(.4) │ │(.5) │ │(.6) │ │(.7) │ │(.8) │ │(.9) │ │(.11)│ │ │
│  │  └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ └─────┘ │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                 Security Labs                              │ │
│  │  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐          │ │
│  │  │  DVWA   │ │ Alpine  │ │ Ubuntu  │ │  Curl   │          │ │
│  │  │ (.40)   │ │ Tools   │ │ Tools   │ │Scanner  │          │ │
│  │  │  :80    │ │ (.50)   │ │ (.52)   │ │ (.53)   │          │ │
│  │  └─────────┘ └─────────┘ └─────────┘ └─────────┘          │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                   Database Layer                           │ │
│  │  ┌───────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐        │ │
│  │  │PostgreSQL │ │  MySQL  │ │ MongoDB │ │  Redis  │        │ │
│  │  │   (.20)   │ │  (.22)  │ │  (.23)  │ │  (.21)  │        │ │
│  │  │   :5432   │ │  :3306  │ │ :27017  │ │  :6379  │        │ │
│  │  └───────────┘ └─────────┘ └─────────┘ └─────────┘        │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                 Monitoring Stack                           │ │
│  │  ┌─────────┐ ┌─────────┐ ┌──────────┐ ┌──────────┐        │ │
│  │  │Promethe-│ │ Grafana │ │   Node   │ │ cAdvisor │        │ │
│  │  │   us    │ │  (.31)  │ │ Exporter │ │  (.33)   │        │ │
│  │  │  (.30)  │ │  :3000  │ │  (.32)   │ │  :8080   │        │ │
│  │  │  :9090  │ │         │ │  :9100   │ │          │        │ │
│  │  └─────────┘ └─────────┘ └──────────┘ └──────────┘        │ │
│  └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

### Complete Service Overview

| Service | Container | IP | Port | Description |
|---------|-----------|----|----- |-------------|
| **INFRASTRUCTURE** | | | | |
| DNS | lab-dns | 172.25.0.2 | 53/udp | BIND9 DNS Server |
| WHOIS | lab-whois | 172.25.0.3 | 43 | Custom WHOIS Server |
| Reverse Proxy | lab-reverse-proxy | 172.25.0.10 | 80,443 | SSL Termination |
| **VIRTUAL HOSTS** | | | | |
| Virtual Host 1 | lab-site1 | 172.25.0.4 | 80 | CI/CD Platform |
| Virtual Host 2 | lab-site2 | 172.25.0.5 | 80 | API Gateway |
| Virtual Host 3 | lab-site3 | 172.25.0.6 | 80 | Admin Portal |
| Blog | lab-blog | 172.25.0.7 | 80 | Blog Platform |
| Shop | lab-shop | 172.25.0.8 | 80 | E-commerce Store |
| Monitor | lab-monitor | 172.25.0.9 | 80 | Monitoring Dashboard |
| WordPress | lab-wordpress | 172.25.0.11 | 80 | WordPress CMS |
| **SECURITY LABS** | | | | |
| DVWA | lab-dvwa | 172.25.0.40 | 80 | Damn Vulnerable Web App |
| **SECURITY TOOLS** | | | | |
| Alpine Tools | lab-alpine-tools | 172.25.0.50 | - | Nmap, Curl, Wget |
| Ubuntu Tools | lab-ubuntu-tools | 172.25.0.52 | - | Full Security Toolkit |
| Curl Scanner | lab-curl-scanner | 172.25.0.53 | - | HTTP Testing |
| **DATABASES** | | | | |
| PostgreSQL | lab-postgres | 172.25.0.20 | 5432 | Admin Database |
| Redis | lab-redis | 172.25.0.21 | 6379 | Cache Store |
| MySQL | lab-mysql | 172.25.0.22 | 3306 | E-commerce + WordPress + DVWA |
| MongoDB | lab-mongodb | 172.25.0.23 | 27017 | Blog Database |
| **MONITORING** | | | | |
| Prometheus | lab-prometheus | 172.25.0.30 | 9090 | Metrics Collection |
| Grafana | lab-grafana | 172.25.0.31 | 3000 | Monitoring Dashboard |
| Node Exporter | lab-node-exporter | 172.25.0.32 | 9100 | System Metrics |
| cAdvisor | lab-cadvisor | 172.25.0.33 | 8080 | Container Metrics |

## 🌐 Virtual Hosts

### Available Virtual Hosts

| Virtual Host | URL | Purpose | Backend | Security Level |
|-------------|-----|---------|---------|----------------|
| Main Site | https://lab.local | Laboratory homepage | Static HTML | Medium |
| CI/CD Platform | https://jenkins.lab.local | Continuous Integration | Nginx | Medium |
| API Gateway | https://api.lab.local | API Management | Nginx | Medium |
| Admin Portal | https://admin.lab.local | Administration | Nginx | Medium |
| Blog Platform | https://blog.lab.local | Content Management | Nginx | Medium |
| E-commerce | https://shop.lab.local | Online Store | Nginx | Medium |
| Monitoring | https://monitor.lab.local | Metrics Dashboard | Nginx | Medium |
| WordPress CMS | https://wp.lab.local | WordPress Site | Apache + PHP | Low |
| **DVWA** | **https://dvwa.lab.local** | **Vulnerable Web App** | **Apache + PHP** | **VERY LOW** |

### Domain Aliases

Each virtual host supports multiple domain aliases for testing different scenarios:

- **Jenkins/CI/CD**: `jenkins.lab.local`, `ci.lab.local`
- **API Gateway**: `api.lab.local`, `gateway.lab.local`
- **Admin Portal**: `admin.lab.local`, `panel.lab.local`
- **E-commerce**: `shop.lab.local`, `store.lab.local`, `ecommerce.lab.local`
- **Monitoring**: `monitor.lab.local`, `grafana.lab.local`, `metrics.lab.local`
- **WordPress**: `wp.lab.local`, `wordpress.lab.local`, `cms.lab.local`
- **DVWA**: `dvwa.lab.local`, `vulnapp.lab.local`, `hacklab.lab.local`

## 🔐 SSL/HTTPS

### SSL Configuration

All virtual hosts are configured with SSL/TLS encryption using self-signed certificates:

- **Certificate**: Wildcard certificate for `*.lab.local`
- **Protocols**: TLS 1.2, TLS 1.3
- **Cipher Suites**: High-security ciphers only
- **Redirect**: Automatic HTTP to HTTPS redirection

### Certificate Details

```bash
# View certificate information
openssl x509 -in nginx/ssl/lab.crt -text -noout

# Certificate covers these domains:
# - *.lab.local
# - lab.local
```

## 🗄️ Databases

### Database Services

#### MySQL (Multi-purpose Database)

- **Container**: lab-mysql
- **Port**: 3306
- **Databases**: 
  - `ecommerce` (shopuser/shoppass123)
  - `wordpress` (wpuser/wppass123)
  - `dvwa` (dvwauser/dvwapass123)
- **Root Password**: rootpass123
- **Purpose**: E-commerce, WordPress, DVWA

#### PostgreSQL (Admin Database)

- **Container**: lab-postgres
- **Port**: 5432
- **Database**: labdb
- **User**: labuser
- **Password**: labpass123
- **Purpose**: User management, admin data

#### MongoDB (Blog Database)

- **Container**: lab-mongodb
- **Port**: 27017
- **Database**: blog
- **User**: mongoadmin
- **Password**: mongopass123
- **Purpose**: Blog posts, comments, media

#### Redis (Cache)

- **Container**: lab-redis
- **Port**: 6379
- **Password**: redispass123
- **Purpose**: Session storage, caching

### Database Schemas

#### E-commerce Schema (MySQL)
```sql
-- Products, customers, orders, order_items tables
-- Sample data included for testing
```

#### WordPress Schema (MySQL)
```sql
-- Standard WordPress tables created automatically
-- Database: wordpress
-- User: wpuser
```

#### DVWA Schema (MySQL)
```sql
-- DVWA tables created automatically
-- Database: dvwa
-- User: dvwauser
-- Intentionally vulnerable configurations
```

## 📊 Monitoring

### Monitoring Stack

#### Prometheus (Metrics Collection)
- **URL**: http://172.25.0.30:9090
- **Purpose**: Time-series metrics collection
- **Targets**: All containers, system metrics
- **Retention**: 200 hours

#### Grafana (Dashboard)
- **URL**: http://172.25.0.31:3000
- **Credentials**: admin/grafana123
- **Dashboards**: Pre-configured monitoring dashboards
- **Data Source**: Prometheus

#### Node Exporter (System Metrics)
- **URL**: http://172.25.0.32:9100
- **Purpose**: Host system metrics
- **Metrics**: CPU, memory, disk, network

#### cAdvisor (Container Metrics)
- **URL**: http://172.25.0.33:8080
- **Purpose**: Container resource usage
- **Metrics**: Container CPU, memory, network, disk

## 🎯 WordPress Setup

### WordPress Installation

1. **Access WordPress**: https://wp.lab.local
2. **Database Configuration**:
   - Database Name: `wordpress`
   - Username: `wpuser`
   - Password: `wppass123`
   - Database Host: `lab-mysql`
   - Table Prefix: `wp_`

3. **Site Configuration**:
   - Site Title: Your choice
   - Username: Your admin username
   - Password: Strong password
   - Email: Your email address

### WordPress Features

- **Full WordPress 6.4** with PHP 8.2
- **MySQL Backend** with dedicated database
- **SSL/HTTPS** enabled
- **File Upload** limit: 100MB
- **Memory Limit**: 256MB
- **Execution Time**: 300 seconds

## 🛡️ Security Labs

### DVWA (Damn Vulnerable Web Application)

**DVWA** is an intentionally vulnerable web application designed for learning web security concepts.

#### Access Information
- **URL**: https://dvwa.lab.local
- **Default Credentials**: admin/password
- **Database**: Dedicated MySQL database
- **Purpose**: Learn web vulnerabilities safely

#### Available Vulnerabilities

| Vulnerability Type | Description | Learning Objective |
|-------------------|-------------|-------------------|
| **SQL Injection** | Database query manipulation | Learn about parameterized queries |
| **XSS (Cross-Site Scripting)** | Client-side code injection | Input validation and output encoding |
| **CSRF (Cross-Site Request Forgery)** | Unauthorized action execution | CSRF tokens and referrer validation |
| **File Inclusion** | Local/Remote file inclusion | Input validation and file access controls |
| **File Upload** | Malicious file upload | File type validation and sandboxing |
| **Command Injection** | OS command execution | Input sanitization |
| **Weak Session IDs** | Predictable session tokens | Secure session management |
| **Insecure CAPTCHA** | Bypassable CAPTCHA implementation | CAPTCHA best practices |

#### Security Levels

DVWA offers different security levels:
- **Low**: No security measures (beginner-friendly)
- **Medium**: Basic security measures with flaws
- **High**: Better security with subtle vulnerabilities
- **Impossible**: Properly secured (shows correct implementation)

#### Setup Instructions

1. Access https://dvwa.lab.local
2. Click "Create / Reset Database"
3. Login with admin/password
4. Navigate through different vulnerability modules
5. Start with "Low" security level

#### Learning Resources

- **DVWA Instructions**: Each module includes instructions
- **Source Code**: View source to understand vulnerabilities
- **Help**: Built-in help explains each vulnerability
- **Security Levels**: Switch between levels to see differences

## 🔧 Security Tools

### Available Security Tools

| Tool | Container | Purpose | Example Usage |
|------|-----------|---------|---------------|
| **Nmap** | lab-alpine-tools | Network/Port Scanner | `docker exec lab-alpine-tools nmap -sS 172.25.0.0/24` |
| **Curl** | lab-alpine-tools | HTTP Testing | `docker exec lab-alpine-tools curl -I https://dvwa.lab.local` |
| **Wget** | lab-alpine-tools | File Download/Testing | `docker exec lab-alpine-tools wget --spider https://wp.lab.local` |
| **Netcat** | lab-ubuntu-tools | Network Testing | `docker exec lab-ubuntu-tools nc -zv 172.25.0.40 80` |
| **Security Suite** | lab-ubuntu-tools | Full Toolkit | `docker exec -it lab-ubuntu-tools bash` |

### Tool Descriptions

#### Alpine Tools Container
- **Lightweight** security tools container
- **Pre-installed**: nmap, curl, wget
- **Quick scans** and basic reconnaissance
- **Low resource usage**

#### Ubuntu Tools Container
- **Comprehensive** security toolkit
- **Pre-installed**: nmap, curl, wget, netcat, and more
- **Interactive shell** for complex operations
- **Full Linux environment**

#### Curl Scanner Container
- **Specialized** for HTTP/HTTPS testing
- **Latest curl** with all features
- **SSL/TLS testing** capabilities
- **Header analysis**

### Interactive Security Shell

```bash
# Access full security toolkit
./scripts/kali-shell.sh

# Or directly access containers
docker exec -it lab-alpine-tools sh
docker exec -it lab-ubuntu-tools bash
```

## 🧪 Testing & Reconnaissance

### Automated Security Scripts

#### Network Reconnaissance
```bash
# Comprehensive network scan
./scripts/scan-network.sh

# What it does:
# - Network discovery (ping sweep)
# - Port scanning of key targets
# - Service version detection
# - Basic vulnerability assessment
```

#### Security Assessment
```bash
# Target-specific security scan
./scripts/security-scan.sh dvwa.lab.local

# What it does:
# - Detailed port scan
# - Web application scanning
# - SSL/TLS analysis
# - HTTP header analysis
```

#### Interactive Security Environment
```bash
# Access security tools interactively
./scripts/kali-shell.sh

# Available tools in shell:
# - nmap (network scanning)
# - curl (web testing)
# - wget (file operations)
# - netcat (network utilities)
# - And more security tools
```

### Manual Testing Examples

#### Network Scanning
```bash
# Discover active hosts
docker exec lab-alpine-tools nmap -sn 172.25.0.0/24

# Scan specific target
docker exec lab-alpine-tools nmap -sS -sV 172.25.0.40

# Scan all open ports
docker exec lab-alpine-tools nmap -p- 172.25.0.10
```

#### Web Application Testing
```bash
# Test web application headers
docker exec lab-alpine-tools curl -I https://dvwa.lab.local

# Test for common vulnerabilities
docker exec lab-alpine-tools curl -X POST https://dvwa.lab.local/login.php

# Check SSL configuration
docker exec lab-alpine-tools curl -vI https://wp.lab.local
```

#### Database Testing
```bash
# Test database connectivity
docker exec lab-ubuntu-tools nc -zv 172.25.0.22 3306

# Check for default credentials (educational purpose)
docker exec lab-ubuntu-tools curl -d "username=admin&password=password" https://dvwa.lab.local/login.php
```

### Security Testing Targets

| Target | URL | Purpose | Difficulty | Default Credentials |
|--------|-----|---------|------------|-------------------|
| **DVWA** | https://dvwa.lab.local | Web vulnerabilities | Beginner | admin/password |
| **WordPress** | https://wp.lab.local | CMS security | Intermediate | Setup required |
| **MySQL** | 172.25.0.22:3306 | Database security | Intermediate | root/rootpass123 |
| **Redis** | 172.25.0.21:6379 | NoSQL security | Beginner | redispass123 |
| **Weak Services** | Various | Misconfiguration | Beginner | See docker-compose.yml |

### Learning Objectives

#### Beginner Level
1. **Network Discovery**: Learn to identify active hosts
2. **Port Scanning**: Understand service enumeration
3. **Basic Web Testing**: HTTP methods and responses
4. **Default Credentials**: Recognize common weak passwords

#### Intermediate Level
1. **Vulnerability Assessment**: Systematic security testing
2. **Web Application Security**: OWASP Top 10 vulnerabilities
3. **Database Security**: SQL injection and privilege escalation
4. **SSL/TLS Analysis**: Certificate and cipher analysis

#### Advanced Level
1. **Comprehensive Reconnaissance**: Multi-stage information gathering
2. **Exploit Chaining**: Combining multiple vulnerabilities
3. **Post-Exploitation**: Lateral movement and persistence
4. **Defense Evasion**: Understanding detection and prevention

## 🔧 Management

### Service Management

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Restart specific service
docker-compose restart dvwa

# View logs
docker-compose logs -f dvwa

# Check service status
docker-compose ps
```

### Security Lab Management

```bash
# Reset DVWA database
docker exec lab-dvwa /bin/bash -c "cd /var/www/html && php setup.php"

# Access DVWA container
docker exec -it lab-dvwa bash

# Reset WordPress
docker-compose down
docker volume rm docker_vuln_labs_wordpress_data
docker-compose up -d wordpress
```

### Data Management

```bash
# Backup security lab data
docker run --rm -v docker_vuln_labs_mysql_data:/data -v $(pwd):/backup ubuntu tar czf /backup/security-lab-backup.tar.gz /data

# View volume usage
docker volume ls
docker system df

# Clean up old containers
docker system prune -a
```

## 🛠️ Configuration

### Environment Variables

Key environment variables for security services:

```yaml
# DVWA Configuration
MYSQL_HOSTNAME: lab-mysql
MYSQL_DATABASE: dvwa
MYSQL_USERNAME: dvwauser
MYSQL_PASSWORD: dvwapass123

# WordPress Configuration
WORDPRESS_DB_HOST: lab-mysql:3306
WORDPRESS_DB_USER: wpuser
WORDPRESS_DB_PASSWORD: wppass123
WORDPRESS_DB_NAME: wordpress
```

### Security Configuration

#### Intentionally Weak Security
- **Default passwords** for educational purposes
- **Disabled security features** in DVWA
- **Permissive file permissions**
- **Verbose error messages**
- **No rate limiting**

#### SSL Configuration
```bash
# SSL certificates location
./nginx/ssl/lab.crt
./nginx/ssl/lab.key

# Certificate covers:
# - *.lab.local
# - lab.local
```

### Network Configuration

All services run on the `labnet` network (172.25.0.0/24):
- **Subnet**: 172.25.0.0/24
- **Gateway**: 172.25.0.1
- **DNS**: 172.25.0.2
- **Isolated environment** for safe testing

## 📚 Technical Documentation

### Security Architecture

#### Defense in Depth (Intentionally Absent)
This lab intentionally lacks many security controls to demonstrate vulnerabilities:

1. **No Web Application Firewall (WAF)**
2. **No Intrusion Detection System (IDS)**
3. **No Rate Limiting**
4. **Default Credentials Everywhere**
5. **Verbose Error Messages**
6. **No Input Validation** (in vulnerable components)

#### Monitoring and Logging
- **Prometheus**: Metrics collection for performance monitoring
- **Grafana**: Visualization of system health
- **Container Logs**: Docker container logging
- **No Security Monitoring**: Intentionally absent for educational purposes

#### Network Security
- **Isolated Docker Network**: Services cannot reach external networks without proxy
- **Internal Communication**: All services communicate via internal network
- **Exposed Services**: Only necessary ports exposed to host

### File Structure Details

```text
security-labs/
├── nginx/
│   ├── dvwa.conf           # DVWA virtual host configuration
│   ├── reverse-proxy.conf  # Main reverse proxy with security headers
│   └── ssl/               # SSL certificates for all domains
├── database/
│   └── init-mysql.sql     # Includes DVWA database setup
├── scripts/
│   ├── scan-network.sh    # Automated network reconnaissance
│   ├── security-scan.sh   # Comprehensive security assessment
│   └── kali-shell.sh      # Interactive security tools access
└── monitoring/
    └── prometheus.yml     # Monitoring configuration
```

### Security Considerations for Production

**⚠️ NEVER use this configuration in production!**

To make this secure for production:

1. **Change All Default Passwords**
2. **Remove Vulnerable Applications** (DVWA)
3. **Enable Security Headers**
4. **Implement WAF**
5. **Add Rate Limiting**
6. **Enable Security Monitoring**
7. **Harden Database Configurations**
8. **Use Valid SSL Certificates**
9. **Implement Access Controls**
10. **Enable Audit Logging**

## 🔍 Troubleshooting

### Common Security Lab Issues

#### DVWA Issues

**Problem**: DVWA database setup fails
```bash
# Check MySQL connection
docker exec lab-dvwa mysql -h lab-mysql -u dvwauser -pdvwapass123 -e "SHOW DATABASES;"

# Reset DVWA database
docker exec lab-dvwa /bin/bash -c "cd /var/www/html && php setup.php"

# Check DVWA logs
docker-compose logs dvwa
```

**Problem**: Cannot access DVWA
```bash
# Check if container is running
docker ps | grep dvwa

# Test direct connection
curl -I http://172.25.0.40

# Check reverse proxy
curl -H "Host: dvwa.lab.local" http://172.25.0.10
```

#### Security Tools Issues

**Problem**: Nmap not working
```bash
# Install nmap in alpine tools
docker exec lab-alpine-tools apk add --no-cache nmap

# Test nmap installation
docker exec lab-alpine-tools nmap --version

# Alternative: use ubuntu tools
docker exec lab-ubuntu-tools nmap --version
```

**Problem**: Permission denied in security tools
```bash
# Check container permissions
docker exec lab-alpine-tools id

# Run as root if needed
docker exec -u root lab-alpine-tools nmap -sS 172.25.0.40
```

#### Network Issues

**Problem**: Cannot reach services
```bash
# Check Docker network
docker network ls
docker network inspect docker_vuln_labs_labnet

# Test internal connectivity
docker exec lab-alpine-tools ping lab-dvwa
docker exec lab-alpine-tools curl http://172.25.0.40
```

**Problem**: DNS resolution not working
```bash
# Test DNS server
docker exec lab-alpine-tools nslookup dvwa.lab.local 172.25.0.2

# Check DNS configuration
docker exec lab-dns cat /etc/bind/db.lab.local
```

### Security Testing Troubleshooting

#### SSL Certificate Issues
```bash
# Test SSL connectivity
openssl s_client -connect 172.25.0.10:443 -servername dvwa.lab.local

# Check certificate validity
curl -k -I https://dvwa.lab.local

# Regenerate certificates if needed
cd nginx/ssl && openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout lab.key -out lab.crt
```

#### Database Connectivity Issues
```bash
# Test MySQL connectivity
docker exec lab-alpine-tools nc -zv 172.25.0.22 3306

# Check database users
docker exec lab-mysql mysql -u root -prootpass123 -e "SELECT User, Host FROM mysql.user;"

# Reset database passwords
docker exec lab-mysql mysql -u root -prootpass123 -e "ALTER USER 'dvwauser'@'%' IDENTIFIED BY 'dvwapass123';"
```

### Performance Issues

#### Resource Usage
```bash
# Monitor resource usage
docker stats

# Check disk usage
docker system df

# Clean up unused resources
docker system prune -a --volumes
```

#### Container Health
```bash
# Check container health
docker-compose ps

# View container logs
docker-compose logs --tail=50 dvwa

# Restart unhealthy containers
docker-compose restart dvwa
```

## 📝 Changelog

### Version 3.0.0 - Security Labs Integration

- ✅ **Added DVWA (Damn Vulnerable Web Application)**
  - Complete OWASP Top 10 vulnerabilities
  - Multiple security levels (Low, Medium, High, Impossible)
  - Dedicated MySQL database
  - SSL-enabled access via https://dvwa.lab.local

- ✅ **Integrated Security Tools**
  - Alpine Tools container with nmap, curl, wget
  - Ubuntu Tools container with comprehensive security toolkit
  - Curl Scanner for specialized HTTP testing
  - Interactive security shell access

- ✅ **Security Testing Scripts**
  - `scan-network.sh` - Automated network reconnaissance
  - `security-scan.sh` - Comprehensive security assessment
  - `kali-shell.sh` - Interactive security tools environment

- ✅ **Enhanced Database Support**
  - DVWA database integration with MySQL
  - Weak credentials for educational purposes
  - Multiple database schemas for different applications

- ✅ **Improved Documentation**
  - Comprehensive security testing guide
  - Learning objectives for different skill levels
  - Troubleshooting section for security labs

### Version 2.0.0 - WordPress Integration

- ✅ Added WordPress 6.4 with PHP 8.2
- ✅ Integrated WordPress with MySQL backend
- ✅ Added SSL support for WordPress
- ✅ Updated DNS configuration for wp.lab.local
- ✅ Enhanced reverse proxy configuration
- ✅ Added WordPress-specific PHP settings
- ✅ Updated database initialization for WordPress
- ✅ Translated all documentation to English
- ✅ Updated sample data to English
- ✅ Added comprehensive WordPress testing

### Version 1.5.0 - Enterprise Features

- ✅ SSL/HTTPS implementation
- ✅ Database integration (PostgreSQL, MySQL, MongoDB, Redis)
- ✅ Monitoring stack (Prometheus + Grafana)
- ✅ Enhanced virtual hosts
- ✅ Comprehensive documentation

### Version 1.0.0 - Initial Release

- ✅ Basic virtual hosts setup
- ✅ DNS and WHOIS servers
- ✅ Docker Compose orchestration

---

## 🎯 Quick Access URLs

### Main Services
- **Lab Homepage**: https://lab.local
- **WordPress**: https://wp.lab.local
- **WordPress Admin**: https://wp.lab.local/wp-admin

### Security Labs
- **🛡️ DVWA (Vulnerable App)**: https://dvwa.lab.local
- **Default Credentials**: admin/password
- **Setup URL**: https://dvwa.lab.local/setup.php

### Virtual Hosts
- **CI/CD Platform**: https://jenkins.lab.local
- **API Gateway**: https://api.lab.local
- **Admin Portal**: https://admin.lab.local
- **E-commerce**: https://shop.lab.local
- **Blog Platform**: https://blog.lab.local
- **Monitoring**: https://monitor.lab.local

### Monitoring & Management
- **Grafana**: http://172.25.0.31:3000 (admin/grafana123)
- **Prometheus**: http://172.25.0.30:9090
- **cAdvisor**: http://172.25.0.33:8080

### Direct Database Access
- **MySQL**: 172.25.0.22:3306 (root/rootpass123)
- **PostgreSQL**: 172.25.0.20:5432 (labuser/labpass123)
- **MongoDB**: 172.25.0.23:27017 (mongoadmin/mongopass123)
- **Redis**: 172.25.0.21:6379 (redispass123)

### Security Tools Access
```bash
# Network reconnaissance
./scripts/scan-network.sh

# Security assessment
./scripts/security-scan.sh dvwa.lab.local

# Interactive security tools
./scripts/kali-shell.sh

# Direct container access
docker exec -it lab-alpine-tools sh
docker exec -it lab-ubuntu-tools bash
```

---

## 🚨 Final Security Reminder

**This laboratory contains intentionally vulnerable applications and weak security configurations designed exclusively for educational purposes.**

### ⚠️ Do NOT:
- Use in production environments
- Connect to untrusted networks
- Store sensitive data
- Use default passwords in real applications

### ✅ Do:
- Use for learning cybersecurity concepts
- Practice ethical hacking techniques
- Understand vulnerability mechanics
- Learn secure coding practices

**Happy learning and ethical hacking!** 🚀

This comprehensive security laboratory provides hands-on experience with real vulnerabilities in a safe, controlled environment. Perfect for cybersecurity students, developers learning secure coding, and professionals practicing penetration testing techniques.
