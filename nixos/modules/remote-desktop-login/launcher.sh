read_request_deadline() {
  local file="$1" deadline
  IFS= read -r deadline < "$file" || return 1
  # Require exactly one line; Bash read alone can skip NULs and extra lines.
  cmp -s "$file" <(printf '%s\n' "$deadline") || return 1
  parse_seconds "$deadline"
}

deadline_is_fresh() {
  local deadline_seconds="$1" now_seconds seconds_remaining
  now_seconds=$(read_uptime_seconds) || return 1
  seconds_remaining=$((deadline_seconds - now_seconds))
  (( seconds_remaining > 0 )) || return 1
  (( seconds_remaining <= REQUEST_LIFETIME_SECONDS ))
}

config_file="$NORMAL_CONFIG"
request_file="$DESKTOP_LOGIN_STATE_DIR/request"

if [[ -f "$request_file" ]]; then
  deadline_seconds=$(read_request_deadline "$request_file") || deadline_seconds=""
  # Consume even invalid requests, and check expiry only after deletion.
  rm -f "$request_file"

  if [[ -n "$deadline_seconds" ]] && deadline_is_fresh "$deadline_seconds"; then
    rm -f "$DESKTOP_LOGIN_STATE_DIR/used"
    config_file="$REMOTE_CONFIG"
  fi
fi

exec "$GREETD" --config "$config_file"
