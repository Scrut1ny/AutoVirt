#!/usr/bin/env bash

source ./utils.sh || { echo "Failed to load utilities module!"; exit 1; }




################################################################################
# Detection
################################################################################
detect_root() {
  (( EUID )) || { fmtr::fatal "Do not run as root.\n"; exit 1; }
}




detect_distro() {
  EXPERIMENTAL=${EXPERIMENTAL:-0}

  local id=""
  [[ -r /etc/os-release ]] && { . /etc/os-release; id=${ID,,}; }

  if [[ $id =~ ^(arch|manjaro|endeavouros|arcolinux|garuda|artix)$ ]] ||
     { command -v pacman &>/dev/null && [[ -d /etc/pacman.d ]]; }; then
    DISTRO=Arch

  # Experimental mode
  elif (( EXPERIMENTAL )); then
    local mgr
    case "$id" in
      debian|ubuntu|linuxmint|kali|pureos|pop|elementary|zorin|mx|parrot|deepin|peppermint|trisquel|bodhi|linuxlite|neon)
        DISTRO=Debian ;;
      fedora|centos|rhel|rocky|alma|oracle)
        DISTRO=Fedora ;;
      opensuse-*|sles)
        DISTRO=openSUSE ;;
      *)
        for mgr in apt:Debian zypper:openSUSE dnf:Fedora; do
          command -v "${mgr%%:*}" &>/dev/null && { DISTRO="${mgr#*:}"; break; }
        done
        ;;
    esac
  fi

  [[ -n $DISTRO ]] || {
    fmtr::fatal "${id:-Unknown} distro isn't supported$( (( EXPERIMENTAL )) || echo ' (Arch only)')."
    exit 1
  }

  export DISTRO EXPERIMENTAL
  readonly DISTRO EXPERIMENTAL
}




detect_cpu() {
  case "$(grep -m1 -oE 'GenuineIntel|AuthenticAMD' /proc/cpuinfo)" in
    GenuineIntel) CPU_VENDOR_ID=GenuineIntel CPU_VIRTUALIZATION=vmx CPU_MANUFACTURER=Intel ;;
    AuthenticAMD) CPU_VENDOR_ID=AuthenticAMD CPU_VIRTUALIZATION=svm CPU_MANUFACTURER=AMD ;;
    *) fmtr::fatal "Unsupported CPU vendor"; exit 1 ;;
  esac

  export CPU_VENDOR_ID CPU_VIRTUALIZATION CPU_MANUFACTURER
  readonly CPU_VENDOR_ID CPU_VIRTUALIZATION CPU_MANUFACTURER
}




################################################################################
# Main menu
################################################################################
main_menu() {
  local -a menu=(
    "Libvirt Setup|libvirt.sh"
    "QEMU (Patched) Setup|qemu.sh"
    "EDK2 (Patched) Setup|edk2.sh"
    "GPU Passthrough Setup|vfio.sh"
    "KVM (Patched) Setup|kvm.sh"
    "Looking Glass Setup|"
    "Deploy Auto/Unattended XML|deploy.sh"
  )

  # Handle Ctrl+C
  trap '
    clear; echo
    prmt::yes_or_no "$(fmtr::ask "Do you want to clear the logs directory?")" \
      && rm -f -- "${LOG_PATH}"/*.log
    exit 0
  ' INT

  local i choice script
  while :; do
    clear
    fmtr::box_text " >> AutoVirt << "; echo

    for i in "${!menu[@]}"; do
      printf '  %b[%d]%b %s\n' \
        "$TEXT_BRIGHT_YELLOW" "$((i+1))" "$RESET" "${menu[i]%%|*}"
    done
    echo

    choice="$(prmt::quick_prompt "  Enter your choice [1-${#menu[@]}]: ")" \
      || { fmtr::fatal "Input stream closed."; exit 1; }
    clear

    if [[ $choice =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#menu[@]} )); then
      fmtr::box_text "${menu[choice-1]%%|*}"
      script="${menu[choice-1]#*|}"

      if [[ -n $script ]]; then
        ./modules/"$script"
      else
        fmtr::warn "This module isn't ready yet."
      fi
    else
      fmtr::error "Invalid option, please try again."
    fi

    prmt::quick_prompt "$(fmtr::info 'Press any key to continue...')"
  done
}




################################################################################
# Main
################################################################################
main() {
  detect_root
  detect_distro
  detect_cpu
  main_menu
}

main
