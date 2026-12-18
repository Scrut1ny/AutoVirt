## 📖 Manual Development

<details>
<summary>Expand for more...</summary>





---





## QEMU

#### clone
```sh
git clone --depth=1 --branch "v11.2.0" "https://github.com/qemu/qemu.git"
```

#### diff
```sh
git add .

git diff HEAD > "v11.2.0.patch"
```

#### patch
```sh
git apply < "v11.2.0.patch"
```

#### (re)build & install
```sh
sudo ninja -C build install
```




---





## EDK2

#### clone
```sh
git clone --depth=1 --branch "edk2-stable202611" "https://github.com/tianocore/edk2.git"
```

#### Initialize Submodules
```sh
git submodule update --init --depth=1 --jobs="$(nproc)"
```

#### diff
```sh
git diff HEAD > "edk2-stable202611.patch"
```

#### patch
```sh
git apply < "edk2-stable202611.patch"
```





---





## LIBTPMS

#### clone
```sh
git clone --depth=1 --branch "v0.10.3" "https://github.com/stefanberger/libtpms.git"
```

#### diff
```sh
git add .

git diff HEAD > "v0.10.3.patch"
```

#### patch
```sh
git apply < "v0.10.3.patch"
```

#### building
```sh
autoreconf -i
./configure
make -j"$(nproc)"
```

#### cleanup
```sh
make clean
make distclean
```






---
