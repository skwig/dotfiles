readonly REQUEST_LIFETIME_SECONDS=15

parse_seconds() {
  local digits="$1"
  # Validate before doing Bash arithmetic. The 10# prefix keeps leading zeros decimal.
  [[ "$digits" =~ ^[0-9]{1,10}$ ]] || return 1
  printf '%s\n' "$((10#$digits))"
}

read_uptime_seconds() {
  local uptime
  # /proc/uptime starts with seconds since boot, including a fractional part.
  read -r uptime _ < "$DESKTOP_LOGIN_UPTIME_FILE" || return 1
  parse_seconds "${uptime%%.*}"
}
