#!/usr/bin/env bash

echo "[*] Deteniendo y eliminando todos los contenedores..."
docker rm -f s1 h1 h2 2>/dev/null || true

echo "[*] Eliminando red p4net..."
docker network rm p4net 2>/dev/null || true

echo "[+] Limpieza completada"