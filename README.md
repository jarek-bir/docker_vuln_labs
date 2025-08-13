# 🌐 Enterprise Virtual Hosts Lab with WordPress

A complete, enterprise-grade laboratory environment for learning and testing virtual hosts, reverse proxy, SSL/TLS, databases, monitoring, and WordPress CMS. This lab simulates a real production environment with multiple applications and services.

## 📋 Table of Contents

- [🚀 Quick Start](#quick-start)
- [📁 Project Structure](#project-structure)
- [🏗️ Architecture](#architecture)
- [🌐 Virtual Hosts](#virtual-hosts)
- [🔐 SSL/HTTPS](#sslhttps)
- [🗄️ Databases](#databases)
- [📊 Monitoring](#monitoring)
- [🎯 WordPress Setup](#wordpress-setup)
- [🧪 Testing](#testing)
- [🔧 Management](#management)
- [🛠️ Configuration](#configuration)
- [📚 Technical Documentation](#technical-documentation)
- [🔍 Troubleshooting](#troubleshooting)
- [📝 Changelog](#changelog)

## 📁 Project Structure

```
docker_vuln_labs/
├── README.md              # Main documentation
├── DISCLAIMER.md          # Security warnings and legal info
├── LICENSE               # MIT License
├── docker-compose.yml    # Main orchestration file
├── .gitignore           # Git ignore rules
│
├── scripts/             # Lab management scripts
│   ├── start-lab.sh            # Start all services
│   ├── test-enterprise-lab.sh  # Full lab testing
│   └── test-vhosts.sh          # Virtual hosts testing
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

## 🚀 Quick Start

### Requirements

- Docker Engine 20.10+
- Docker Compose 2.0+
- Minimum 4GB RAM
- Minimum 15GB free disk space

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
```

### First Steps

1. **Open main page:** <http://172.25.0.10>
2. **Grafana dashboard:** <http://172.25.0.31:3000> (admin/grafana123)
3. **Prometheus metrics:** <http://172.25.0.30:9090>
4. **WordPress setup:** <https://wp.lab.local> (setup wizard)
5. **Add to /etc/hosts** (optional for browser access):

```bash
# Add these entries to your /etc/hosts file
172.25.0.10 lab.local www.lab.local
172.25.0.10 site1.lab.local jenkins.lab.local ci.lab.local
172.25.0.10 site2.lab.local api.lab.local gateway.lab.local
172.25.0.10 site3.lab.local admin.lab.local panel.lab.local
172.25.0.10 blog.lab.local
172.25.0.10 shop.lab.local store.lab.local ecommerce.lab.local
172.25.0.10 monitor.lab.local metrics.lab.local
172.25.0.10 wp.lab.local wordpress.lab.local cms.lab.local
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

### Service Overview

| Service | Container | IP | Port | Description |
|---------|-----------|----|----- |-------------|
| DNS | lab-dns | 172.25.0.2 | 53/udp | BIND9 DNS Server |
| WHOIS | lab-whois | 172.25.0.3 | 43 | Custom WHOIS Server |
| Virtual Host 1 | lab-site1 | 172.25.0.4 | 80 | CI/CD Platform |
| Virtual Host 2 | lab-site2 | 172.25.0.5 | 80 | API Gateway |
| Virtual Host 3 | lab-site3 | 172.25.0.6 | 80 | Admin Portal |
| Blog | lab-blog | 172.25.0.7 | 80 | Blog Platform |
| Shop | lab-shop | 172.25.0.8 | 80 | E-commerce Store |
| Monitor | lab-monitor | 172.25.0.9 | 80 | Monitoring Dashboard |
| WordPress | lab-wordpress | 172.25.0.11 | 80 | WordPress CMS |
| Reverse Proxy | lab-reverse-proxy | 172.25.0.10 | 80,443 | SSL Termination |
| PostgreSQL | lab-postgres | 172.25.0.20 | 5432 | Admin Database |
| Redis | lab-redis | 172.25.0.21 | 6379 | Cache Store |
| MySQL | lab-mysql | 172.25.0.22 | 3306 | E-commerce + WordPress DB |
| MongoDB | lab-mongodb | 172.25.0.23 | 27017 | Blog Database |
| Prometheus | lab-prometheus | 172.25.0.30 | 9090 | Metrics Collection |
| Grafana | lab-grafana | 172.25.0.31 | 3000 | Monitoring Dashboard |
| Node Exporter | lab-node-exporter | 172.25.0.32 | 9100 | System Metrics |
| cAdvisor | lab-cadvisor | 172.25.0.33 | 8080 | Container Metrics |

## 🌐 Virtual Hosts

### Available Virtual Hosts

| Virtual Host | URL | Purpose | Backend |
|-------------|-----|---------|---------|
| Main Site | <https://lab.local> | Laboratory homepage | Static HTML |
| CI/CD Platform | <https://site1.lab.local><br/><https://jenkins.lab.local> | Continuous Integration | Nginx |
| API Gateway | <https://site2.lab.local><br/><https://api.lab.local> | API Management | Nginx |
| Admin Portal | <https://site3.lab.local><br/><https://admin.lab.local> | Administration | Nginx |
| Blog Platform | <https://blog.lab.local> | Content Management | Nginx |
| E-commerce | <https://shop.lab.local><br/><https://store.lab.local> | Online Store | Nginx |
| Monitoring | <https://monitor.lab.local><br/><https://metrics.lab.local> | Metrics Dashboard | Nginx |
| WordPress CMS | <https://wp.lab.local><br/><https://cms.lab.local> | WordPress Site | Apache + PHP |

### Domain Aliases

Each virtual host supports multiple domain aliases for testing different scenarios:

- **Jenkins/CI/CD**: `site1.lab.local`, `jenkins.lab.local`, `ci.lab.local`
- **API Gateway**: `site2.lab.local`, `api.lab.local`, `gateway.lab.local`
- **Admin Portal**: `site3.lab.local`, `admin.lab.local`, `panel.lab.local`
- **E-commerce**: `shop.lab.local`, `store.lab.local`, `ecommerce.lab.local`
- **Monitoring**: `monitor.lab.local`, `grafana.lab.local`, `metrics.lab.local`
- **WordPress**: `wp.lab.local`, `wordpress.lab.local`, `cms.lab.local`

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

### HTTPS URLs

All services are accessible via HTTPS:

- <https://lab.local> - Main site
- <https://wp.lab.local> - WordPress
- <https://shop.lab.local> - E-commerce
- <https://api.lab.local> - API Gateway
- And all other virtual hosts...

## 🗄️ Databases

### Database Services

#### PostgreSQL (Admin Database)

- **Container**: lab-postgres
- **Port**: 5432
- **Database**: labdb
- **User**: labuser
- **Password**: labpass123
- **Purpose**: User management, admin data

#### MySQL (E-commerce + WordPress)

- **Container**: lab-mysql
- **Port**: 3306
- **Databases**: ecommerce, wordpress
- **Users**:
  - shopuser/shoppass123 (e-commerce)
  - wpuser/wppass123 (WordPress)
- **Purpose**: Product catalog, orders, WordPress content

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

#### Admin Schema (PostgreSQL)

```sql
-- Users, roles, permissions, audit_logs tables
-- Enterprise admin functionality
```

#### Blog Schema (MongoDB)

```javascript
// Collections: posts, comments, categories, tags
// Document-based content management
```

## 📊 Monitoring

### Monitoring Stack

#### Prometheus (Metrics Collection)

- **URL**: <http://172.25.0.30:9090>
- **Purpose**: Time-series metrics collection
- **Targets**: All containers, system metrics
- **Retention**: 200 hours

#### Grafana (Dashboard)

- **URL**: <http://172.25.0.31:3000>
- **Credentials**: admin/grafana123
- **Dashboards**: Pre-configured monitoring dashboards
- **Data Source**: Prometheus

#### Node Exporter (System Metrics)

- **URL**: <http://172.25.0.32:9100>
- **Purpose**: Host system metrics
- **Metrics**: CPU, memory, disk, network

#### cAdvisor (Container Metrics)

- **URL**: <http://172.25.0.33:8080>
- **Purpose**: Container resource usage
- **Metrics**: Container CPU, memory, network, disk

### Available Metrics

- **System Metrics**: CPU usage, memory utilization, disk I/O
- **Container Metrics**: Resource consumption per container
- **Network Metrics**: Traffic, connections, errors
- **Application Metrics**: HTTP requests, response times

### Grafana Dashboards

1. **System Overview**: Host system performance
2. **Container Monitoring**: Docker containers health
3. **Network Analysis**: Traffic patterns and performance
4. **Application Performance**: Service-specific metrics

## 🎯 WordPress Setup

### WordPress Installation

1. **Access WordPress**: <https://wp.lab.local>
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

### WordPress URLs

- **Frontend**: <https://wp.lab.local>
- **Admin Panel**: <https://wp.lab.local/wp-admin>
- **Login**: Use your admin credentials

### WordPress Database

The WordPress database is automatically created with:

- Database: `wordpress`
- Character Set: `utf8mb4`
- Collation: `utf8mb4_unicode_ci`
- User: `wpuser` with full privileges

## 🧪 Testing

### Automated Testing

```bash
# Run comprehensive tests
./test-enterprise-lab.sh

# Test specific components
./test-vhosts.sh

# Manual service checks
docker-compose ps
docker-compose logs [service_name]
```

### Test Scenarios

#### Virtual Host Testing

```bash
# Test all virtual hosts
curl -H "Host: site1.lab.local" http://172.25.0.10
curl -H "Host: wp.lab.local" http://172.25.0.10
curl -H "Host: shop.lab.local" http://172.25.0.10
```

#### SSL Testing

```bash
# Test SSL connectivity
openssl s_client -connect 172.25.0.10:443 -servername lab.local
curl -k https://wp.lab.local
```

#### Database Testing

```bash
# Test database connections
docker exec lab-mysql mysql -u wpuser -pwppass123 -e "SHOW DATABASES;"
docker exec lab-postgres psql -U labuser -d labdb -c "\l"
docker exec lab-mongodb mongosh --eval "show dbs"
```

#### WordPress Testing

```bash
# Test WordPress installation
curl -I https://wp.lab.local
curl -I https://wp.lab.local/wp-admin
```

### Performance Testing

```bash
# Load testing with curl
for i in {1..100}; do
    curl -s -o /dev/null -w "%{http_code}\n" https://wp.lab.local
done

# Monitor resource usage
docker stats
```

## 🔧 Management

### Service Management

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Restart specific service
docker-compose restart wordpress

# View logs
docker-compose logs -f wordpress

# Execute commands in containers
docker exec -it lab-wordpress bash
docker exec -it lab-mysql mysql -u root -p
```

### Data Management

```bash
# Backup WordPress data
docker run --rm -v whois-lab_wordpress_data:/data -v $(pwd):/backup ubuntu tar czf /backup/wordpress-backup.tar.gz /data

# Backup MySQL databases
docker exec lab-mysql mysqldump -u root -prootpass123 --all-databases > mysql-backup.sql

# View volume usage
docker volume ls
docker system df
```

### Configuration Updates

```bash
# Reload nginx configuration
docker exec lab-reverse-proxy nginx -s reload

# Update WordPress configuration
docker exec lab-wordpress wp config list --allow-root

# Monitor services
docker-compose top
```

## 🛠️ Configuration

### Environment Variables

Key environment variables for WordPress:

```yaml
WORDPRESS_DB_HOST: lab-mysql:3306
WORDPRESS_DB_USER: wpuser
WORDPRESS_DB_PASSWORD: wppass123
WORDPRESS_DB_NAME: wordpress
WORDPRESS_TABLE_PREFIX: wp_
WORDPRESS_DEBUG: 1
```

### Volume Mounts

- `wordpress_data:/var/www/html` - WordPress files
- `mysql_data:/var/lib/mysql` - MySQL data
- `./wordpress/uploads.ini:/usr/local/etc/php/conf.d/uploads.ini` - PHP configuration

### Network Configuration

All services run on the `labnet` network (172.25.0.0/24):

- Subnet: 172.25.0.0/24
- Gateway: 172.25.0.1
- DNS: 172.25.0.2

### SSL Configuration

SSL certificates are mounted from `./nginx/ssl/`:

- Certificate: `lab.crt`
- Private Key: `lab.key`
- Covers: `*.lab.local` and `lab.local`

## 📚 Technical Documentation

### File Structure

```text
whois-lab/
├── docker-compose.yml          # Main orchestration file
├── start-lab.sh               # Lab startup script
├── test-enterprise-lab.sh     # Testing script
├── dns/                       # DNS configuration
│   ├── named.conf            # BIND9 configuration
│   └── db.lab.local          # DNS zone file
├── nginx/                     # Nginx configurations
│   ├── reverse-proxy.conf    # Main reverse proxy
│   ├── site1.conf           # Virtual host 1
│   ├── site2.conf           # Virtual host 2
│   ├── site3.conf           # Virtual host 3
│   ├── blog.conf            # Blog virtual host
│   ├── shop.conf            # Shop virtual host
│   ├── monitor.conf         # Monitor virtual host
│   ├── html/                # Static web content
│   └── ssl/                 # SSL certificates
├── wordpress/                 # WordPress configuration
│   └── uploads.ini          # PHP upload settings
├── database/                  # Database initialization
│   ├── init-mysql.sql       # MySQL setup
│   ├── init-postgres.sql    # PostgreSQL setup
│   └── init-mongo.js        # MongoDB setup
├── monitoring/                # Monitoring configuration
│   ├── prometheus.yml       # Prometheus config
│   └── grafana/            # Grafana dashboards
└── whois/                    # Custom WHOIS server
    ├── Dockerfile
    └── whois-server.py
```

### Security Considerations

1. **SSL/TLS**: All traffic encrypted with TLS 1.2+
2. **Database Security**: Isolated databases with specific users
3. **Network Isolation**: Docker network isolation
4. **Access Control**: Service-specific authentication
5. **Monitoring**: Comprehensive logging and monitoring

### Scalability

- **Horizontal Scaling**: Add more virtual hosts easily
- **Database Scaling**: Separate databases for different services
- **Load Balancing**: Nginx reverse proxy with upstream pools
- **Monitoring**: Prometheus for metrics collection

### Backup Strategy

1. **Volume Backups**: Regular backup of Docker volumes
2. **Database Dumps**: Automated database backups
3. **Configuration Backups**: Version control for configurations
4. **Monitoring Data**: Prometheus data retention

## 🔍 Troubleshooting

### Common Issues

#### WordPress Issues

**Problem**: WordPress installation fails

```bash
# Check WordPress container logs
docker-compose logs wordpress

# Check MySQL connection
docker exec lab-wordpress wp db check --allow-root

# Reset WordPress if needed
docker-compose down
docker volume rm whois-lab_wordpress_data
docker-compose up -d
```

**Problem**: File upload issues

```bash
# Check PHP configuration
docker exec lab-wordpress php -i | grep upload

# Verify uploads.ini is loaded
docker exec lab-wordpress php -m
```

#### Database Issues

**Problem**: MySQL connection refused

```bash
# Check MySQL status
docker exec lab-mysql mysqladmin -u root -prootpass123 status

# Check MySQL logs
docker-compose logs mysql

# Reset MySQL data if needed
docker-compose down
docker volume rm whois-lab_mysql_data
docker-compose up -d
```

#### SSL Issues

**Problem**: SSL certificate errors

```bash
# Regenerate SSL certificates
cd nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout lab.key -out lab.crt \
    -subj "/CN=*.lab.local"

# Restart reverse proxy
docker-compose restart reverse-proxy
```

#### Network Issues

**Problem**: Service connectivity issues

```bash
# Check network status
docker network ls
docker network inspect whois-lab_labnet

# Test internal connectivity
docker exec lab-wordpress ping lab-mysql
docker exec lab-reverse-proxy ping lab-wordpress
```

### Debugging Commands

```bash
# Check all container status
docker-compose ps

# View resource usage
docker stats

# Check logs for all services
docker-compose logs

# Test internal DNS resolution
docker exec lab-wordpress nslookup lab-mysql

# Check port bindings
docker port lab-reverse-proxy
```

### Performance Issues

```bash
# Monitor resource usage
docker stats

# Check WordPress performance
docker exec lab-wordpress wp db optimize --allow-root

# Clear WordPress cache (if caching plugin installed)
docker exec lab-wordpress wp cache flush --allow-root
```

## 📝 Changelog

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

- **Lab Homepage**: <https://lab.local>
- **WordPress**: <https://wp.lab.local>
- **WordPress Admin**: <https://wp.lab.local/wp-admin>

### Virtual Hosts

- **CI/CD Platform**: <https://jenkins.lab.local>
- **API Gateway**: <https://api.lab.local>
- **Admin Portal**: <https://admin.lab.local>
- **E-commerce**: <https://shop.lab.local>
- **Blog Platform**: <https://blog.lab.local>
- **Monitoring**: <https://monitor.lab.local>

### Monitoring & Management

- **Grafana**: <http://172.25.0.31:3000> (admin/grafana123)
- **Prometheus**: <http://172.25.0.30:9090>
- **cAdvisor**: <http://172.25.0.33:8080>

### Direct Database Access

- **MySQL**: 172.25.0.22:3306
- **PostgreSQL**: 172.25.0.20:5432
- **MongoDB**: 172.25.0.23:27017
- **Redis**: 172.25.0.21:6379

---

**Happy learning and testing!** 🚀

This enterprise lab provides a comprehensive environment for learning modern web infrastructure, virtual hosting, SSL/TLS, database management, monitoring, and WordPress administration.
