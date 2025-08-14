#!/bin/bash

echo "🕷️  Network Reconnaissance Script"
echo "================================="

echo ""
echo "1. 🌐 Discovering active hosts..."
docker exec lab-nmap nmap -sn 172.25.0.0/24

echo ""
echo "2. 🔍 Port scanning main targets..."
echo ""
echo "📍 Scanning reverse proxy (172.25.0.10):"
docker exec lab-nmap nmap -sS -O 172.25.0.10

echo ""
echo "📍 Scanning DVWA (172.25.0.40):"
docker exec lab-nmap nmap -sS -sV 172.25.0.40

echo ""
echo "📍 Scanning MySQL (172.25.0.22):"
docker exec lab-nmap nmap -sS -sV -p 3306 172.25.0.22

echo ""
echo "📍 Scanning Grafana (172.25.0.31):"
docker exec lab-nmap nmap -sS -sV -p 3000 172.25.0.31

echo ""
echo "3. 🕸️  Web vulnerability scanning..."
echo ""
echo "📍 OWASP ZAP scan on DVWA:"
docker exec lab-web-scanner zap-baseline.py -t http://172.25.0.40

echo ""
echo "📍 Directory enumeration on DVWA (using curl):"
docker exec lab-security-tools curl -I http://172.25.0.40
docker exec lab-security-tools curl -I http://172.25.0.40/login.php
docker exec lab-security-tools curl -I http://172.25.0.40/setup.php

echo ""
echo "✅ Reconnaissance complete!"
echo ""
echo "💡 Tips:"
echo "   - Access DVWA: https://dvwa.lab.local"
echo "   - Run individual scans: docker exec lab-nmap nmap [options] [target]"
echo "   - Web vulnerability scan: docker exec lab-web-scanner zap-baseline.py -t [target]"
echo "   - Security tools: docker exec -it lab-security-tools bash"
