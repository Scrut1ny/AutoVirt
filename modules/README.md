## 📚 Documentation & References

<details>
<summary>QEMU</summary>

---

## KVM-specific Custom MSR/Signatures

> Reference(s): [`kvm_para.h`](https://gitlab.com/qemu-project/qemu/-/blob/master/include/standard-headers/asm-x86/kvm_para.h)

## Hypervisor Bit

Clears `CPUID.1.ECX[31]` - the universal "hypervisor present" indicator.

```bash
qemu-system-x86_64 -cpu host,-hypervisor
```
```xml
  <cpu>
    <feature policy="disable" name="hypervisor"/>
  </cpu>
```

## KVM Signature & Feature Bits

Hides `CPUID 0x40000000` (`KVMKVMKVM` signature) and `CPUID 0x40000001` (KVM feature bits).

```bash
qemu-system-x86_64 -cpu host,kvm=off
```
```xml
<features>
  <kvm>
    <hidden state="on"/>
  </kvm>
</features>
```

## KVM PV Enforce CPUID

> Reference(s): [`kvm.c`](https://github.com/qemu/qemu/raw/refs/heads/master/target/i386/kvm/kvm.c)
> [`kvm-pv.rst`](https://github.com/qemu/qemu/blob/master/docs/system/i386/kvm-pv.rst)
> [`#GP`](https://en.wikipedia.org/wiki/General_protection_fault)

When enabled, QEMU sets the `kvm_pv_enforce_cpuid` property, which triggers `target/i386/kvm/kvm.c` to issue `kvm_vcpu_enable_cap` with `KVM_CAP_ENFORCE_PV_FEATURE_CPUID`. 

This forces KVM to strictly enforce paravirtual CPUID feature advertisement. If the guest attempts to access a KVM PV MSR (range `0x4b564d00-08`) corresponding to a feature that was not explicitly advertised in the KVM CPUID leaf (`0x40000001`), KVM will inject a `#GP` (General Protection Fault) into the guest. This ensures the guest OS cannot interact with or utilize unrequested paravirtual optimizations.

```bash
qemu-system-x86_64 -cpu host,kvm-pv-enforce-cpuid=on
```

```xml
<qemu:commandline>
  <qemu:arg value='-cpu'/>
  <qemu:arg value='host,kvm-pv-enforce-cpuid=on'/>
</qemu:commandline>
```

## Hyper-V Enlightenments

> Reference: [`hyperv.rst`](https://github.com/qemu/qemu/blob/master/docs/system/i386/hyperv.rst)

---

</details>










<details>
<summary>EDK2</summary>

---

## Secure Boot

- [Microsoft Secure Boot Objects](https://github.com/microsoft/secureboot_objects)

  <details>
  <summary><strong>Platform Key (PK)</strong></summary>

  - PK (x1)
    - [WindowsOEMDevicesPK.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/PK/Certificate/WindowsOEMDevicesPK.der)

  </details>

  <details>
  <summary><strong>2023 Certificates</strong></summary>

  - PreSignedObjects
    - KEK (x1)
      - [microsoft corporation kek 2k ca 2023.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/KEK/Certificates/microsoft%20corporation%20kek%202k%20ca%202023.der)
    - DB (x3)
      - [windows uefi ca 2023.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/DB/Certificates/windows%20uefi%20ca%202023.der)
      - [microsoft uefi ca 2023.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/DB/Certificates/microsoft%20uefi%20ca%202023.der)
      - [microsoft option rom uefi ca 2023.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/DB/Certificates/microsoft%20option%20rom%20uefi%20ca%202023.der)

  - PostSignedObjects
    - DBX (x64 / AMD64)
      - [dbx_x64.efiauth2](https://github.com/microsoft/secureboot_objects/blob/main/PostSignedObjects/SignedByKEK2023/dbx_x64.efiauth2)

  </details>

  <details>
  <summary><strong>2011 Certificates (Legacy Compatibility)</strong></summary>

  - PreSignedObjects
    - KEK (x1)
      - [MicCorKEKCA2011_2011-06-24.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/KEK/Certificates/MicCorKEKCA2011_2011-06-24.der)
    - DB (x2)
      - [MicCorUEFCA2011_2011-06-27.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/DB/Certificates/MicCorUEFCA2011_2011-06-27.der)
      - [MicWinProPCA2011_2011-10-19.der](https://github.com/microsoft/secureboot_objects/raw/refs/heads/main/PreSignedObjects/DB/Certificates/MicWinProPCA2011_2011-10-19.der)

  - PostSignedObjects
    - DBX (x64 / AMD64)
      - [DBXUpdate.bin](https://github.com/microsoft/secureboot_objects/blob/main/PostSignedObjects/DBX/amd64/DBXUpdate.bin) — ([*former source*](https://uefi.org/revocationlistfile))
      - [SignedByKEK2011](https://github.com/microsoft/secureboot_objects/tree/main/PostSignedObjects/SignedByKEK2011/dbx_x64_Legacy)

  </details>

| EFI Variable (efivar) | GUID | Secure Boot EFI Variables |
|---|---|---|
| EFI_GLOBAL_VARIABLE | `8be4df61-93ca-11d2-aa0d-00e098032b8c` | PK, KEK, PKDefault, KEKDefault, dbDefault, dbxDefault, dbtDefault |
| EFI_IMAGE_SECURITY_DATABASE_GUID | `d719b2cb-3d3a-4596-a3bc-dad00e67656f` | db, dbx, dbt |

- **PK, KEK, db, dbx, dbt**: Active Secure Boot policy variables containing the platform key, key exchange keys, authorized signature database, forbidden signature database, and authorized timestamp database.

- **PKDefault, KEKDefault, dbDefault, dbxDefault, dbtDefault**: Platform-defined default copies of the corresponding Secure Boot keys and signature databases, provided for restoring the platform's default configuration.


## virt-fw-vars
- [virt-fw-vars - man page](https://man.archlinux.org/man/extra/virt-firmware/virt-fw-vars.1.en)
  - [JSON support for efivars](https://gitlab.com/kraxel/virt-firmware/-/blob/master/virt/firmware/efi/efijson.py)
- [QEMU - UEFI Variable Store](https://www.qemu.org/docs/master/interop/qemu-qmp-ref.html#uefi-variable-store)

## BmpImageDecoder (BMP Validator)
- https://github.com/tianocore/edk2/blob/master/BaseTools/Source/Python/AutoGen/GenC.py#L1892
  - File Type: Bytes `0–1` must be `0x42 0x4D`
  - Bit Depth: Must be `1`, `4`, `8`, or `24`
  - Compression: Must be `0`
  - Width/Height: `≤65535x65535`

## Old script for reference

<details>
<summary>Expand to view...</summary>

```bash
################################################################################
# Compile OVMF and inject Secure Boot certs into template VARS
################################################################################
compile_and_inject_ovmf() {
  local WORKSPACE EDK_TOOLS_PATH CONF_PATH TEMP_DIR URL UUID

  fmtr::info "Configuring build environment..."

  export WORKSPACE="$(pwd)"
  export EDK_TOOLS_PATH="$WORKSPACE/BaseTools"
  export CONF_PATH="$WORKSPACE/Conf"

  [ -d BaseTools/Build ] || { make -C BaseTools -j"$(nproc)" && source edksetup.sh; } &>>"$LOG_FILE" || { fmtr::fatal "Failed to build BaseTools"; return 1; }

  build -a X64 -p OvmfPkg/OvmfPkgX64.dsc -b RELEASE -t GCC -n 0 -s \
    --define SECURE_BOOT_ENABLE=TRUE \
    --define TPM1_ENABLE=TRUE \
    --define TPM2_ENABLE=TRUE \
    --define SMM_REQUIRE=TRUE &>>"$LOG_FILE" || { fmtr::fatal "Failed to build OVMF"; return 1; }

  $ROOT_ESC mkdir -p "$OUT_DIR/firmware"

  for f in CODE VARS; do
    $ROOT_ESC "$OUT_DIR/emulator/bin/qemu-img" convert -f raw -O qcow2 "Build/OvmfX64/RELEASE_GCC/FV/OVMF_${f}.fd" "$OUT_DIR/firmware/OVMF_${f}.qcow2" || return 1
  done

  TEMP_DIR="$(mktemp -d)" || return 1
  trap 'rm -rf "$TEMP_DIR"' RETURN

  URL="https://raw.githubusercontent.com/microsoft/secureboot_objects/main"
  UUID="77fa9abd-0359-4d32-bd60-28f4e78f784b"

  local -A certs=(
    # PK (Platform Key)
    ["ms_pk_oem.der"]="$URL/PreSignedObjects/PK/Certificate/WindowsOEMDevicesPK.der"
    # KEK (Key Exchange Key)
    ["ms_kek_2011.der"]="$URL/PreSignedObjects/KEK/Certificates/MicCorKEKCA2011_2011-06-24.der"
    ["ms_kek_2023.der"]="$URL/PreSignedObjects/KEK/Certificates/microsoft%20corporation%20kek%202k%20ca%202023.der"
    # DB (Signature Database)
    ["ms_db_uefi_2011.der"]="$URL/PreSignedObjects/DB/Certificates/MicCorUEFCA2011_2011-06-27.der"
    ["ms_db_pro_2011.der"]="$URL/PreSignedObjects/DB/Certificates/MicWinProPCA2011_2011-10-19.der"
    ["ms_db_optionrom_2023.der"]="$URL/PreSignedObjects/DB/Certificates/microsoft%20option%20rom%20uefi%20ca%202023.der"
    ["ms_db_uefi_2023.der"]="$URL/PreSignedObjects/DB/Certificates/microsoft%20uefi%20ca%202023.der"
    ["ms_db_windows_2023.der"]="$URL/PreSignedObjects/DB/Certificates/windows%20uefi%20ca%202023.der"
    # DBX (Forbidden Signatures Database)
    ["dbxupdate.bin"]="$URL/PostSignedObjects/DBX/amd64/DBXUpdate.bin"
  )

  for c in "${!certs[@]}"; do
    wget -q -O "$TEMP_DIR/$c" "${certs[$c]}" &
  done
  wait || { fmtr::fatal "Failed to download one or more certificates"; return 1; }

  # Generate efivars.json
  local efivars_json="$TEMP_DIR/efivars.json"
  local -A guids=(
    ["dbDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
    ["dbxDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
    ["KEKDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
    ["PKDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
  )

  {
    local entries=() var path hex attr data entry

    for var in "${!guids[@]}"; do
      path="/sys/firmware/efi/efivars/${var}-${guids[$var]}"
      [[ -f "$path" ]] || continue

      hex=$(hexdump -ve '1/1 "%.2x"' "$path" 2>/dev/null)
      [[ ${#hex} -ge 8 ]] || continue

      # Parse attribute (little-endian 4 bytes) and data
      attr=$(( 16#${hex:6:2}${hex:4:2}${hex:2:2}${hex:0:2} ))
      data=${hex:8}

      # Build JSON entry
      entry=$(printf '        {
              "name": "%s",
              "guid": "%s",
              "attr": %d,' "$var" "${guids[$var]}" "$attr")

      # Handle EFI_VARIABLE_TIME_BASED_AUTHENTICATED_WRITE_ACCESS (0x20)
      if (( attr & 0x20 )) && [[ ${#data} -ge 32 ]]; then
        entry+=$(printf '
              "data": "%s",
              "time": "%s"
          }' "${data:32}" "${data:0:32}")
      else
        entry+=$(printf '
              "data": "%s"
          }' "$data")
      fi

      entries+=("$entry")
    done

    # Output complete JSON
    printf '{\n    "version": 2,\n    "variables": [\n'
    local IFS=','$'\n'
    echo "${entries[*]}"
    printf '    ]\n}\n'
  } > "$efivars_json"

  $ROOT_ESC virt-fw-vars --input "$OUT_DIR/firmware/OVMF_VARS.qcow2" --output "$OUT_DIR/firmware/OVMF_VARS.qcow2" \
    --secure-boot \
    --set-pk "$UUID" "$TEMP_DIR/ms_pk_oem.der" \
    --add-kek "$UUID" "$TEMP_DIR/ms_kek_2011.der" \
    --add-kek "$UUID" "$TEMP_DIR/ms_kek_2023.der" \
    --add-db "$UUID" "$TEMP_DIR/ms_db_uefi_2011.der" \
    --add-db "$UUID" "$TEMP_DIR/ms_db_pro_2011.der" \
    --add-db "$UUID" "$TEMP_DIR/ms_db_optionrom_2023.der" \
    --add-db "$UUID" "$TEMP_DIR/ms_db_uefi_2023.der" \
    --add-db "$UUID" "$TEMP_DIR/ms_db_windows_2023.der" \
    --set-dbx "$TEMP_DIR/dbxupdate.bin" \
    --set-json "$efivars_json" &>>"$LOG_FILE" || { fmtr::fatal "Failed to inject"; return 1; }
}
```

</details>

---

</details>











<details>
<summary>LIBTPMS</summary>

---

## Layer 1: libtpms (Runtime Identity)

- [VendorInfo.c](https://github.com/stefanberger/libtpms/blob/v0.10.3/src/tpm2/VendorInfo.c)
- [RuntimeAlgorithm.c](https://github.com/stefanberger/libtpms/blob/v0.10.3/src/tpm2/RuntimeAlgorithm.c)
- [RuntimeCommands.c](https://github.com/stefanberger/libtpms/blob/v0.10.3/src/tpm2/RuntimeCommands.c)

## Layer 2: swtpm Certificates (EK & Platform certs)

```bash
swtpm_setup \
  --tpmstate <dir> \
  --tpm2 \
  --create-ek-cert \
  --create-platform-cert \
  --lock-nvram
```

## Re-provision TPM State

> ⚠️ Delete existing TPM state first - old identity is baked into persistent state.

```bash
rm -rf <dir>/*; mkdir -p <dir>

swtpm_setup \
  --tpmstate <dir> \
  --tpm2 \
  --create-ek-cert \
  --create-platform-cert \
  --lock-nvram
```

---

</details>










<details>
<summary>KVM</summary>

---

- CPUID (`CPUID.1:ECX[31]` hypervisor-present bit, KVM signature leaf `KVMKVMKVM` at `0x40000000`, feature leaf `0x40000001`)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/x86/cpuid.rst
  - Code:
    - https://github.com/torvalds/linux/blob/master/arch/x86/include/uapi/asm/kvm_para.h
    - https://github.com/torvalds/linux/blob/master/arch/x86/kvm/cpuid.c

---

- KVM-specific MSRs (paravirt MSR range `0x4b564d00`–`0x4b564dff`, plus legacy `0x11`/`0x12`)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/x86/msr.rst
  - Code:
    - https://github.com/torvalds/linux/blob/master/arch/x86/include/uapi/asm/kvm_para.h

---

- KVM Hypercall (`VMCALL` on Intel / `VMMCALL` on AMD)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/x86/hypercalls.rst
  - Code:
    - Opcodes: https://github.com/torvalds/linux/blob/master/include/uapi/linux/kvm_para.h
    - `kvm_emulate_hypercall()`: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/x86.c

---

- TSC / RDTSC artifacts (TSC offsetting/scaling, invariant TSC, frequency leaves `0x15`/`0x16`)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/api.rst#455-kvm_set_tsc_khz
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/api.rst#456-kvm_get_tsc_khz
  - Code:
    - Offset/scale: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/x86.c
    - Intel/VMX TSC offsetting: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/vmx/vmx.c
    - AMD/SVM TSC ratio: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/svm/svm.c

---

- HLT / MWAIT / PAUSE exits (`KVM_CAP_X86_DISABLE_EXITS`)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/api.rst#713-kvm_cap_x86_disable_exits
  - Code:
    - UAPI flags: https://github.com/torvalds/linux/blob/master/include/uapi/linux/kvm.h
    - Helpers `kvm_{mwait,hlt,pause}_in_guest()`: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/x86.h
    - Intel/VMX PLE: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/vmx/vmx.c
    - AMD/SVM pause filter: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/svm/svm.c

---

- `IA32_APERF` and `IA32_MPERF` MSRs (`KVM_X86_DISABLE_EXITS_APERFMPERF`)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/api.rst#713-kvm_cap_x86_disable_exits
  - Code:
    - UAPI flag: https://github.com/torvalds/linux/blob/master/include/uapi/linux/kvm.h
    - Helper `kvm_aperfmperf_in_guest()`: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/x86.h
    - Intel/VMX passthrough: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/vmx/vmx.c
    - AMD/SVM passthrough: https://github.com/torvalds/linux/blob/master/arch/x86/kvm/svm/svm.c

---

- APIC / x2APIC virtualization (EOI / self-IPI latency, APICv/AVIC)
  - Documentation:
    - https://github.com/torvalds/linux/blob/master/Documentation/virt/kvm/api.rst#77-kvm_cap_x2apic_api
  - Code:
    - https://github.com/torvalds/linux/blob/master/arch/x86/kvm/lapic.c

---

</details>



