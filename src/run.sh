#!/usr/bin/env bash

#download server
download_server.sh

#Print server java version
echo "SERVER JAVA VERSION: $(/app/jre64/bin/java --version)"

# Create a FIFO pipe for server standard input
PIPE="/tmp/pz_stdin"
rm -f "$PIPE"
mkfifo "$PIPE"

# Run server with input piped from FIFO in background
tail -f "$PIPE" | /app/start-server.sh \
    -servername ${SERVER_NAME:-server} \
    -adminusername ${ADMIN_USERNAME:-admin} \
    -adminpassword ${ADMIN_PASSWORD:-$(head -c 16 /dev/urandom | base64 | tr -dc 'a-zA-Z0-9')} &

SERVER_PID=$!

# Graceful shutdown handler
stop_server() {
    echo "[INFO] Guardado automatico activado por apagado del contenedor..."
    echo "save" > "$PIPE"
    sleep 2
    echo "quit" > "$PIPE"
    wait "$SERVER_PID" 2>/dev/null
    echo "[INFO] Servidor guardado y cerrado correctamente."
    rm -f "$PIPE"
    exit 0
}

trap stop_server SIGTERM SIGINT

wait "$SERVER_PID" 2>/dev/null

