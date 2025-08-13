# 🌐 Enterprise Virtual Hosts Lab

Kompletne, enterprise-grade laboratorium do nauki i testowania virtual hostów, reverse proxy, SSL/TLS, baz danych i monitoringu. Lab symuluje rzeczywiste środowisko produkcyjne z wieloma aplikacjami i usługami.

## 📋 Spis treści

- [🚀 Szybki start](#-szybki-start)
- [🏗️ Architektura](#️-architektura)
- [🌐 Virtual Hosty](#-virtual-hosty)
- [🔐 SSL/HTTPS](#-sslhttps)
- [🗄️ Bazy danych](#️-bazy-danych)
- [📊 Monitoring](#-monitoring)
- [🧪 Testowanie](#-testowanie)
- [🔧 Zarządzanie](#-zarządzanie)
- [🛠️ Konfiguracja](#️-konfiguracja)
- [📚 Dokumentacja techniczna](#-dokumentacja-techniczna)
- [🔍 Troubleshooting](#-troubleshooting)
- [📝 Changelog](#-changelog)

## 🚀 Szybki start

### Wymagania

- Docker Engine 20.10+
- Docker Compose 2.0+
- Min. 4GB RAM
- Min. 10GB wolnego miejsca

### Instalacja i uruchomienie

```bash
# Klonowanie repozytorium
git clone <repository-url>
cd whois-lab

# Uruchomienie całego laba
docker-compose up -d

# Lub użyj skryptu pomocniczego
./start-lab.sh

# Test wszystkich usług
./test-enterprise-lab.sh
```

### Pierwsze kroki

1. **Otwórz główną stronę:** http://172.25.0.10
2. **Grafana dashboard:** http://172.25.0.31:3000 (admin/grafana123)
3. **Prometheus metryki:** http://172.25.0.30:9090
4. **Dodaj do /etc/hosts** (opcjonalnie dla przeglądarki):
   ```bash
   echo "172.25.0.10 lab.local jenkins.lab.local api.lab.local admin.lab.local blog.lab.local shop.lab.local monitor.lab.local" | sudo tee -a /etc/hosts
   ```

## 🏗️ Architektura

### Diagram infrastruktury

```
                    ┌─────────────────────────────────────────┐
                    │           Internet/Browser              │
                    └─────────────────┬───────────────────────┘
                                      │
                    ┌─────────────────┴───────────────────────┐
                    │         Nginx Reverse Proxy             │
                    │      172.25.0.10 (HTTP/HTTPS)          │
                    │   SSL Termination + Load Balancing     │
                    └─────────────────┬───────────────────────┘
                                      │
        ┌─────────────────────────────┼─────────────────────────────┐
        │                             │                             │
   ┌────▼────┐  ┌────▼────┐  ┌────▼────┐  ┌────▼────┐  ┌────▼────┐
   │ Site1   │  │ Site2   │  │ Site3   │  │  Blog   │  │  Shop   │
   │Jenkins  │  │ API GW  │  │ Admin   │  │WordPress│  │E-commerce│
   │.4:80    │  │.5:80    │  │.6:80    │  │.7:80    │  │.8:80    │
   └─────────┘  └─────────┘  └─────────┘  └─────────┘  └─────────┘
        │             │            │           │           │
        │             ▼            ▼           ▼           ▼
        │     ┌─────────────────────────────────────────────────┐
        │     │              Database Layer                     │
        │     │  PostgreSQL    MySQL      MongoDB     Redis    │
        │     │   .20:5432   .22:3306    .23:27017  .21:6379   │
        │     └─────────────────────────────────────────────────┘
        │
        ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Monitoring Stack                           │
│  Prometheus(.30)  Grafana(.31)  NodeExp(.32)  cAdvisor(.33)    │
└─────────────────────────────────────────────────────────────────┘
```

### Komponenty systemu

| Komponent | IP Address | Porty | Opis |
|-----------|------------|-------|------|
| **Reverse Proxy** | 172.25.0.10 | 80, 443 | Nginx SSL termination |
| **DNS Server** | 172.25.0.2 | 53 | BIND9 for *.lab.local |
| **WHOIS Server** | 172.25.0.3 | 43 | Custom WHOIS service |
| **Applications** | 172.25.0.4-9 | 80 | Backend services |
| **Databases** | 172.25.0.20-23 | Various | PostgreSQL, MySQL, MongoDB, Redis |
| **Monitoring** | 172.25.0.30-33 | Various | Prometheus, Grafana, Exporters |

## 🌐 Virtual Hosty

Lab oferuje 6 różnych aplikacji dostępnych przez virtual hosty:

### 🔧 CI/CD Platform (Jenkins-like)
- **Domeny:** `jenkins.lab.local`, `ci.lab.local`, `site1.lab.local`
- **Backend:** 172.25.0.4:80
- **Funkcje:**
  - Dashboard buildów CI/CD
  - Status buildów (SUCCESS/FAILED/IN PROGRESS)
  - API endpoint: `/api` - informacje o buildach
  - Mock pipeline results

### 🚀 API Gateway
- **Domeny:** `api.lab.local`, `gateway.lab.local`, `site2.lab.local`
- **Backend:** 172.25.0.5:80 + Redis cache
- **Funkcje:**
  - REST API endpoints
  - Rate limiting simulation
  - Health check: `/api/status`
  - User management: `/api/users`
  - Połączenie z Redis dla cache

### 👨‍💼 Admin Portal
- **Domeny:** `admin.lab.local`, `panel.lab.local`, `site3.lab.local`
- **Backend:** 172.25.0.6:80 + PostgreSQL
- **Funkcje:**
  - System metrics dashboard
  - User management
  - Server logs viewing
  - Statistics API: `/admin/stats`
  - Real-time monitoring data

### 📝 Blog Platform (WordPress-like)
- **Domeny:** `blog.lab.local`, `wordpress.lab.local`
- **Backend:** 172.25.0.7:80 + MongoDB
- **Funkcje:**
  - CMS/Blog interface
  - Article management
  - Comment system
  - Posts API: `/api/posts`
  - Author profiles

### 🛒 E-commerce Store
- **Domeny:** `shop.lab.local`, `store.lab.local`, `ecommerce.lab.local`
- **Backend:** 172.25.0.8:80 + MySQL
- **Funkcje:**
  - Product catalog
  - Shopping cart simulation
  - Order management
  - Products API: `/api/products`
  - Customer data management

### 📊 Monitoring Dashboard
- **Domeny:** `monitor.lab.local`, `grafana.lab.local`, `metrics.lab.local`
- **Backend:** 172.25.0.9:80
- **Funkcje:**
  - Real-time metrics display
  - System status overview
  - Service health monitoring
  - Metrics API: `/api/metrics`
  - Integration with Prometheus

## 🔐 SSL/HTTPS

### Certyfikaty SSL

Lab wykorzystuje self-signed certyfikaty SSL dla wszystkich domen `*.lab.local`:

```bash
# Lokalizacja certyfikatów
nginx/ssl/lab.crt  # Certyfikat publiczny
nginx/ssl/lab.key  # Klucz prywatny
```

### Konfiguracja SSL

- **Protokoły:** TLS 1.2, TLS 1.3
- **Szyfrowanie:** HIGH:!aNULL:!MD5
- **HTTP Redirect:** Automatyczne przekierowanie HTTP → HTTPS
- **HSTS:** Włączone dla wszystkich domen

### Testowanie SSL

```bash
# Test SSL handshake
openssl s_client -connect 172.25.0.10:443 -servername jenkins.lab.local

# Test HTTPS
curl -k -H "Host: jenkins.lab.local" https://172.25.0.10
```

## 🗄️ Bazy danych

### PostgreSQL (Admin Portal)

- **Host:** 172.25.0.20:5432
- **Database:** `labdb`
- **User:** `labuser` / `labpass123`
- **Schema:** `admin`

**Tabele:**
- `admin.users` - użytkownicy systemu
- `admin.system_metrics` - metryki systemowe
- `admin.server_logs` - logi serwera

### MySQL (E-commerce)

- **Host:** 172.25.0.22:3306
- **Database:** `ecommerce`
- **User:** `shopuser` / `shoppass123`

**Tabele:**
- `products` - katalog produktów
- `customers` - dane klientów
- `orders` - zamówienia
- `order_items` - pozycje zamówień

### MongoDB (Blog Platform)

- **Host:** 172.25.0.23:27017
- **Database:** `blog`
- **User:** `mongoadmin` / `mongopass123`

**Collections:**
- `posts` - artykuły blogowe
- `users` - autorzy
- `comments` - komentarze

### Redis (Cache/Sessions)

- **Host:** 172.25.0.21:6379
- **Password:** `redispass123`

**Użycie:**
- Cache dla API Gateway
- Session storage
- Real-time data

## 📊 Monitoring

### Prometheus (Metryki)

- **URL:** http://172.25.0.30:9090
- **Konfiguracja:** `monitoring/prometheus.yml`
- **Retention:** 200h

### Grafana (Dashboards)

- **URL:** http://172.25.0.31:3000
- **Login:** `admin` / `grafana123`
- **Data Source:** Prometheus (pre-configured)

### Node Exporter (System Metrics)

- **URL:** http://172.25.0.32:9100/metrics
- **Metryki:** CPU, Memory, Disk, Network

### cAdvisor (Container Metrics)

- **URL:** http://172.25.0.33:8080
- **Metryki:** Container CPU, Memory, Network, Disk I/O

## 🧪 Testowanie

### Skrypty testowe

1. **`./test-vhosts.sh`** - Podstawowy test virtual hostów
2. **`./test-enterprise-lab.sh`** - Kompletny test enterprise funkcji
3. **`./start-lab.sh`** - Skrypt uruchomienia z instrukcjami

### Testy manualne

#### Virtual Hosts via curl

```bash
# HTTPS test
curl -k -H "Host: jenkins.lab.local" https://172.25.0.10

# API endpoints
curl -k -H "Host: api.lab.local" https://172.25.0.10/api/status

# Database connectivity test
curl -k -H "Host: admin.lab.local" https://172.25.0.10/admin/stats
```

#### DNS Testing

```bash
# Test DNS resolution
nslookup jenkins.lab.local 172.25.0.2
dig @172.25.0.2 api.lab.local
```

## 🔧 Zarządzanie

### Podstawowe operacje

```bash
# Uruchomienie wszystkich usług
docker-compose up -d

# Zatrzymanie wszystkich usług
docker-compose down

# Restart konkretnej usługi
docker-compose restart reverse-proxy

# Sprawdzenie statusu
docker-compose ps

# Logi wszystkich usług
docker-compose logs -f
```

### Backup baz danych

```bash
# PostgreSQL backup
docker exec lab-postgres pg_dump -U labuser labdb > backups/postgres_$(date +%Y%m%d).sql

# MySQL backup
docker exec lab-mysql mysqldump -u shopuser -pshoppass123 ecommerce > backups/mysql_$(date +%Y%m%d).sql

# MongoDB backup
docker exec lab-mongodb mongodump --host localhost --port 27017 --username mongoadmin --password mongopass123 --out /tmp/mongo_backup
```

## 🛠️ Konfiguracja

### Dostosowanie konfiguracji

#### Nginx Reverse Proxy

Główna konfiguracja: `nginx/reverse-proxy.conf`

```nginx
# Dodanie nowego virtual hosta
server {
    listen 80;
    listen 443 ssl;
    server_name newapp.lab.local;
    
    ssl_certificate /etc/nginx/ssl/lab.crt;
    ssl_certificate_key /etc/nginx/ssl/lab.key;
    
    location / {
        proxy_pass http://172.25.0.50;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

#### DNS Configuration

Plik: `dns/db.lab.local`

```dns
; Dodanie nowej domeny
newapp  IN  A     172.25.0.10
```

### Environment Variables

Główne zmienne środowiskowe w `docker-compose.yml`:

```yaml
# PostgreSQL
POSTGRES_DB: labdb
POSTGRES_USER: labuser
POSTGRES_PASSWORD: labpass123

# MySQL
MYSQL_ROOT_PASSWORD: rootpass123
MYSQL_DATABASE: ecommerce

# Grafana
GF_SECURITY_ADMIN_USER: admin
GF_SECURITY_ADMIN_PASSWORD: grafana123
```

## 📚 Dokumentacja techniczna

### Struktura projektu

```
whois-lab/
├── docker-compose.yml          # Główna konfiguracja
├── README.md                   # Ta dokumentacja
├── start-lab.sh               # Skrypt startowy
├── test-enterprise-lab.sh     # Test enterprise funkcji
├── dns/                       # Konfiguracja DNS (BIND9)
├── nginx/                     # Konfiguracje Nginx
│   ├── reverse-proxy.conf     # Główny reverse proxy
│   ├── ssl/                   # Certyfikaty SSL
│   └── html/                  # Statyczne pliki
├── whois/                     # WHOIS Server
├── database/                  # Inicjalizacja baz danych
└── monitoring/                # Konfiguracja monitoringu
```

### Network Architecture

```yaml
# Docker network: whois-lab_labnet
# Subnet: 172.25.0.0/24

IP Allocation:
- 172.25.0.2   # DNS Server (BIND9)
- 172.25.0.3   # WHOIS Server
- 172.25.0.4-9 # Application backends
- 172.25.0.10  # Reverse Proxy (main entry)
- 172.25.0.20-23 # Databases
- 172.25.0.30-33 # Monitoring stack
```

## 🔍 Troubleshooting

### Najczęstsze problemy

#### 1. Kontener nie startuje

```bash
# Sprawdź logi
docker-compose logs <service_name>

# Restart konkretnej usługi
docker-compose restart <service_name>
```

#### 2. Błędy SSL/HTTPS

```bash
# Sprawdź certyfikat
openssl x509 -in nginx/ssl/lab.crt -noout -text

# Restart reverse proxy
docker-compose restart reverse-proxy
```

#### 3. Problemy z DNS

```bash
# Sprawdź czy DNS działa
nslookup jenkins.lab.local 172.25.0.2

# Restart DNS
docker-compose restart dns
```

### Debug Commands

```bash
# Sprawdź wszystkie kontenery
docker ps -a

# Sprawdź sieci Docker
docker network inspect whois-lab_labnet

# Test connectivity między kontenerami
docker exec lab-reverse-proxy ping lab-site1

# Sprawdź resource usage
docker stats --no-stream
```

## 📝 Changelog

### v3.0.0 - Enterprise Edition (2025-08-13)

#### ✨ Nowe funkcje
- **SSL/HTTPS Support** - Pełna implementacja SSL dla wszystkich virtual hostów
- **Database Integration** - PostgreSQL, MySQL, MongoDB, Redis z danymi testowymi
- **Monitoring Stack** - Prometheus, Grafana, Node Exporter, cAdvisor
- **Advanced Testing** - Kompletny test suite dla enterprise funkcji

#### 🔧 Ulepszenia
- HTTP → HTTPS automatyczne przekierowania
- Właściwe certyfikaty SSL wildcard dla *.lab.local
- Real-time monitoring wszystkich usług
- Database schemas z realistic test data
- Enterprise-grade network architecture

### v2.0.0 - Virtual Hosts Lab (2025-08-13)

#### ✨ Nowe funkcje
- **Reverse Proxy** - Nginx jako główny entry point
- **6 Virtual Hosts** - Jenkins, API Gateway, Admin, Blog, Shop, Monitor
- **DNS Integration** - Pełna integracja z BIND9
- **Responsive UI** - HTML dashboards dla każdej usługi

### v1.0.0 - Basic WHOIS Lab (2025-08-10)

#### 🎯 Podstawowe funkcje
- **DNS Server** - BIND9 dla lab.local domain
- **WHOIS Server** - Custom Python implementation
- **Basic Nginx** - 3 simple static sites
- **Docker Compose** - Basic containerization

---

## 📞 Support

### Skrypty pomocnicze
- `./start-lab.sh` - Szybki start z instrukcjami
- `./test-vhosts.sh` - Test podstawowych funkcji
- `./test-enterprise-lab.sh` - Kompletny test enterprise

---

**🚀 Lab Enterprise Virtual Hosts - Complete DevOps Environment**

*Utworzony dla nauki i praktycznych zastosowań DevOps.*
