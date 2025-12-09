#!/usr/bin/env bash
set -e

echo "[*] Limpiando contenedor previo del switch..."
docker rm -f s1 2>/dev/null || true

echo "[*] Creando red bridge para conectar hosts y switch..."
docker network rm p4net 2>/dev/null || true
docker network create --subnet=10.0.0.0/24 p4net

echo "[*] Lanzando switch P4 en background..."
docker run -d --rm \
  --name s1 \
  --network p4net \
  --ip 10.0.0.254 \
  --privileged \
  --cap-add=NET_ADMIN \
  -v $(pwd)/basic.json:/p4app/basic.json \
  p4lang/behavioral-model \
  simple_switch -i 0@eth0 --thrift-port 9090 --log-console /p4app/basic.json

echo "[+] Esperando a que el switch arranque..."
sleep 3

echo "[+] Switch P4 arrancado correctamente"
echo "[+] Para ver logs: docker logs -f s1"
echo "[+] Para conectarte al CLI:"
echo "    docker exec -it s1 simple_switch_CLI --thrift-port 9090"