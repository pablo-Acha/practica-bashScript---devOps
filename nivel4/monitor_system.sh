#!/bin/bash

# ================== CONFIGURACIÓN ==================
CPU_LIMIT=80
RAM_LIMIT=40
DISK_LIMIT=80

ALERT_LOG="/var/log/alerts.log"
DATE=$(date "+%Y-%m-%d %H:%M:%S")

HIST_LOG="/var/log/metrics_$(date +%Y%m%d).log"

WEBHOOK_URL="https://discord.com/api/webhooks/1439764951572156487/GLNQElguElVvBAYV5mjhAHCOC4Fvjura-nVv5QngWe-IuEd8W-3JdllRzUccH45ZyM8q"

RED="\e[31m"
GREEN="\e[32m"
NC="\e[0m"

sudo touch $ALERT_LOG $HIST_LOG
sudo chown $USER:$USER $ALERT_LOG $HIST_LOG

# ================== OBTENER MÉTRICAS ==================
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
CPU_USAGE=$(printf "%.0f" $CPU_USAGE)   # redondear

RAM_USAGE=$(free | grep Mem | awk '{print ($3/$2) * 100}')
RAM_USAGE=$(printf "%.0f" $RAM_USAGE)

DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')

# ================== MOSTRAR EN TERMINAL ==================
echo -e "----- MÉTRICAS DEL SISTEMA ($DATE) -----"

if [ $CPU_USAGE -ge $CPU_LIMIT ]; then
    echo -e "CPU:  ${RED}$CPU_USAGE% (ALTO)${NC}"
else
    echo -e "CPU:  ${GREEN}$CPU_USAGE% (OK)${NC}"
fi

if [ $RAM_USAGE -ge $RAM_LIMIT ]; then
    echo -e "RAM:  ${RED}$RAM_USAGE% (ALTO)${NC}"
else
    echo -e "RAM:  ${GREEN}$RAM_USAGE% (OK)${NC}"
fi

if [ $DISK_USAGE -ge $DISK_LIMIT ]; then
    echo -e "DISCO: ${RED}$DISK_USAGE% (ALTO)${NC}"
else
    echo -e "DISCO: ${GREEN}$DISK_USAGE% (OK)${NC}"
fi

# ================== GUARDAR HISTÓRICO ==================
echo "$DATE | CPU: $CPU_USAGE% | RAM: $RAM_USAGE% | DISCO: $DISK_USAGE%" >> "$HIST_LOG"

# ================== VERIFICAR ALERTAS ==================
ALERT=false
MESSAGE=""

if [ $CPU_USAGE -ge $CPU_LIMIT ]; then
    ALERT=true
    MESSAGE+="CPU alta ($CPU_USAGE%). "
fi

if [ $RAM_USAGE -ge $RAM_LIMIT ]; then
    ALERT=true
    MESSAGE+="RAM alta ($RAM_USAGE%). "
fi

if [ $DISK_USAGE -ge $DISK_LIMIT ]; then
    ALERT=true
    MESSAGE+="DISCO alto ($DISK_USAGE%). "
fi

# ================== SI HAY ALERTA ==================
if [ "$ALERT" = true ]; then
    echo "$DATE | ALERTA: $MESSAGE" >> "$ALERT_LOG"

    if [ ! -z "$WEBHOOK_URL" ]; then
        curl -X POST -H "Content-Type: application/json" \
            -d "{\"content\": \"⚠️ ALERTA del servidor: $MESSAGE\"}" \
            "$WEBHOOK_URL" > /dev/null 2>&1
    fi
fi
