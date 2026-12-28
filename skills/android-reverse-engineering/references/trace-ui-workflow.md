# `trace-ui` Playbook (Large-Scale ARM64 Trace Visualizer & Taint DAG)

`trace-ui` (`/usr/bin/trace-ui`, `v0.5.8`, `imj01y/trace-ui` 462★, Tauri 2 + React desktop app) is a dedicated interactive analyzer for massive ARM64 instruction traces (tens to hundreds of millions of lines) captured via **[GumTrace](https://github.com/lidongyooo/GumTrace)** (494★, Frida Gum Stalker real-device tracer) or **[unidbg](https://github.com/zhkl0228/unidbg)** (5.4k★).

## When to Use `trace-ui` vs `runidbg-cli ui`

| Trace Format / Workflow | Tool to Launch |
|---|---|
| `.rtrace` / `.trace` (+ `.ext`) / `.rtape` captured by `runidbg` or `runidbg-zygisk` | **`runidbg-cli ui <file.rtrace> --open`** + **`runidbg` MCP** (`trace_taint`, `trace_decompile`, `trace_vm_analyze`, `trace_crypto_scan`) |
| Huge ARM64 text/binary traces captured by **`GumTrace`** (Android/iOS Frida Stalker) or **`unidbg`** (`traceCode`) | **`trace-ui`** (`/usr/bin/trace-ui`) — auto-detects both GumTrace and unidbg formats on open |

## Key Capabilities of `trace-ui`

- **Zero-Copy `mmap` + Virtual Scrolling:** Opens tens of millions of ARM64 trace lines with constant memory; caches index after first open for sub-second reloads.
- **Backward Taint Slicing:** Start from any output register or memory address and slice backward with independent toggles for data dependencies and control dependencies; export slices as JSON/TXT.
- **Data-Dependency DAG & C Expression Reconstruction:** Builds a visual DAG from target registers/memory and reconstructs C-style expressions to expose hidden OLLVM/VMP data flow.
- **28-Algorithm Crypto Constant Scanner:** Automatically scans trace streams for AES, DES, SM3, MD5, SHA, CRC32, TEA, RC4, and other crypto magic constants.
- **Call-Tree Folding & Live Register/Memory Inspector:** Collapses OLLVM dispatcher noise and inspect exact `x0-x28`/SIMD/memory values at any sequence index.
- **Built-In MCP Server (Desktop-Hosted):** When `trace-ui` is running with a loaded trace, its internal MCP endpoint can also expose the active trace session to AI clients.
