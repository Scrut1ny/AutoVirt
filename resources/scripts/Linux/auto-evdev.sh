#!/usr/bin/env bash

# Refs: https://libvirt.org/formatdomain.html#input-devices
#       https://wiki.archlinux.org/title/PCI_passthrough_via_OVMF#Passing_keyboard/mouse_via_Evdev

set -euo pipefail

grab_toggle=shift-shift              # grabToggle: ctrl-ctrl|alt-alt|shift-shift|meta-meta|scrolllock|ctrl-scrolllock
kbd_attrs=' grab="all" repeat="on"'  # keyboards only; mice/trackpads need neither

shopt -s nullglob                    # no match -> no iteration (not a literal pattern)
declare -A seen                      # real paths already emitted

for dev in /dev/input/by-{id,path}/*-event-{kbd,mouse}; do
  real=$(readlink -f -- "$dev") || continue
  [[ -v seen[$real] ]] && continue
  seen[$real]=1

  attrs=; [[ $dev == *-event-kbd ]] && attrs=$kbd_attrs
  printf '    <input type="evdev">
      <source dev="%s" grabToggle="%s"%s/>
    </input>\n' "$dev" "$grab_toggle" "$attrs"
done
