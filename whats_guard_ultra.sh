#!/data/data/com.termux/files/usr/bin/bash
log="/sdcard/whats_guard_ultra.log"
ssdir="/sdcard/whats_guard_snaps"
mkdir -p "$ssdir"

# check Termux API availability
check_api() {
  for cmd in termux-notification termux-screenshot; do
    command -v $cmd >/dev/null 2>&1 || {
      echo "[!] $cmd not found. Install Termux:API first." | tee -a "$log"
      termux-notification -t "WhatsGuard ERROR" -c "$cmd missing, stopping monitor"
      exit 1
    }
  done
}

check_api

# Colors
RED=$(printf "\033[31m")
YEL=$(printf "\033[33m")
GRN=$(printf "\033[32m")
RST=$(printf "\033[0m")

log_msg() {
  level="$1"; msg="$2"
  ts="$(date "+%F %T")"
  case $level in
    INFO) color="$GRN";;
    WARN) color="$YEL";;
    ALERT) color="$RED";;
    *) color="$RST";;
  esac
  echo -e "[$ts] [$level] $color$msg$RST" | tee -a "$log"
}

notify() {
  termux-notification -t "WhatsGuard $1" -c "$2"
}

notify INFO "Ultra Auto-Defense (Self-Check Edition) started"
log_msg INFO "=== WhatsGuard Ultra (Self-Check Edition) Started ==="

# initial screenshot on startup
snap="$ssdir/startup_$(date "+%F_%H-%M-%S").png"
termux-screenshot "$snap" && log_msg INFO "Startup screenshot saved: $snap"

while true; do
  ts="$(date "+%F_%H-%M-%S")"
  alert=0

  # --- WhatsApp Web ---
  active=$(ss -tnp 2>/dev/null | grep -E "web.whatsapp.com|whatsapp.net" || true)
  if [ -n "$active" ]; then
    log_msg ALERT "WhatsApp Web activity detected!"
    echo "$active" >> $log
    snap="$ssdir/web_alert_$ts.png"
    termux-screenshot "$snap" && log_msg WARN "Screenshot saved: $snap"
    notify ALERT "⚠️ WhatsApp Web active! Screenshot captured."
    alert=1
  fi

  # --- WhatsApp Clones ---
  clones=$(pm list packages 2>/dev/null | grep -i whatsapp | wc -l)
  if [ "$clones" -gt 1 ]; then
    log_msg ALERT "Multiple WhatsApp packages ($clones) detected -> auto-fix"
    notify ALERT "⚠️ Multiple WhatsApp apps detected!"
    for pkg in $(pm list packages | grep -i whatsapp | grep -v "com.whatsapp" | cut -d: -f2); do
      am force-stop "$pkg" 2>/dev/null
      log_msg WARN "Stopped suspicious package: $pkg"
    done
    snap="$ssdir/clone_alert_$ts.png"
    termux-screenshot "$snap" && log_msg WARN "Screenshot saved: $snap"
    alert=1
  fi

  # --- WhatsApp Running ---
  ps -A | grep com.whatsapp >/dev/null 2>&1
  if [ $? -ne 0 ]; then
    log_msg ALERT "WhatsApp not running -> restarting"
    notify ALERT "⚠️ WhatsApp stopped, restarting..."
    monkey -p com.whatsapp -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
    snap="$ssdir/restart_fix_$ts.png"
    termux-screenshot "$snap" && log_msg INFO "Screenshot after restart: $snap"
  else
    log_msg INFO "WhatsApp is running normally"
  fi

  # --- Safe ---
  if [ $alert -eq 0 ]; then
    log_msg INFO "No suspicious activity"
  fi

  sleep 15
done
