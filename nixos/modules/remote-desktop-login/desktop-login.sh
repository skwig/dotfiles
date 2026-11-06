die() {
  printf '%s\n' "$1" >&2
  exit 1
}

lock_login_requests() {
  umask 077
  install -d -m 0700 "$DESKTOP_LOGIN_STATE_DIR"
  # Keep the lock open on fd 9 until this script exits.
  exec 9>"$DESKTOP_LOGIN_STATE_DIR/lock"
  flock -n 9 || die "Another desktop-login request is running."
}

require_no_graphical_session() {
  local sessions session session_class session_type
  sessions=$(loginctl list-sessions --no-legend --no-pager) ||
    die "Cannot enumerate sessions; refusing to restart greetd."

  while read -r session _; do
    [[ -n "$session" ]] || continue

    session_class=$(loginctl show-session "$session" --property=Class --value --no-pager) ||
      die "Cannot inspect class of session $session; refusing to restart greetd."
    [[ -n "$session_class" ]] ||
      die "Cannot inspect class of session $session; refusing to restart greetd."
    # The greeter can report Wayland, but it isn't a logged-in desktop.
    [[ "$session_class" == greeter ]] && continue

    session_type=$(loginctl show-session "$session" --property=Type --value --no-pager) ||
      die "Cannot inspect session $session; refusing to restart greetd."
    case "$session_type" in
      wayland|x11) die "A graphical session already exists; refusing to restart greetd." ;;
      tty|unspecified) ;;
      *) die "Unknown type for session $session; refusing to restart greetd." ;;
    esac
  done <<< "$sessions"
}

publish_login_request() {
  local now_seconds deadline_seconds
  now_seconds=$(read_uptime_seconds) || die "Cannot determine request expiry."
  deadline_seconds=$((now_seconds + REQUEST_LIFETIME_SECONDS))

  trap 'rm -f "$pending_file"' EXIT
  trap 'rm -f "$request_file"; exit 1' HUP INT TERM

  # Rename only after the complete request is written.
  printf '%s\n' "$deadline_seconds" > "$pending_file"
  mv -f "$pending_file" "$request_file"
}

argument_count=$#
if [[ "$argument_count" -ne 0 ]]; then
  die "Usage: sudo desktop-login"
fi

root_user_id=0
if [[ "$(id -u)" != "$root_user_id" ]]; then
  die "Run this using sudo."
fi

request_file="$DESKTOP_LOGIN_STATE_DIR/request"
pending_file="$DESKTOP_LOGIN_STATE_DIR/request.tmp"

lock_login_requests
require_no_graphical_session
publish_login_request

if ! systemctl restart greetd.service; then
  rm -f "$request_file"
  die "Failed to restart greetd."
fi

echo "Login requested. Check greetd/Sunshine if streaming is unavailable."
