#!/data/data/com.termux/files/usr/bin/bash
log="/sdcard/whats_guard_live.txt"

echo "=== WhatsApp Live Monitor Started === $(date)" > $log
termux-notification -t "WhatsGuard" -c "Live Monitor started"

while true; do
  ts="$(date "+%F %T")"

  # فحص نشاط WhatsApp Web
  active=$(ss -tnp 2>/dev/null | grep -E "web.whatsapp.com|whatsapp.net" || true)
  if [ -n "$active" ]; then
    echo "[$ts] ⚠️ WhatsApp Web/Net Activity Detected:" >> $log
    echo "$active" >> $log
    termux-notification -t "WhatsGuard ALERT" -c "WhatsApp Web activity detected at $ts"
  fi

  # فحص نسخ واتساب
  clones=$(pm list packages 2>/dev/null | grep -i whatsapp | wc -l)
  if [ "$clones" -gt 1 ]; then
    echo "[$ts] ⚠️ Multiple WhatsApp packages found ($clones)" >> $log
    termux-notification -t "WhatsGuard ALERT" -c "Multiple WhatsApp apps detected!"
  fi

  # log عادي
  if [ -z "$active" ] && [ "$clones" -le 1 ]; then
    echo "[$ts] OK - No suspicious activity" >> $log
  fi

  sleep 20
done
