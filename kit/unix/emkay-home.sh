#!/usr/bin/env bash
# Emkay Home on a Mac or a Linux PC – the launcher behind
# "Start Emkay Home.command" / "Stop Emkay Home.command" (macOS) and
# start-linux.sh / stop-linux.sh.
#
#   emkay-home.sh start | stop
#
# macOS: the house runs in a small Linux VM made with Lima (github.com/lima-vm,
#   Apple's own virtualization): Lima is fetched once into
#   ~/Library/Application Support/Emkay Home, the VM is a Debian 13 with ports
#   80, 443 and 8500 forwarded to this Mac's own address, and Emkay Home's
#   installer runs in it the first time. The VM keeps running when this
#   window closes; "Stop" stops it.
# Linux: no VM needed – Emkay Home's own installer, as the one line on
#   emkay.ai, and the emkay-home command it leaves behind.
set -uo pipefail
DO="${1:-start}"
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REF="${EMKAY_HOME_REF:-main}"
INSTALLER="https://raw.githubusercontent.com/emkay-voice/emkay-home/$REF/install/home.sh"

# --- texts (kit/texts.txt, as the Windows launcher) ----------------------------
if [ "$(uname)" = Darwin ]; then
  LANG_WANT=$(defaults read -g AppleLanguages 2>/dev/null | sed -n '2s/[^A-Za-z-]//gp')
fi
LANG_WANT=$(printf '%s' "${LANG_WANT:-${LANG:-en}}" | sed 's/[.@].*//; s/_/-/' | tr 'A-Z' 'a-z')
say() {
  local t
  for l in "$LANG_WANT" "${LANG_WANT%%-*}" en; do
    t=$(awk -F'|' -v l="$l" -v k="$1" '$1 == l && $2 == k { sub(/^[^|]*\|[^|]*\|/, ""); print; exit }' "$KIT/texts.txt")
    [ -n "$t" ] && { printf '%s' "${t//\{0\}/${2:-}}"; return; }
  done
  printf '%s' "$1"
}
C_ACCENT=$'\e[38;5;39m'; C_DIM=$'\e[38;5;245m'; C_BAD=$'\e[38;5;203m'; C_OFF=$'\e[0m'
line() { printf '  %s\n' "$*"; }
done_() { printf '\n'; [ -t 0 ] && read -r -p "  $(say close) " _; exit "${1:-0}"; }
fail() { printf '\n  %s! %s%s\n' "$C_BAD" "$(say failed "$LOG")" "$C_OFF"; done_ 1; }
wait_house() {   # the house answers on this machine
  for _ in $(seq 1 120); do curl -fsS -m 3 -o /dev/null http://127.0.0.1/api/info && return 0; sleep 2; done
  return 1
}
show() {
  local url="http://$1/"
  printf '\n'; line "$(say running)"; printf '\n      %s%s%s\n\n' "$C_ACCENT" "$url" "$C_OFF"
  line "$C_DIM$(say awake)$C_OFF"
  if command -v open > /dev/null; then open "$url"; elif command -v xdg-open > /dev/null; then xdg-open "$url" > /dev/null 2>&1 & fi
}

printf '\033]0;Emkay Home\007\n'; line "$C_ACCENT$(say hello)$C_OFF"; printf '\n'

# --- Linux -------------------------------------------------------------------------
if [ "$(uname)" = Linux ]; then
  LOG=/tmp/emkay-home-install.log
  if [ "$DO" = stop ]; then
    command -v emkay-home > /dev/null || { line "$(say not_here)"; done_; }
    emkay-home stop && line "$(say stopped)"; done_
  fi
  if command -v emkay-home > /dev/null; then emkay-home start > /dev/null 2>&1
  else
    line "$(say setting_up)"; printf '\n'
    curl -fsSL "$INSTALLER" | EMKAY_HOME_REF="$REF" bash || fail
  fi
  line "$(say starting)"; wait_house || fail
  show "$(hostname -I 2>/dev/null | awk '{print $1}')"; done_
fi

# --- macOS ---------------------------------------------------------------------------
[ "$(uname)" = Darwin ] || { line "?"; done_ 1; }
DATA="$HOME/Library/Application Support/Emkay Home"
LOG="$DATA/emkay-home.log"
export LIMA_HOME="$DATA/vms"
LIMACTL="$DATA/lima/bin/limactl"
mkdir -p "$DATA" "$LIMA_HOME"
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 13 ] || { line "$(say mac_old)"; done_ 1; }

if [ "$DO" = stop ]; then
  [ -x "$LIMACTL" ] && "$LIMACTL" list -q 2>/dev/null | grep -qx emkay-home || { line "$(say not_here)"; done_; }
  "$LIMACTL" stop emkay-home >> "$LOG" 2>&1; line "$(say stopped)"; done_
fi

# Lima, once – fetched with curl, so macOS doesn't quarantine it, and checked
# against the release's own checksums
if [ ! -x "$LIMACTL" ]; then
  line "$(say lima_get)"
  tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/lima-vm/lima/releases/latest | sed 's|.*/||')
  arch=$(uname -m); [ "$arch" = x86_64 ] || arch=arm64
  file="lima-${tag#v}-Darwin-$arch.tar.gz"
  base="https://github.com/lima-vm/lima/releases/download/$tag"
  (cd "$DATA" && curl -fsSLO "$base/$file" && curl -fsSL "$base/SHA256SUMS" | grep " $file\$" | shasum -a 256 -c - \
     && mkdir -p lima && tar -xzf "$file" -C lima && rm "$file") >> "$LOG" 2>&1 || fail
fi

# The VM, once: Debian 13 with the house's ports on this Mac's address
if ! "$LIMACTL" list -q 2>/dev/null | grep -qx emkay-home; then
  line "$(say making)"
  cat > "$DATA/emkay-home.yaml" <<'YAML'
# Emkay Home's VM (made by Emkay Home's launcher)
vmType: vz
cpus: 4
memory: 4GiB
disk: 40GiB
images:
  - location: https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-arm64.qcow2
    arch: aarch64
  - location: https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2
    arch: x86_64
mounts: []
containerd:
  system: false
  user: false
hostname: emkay-home
portForwards:
  - guestPort: 80
    hostIP: 0.0.0.0
  - guestPort: 443
    hostIP: 0.0.0.0
  - guestPort: 8500
    hostIP: 0.0.0.0
  - guestPortRange: [1, 65535]
    ignore: true
YAML
  "$LIMACTL" create --tty=false --name=emkay-home "$DATA/emkay-home.yaml" >> "$LOG" 2>&1 || fail
fi
line "$(say starting)"
"$LIMACTL" start --tty=false emkay-home >> "$LOG" 2>&1 || fail

# Emkay Home in it, the first time (the installer shows its own progress)
if ! "$LIMACTL" shell emkay-home sudo test -f /opt/emkay-home/compose/.env 2>/dev/null; then
  line "$(say setting_up)"; printf '\n'
  "$LIMACTL" shell emkay-home sudo env EMKAY_HOME_REF="$REF" bash -c "curl -fsSL '$INSTALLER' | bash" || fail
fi
wait_house || fail
show "$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo localhost)"
done_
