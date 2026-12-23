## 📖 Manual Development

<details>
<summary>QEMU</summary>

---

#### clone
```bash
git clone --depth=1 --branch "v11.2.0" "https://github.com/qemu/qemu.git"
```

#### patch
```bash
git apply < "v11.2.0.patch"
```

#### diff
```bash
git add . && git diff HEAD -- ':!v11.2.0.patch' > "v11.2.0.patch"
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

#### clone
```bash
git clone --depth=1 --branch "edk2-stable202611" "https://github.com/tianocore/edk2.git"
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

---

</details>









<details>
<summary>LIBTPMS</summary>

---

#### clone
```bash
git clone --depth=1 --branch "v0.10.3" "https://github.com/stefanberger/libtpms.git"
```

#### patch
```bash
git apply < "v0.10.3.patch"
```

#### diff
```bash
git add . && git diff HEAD -- ':!v0.10.3.patch' > "v0.10.3.patch"
```

#### building
```bash
autoreconf -i && ./configure --without-tpm1 --disable-static && make -j"$(nproc)"
```

#### cleanup
```bash
make clean && make distclean
```

---

</details>
