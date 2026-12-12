#!/bin/bash
set -e

pkill -f "port_fwd_8095_8097_ui.py" 2>/dev/null || true
pkill -f "open_8095_8097.py" 2>/dev/null || true

cat <<'PYEOF' > /tmp/port_fwd_8095_8097_ui.py
import socket
import threading

ROUTES = {
8095: ("127.0.0.1", 8000),
8096: ("127.0.0.1", 80),
8097: ("127.0.0.1", 8000),
}

def relay(src, dst):
try:
    while True:
        data = src.recv(4096)
        if not data:
            break
        dst.sendall(data)
except OSError:
    pass
finally:
    for s in (src, dst):
        try:
            s.close()
        except OSError:
            pass

def handle_client(conn, target):
try:
    upstream = socket.create_connection(target, timeout=5)
except OSError:
    conn.close()
    return
threading.Thread(target=relay, args=(conn, upstream), daemon=True).start()
threading.Thread(target=relay, args=(upstream, conn), daemon=True).start()

def serve(port, target):
srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", port))
srv.listen(64)
while True:
    conn, _ = srv.accept()
    threading.Thread(target=handle_client, args=(conn, target), daemon=True).start()

for p, tgt in ROUTES.items():
threading.Thread(target=serve, args=(p, tgt), daemon=True).start()

threading.Event().wait()
PYEOF

nohup python3 -u /tmp/port_fwd_8095_8097_ui.py >/tmp/port_fwd_8095_8097_ui.log 2>&1 &
sleep 1
ss -tlnp | grep -E "8095|8096|8097"
