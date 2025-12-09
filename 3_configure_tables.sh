#!/usr/bin/env bash
set -e

echo "[*] Obteniendo direcciones MAC de los hosts..."
MAC_H1=$(docker exec h1 cat /sys/class/net/eth0/address)
MAC_H2=$(docker exec h2 cat /sys/class/net/eth0/address)

echo "    h1 MAC: $MAC_H1"
echo "    h2 MAC: $MAC_H2"
echo ""

echo "[*] Configurando tabla ipv4_lpm en el switch P4..."

# Crear archivo de comandos temporal
cat > /tmp/p4_commands.txt <<EOF
show_tables
table_add MyIngress.ipv4_lpm MyIngress.ipv4_forward 10.0.0.15/32 => $MAC_H1 0
table_add MyIngress.ipv4_lpm MyIngress.ipv4_forward 10.0.0.16/32 => $MAC_H2 0
table_dump MyIngress.ipv4_lpm
EOF

echo "[*] Enviando comandos al switch..."
docker exec -i s1 simple_switch_CLI --thrift-port 9090 < /tmp/p4_commands.txt

echo ""
echo "[+] Configuracion completada!"
echo "[+] Tabla ipv4_lpm configurada con 2 entradas:"
echo "    10.0.0.15/32 => MAC: $MAC_H1, puerto: 0"
echo "    10.0.0.16/32 => MAC: $MAC_H2, puerto: 0"
echo ""
echo "[+] Para probar la conectividad:"
echo "    docker exec h1 ping -c 3 10.0.0.16"
echo "    docker exec h2 ping -c 3 10.0.0.15"

# Limpiar
rm -f /tmp/p4_commands.txt