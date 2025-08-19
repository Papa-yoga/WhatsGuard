#!/data/data/com.termux/files/usr/bin/bash
log="/sdcard/whats_guard_report.txt"
echo "=== WhatsApp Security Check (No-ADB edition) ===" > $log

echo "[*] Checking installed WhatsApp packages..." >> $log
pm list packages 2>/dev/null | grep -i whatsapp >> $log || echo "pm not available" >> $log

echo "[*] Checking internet connections for WhatsApp Web..." >> $log
ss -tnp 2>/dev/null | grep -E "web.whatsapp.com|whatsapp.net" >> $log || echo "No active web sessions found" >> $log

echo "[*] Listing running processes related to WhatsApp..." >> $log
ps -A | grep whatsapp >> $log || echo "No WhatsApp process detected" >> $log

termux-notification -t "WhatsGuard" -c "Report saved: $log"
