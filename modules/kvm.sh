#!/usr/bin/env bash

source ./utils.sh || { echo "Failed to load utilities module!"; exit 1; }




readonly ROOT_DIR="$(pwd)"
readonly SRC_DIR="$ROOT_DIR/src"

readonly LINUX_URI="https://github.com/torvalds/linux.git"
readonly PATCH_DIR="$ROOT_DIR/patches/KVM"

KVM_TAG=""
KVM_PATCH=""





REQUIRED_PKGS_Arch=(
  # build dependencies
  base-devel flex bison bc libelf openssl cpio

  # script dependencies
  git
)

# EXPERIMENTAL
REQUIRED_PKGS_Debian=(
  # build dependencies
  build-essential flex bison bc libelf-dev libssl-dev cpio

  # script dependencies
  git
)

# EXPERIMENTAL
REQUIRED_PKGS_openSUSE=(
  # build dependencies
  gcc make flex bison bc libelf-devel libopenssl-devel cpio

  # script dependencies
  git
)

# EXPERIMENTAL
REQUIRED_PKGS_Fedora=(
  # build dependencies
  gcc make flex bison bc elfutils-libelf-devel openssl-devel cpio

  # script dependencies
  git
)






################################################################################
# Select kernel release tag
################################################################################
select_tag() {
  local tag ref

  while :; do
    read -r -p "$(fmtr::ask 'Enter kernel release tag (e.g. v7.4): ')" tag \
      || { fmtr::fatal "Input stream closed."; exit 1; }
    [[ -n "$tag" ]] || { fmtr::error "Tag cannot be empty."; continue; }

    # Mainline release tags are prefixed with 'v'
    [[ "$tag" == v* ]] || tag="v$tag"

    fmtr::info "Validating tag '$tag' against '$LINUX_URI'..."
    ref="$(git ls-remote --tags "$LINUX_URI" "refs/tags/$tag" 2>>"$LOG_FILE")"
    if [[ -n "$ref" ]]; then
      KVM_TAG="$tag"
      fmtr::log "Selected kernel release: $KVM_TAG"
      return 0
    fi

    fmtr::error "Tag '$tag' not found, try again."
  done
}




################################################################################
# Select KVM patch (optional)
################################################################################
select_patch() {
  local -a patches=()
  local f choice i

  if [[ -d "$PATCH_DIR" ]]; then
    for f in "$PATCH_DIR"/*.patch "$PATCH_DIR"/*.diff; do
      [[ -f "$f" ]] && patches+=("$(basename "$f")")
    done
  fi

  (( ${#patches[@]} )) || { fmtr::warn "No patch files found in '$PATCH_DIR'; continuing unpatched."; return 0; }

  while :; do
    fmtr::info "Available patches in 'patches/KVM':\n"
    printf '  %b[0]%b %s\n' "$TEXT_BRIGHT_YELLOW" "$RESET" "None"
    for i in "${!patches[@]}"; do
      printf '  %b[%d]%b %s\n' "$TEXT_BRIGHT_YELLOW" "$((i+1))" "$RESET" "${patches[i]}"
    done

    read -r -p "$(fmtr::ask "Enter choice [0-${#patches[@]}]: ")" choice \
      || { fmtr::fatal "Input stream closed."; exit 1; }

    if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 0 && choice <= ${#patches[@]} )); then
      (( choice )) || { fmtr::log "Continuing without a patch."; return 0; }
      KVM_PATCH="$PATCH_DIR/${patches[choice-1]}"
      fmtr::log "Selected patch: ${patches[choice-1]}"
      return 0
    fi

    fmtr::error "Invalid selection."
  done
}




################################################################################
# Acquire linux source (sparse)
################################################################################
acquire_linux_source() {
  mkdir -p "$SRC_DIR" && cd "$SRC_DIR" || { fmtr::fatal "Failed to enter source dir: $SRC_DIR"; exit 1; }

  clone_repo() {
    fmtr::info "Cloning '$KVM_TAG' from '$LINUX_URI' (sparse)..."
    git clone --depth=1 --branch="$KVM_TAG" --filter=blob:none --sparse "$LINUX_URI" "$KVM_TAG" &>>"$LOG_FILE" \
    || { fmtr::fatal "Clone failed!"; exit 1; }

    cd "$KVM_TAG" || { fmtr::fatal "Missing '$KVM_TAG' directory!"; exit 1; }

    fmtr::info "Expanding sparse checkout (KVM build paths only)..."
    git sparse-checkout set --no-cone \
      '/**' \
      '!/Documentation/**' '/Documentation/Kconfig' \
      '!/samples/**' '/samples/**/Kconfig*' \
      '!/arch/**' '/arch/Kconfig' '/arch/*/crypto/Kconfig' '/arch/x86/**' \
      '!/drivers/**' '/drivers/**/Kconfig*' \
      '!/net/**' '/net/**/Kconfig*' \
      '!/fs/**' '/fs/**/Kconfig*' \
      '!/sound/**' '/sound/**/Kconfig*' \
      '!/tools/**' '/tools/Makefile' '/tools/objtool/**' \
      '/tools/arch/x86/**' '/tools/include/**' '/tools/lib/**' '/tools/build/**' '/tools/scripts/**' \
      &>>"$LOG_FILE" \
    || { fmtr::fatal "Sparse checkout failed!"; exit 1; }
  }

  if [ -d "$KVM_TAG" ]; then
    fmtr::warn "Repository directory '$KVM_TAG' found."
    if prmt::yes_or_no "$(fmtr::ask "Purge '$KVM_TAG' directory?")"; then
      rm -rf "$KVM_TAG" || { fmtr::fatal "Failed to purge '$KVM_TAG' directory!"; exit 1; }
      fmtr::info "Directory purged successfully."
      if prmt::yes_or_no "$(fmtr::ask "Clone '$LINUX_URI' again?")"; then
        clone_repo
      else
        fmtr::info "No source tree available; exiting."
        exit 0
      fi
    else
      fmtr::info "Reusing existing checkout..."
      cd "$KVM_TAG" || { fmtr::fatal "Missing '$KVM_TAG' directory!"; exit 1; }
    fi
  else
    clone_repo
  fi
}




################################################################################
# Apply KVM patch
################################################################################
apply_patch() {
  [[ -n "$KVM_PATCH" ]] || { fmtr::info "No patch selected; skipping."; return 0; }
  [[ -f "$KVM_PATCH" ]] || { fmtr::error "Missing '$KVM_PATCH' patch file!"; return 1; }

  fmtr::info "Applying '$(basename "$KVM_PATCH")'..."
  git apply < "$KVM_PATCH" &>>"$LOG_FILE" || { fmtr::error "Failed to apply '$KVM_PATCH'!"; return 1; }
  fmtr::log "Applied '$(basename "$KVM_PATCH")' successfully."
}




################################################################################
# Build KVM modules
################################################################################
build_kvm_modules() {
  fmtr::info "Seeding kernel configuration from running kernel..."
  zcat /proc/config.gz > .config 2>/dev/null \
  || cp "/boot/config-$(uname -r)" .config \
  || { fmtr::error "Failed to source a kernel config!"; return 1; }

  fmtr::info "Adjusting configuration for module-only build..."
  scripts/config \
    -m KVM -m KVM_INTEL -m KVM_AMD \
    -d LOCALVERSION_AUTO -d WERROR -d MODVERSIONS \
    -d DEBUG_INFO -d TRIM_UNUSED_KSYMBOLS -d MODULE_SIG_ALL -d RUST \
  || { fmtr::error "Failed to modify configuration!"; return 1; }

  fmtr::info "Preparing modules..."
  make olddefconfig modules_prepare &>>"$LOG_FILE" \
  || { fmtr::error "modules_prepare failed; check $LOG_FILE"; return 1; }

  fmtr::info "Building KVM modules..."
  make -j"$(nproc)" M=arch/x86/kvm KBUILD_MODPOST_WARN=1 modules &>>"$LOG_FILE" \
  || { fmtr::error "Module build failed; check $LOG_FILE"; return 1; }

  local -a artifacts=() mod
  for mod in kvm.ko kvm-intel.ko kvm-amd.ko; do
    [[ -f "arch/x86/kvm/$mod" ]] && artifacts+=("arch/x86/kvm/$mod")
  done

  (( ${#artifacts[@]} )) \
    && fmtr::log "Built module(s): ${artifacts[*]}" \
    || fmtr::warn "Build finished but no module artifacts were found."
}




################################################################################
# Cleanup
################################################################################
cleanup() {
  fmtr::info "Cleaning up..."
  rm -rf "$SRC_DIR/$KVM_TAG"
  rmdir "$SRC_DIR" 2>/dev/null
}




################################################################################
# Main menu
################################################################################
main() {
  install_req_pkgs "KVM"
  select_tag
  select_patch
  acquire_linux_source
  apply_patch
  prmt::yes_or_no "$(fmtr::ask "Build KVM modules?")" && build_kvm_modules
  ! prmt::yes_or_no "$(fmtr::ask "Keep repository directory?")" && cleanup
}

main
