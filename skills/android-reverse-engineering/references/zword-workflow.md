# `zword` Workflow Reference (Sub-Second Native Static Analysis & IR Emulation)

`zword` (`/usr/bin/zword`, MCP server `zword` backed by `/usr/bin/zword-mcp`) is a Rust static reverse engineering engine with byte-backed provenance (`observed` vs `inferred`). Use it as the **first-pass native `.so` decompiler** (sub-second whole-binary indexing, clean typed C with struct recovery, ARM64 C++/Rust exception landing pads, and Android `DT_RELR` / `DT_ANDROID_RELR` / `DT_ANDROID_RELA` packed relocation support) before escalating to headless `rea`/Ghidra, live `ghidra` GUI, or `runidbg`.

## Store & Import Root Convention (Important)

- **Shared store:** `$HOME/zword/store` (shared between Antigravity MCP, OMP MCP, and `zword` CLI when `--store $HOME/zword/store` is passed).
- **MCP `--import-root`:** `$HOME/zword/samples`.
  - `zword-mcp` opens files by path **only under `$HOME/zword/samples`** (pass relative paths like `"libtarget.so"` or `"app.apk"`).
  - Stage target `.so` / `.apk` files into `$HOME/zword/samples/` first (e.g., `cp /path/to/libtarget.so $HOME/zword/samples/`), call `import_artifact` once, and **reuse the returned `binary_id`** on every subsequent MCP call (avoids re-hashing the file and works for read-only tools).
  - Alternatively, use the `zword` CLI directly on any local path with `--store $HOME/zword/store` to populate the shared store, then query by `binary_id` over MCP.

## MCP Catalog (`call_mcp_tool`, server: `zword`, mode: `compact`)

22 direct tools are loaded by default, plus 149+ specialist tools reachable via `discover_tools` → `invoke_tool` / `invoke_read_tool`:

| Category | Direct Tools | Notes |
|---|---|---|
| **Import & Metadata** | `import_artifact`, `inspect_artifact`, `list_store`, `metadata` | `inspect_artifact` also lists members inside `.apk` / `.zip` without extracting |
| **Functions & Classes** | `find_function`, `function_at`, `list_functions`, `read_class` | Use `contains: true` / `ignore_case: true` on `find_function`; `read_class` recovers C++ RTTI/vtables |
| **Decompile & Disasm** | `decompile`, `read_decompilation`, `instructions_at` | Pass `assume_entry: true` for stripped function starts known from xrefs/tables |
| **Call Graph & Xrefs** | `callers`, `callees`, `caller_args`, `xrefs` | `caller_args` resolves concrete arguments passed at call sites |
| **Search** | `find_string`, `search_constants`, `search_instructions` | `find_string` uses parameter **`text`** (not `query`) and returns both code callers and `.data.rel.ro` vtable/relocation `data_references`; `search_constants` supports named crypto constants (e.g., `"crc32"`, `"aes"`) |
| **Safe IR Emulation** | `emulate_function` | Interprets Zword's lifted IR (never executes host bytes); accepts `hex:...` and `buf:<len>` args — ideal for pure string decoders, checksums, and small transforms |
| **Specialist Access** | `discover_tools`, `invoke_tool`, `invoke_read_tool` | Accesses DEX/APK JNI bindings, sweeps, DWARF/PDB types, annotations, library signatures, binary diffing, patching, and Ghidra/IDA interop |

## Reading Statuses & Provenance

- `complete` — full coverage for the query.
- `partial` — rows returned are valid, but discovery or analysis hit a bound (check `partial_reasons`; never treat an empty list as proof of absence, especially for indirect/register/vtable calls).
- `preparing` — index build exceeded `budget_ms`; repeat the call or pass a larger `budget_ms` (e.g., `60000` for large `.so`/APKs).
- Always separate **observed** facts (bytes, offsets, symbols, imports, exports, exception tables) from **inferred** output (boundaries, types, `/* arguments inferred */` calls).

## Android-Specific Capabilities (`zword` CLI & Specialist MCP Tools)

- **APK container inspection & JNI binding in one tool:**
  ```bash
  zword inspect app.apk --store $HOME/zword/store
  zword android-jni-binding app.apk ... --store $HOME/zword/store
  zword android-jni-render ... --store $HOME/zword/store
  ```
  *(Also accessible via `zword.discover_tools {"query": "android_jni"}` → `invoke_tool`.)*
- **C++ RTTI & vtable recovery:** `read_class` (MCP) or `zword classes` / `zword class` (CLI).
- **Binary patching preview (AArch64 / x86-64):** `zword assemble`, `zword patch`, `zword patch-preview`, `zword patch-write` (verified by re-decoding assembled bytes and previewing pseudocode diff before writing).
- **Ghidra / IDA interop:** Sync recovered names, comments, and prototypes between Zword and Ghidra using `zword interop-import` (Ghidra XML / IDA `.idc`) and `zword interop-export` (Ghidra / IDAPython scripts).

## When to Pair with `ghidra` / `rea` or Escalate to `runidbg`

- **Pair with `ghidra` / `rea` when:**
  - Rust/C++ inline or SIMD-loaded string constants appear in Zword as raw global pointers (`&g_...`) or hex immediates (`0x74736575`) — Ghidra often resolves `builtin_strncpy` / string labels directly.
  - You need APK signature auditing, Flutter/Dart AOT inspection, protobuf descriptor recovery (`rea`), or interactive manual struct/symbol curation inside CodeBrowser (`ghidra`).
- **Escalate to `runidbg` when:**
  - A function needs real ARM64 execution with `JNIEnv`, Android libc/allocator state, or QuickJS hooks (`emulate_function` is IR-only for pure functions).
  - Static pseudocode hits OLLVM control-flow flattening, custom VMP dispatchers, runtime string decryption, or anti-debug traps.
