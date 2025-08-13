#!/bin/bash

echo "🧪 Test Virtual Hosts Lab"
echo "========================="

PROXY_IP="172.25.0.10"

echo -e "\n📋 Testowanie wszystkich virtual hostów...\n"

# Test głównej strony
echo "🏠 Główna strona lab.local:"
curl -s -H "Host: lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"

echo -e "\n🔧 CI/CD Platform (Jenkins):"
echo "jenkins.lab.local:"
curl -s -H "Host: jenkins.lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"
echo "API endpoint /api:"
curl -s -H "Host: ci.lab.local" http://$PROXY_IP/api | jq '.service' || echo "❌ Błąd"

echo -e "\n🚀 API Gateway:"
echo "api.lab.local:"
curl -s -H "Host: api.lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"
echo "Status endpoint:"
curl -s -H "Host: gateway.lab.local" http://$PROXY_IP/api/status | jq '.status' || echo "❌ Błąd"

echo -e "\n👨‍💼 Admin Portal:"
echo "admin.lab.local:"
curl -s -H "Host: admin.lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"
echo "Stats endpoint:"
curl -s -H "Host: panel.lab.local" http://$PROXY_IP/admin/stats | jq '.users' || echo "❌ Błąd"

echo -e "\n📝 Blog Platform:"
echo "blog.lab.local:"
curl -s -H "Host: blog.lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"
echo "Posts API:"
curl -s -H "Host: wordpress.lab.local" http://$PROXY_IP/api/posts | jq '.posts | length' || echo "❌ Błąd"

echo -e "\n🛒 E-commerce Store:"
echo "shop.lab.local:"
curl -s -H "Host: shop.lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"
echo "Products API:"
curl -s -H "Host: store.lab.local" http://$PROXY_IP/api/products | jq '.products | length' || echo "❌ Błąd"

echo -e "\n📊 Monitoring Dashboard:"
echo "monitor.lab.local:"
curl -s -H "Host: monitor.lab.local" http://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Błąd"
echo "Metrics API:"
curl -s -H "Host: grafana.lab.local" http://$PROXY_IP/api/metrics | jq '.cpu' || echo "❌ Błąd"

echo -e "\n✅ Test zakończony!"
echo -e "\n💡 Dodaj do /etc/hosts lub użyj DNS serwera 172.20.0.2"
echo "   Przykład: echo '172.25.0.10 jenkins.lab.local api.lab.local' >> /etc/hosts"
