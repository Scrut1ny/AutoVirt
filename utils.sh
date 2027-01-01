#!/usr/bin/env bash

# =============================================================================
# ANSI ESCAPE CODES - Text Styles, Colors, Backgrounds
# =============================================================================

# Styles
readonly RESET=$'\033[0m'
readonly TEXT_BOLD=$'\033[1m'    TEXT_DIM=$'\033[2m'      TEXT_ITALIC=$'\033[3m'
readonly TEXT_UNDER=$'\033[4m'   TEXT_BLINK=$'\033[5m'    TEXT_REVERSE=$'\033[7m'
readonly TEXT_HIDDEN=$'\033[8m'  TEXT_STRIKE=$'\033[9m'

# Colors: TEXT_/BACK_<C> (3x/4x) and their bright variants (9x/10x, BLACK -> GRAY)
_i=0
for _c in BLACK RED GREEN YELLOW BLUE MAGENTA CYAN WHITE; do
  _b=BRIGHT_$_c; [[ $_c == BLACK ]] && _b=GRAY
  printf -v "TEXT_$_c" '\033[%dm' $((30 + _i))
  printf -v "TEXT_$_b" '\033[%dm' $((90 + _i))
  printf -v "BACK_$_c" '\033[%dm' $((40 + _i))
  printf -v "BACK_$_b" '\033[%dm' $((100 + _i))
  readonly "TEXT_$_c" "TEXT_$_b" "BACK_$_c" "BACK_$_b"
  _i=$((_i + 1))
done
unset -v _i _c _b

# =============================================================================
# LOGGING (low-level)
# =============================================================================

# __log::write <fd> <message...> - prints to <fd> and appends to $LOG_FILE
__log::write() {
    local fd=$1 line
    shift
    printf -v line '%b\n' "$*"
    printf '%s' "$line" >&"$fd"
    printf '%s' "$line" >>"$LOG_FILE"
}

# =============================================================================
# FORMAT / LOG HELPERS
# =============================================================================

__fmtr::line() {
    local icon=$1 color=$2
    shift 2
    printf '\n  %b%s%b %s' "$color" "$icon" "$RESET" "$*"
}

fmtr::log()   { __log::write 1 "$(__fmtr::line '[+]' "$TEXT_BRIGHT_GREEN"  "$@")"; }
fmtr::info()  { __log::write 1 "$(__fmtr::line '[i]' "$TEXT_BRIGHT_CYAN"   "$@")"; }
fmtr::warn()  { __log::write 1 "$(__fmtr::line '[!]' "$TEXT_BRIGHT_YELLOW" "$@")"; }
fmtr::error() { __log::write 2 "$(__fmtr::line '[-]' "$TEXT_BRIGHT_RED"    "$@")"; }
fmtr::fatal() { __log::write 2 "$(printf '\n  %b[X] %s%b' "$TEXT_RED$TEXT_BOLD" "$*" "$RESET")"; }

fmtr::box_text() {
    local text=$1 pad border
    printf -v pad '%*s' $(( ${#text} + 2 )) ''
    border=${pad// /═}
    printf '\n  ╔%s╗\n  ║ %s ║\n  ╚%s╝\n' "$border" "$text" "$border"
}

fmtr::ask_inline() { printf '\n  %b[?]%b %s' "$TEXT_BLACK$BACK_BRIGHT_GREEN" "$RESET" "$1"; }
fmtr::ask()        { __log::write 1 "$(fmtr::ask_inline "$1")"; }

# =============================================================================
# PROMPTS
# =============================================================================

prmt::yes_or_no() {
    local prompt=$* ans
    while :; do
      read -rp "$prompt [y/n]: " ans || return 1
      printf '%s\n' "$ans" >>"$LOG_FILE"
      case ${ans,,} in
        y*) return 0 ;;
        n*) return 1 ;;
        *)  printf '\n  [!] Please answer y/n\n' ;;
      esac
    done
}

prmt::quick_prompt() {
    local response
    read -n1 -srp "$1" response || return
    printf '%s\n' "$response"
    printf '%s\n' "$response" >>"$LOG_FILE"
}

# =============================================================================
# COMPATIBILITY
# =============================================================================

# Sets $ROOT_ESC to the first available privilege escalation tool (sudo, doas, pkexec).
compat::get_escalation_cmd() {
    local cmd
    for cmd in sudo doas pkexec; do
      command -v -- "$cmd" &>/dev/null && { ROOT_ESC=$cmd; export ROOT_ESC; return 0; }
    done

    fmtr::error "No supported privilege escalation tool found (sudo/doas/pkexec)."
    exit 1
}

# =============================================================================
# PACKAGES
# =============================================================================

install_req_pkgs() {
    local component=$1
    [[ -n $component ]] || { fmtr::error "Component name not specified!"; exit 1; }

    fmtr::log "Checking for required missing $component packages..."

    local -a mgr flags check
    case $DISTRO in
      Arch)     mgr=(pacman); flags=(-S --noconfirm); check=(pacman -Q) ;;
      Debian)   mgr=(apt);    flags=(-y install);     check=(dpkg -s)   ;;
      openSUSE) mgr=(zypper); flags=(install -y);     check=(rpm -q)    ;;
      Fedora)   mgr=(dnf);    flags=(-yq install);    check=(rpm -q)    ;;
      *) fmtr::error "Unsupported distribution: $DISTRO."; exit 1 ;;
    esac

    declare -n req="REQUIRED_PKGS_${DISTRO}" 2>/dev/null
    (( ${#req[@]} )) || { fmtr::error "$component packages undefined for $DISTRO."; exit 1; }

    local -a missing=()
    local pkg
    for pkg in "${req[@]}"; do
      "${check[@]}" "$pkg" &>/dev/null || missing+=("$pkg")
    done

    (( ${#missing[@]} )) || { fmtr::log "All required $component packages already installed."; return 0; }

    fmtr::warn "Missing required $component packages: ${missing[*]}"
    if prmt::yes_or_no "$(fmtr::ask_inline "Install required missing $component packages?")"; then
      "$ROOT_ESC" "${mgr[@]}" "${flags[@]}" "${missing[@]}" &>>"$LOG_FILE" \
        || { fmtr::error "Failed to install required $component packages"; exit 1; }
      fmtr::log "Installed: ${missing[*]}"
    else
      fmtr::log "Exiting due to required missing $component packages."
      exit 1
    fi
}

# =============================================================================
# LOGGING (init)
# =============================================================================

log::init() {
    : "${LOG_PATH:=$PWD/logs}"
    : "${LOG_FILE:=$LOG_PATH/${EPOCHSECONDS:-$(date +%s)}.log}"

    export LOG_PATH LOG_FILE
    mkdir -p -- "$LOG_PATH" || { printf 'Failed to create log directory.\n' >&2; exit 1; }
    : >"$LOG_FILE"          || { printf 'Failed to open log file.\n'       >&2; exit 1; }
}

# =============================================================================
# AUTO-INIT (when sourced)
# =============================================================================

log::init
compat::get_escalation_cmd
