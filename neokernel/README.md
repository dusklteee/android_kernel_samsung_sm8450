# NeoKernel build files (Galaxy S22, r0q)

Everything needed to rebuild the NeoKernel release from this tree.

| Path | What |
|---|---|
| `build.sh` | Builds the GKI `Image` with plain `make` |
| `base.config` | ZeroX v1.1 config, as read from the running kernel (`/proc/config.gz`) |
| `fragments/` | NeoKernel config changes, merged on top in name order |
| `tools/flatten_symbol_list` | AOSP helper that turns the KMI symbol lists into the raw whitelist |
| `susfs/build.sh` | Builds the SuSFS LKM (KernelSU-Next `kernel/susfs`) and its loader module zip |
| `susfs/patches/` | Changes applied to the LKM before building |
| `susfs/loader/` | KernelSU module scripts that load the LKM at boot |

## Building

```sh
git clone --recurse-submodules -b neokernel-s22 https://github.com/dusklteee/android_kernel_samsung_sm8450
cd android_kernel_samsung_sm8450
export CLANG=/path/to/clang-r416183b/bin             # Samsung/AOSP clang 12
export KBT=/path/to/kernel-build-tools/linux-x86     # only if the host has OpenSSL 4.x
neokernel/build.sh
neokernel/susfs/build.sh
```

Output lands in `../out/dist/`: `Image`, `Module.symvers`, `config` and
`NeoKernel-S22-SuSFS-<version>.zip`.

The vendor modules stay stock. ZeroX ignores module symbol CRCs, so they load on
this kernel as they do on ZeroX v1.1.
