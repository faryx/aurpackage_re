# `jnisleuth` Playbook (JNI Boundary, `RegisterNatives` & OLLVM `BR X8` Deobfuscation)

`jnisleuth` (`/usr/bin/jnisleuth`, MCP server `jnisleuth` via `/usr/bin/jnisleuth-mcp`, `v0.4.0`, `GHIDRA_INSTALL_DIR=/opt/ghidra`) is a surgical bridge between Android DEX `native` methods and stripped/OLLVM-obfuscated ARM64/ARMv7/x86_64 `.so` binaries. Reach for it whenever dynamic `RegisterNatives` hides JNI targets or OLLVM `CSEL + BR X8` indirect jumps break static decompilers (`zword` / Ghidra).

## MCP Tools (`call_mcp_tool`, server: `jnisleuth` — 9 Tools)

| Tool | Purpose | When to Call |
|---|---|---|
| `resolve_apk_jni_map` | Extracts all DEX `native` declarations (APK / Split-APK / `.xapk`) and maps them to exact ELF file offsets in `lib/*.so` (static `Java_*` + `.rodata`/`.data.rel.ro` `JNINativeMethod` triplets) | First step whenever an APK uses `RegisterNatives` or stripped JNI exports |
| `resolve_ollvm_indirect_branches` | Statically resolves OLLVM `CSEL + BR X8` state-machine dispatchers and `.rodata` jump tables in `JNI_OnLoad` (or auto-discovered functions) and can output a patched `.so` | Immediately when `zword` or Ghidra shows unresolved `br x8` / flattened switch dispatchers |
| `extract_jni_onload_strings` | Dumps stack-constructed and XOR-decrypted strings inside `.init_array` and `JNI_OnLoad` | When `JNI_OnLoad` constructs method names, signatures, or keys on the stack |
| `emulate_jni_onload` | Micro-emulates ARM64 `.init_array` constructors and `JNI_OnLoad` (Unicorn or built-in zero-dep pure-ARM64 engine) to harvest runtime-decrypted `RegisterNatives` tables & strings | When `JNINativeMethod` triplets are decrypted at load time instead of sitting plaintext in `.rodata` |
| `trace_jni_upcalls` | Lists every Java reflection callback (`FindClass`, `GetMethodID`, `CallObjectMethod`, `SetByteArrayRegion`) and inline `SVC #0` syscall in a target function | Before writing a `runidbg` or `unidroid` harness — shows exact JNI upcalls to stub |
| `get_cross_boundary_slice` | Returns the Java caller (via `jadx` CLI if available), typed C view, `JNIEnv*` upcalls, and mapped native target in one slice | Rapid Java↔Native handoff inspection |
| `sync_ghidra_jni_types` | Applies full 233-slot `JNIEnv*`, `JavaVM*`, `JNINativeMethod` structs, and recovered signatures into a Ghidra analysis | After mapping dynamic JNI methods so Ghidra pseudocode shows real `(*env)->GetStringUTFChars(...)` instead of raw `*(code **)(param_1 + 0x548)` |
| `sync_ida_jni_types` | Same verified C headers & signatures for IDA Pro 9.0 | When working alongside IDA Pro |
| `generate_html_report` | Generates a self-contained offline JNISleuth Studio interactive HTML report for an APK, Split-APK, or `.so` | Delivering an interactive visual JNI map to the operator |

## High-Value CLI Commands (`/usr/bin/jnisleuth`)

```bash
# 1. Full JNI scan + offline interactive Studio HTML report
jnisleuth scan --apk app.apk --html-report jnisleuth_report.html

# 2. Auto-discover, resolve & patch OLLVM CSEL + BR X8 indirect branches into a clean .so
#    Feed the patched .deobf.so directly into zword / ghidra for clean C decompilation!
jnisleuth deobfuscate --so libtarget.so --offset auto --patch-out libtarget.deobf.so

# 3. Micro-emulate ARM64 .init_array + JNI_OnLoad to harvest decrypted RegisterNatives tables
jnisleuth emulate --so libtarget.so --engine auto

# 4. Launch local JNISleuth Studio web workbench
jnisleuth ui --apk app.apk --port 8765
```

## Power Combo: `jnisleuth` → `zword` / `ghidra` → `runidbg`

1. Run `jnisleuth.resolve_apk_jni_map` (and `emulate_jni_onload` if dynamic tables are encrypted) → get exact `libfoo.so + 0xoffset` for every `native` method.
2. If `JNI_OnLoad` or the target function has OLLVM `BR X8`, run `jnisleuth deobfuscate --so libfoo.so --offset auto --patch-out $HOME/zword/samples/libfoo.deobf.so` → re-open the patched `.so` in **`zword`** or **`ghidra`** for clean decompiled C.
3. Run `jnisleuth.trace_jni_upcalls` → feed the discovered `FindClass`/`GetMethodID` list directly into **`runidbg`** (ARM64) or **`unidroid`** (ARM32/ARM64) policy/harness so your first emulation run passes without trial-and-error crashes.
