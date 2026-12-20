#!/data/data/com.termux/files/usr/bin/bash
unset LD_PRELOAD

PC_NOME="192.168.0.10"

SPACEDESK_ATIV="ph.spacedesk.beta/ph.spacedesk.httpwww.spacedesk.SAActivityConnect"
FULLY_ATIV="de.ozerov.fully/de.ozerov.fully.MainActivity"
RELOGIO_ATIV="com.cama.app.huge80sclockPro/com.cama.app.huge80sclockPro.MainActivity"

APP_PC="$FULLY_ATIV"
INTERVALO=5
FALHAS_PARA_DESLIGAR=3

termux-wake-lock

abrir_app() {
  PATH=/system/bin:$PATH LD_LIBRARY_PATH= /system/bin/am start --user 0 -n "$1" -f 0x00020000 >/dev/null 2>&1
}

estado="off"
falhas=0

while true; do
  if ping -c 1 -W 2 "$PC_NOME" >/dev/null 2>&1; then
    falhas=0
    if [ "$estado" = "off" ]; then
      estado="on"
      echo "$(date +%T) PC online, abrindo o app do PC"
      abrir_app "$APP_PC"
    fi
  else
    falhas=$((falhas + 1))
    if [ "$estado" = "on" ] && [ "$falhas" -ge "$FALHAS_PARA_DESLIGAR" ]; then
      estado="off"
      echo "$(date +%T) PC offline, voltando ao relogio"
      abrir_app "$RELOGIO_ATIV"
    fi
  fi
  sleep "$INTERVALO"
done
