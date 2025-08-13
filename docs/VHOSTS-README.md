# 🌐 Virtual Hosts Testing Lab

Rozbudowany lab do testowania virtual hostów (vhosts) z wieloma usługami symulującymi rzeczywiste środowisko.

## 🏗️ Architektura

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│  DNS Server     │    │  Reverse Proxy   │    │  Backend Sites  │
│  172.20.0.2:53  │◄──►│  172.20.0.10:80  │◄──►│  172.20.0.4-9   │
│  (BIND9)        │    │  (Nginx)         │    │  (Nginx)        │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 🚀 Uruchomienie

```bash
# Budowanie i uruchomienie wszystkich usług
docker-compose up -d

# Sprawdzenie statusu
docker-compose ps

# Logowanie (opcjonalne)
docker-compose logs -f reverse-proxy
```

## 🎯 Virtual Hosty

### 1. 🔧 CI/CD Platform (Jenkins-like)
- **Domeny:** `jenkins.lab.local`, `ci.lab.local`, `site1.lab.local`
- **Backend:** 172.20.0.4
- **Funkcje:** Dashboard buildów, API statusu

### 2. 🚀 API Gateway  
- **Domeny:** `api.lab.local`, `gateway.lab.local`, `site2.lab.local`
- **Backend:** 172.20.0.5
- **Endpointy:** `/api/status`, `/api/users`

### 3. 👨‍💼 Admin Portal
- **Domeny:** `admin.lab.local`, `panel.lab.local`, `site3.lab.local`
- **Backend:** 172.20.0.6
- **Funkcje:** Dashboard systemu, statystyki

### 4. 📝 Blog Platform
- **Domeny:** `blog.lab.local`, `wordpress.lab.local`
- **Backend:** 172.20.0.7
- **API:** `/api/posts`

### 5. 🛒 E-commerce Store
- **Domeny:** `shop.lab.local`, `store.lab.local`, `ecommerce.lab.local`
- **Backend:** 172.20.0.8
- **API:** `/api/products`, `/api/cart`

### 6. 📊 Monitoring Dashboard
- **Domeny:** `monitor.lab.local`, `grafana.lab.local`, `metrics.lab.local`
- **Backend:** 172.20.0.9
- **API:** `/api/metrics`

## 🧪 Testowanie

### Opcja 1: Konfiguracja DNS
```bash
# Użyj DNS serwera laba
echo "nameserver 172.20.0.2" | sudo tee /etc/resolv.conf.backup
sudo cp /etc/resolv.conf.backup /etc/resolv.conf
```

### Opcja 2: Edycja /etc/hosts
```bash
# Dodaj wpisy do /etc/hosts
sudo tee -a /etc/hosts << EOF
172.20.0.10 lab.local www.lab.local
172.20.0.10 jenkins.lab.local ci.lab.local site1.lab.local
172.20.0.10 api.lab.local gateway.lab.local site2.lab.local
172.20.0.10 admin.lab.local panel.lab.local site3.lab.local
172.20.0.10 blog.lab.local wordpress.lab.local
172.20.0.10 shop.lab.local store.lab.local ecommerce.lab.local
172.20.0.10 monitor.lab.local grafana.lab.local metrics.lab.local
EOF
```

### Opcja 3: Curl z nagłówkami Host
```bash
curl -H "Host: jenkins.lab.local" http://172.20.0.10
curl -H "Host: api.lab.local" http://172.20.0.10/api/status
curl -H "Host: shop.lab.local" http://172.20.0.10
```

### Automatyczny test
```bash
# Uruchom skrypt testowy
./test-vhosts.sh
```

## 🌍 Przykłady użycia w przeglądarce

Po skonfigurowaniu DNS lub /etc/hosts:

- http://lab.local - Główna strona z przeglądem
- http://jenkins.lab.local - Dashboard CI/CD
- http://api.lab.local - API Gateway
- http://admin.lab.local - Panel administracyjny
- http://blog.lab.local - Platforma blogowa
- http://shop.lab.local - Sklep internetowy
- http://monitor.lab.local - Dashboard monitoringu

## 🔍 Debugowanie

### Sprawdzanie konfiguracji
```bash
# Test konfiguracji reverse proxy
docker exec lab-reverse-proxy nginx -t

# Sprawdzenie logów
docker-compose logs reverse-proxy
docker-compose logs dns

# Bezpośredni dostęp do backend serwisów
curl http://172.20.0.4  # site1 direct
curl http://172.20.0.5  # site2 direct
```

### DNS Testing
```bash
# Test DNS
nslookup jenkins.lab.local 172.20.0.2
dig @172.20.0.2 api.lab.local

# Lista wszystkich rekordów
dig @172.20.0.2 lab.local ANY
```

## 📊 Monitorowanie

```bash
# Statystyki kontenerów
docker stats

# Sprawdzenie sieci
docker network inspect whois-lab_labnet

# Logi w czasie rzeczywistym
docker-compose logs -f --tail=50
```

## 🛠️ Rozszerzenia

### Dodanie nowego virtual hosta

1. Utwórz plik konfiguracji: `nginx/newservice.conf`
2. Dodaj usługę do `docker-compose.yml`
3. Dodaj wpisy DNS w `dns/db.lab.local`
4. Dodaj konfigurację w `nginx/reverse-proxy.conf`
5. Przebuduj: `docker-compose up -d --build`

### HTTPS Support
```bash
# Generowanie certyfikatów self-signed
mkdir -p nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/ssl/lab.key -out nginx/ssl/lab.crt \
  -subj "/CN=*.lab.local"
```

## 🚫 Troubleshooting

### Problemy z DNS
- Sprawdź czy port 53 nie jest zajęty: `sudo netstat -tulpn | grep :53`
- Restart DNS: `docker-compose restart dns`

### Problemy z Proxy
- Sprawdź logi: `docker-compose logs reverse-proxy`
- Test konfiguracji: `docker exec lab-reverse-proxy nginx -t`

### Problemy z siecią
- Sprawdź routing: `docker network ls`
- Reset sieci: `docker-compose down && docker-compose up -d`

## 📝 Notatki

- Sieć: 172.20.0.0/24
- DNS Server: 172.20.0.2:53
- Reverse Proxy: 172.20.0.10:80
- WHOIS Server: 172.20.0.3:43
- Backend Services: 172.20.0.4-9


sudo tee -a /etc/hosts << EOF
172.25.0.10 lab.local www.lab.local
172.25.0.10 jenkins.lab.local ci.lab.local
172.25.0.10 api.lab.local gateway.lab.local
172.25.0.10 admin.lab.local panel.lab.local
172.25.0.10 blog.lab.local wordpress.lab.local
172.25.0.10 shop.lab.local store.lab.local
172.25.0.10 monitor.lab.local grafana.lab.local
EOF

# Uruchomienie
docker-compose up -d

# Zatrzymanie (zachowuje kontenery)
docker-compose stop

# Zatrzymanie i usunięcie (to co właśnie zrobiłeś)
docker-compose down

# Restart
docker-compose restart

# Sprawdzenie statusu
docker-compose ps

# Logowanie
docker-compose logs -f

