#!/bin/bash

echo "🛡️  Security Assessment Script"
echo "=============================="

TARGET=${1:-"dvwa.lab.local"}

echo ""
echo "🎯 Target: $TARGET"
echo ""

echo "1. 🔍 Basic reconnaissance..."
docker exec lab-nmap nmap -sS -sV -O -A $TARGET

echo ""
echo "2. 🕸️  Web application scanning..."
docker exec lab-nikto nikto -h https://$TARGET

echo ""
echo "3. 📁 Directory enumeration..."
docker exec lab-dirb dirb https://$TARGET

echo ""
echo "4. 🔐 SSL/TLS analysis..."
docker exec lab-nmap nmap --script ssl-enum-ciphers -p 443 $TARGET

echo ""
echo "5. 🌐 HTTP headers analysis..."
docker exec lab-kali-tools curl -I https://$TARGET

echo ""
echo "✅ Security assessment complete for $TARGET"
echo ""
echo "📋 Next steps:"
echo "   - Review scan results above"
echo "   - Access target: https://$TARGET"
echo "   - Manual testing with browser"
echo "   - Check DVWA setup at: https://dvwa.lab.local/setup.php"
