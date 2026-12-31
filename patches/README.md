## 📖 Manual Development

<details>
<summary>QEMU</summary>

---

- https://github.com/qemu/qemu

---

#### clone
```bash
git clone --depth=1 --branch "v11.2.0" "https://github.com/qemu/qemu.git" && cd qemu
```

#### patch
```bash
git apply < "v11.2.0.patch"
```

#### diff
```bash
git add . && git diff HEAD -- ':!v11.2.0.patch' > "v11.2.0.patch"
```

#### configure
```bash
will be added...
```

#### (re)build & install
```bash
sudo ninja -C build install
```

---

</details>










<details>
<summary>EDK2</summary>

---

- https://github.com/tianocore/edk2

---

#### clone
```bash
git clone --depth=1 --branch "edk2-stable202611" "https://github.com/tianocore/edk2.git" && cd edk2
```

#### Initialize Submodules
```bash
git submodule update --init --depth=1 --jobs="$(nproc)"
```

#### patch
```bash
git apply < "edk2-stable202611.patch"
```

#### diff
```bash
git add . && git diff HEAD -- ':!edk2-stable202611.patch' > "edk2-stable202611.patch"
```

#### configure & build
```bash
to be added...
```

---

</details>










<details>
<summary>LIBTPMS</summary>

---

- https://github.com/stefanberger/libtpms

---

#### clone
```bash
git clone --depth=1 --branch "v0.10.3" "https://github.com/stefanberger/libtpms.git" && cd libtpms
```

#### patch
```bash
git apply < "v0.10.3.patch"
```

#### diff
```bash
git add . && git diff HEAD -- ':!v0.10.3.patch' > "v0.10.3.patch"
```

#### configure & build (output: libtpms/src/.libs/)
```bash
autoreconf -i && ./configure --without-tpm1 --disable-static && make -j"$(nproc)"
```

#### cleanup
```bash
make clean && make distclean
```

---

</details>










<details>
<summary>KVM</summary>

---

- [https://github.com/torvalds/linux](https://github.com/torvalds/linux/tree/master/arch/x86/kvm)

---

#### clone
```bash
git clone --depth=1 --branch v7.4 --filter=blob:none --sparse https://github.com/torvalds/linux.git && cd linux
```

#### sparse checkout
```bash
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
  '/tools/arch/x86/**' '/tools/include/**' '/tools/lib/**' '/tools/build/**' '/tools/scripts/**'
```

#### patch
```bash
git apply v7.4.patch
```

#### diff
```bash
git add . && git diff HEAD -- ':!v7.4.patch' > v7.4.patch
```

#### configure & build (output: arch/x86/kvm/{kvm.ko,kvm-intel.ko,kvm-amd.ko})
```bash
zcat /proc/config.gz > .config || cp /boot/config-$(uname -r) .config
scripts/config -m KVM -m KVM_INTEL -m KVM_AMD -d LOCALVERSION_AUTO -d WERROR -d MODVERSIONS -d DEBUG_INFO -d TRIM_UNUSED_KSYMBOLS -d MODULE_SIG_ALL -d RUST
make olddefconfig modules_prepare
make -j$(nproc) M=arch/x86/kvm KBUILD_MODPOST_WARN=1 modules
```

---

</details>
