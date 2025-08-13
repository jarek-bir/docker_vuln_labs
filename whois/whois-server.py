import socket

data = {
    "site1.lab.local": "Domain Name: SITE1.LAB.LOCAL\nRegistrant: Alice Corp\n",
    "site2.lab.local": "Domain Name: SITE2.LAB.LOCAL\nRegistrant: Bob Inc\n",
    "site3.lab.local": "Domain Name: SITE3.LAB.LOCAL\nRegistrant: Carol Ltd\n",
}

s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 43))
s.listen(5)

print("WHOIS server running...")
while True:
    conn, addr = s.accept()
    try:
        query = conn.recv(1024).decode(errors="ignore").strip().lower()
        response = data.get(query, f"No match for {query}\n")
        conn.send(response.encode())
    finally:
        conn.close()
