#!/bin/bash

REPO_URL="https://github.com/pablo-Acha/clash-of-clan.git"
APP_DIR="/var/www/clash-app"
LOG_FILE="/home/pablo/Escritorio/cosas/devOPs/practicaBashScript/nivel3/deploy.log"
DATE=$(date "+%Y-%m-%d %H:%M:%S")

WEBHOOK_URL="https://discord.com/api/webhooks/1439764951572156487/GLNQElguElVvBAYV5mjhAHCOC4Fvjura-nVv5QngWe-IuEd8W-3JdllRzUccH45ZyM8q"

echo "===== Despliegue iniciado: $DATE =====" >> "$LOG_FILE"

if [ ! -d "$APP_DIR/.git" ]; then
    echo "[INFO] Repositorio no detectado. Clonando..." >> "$LOG_FILE"
    git clone "$REPO_URL" "$APP_DIR" >> "$LOG_FILE" 2>&1

    if [ $? -ne 0 ]; then
        echo "[ERROR] Falló la clonación del repositorio." >> "$LOG_FILE"
        if [ ! -z "$WEBHOOK_URL" ]; then
            curl -X POST -H "Content-Type: application/json" \
            -d "{\"content\": \"❌ Falló la clonación del repositorio en el despliegue\"}" \
            "$WEBHOOK_URL"
        fi
        exit 1
    fi
else
    echo "[INFO] Actualizando con git pull..." >> "$LOG_FILE"
    cd "$APP_DIR"
    git pull >> "$LOG_FILE" 2>&1

    if [ $? -ne 0 ]; then
        echo "[ERROR] Falló git pull." >> "$LOG_FILE"
        if [ ! -z "$WEBHOOK_URL" ]; then
            curl -X POST -H "Content-Type: application/json" \
            -d "{\"content\": \"❌ Falló git pull en el despliegue\"}" \
            "$WEBHOOK_URL"
        fi
        exit 1
    fi
fi

echo "[INFO] Reiniciando servicio..." >> "$LOG_FILE"

 sudo systemctl restart nginx >> "$LOG_FILE" 2>&1

if [ $? -ne 0 ]; then
    echo "[ERROR] Falló el reinicio del servicio." >> "$LOG_FILE"
    if [ ! -z "$WEBHOOK_URL" ]; then
        curl -X POST -H "Content-Type: application/json" \
        -d "{\"content\": \"❌ Falló el reinicio del servicio durante el despliegue\"}" \
        "$WEBHOOK_URL"
    fi
    exit 1
fi

echo "[OK] Despliegue completado correctamente." >> "$LOG_FILE"

# Notificación opcional
if [ ! -z "$WEBHOOK_URL" ]; then
    curl -X POST -H "Content-Type: application/json" \
    -d "{\"content\": \"🚀 Nuevo despliegue realizado con éxito en el servidor.\"}" \
    "$WEBHOOK_URL"
fi

echo "===== Fin del despliegue =====" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
