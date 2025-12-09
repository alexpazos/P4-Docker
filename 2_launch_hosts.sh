#!/usr/bin/env bash
set -e

echo "[*] Limpiando hosts previos..."
docker rm -f h1 h2 2>/dev/null || true

echo "[*] Lanzando host h1 (10.0.0.15)..."
docker run -d --rm \
  --name h1 \
  --network p4net \
  --ip 10.0.0.15 \
  --cap-add=NET_ADMIN \
  --privileged \
  ubuntu:latest \
  sleep infinity

echo "[*] Lanzando host h2 (10.0.0.16)..."
docker run -d --rm \
  --name h2 \
  --network p4net \
  --ip 10.0.0.16 \
  --cap-add=NET_ADMIN \
  --privileged \
  ubuntu:latest \
  sleep infinity

echo "[+] Hosts desplegados correctamente:"
echo "    h1: 10.0.0.15 (MAC: $(docker exec h1 cat /sys/class/net/eth0/address))"
echo "    h2: 10.0.0.16 (MAC: $(docker exec h2 cat /sys/class/net/eth0/address))"
echo ""
echo "[+] Para acceder a los hosts:"
echo "    docker exec -it h1 bash"
echo "    docker exec -it h2 bash"