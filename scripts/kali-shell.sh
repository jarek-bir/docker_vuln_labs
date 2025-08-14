#!/bin/bash

echo "🔧 Kali Tools Interactive Shell"
echo "================================"

echo ""
echo "🐧 Starting interactive Kali Linux container..."
echo "   Available tools: nmap, nikto, dirb, curl, wget, sqlmap, etc."
echo ""
echo "💡 Example commands:"
echo "   nmap -sS 172.25.0.0/24"
echo "   nikto -h https://dvwa.lab.local"
echo "   sqlmap -u 'https://dvwa.lab.local/vulnerabilities/sqli/?id=1&Submit=Submit#'"
echo "   curl -I https://dvwa.lab.local"
echo ""
echo "🚪 Type 'exit' to return to host shell"
echo ""

# Install additional tools if not present
docker exec -it lab-kali-tools bash -c "
    apt update >/dev/null 2>&1
    apt install -y sqlmap gobuster hydra john metasploit-framework >/dev/null 2>&1
"

# Start interactive shell
docker exec -it lab-kali-tools bash
