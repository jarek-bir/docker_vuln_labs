#!/bin/bash

echo "🧪 Enterprise Virtual Hosts Lab with WordPress - Complete Test Suite"
echo "====================================================================="

PROXY_IP="172.25.0.10"

echo -e "\n🔐 Testing HTTPS Support..."
echo "HTTPS Jenkins (SSL):"
curl -k -H "Host: jenkins.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ HTTPS Error"

echo -e "\n🌐 Testing HTTP to HTTPS redirect..."
echo "HTTP to HTTPS redirect test:"
curl -s -I -H "Host: api.lab.local" http://$PROXY_IP | grep -i location || echo "❌ No redirect"

echo -e "\n📊 Testing Monitoring Stack..."
echo "Prometheus (9090):"
curl -s http://172.25.0.30:9090/api/v1/label/__name__/values | head -c 100 || echo "❌ Prometheus Error"

echo -e "\nGrafana (3000):"
curl -s http://172.25.0.31:3000/api/health | grep '"database":"ok"' || echo "❌ Grafana Error"

echo -e "\nNode Exporter (9100):"
curl -s http://172.25.0.32:9100/metrics | grep "node_cpu_seconds_total" | head -1 || echo "❌ Node Exporter Error"

echo -e "\n🗄️ Testing Database Connections..."
echo "PostgreSQL (5432):"
docker exec lab-postgres pg_isready -U labuser -d labdb || echo "❌ PostgreSQL Error"

echo -e "\nMySQL (3306):"
docker exec lab-mysql mysqladmin ping -h localhost -u root -prootpass123 || echo "❌ MySQL Error"

echo -e "\nWordPress Database (MySQL):"
docker exec lab-mysql mysql -u wpuser -pwppass123 -e "SELECT COUNT(*) as 'WordPress DB Ready' FROM information_schema.schemata WHERE schema_name = 'wordpress';" || echo "❌ WordPress DB Error"

echo -e "\nRedis (6379):"
docker exec lab-redis redis-cli -a redispass123 ping || echo "❌ Redis Error"

echo -e "\nMongoDB (27017):"
docker exec lab-mongodb mongosh --quiet --eval "db.adminCommand('ping')" || echo "❌ MongoDB Error"

echo -e "\n🌐 Testing All Virtual Hosts (HTTPS)..."

echo -e "\n🔧 CI/CD Platform (Jenkins):"
curl -k -s -H "Host: jenkins.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Error"

echo -e "\n🚀 API Gateway:"
curl -k -s -H "Host: api.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Error"

echo -e "\n👨‍💼 Admin Portal:"
curl -k -s -H "Host: admin.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Error"

echo -e "\n📝 Blog Platform:"
curl -k -s -H "Host: blog.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Error"

echo -e "\n🛒 E-commerce Store:"
curl -k -s -H "Host: shop.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Error"

echo -e "\n📊 Monitoring Dashboard:"
curl -k -s -H "Host: monitor.lab.local" https://$PROXY_IP | grep -o '<title>.*</title>' || echo "❌ Error"

echo -e "\n🎯 WordPress CMS:"
curl -k -s -H "Host: wp.lab.local" https://$PROXY_IP | grep -i "WordPress\|wp-" | head -1 || echo "❌ WordPress Error"

echo -e "\n🔗 Testing API Endpoints..."
echo "API Status endpoint:"
curl -k -s -H "Host: api.lab.local" https://$PROXY_IP/api/status | jq '.status' || echo "❌ API Error"

echo -e "\nAdmin Stats endpoint:"
curl -k -s -H "Host: admin.lab.local" https://$PROXY_IP/admin/stats | jq '.users' || echo "❌ Admin API Error"

echo -e "\n✅ Enterprise Lab with WordPress Test Complete!"
echo -e "\n📋 Service URLs:"
echo "🌐 Main Lab Page:     https://172.25.0.10 (or https://lab.local)"
echo "🎯 WordPress:         https://172.25.0.10 (Host: wp.lab.local) or https://wp.lab.local"
echo "🎯 WordPress Admin:   https://wp.lab.local/wp-admin"
echo "📊 Prometheus:        http://172.25.0.30:9090"
echo "📈 Grafana:           http://172.25.0.31:3000 (admin/grafana123)"
echo "🖥️  cAdvisor:          http://172.25.0.33:8080"
echo "📊 Node Exporter:     http://172.25.0.32:9100"
echo ""
echo "🗄️ Database Access:"
echo "🐘 PostgreSQL:        172.25.0.20:5432 (labuser/labpass123)"
echo "🐬 MySQL:             172.25.0.22:3306 (shopuser/shoppass123)"
echo "🎯 WordPress MySQL:   172.25.0.22:3306 (wpuser/wppass123 - wordpress db)"
echo "📮 Redis:             172.25.0.21:6379 (password: redispass123)"
echo "🍃 MongoDB:           172.25.0.23:27017 (mongoadmin/mongopass123)"
echo ""
echo "💡 Add to /etc/hosts for browser access:"
echo "   172.25.0.10 lab.local jenkins.lab.local api.lab.local"
echo "   172.25.0.10 admin.lab.local blog.lab.local shop.lab.local monitor.lab.local"
echo "   172.25.0.10 wp.lab.local wordpress.lab.local cms.lab.local"
