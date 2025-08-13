#!/bin/bash

echo "🚀 Enterprise Virtual Hosts Lab with WordPress - Quick Start"
echo "============================================================="

echo "1. 🏗️  Starting the lab..."
docker-compose up -d

echo ""
echo "2. ⏳ Waiting for services to start..."
sleep 10

echo ""
echo "3. 🧪 Checking service status..."
docker-compose ps

echo ""
echo "4. 🌐 Testing virtual hosts..."
echo ""

# Test main page
echo "🏠 Main page (http://172.25.0.10):"
echo "   or use: curl -H 'Host: lab.local' http://172.25.0.10"

echo ""
echo "📋 List of all virtual hosts:"
echo "   🔧 CI/CD:     jenkins.lab.local, ci.lab.local"
echo "   🚀 API:       api.lab.local, gateway.lab.local"  
echo "   👨‍💼 Admin:     admin.lab.local, panel.lab.local"
echo "   📝 Blog:      blog.lab.local"
echo "   🛒 Shop:      shop.lab.local, store.lab.local"
echo "   📊 Monitor:   monitor.lab.local, grafana.lab.local"
echo "   🎯 WordPress: wp.lab.local, wordpress.lab.local, cms.lab.local"

echo ""
echo "🔧 DNS/Hosts configuration:"
echo "   Option 1: Use DNS server 172.25.0.2"
echo "   Option 2: Add to /etc/hosts:"
echo "            172.25.0.10 jenkins.lab.local api.lab.local admin.lab.local"
echo "            172.25.0.10 blog.lab.local shop.lab.local monitor.lab.local"
echo "            172.25.0.10 wp.lab.local wordpress.lab.local cms.lab.local"

echo ""
echo "🧪 Automated testing:"
echo "   ./test-enterprise-lab.sh"

echo ""
echo "🌐 Browser access:"
echo "   https://jenkins.lab.local  (after DNS/hosts configuration)"
echo "   https://wp.lab.local       (WordPress setup)"

echo ""
echo "🎯 WordPress Setup:"
echo "   1. Visit https://wp.lab.local"
echo "   2. Database: wordpress"
echo "   3. Username: wpuser"
echo "   4. Password: wppass123"
echo "   5. Host: lab-mysql"

echo ""
echo "✅ Lab ready for testing virtual hosts and WordPress!"
