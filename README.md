# aurpackage_re

Prebuilt Arch Linux (`x86_64`) packages, reproducible `PKGBUILD`s, MCP configs, and the unified **9-MCP Android Reverse Engineering AI skill** (`skills/android-reverse-engineering`).

## Included Packages (`prebuilt/x86_64/` & `pkgbuilds/`)

| Package | Version | Role | Upstream |
| --- | --- | --- | --- |
| `zword-bin` | `0.2.7-1` | Sub-second Rust static native `.so` decompiler, struct/RTTI recovery, IR decoder emulator & MCP (`zword`, `zword-mcp`) | [sai2fast/zword](https://github.com/sai2fast/zword) |
| `rust-asc-bin` | `0.1.2.post1-1` | Stateless millisecond APK/DEX xref search, `radguard` full-APK exporter & MCP (`rust_ASC`) | [MG1937/rust_ASC](https://github.com/MG1937/rust_ASC) |
| `ddc-bin` | `0.1.35-1` | `javac`-verified Rust DEX→Java decompiler, XAPK/APKS merger & MCP (`ddc`) | [ejfkdev/ddc](https://github.com/ejfkdev/ddc) |
| `rdx-bin` | `1.2.0.r1.gff08131-1` | Native Rust APK/XAPK/APKS/DEX workbench, resources, Kotlin metadata, security plugins & 62-tool MCP (`rdx`) | [Ch0pin/rdx](https://github.com/Ch0pin/rdx) |
| `dexdec-bin` | `1.0.2.r35.g08ed478-1` | Rust Kotlin+Java fault-isolated decompiler, Tauri desktop GUI (`DexDec`), CLI & MCP (`dexdec`, `dexdec-mcp`) | [asLody/dexdec](https://github.com/asLody/dexdec) |
| `jnisleuth-mcp` | `0.4.0-1` | `RegisterNatives` recovery, OLLVM `CSEL + BR X8` indirect-branch ELF patcher, Ghidra/IDA JNI sync & MCP (`jnisleuth`, `jnisleuth-mcp`) | [nighthawkk/JNISleuth-MCP](https://github.com/nighthawkk/JNISleuth-MCP) |
| `runidbg-bin` | `0.8.0rc1-1` | Pure-Rust ARM64 `.so` emulator (`Unicorn`/`Dynarmic`/`KVM`), `.rtrace` taint/slice-to-C/VMP, `.rcap` capture/replay, `.rtape` time-travel & 45-tool MCP (`runidbg-cli`) | [tiwe0/runidbg](https://github.com/tiwe0/runidbg) |
| `unidroid-bin` | `0.8.1-1` | Low-memory Rust ARM32 (`armeabi-v7a`) & ARM64 (`arm64-v8a`) `.so` emulator with bundled bionic `rootfs`, `diff` & `fields` (`unidroid`) | [zhoupb01/unidroid](https://github.com/zhoupb01/unidroid) |
| `trace-ui-bin` | `0.5.8-1` | Tauri 2 large-scale ARM64 trace visualizer (`GumTrace` & `unidbg`) with backward taint DAG & 28-crypto scanner (`trace-ui`) | [imj01y/trace-ui](https://github.com/imj01y/trace-ui) |

## Quick Install (Arch Linux / `yay`)

### Option 1 — Install Prebuilt Packages Directly
```bash
git clone https://github.com/faryx/aurpackage_re.git
cd aurpackage_re
./scripts/install-prebuilt.sh
```

Or install any single package:
```bash
yay -U prebuilt/x86_64/zword-bin-0.2.7-1-x86_64.pkg.tar.zst
```

### Option 2 — Rebuild From Permanent Upstream `PKGBUILD`s
```bash
./scripts/build-all.sh
```

### Option 3 — Install / Sync the AI Agent Skill
```bash
./scripts/sync-skill.sh
# Installs into ~/.agents/skills/android-reverse-engineering
```

## MCP Configuration Templates

Ready-to-use templates live in [`mcp-configs/`](mcp-configs/):
- `antigravity-mcp_config.example.json` → `~/.gemini/config/mcp_config.json`
- `omp-mcp.example.json` → `~/.omp/agent/mcp.json`

Create Zword's local store/import directories before first MCP use:
```bash
mkdir -p ~/zword/store ~/zword/samples
```
