#!/bin/bash

if [ -z "$1" ]; then
  echo "Uso: ./check_service.sh <servicio>"
  exit 1
fi

SERVICIO=$1
STATUS=$(systemctl is-active $SERVICIO)

FECHA=$(date "+%Y-%m-%d %H:%M:%S")

if [ "$STATUS" == "active" ]; then
  echo "$FECHA - $SERVICIO está activo"
  echo "$FECHA - $SERVICIO : ACTIVE" >> service_status.log
else
  echo "$FECHA - ALERTA: $SERVICIO NO está activo!"
  echo "$FECHA - $SERVICIO : INACTIVE" >> service_status.log

  echo "El servicio $SERVICIO está inactivo" | mail -s "Alerta servicio caído" pabloate901@gmail.com

fi
