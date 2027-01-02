# Rust LLVM + Arkari obfuscation module
Merge [rust-lang/llvm-project](https://github.com/rust-lang/llvm-project) and [Fork with Rust-specific patch komimoe/Arkari](https://github.com/ParkSnoopy/Arkari)

<br>  

```mermaid
gitGraph
    branch llvm/llvm-project
    commit id: "tag: llvmorg-23.1.8"
    checkout main
    branch rust-lang/llvm-project
    commit id: "branch: rustc/23.1-2026-07-22"
    checkout llvm/llvm-project
    merge rust-lang/llvm-project id: "diff: llvmorg-23.1.8 ... rustc/23.1-2026-07-22"
    checkout llvm/llvm-project
    checkout main
    branch ParkSnoopy/Arkari
    commit id: "branch: llvm-23.x"
    checkout llvm/llvm-project
    merge ParkSnoopy/Arkari id: "diff: llvmorg-23.1.8 ... llvm-23.x"
    checkout main
    commit id: "base: llvmorg-23.1.8"
    merge llvm/llvm-project
    commit id: "some fix"
```

### Release Targets  
- Windows 64-bit  
- Linux 64-bit  

<br>  
<br>  

# 🕹️ HOW TO USE

## About `RUSTFLAGS`  
- `--irobf` : Turn obfuscation module on  
- `--irobf-indbr` : Indirect jumps with encrypted jump targets  
- `--irobf-icall` : Indirect function calls with encrypted target function addresses  
- `--irobf-indgv` : Indirect global variable references with encrypted variable addresses  
- `--irobf-cse` : C/Rust string encryption  
- `--irobf-rust-strings` : Opt-in replacement of selected Rust string fingerprints before optimization and encryption (`core` → `base`, `alloc` → `arena`, `std` → `sys`, path component `rustc` → `build`)  
- `--irobf-fla` : Control-flow flattening (procedure-related)  
- `--irobf-dummy` : Randomized, bounded compute kernels on never-taken branches (`--level-dummy` accepts 0-3; default 0)  
- `--irobf-cie` : Integer constant encryption  
- `--irobf-cfe` : Floating-point constant encryption  

Replacement changes matching root namespace and source-path text in local UTF-8 byte-array constants, preserving byte lengths and embedded NULs.  
It does not rename symbols, rewrite public/mutable/sectioned constants, touch URL-containing arrays, or infer whether matching text is used as an application protocol value.  
Enable `--irobf-cse` separately to encrypt the replacements during compilation/pre-link processing.  
Omitting `--irobf-rust-strings` preserves original string contents after decryption.  
Precompiled libraries are not rewritten: standard-library coverage requires rebuilding them with the new compiler and these flags, without passing them to the unmodified stage0 compiler.  

### Linux:  
1. Link the toolchain  
```bash
rustup toolchain link <toolchain name> </path/to/extracted/stage1>
```
2. Run with obfuscation `RUSTFLAGS`  
```bash
RUSTFLAGS="-Cllvm-args=--irobf -Cllvm-args=--irobf-indbr -Cllvm-args=--irobf-icall -Cllvm-args=--irobf-indgv -Cllvm-args=--irobf-cse -Cllvm-args=--irobf-fla -Cllvm-args=--irobf-dummy -Cllvm-args=--irobf-cie -Cllvm-args=--irobf-cfe" \
cargo +<toolchain name> build --release
```

### Windows:  
1. Link the toolchain  
```cmd
rustup toolchain link <toolchain name> <C:\path\to\extracted\stage1>
```

2. Run with obfuscation `RUSTFLAGS`  
```cmd
set RUSTFLAGS=-Cllvm-args=--irobf -Cllvm-args=--irobf-indbr -Cllvm-args=--irobf-icall -Cllvm-args=--irobf-indgv -Cllvm-args=--irobf-cse -Cllvm-args=--irobf-fla -Cllvm-args=--irobf-dummy -Cllvm-args=--irobf-cie -Cllvm-args=--irobf-cfe
cargo +<toolchain name> build --release
set RUSTFLAGS=
```
### via [`cargo-rrea`](https://github.com/ParkSnoopy/cargo-rrea):
> [!WARNING]
> Windows not tested natively
```bash
cargo install cargo-rrea --locked
cargo rrea build --release
```
> Install will download and bundle `rustc` inside `cargo-rrea` subcommend (this will download the latest release `stage1` artifact from release)  
> Build will output obfuscated `elf/exe` and `.so/.dll` under `target/release/dist/`  

## 🚧 Issue  

### 💥 Incompatibility  
Maybe some obfuscation flag can cause incompatibility with the crate used in the project. <br>
- Using the `--irobf-fla` flag with the `windows-rs` crate compile failed.  
- Using the `--irobf-fla` flag with the `rand` crate compile failed. (exit code: 0xc0000005, STATUS_ACCESS_VIOLATION)  

<br>  
<br>  

---
# 🛠️ How to Build

- On Linux (with ninja)
```bash
cmake -S llvm -B build -GNinja -DCMAKE_INSTALL_PREFIX="./Release" -DLLVM_ENABLE_PROJECTS="" -DLLVM_TARGETS_TO_BUILD="X86" -DLLVM_INSTALL_UTILS=ON -DLLVM_INCLUDE_TESTS=OFF -DLLVM_BUILD_TESTS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_BUILD_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_ENABLE_BACKTRACES=OFF -DLLVM_BUILD_DOCS=OFF -DBUILD_SHARED_LIBS=OFF -DCMAKE_BUILD_TYPE=Release
```

- On Windows (with MSBuild)
```bash
cmake -S llvm -B build -DCMAKE_INSTALL_PREFIX="./Release" -DLLVM_ENABLE_PROJECTS="" -DLLVM_TARGETS_TO_BUILD="X86" -DLLVM_INSTALL_UTILS=ON -DLLVM_INCLUDE_TESTS=OFF -DLLVM_BUILD_TESTS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_BUILD_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_ENABLE_BACKTRACES=OFF -DLLVM_BUILD_DOCS=OFF -DBUILD_SHARED_LIBS=OFF -DCMAKE_BUILD_TYPE=Release -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded
```

## Used Version
- [repo `rust-lang/llvm-project` branch `rustc/23.1-2026-07-22`](https://github.com/rust-lang/llvm-project/commit/92e03afdfa564c44fe05fac9cc43180df9a9859d)
- [repo `ParkSnoopy/Arkari` branch `llvm-23.x`](https://github.com/ParkSnoopy/Arkari/commit/826cc52b21d4bef42186906edf87977dd6ecd264)

## Used Config
`config.toml` for building `rust-lang/rust`

> Replace `"target-triple"` by wanted target triple  
> (e.g. "x86_64-unknown-linux-gnu" or "x86_64-pc-windows-msvc" etc.)  

```toml
change-id = 999999

[llvm]
targets          = "X86"
download-ci-llvm = false
link-shared      = false
ninja            = true

[build]
build  =  "target-triple"
host   = ["target-triple"]
target = ["target-triple"]
extended = false
submodules = true

[target.target-triple]
llvm-config   = "/path/to/-DLLVM_INSTALL_PREFIX/bin/llvm-config"
```

<br>  
<br>  
<br>  

## 💀 How this project was built...

> Check for [`rust-ollvm-20.1.8`'s README](https://github.com/ParkSnoopy/rust_llvm-arkari_ollvm/blob/rust-ollvm-20.1.8/README.md#-how-this-project-was-built) for detailed informations.

---

## ⭐ Star History

<a href="https://www.star-history.com/#ParkSnoopy/rust_llvm-arkari_ollvm&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=ParkSnoopy/rust_llvm-arkari_ollvm&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=ParkSnoopy/rust_llvm-arkari_ollvm&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=ParkSnoopy/rust_llvm-arkari_ollvm&type=date&legend=top-left" />
 </picture>
</a>
