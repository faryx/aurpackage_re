---
description: Reverse engineer Android APK, XAPK, APKS, AAB, DEX, JAR, AAR, and native .so (ARM64 & ARM32) libraries using a star- and strength-prioritized 9-MCP + CLI stack: Java/Kotlin/DEX engines (rust_asc zero-index millisecond xref & radguard export, ddc javac-verified Rust decompiler & XAPK/APKS merger, rdx resource/Kotlin/deeplink/security-plugin workbench, dexdec Kotlin+Java fault-isolated decompiler & live GUI, plus jadx/Vineflower for full resources/scripts); Native static, JNI & OLLVM engines (zword sub-second Rust decompiler & IR decoder emulator, ghidra live GUI + rea headless Ghidra/APK signature/Flutter Dart AOT/JNI map/diffing, and jnisleuth RegisterNatives + OLLVM BR X8 ELF patcher); Dynamic emulation & trace engines (runidbg v0.8.0-rc.1 ARM64 emulator, runidbg-zygisk/librunidbg_agent.so + Frida 16/17 ctrl.shm tracer, .rcap capture/replay, taint slicing, slice-to-C, VMP & .rtape time-travel; unidroid v0.8.1 low-memory ARM32+ARM64 emulator with built-in bionic rootfs, diff & input-field sensitivity; trace-ui visual taint DAG & 28-crypto scanner; Frida adaptive bypass loop), plus Fragment Injection detection and conditional Firebase/Google API testing when Google/Firebase keys are present. Use when reverse engineering Android apps, Kotlin/Java/Flutter/native binaries, or ARM64/ARM32 .so libraries, searching cross-DEX xrefs, decompiling or patching OLLVM/VMP/JNI native code, emulating or tracing dynamic algorithms, analyzing .rtrace/.rtape/GumTrace/unidbg captures, extracting APIs, auditing security/WebView/Intent/Fragment Injection, bypassing RASP/SSL pinning, or testing exposed Google/Firebase credentials.
---

# Android Reverse Engineering

Full-spectrum Android static and dynamic reverse engineering organized into **three prioritized pillars** — ordered by real capability and community adoption — across **9 registered MCP servers** (`rust_asc`, `ddc`, `rdx`, `dexdec`, `zword`, `ghidra`, `rea`, `jnisleuth`, `runidbg`) plus **`unidroid`**, **`trace-ui`**, **`jadx`/`vineflower`**, and **`Frida`**:

- **Pillar 1 — Java / Kotlin / APK / XAPK / AAB / DEX & Resources:** `rust_asc` (`ASC` 2.8k★ / `rust_ASC` 231★) + `ddc` (459★) → `rdx` (203★) → `dexdec` (150★) → `jadx` (52k★) / `vineflower` (2.5k★).
- **Pillar 2 — Native `.so` Static, JNI Boundary & OLLVM Deobfuscation:** `zword` (7k★) → `ghidra` (104k★) + `rea` → `jnisleuth` (20★, surgical OLLVM `BR X8` + `RegisterNatives` patcher).
- **Pillar 3 — Dynamic Execution (ARM64 & ARM32), Tracing, Taint/VMP & Visualization:** `runidbg` (196★, v0.8.0-rc.1 ARM64 + on-device Zygisk/Agent/Frida + `.rcap` capture/replay) → `unidroid` (15★, v0.8.1 **ARM32 `armeabi-v7a` + ARM64** low-memory) → `Frida` adaptive bypass → `trace-ui` (462★, GumTrace/unidbg trace visualizer).

## Prerequisites

- **9 MCP servers** are registered globally across Antigravity (`~/.gemini/config/mcp_config.json`), OMP (`~/.omp/agent/mcp.json`), and Copilot (`~/.copilot/mcp-config.json`): `rust_asc`, `ddc`, `rdx`, `dexdec`, `zword`, `ghidra`, `rea`, `jnisleuth`, `runidbg`.
- **Companion CLI/GUI tools:** `/usr/bin/unidroid` (bundled ARM32+ARM64 bionic rootfs at `/opt/unidroid/rootfs`), `/usr/bin/trace-ui`, `/usr/bin/DexDec`, `/usr/bin/jadx`, `vineflower`, `d2j-dex2jar`, `adb`, and `frida` (`setup-frida.sh`).

Run the dependency checker to verify installed CLI/GUI binaries and MCP registrations:

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/check-deps.sh
```

If anything is missing, follow `$HOME/.agents/skills/android-reverse-engineering/references/setup-guide.md`.

## Priority Tool Matrix (9 MCP Servers + Core Engines)

Invoke MCP tools via `call_mcp_tool` (check `<appDataDir>/mcp/<serverName>/<toolName>.json` for exact schemas). Pick the **highest-priority engine for the exact question** rather than running redundant scans:

### Pillar 1 — Java / Kotlin / APK / XAPK / DEX & Resources

| Priority | Engine (Stars) | Mode / Tools | Where It Dominates | Playbook |
|---|---|---|---|---|
| **P1** | **`rust_asc`** (`ASC` 2.8k★ / `rust_ASC` 231★) | MCP (`6` tools) + CLI `export` / `extends` / `impl` | Fastest stateless cross-DEX `findrefs` (55–136 ms, 0 MB disk cache), instant `getmanifest`, `getclass`, and fastest parallel full-APK export (`radguard`) | [`references/rust-asc-workflow.md`](references/rust-asc-workflow.md) |
| **P1** | **`ddc`** (459★) | MCP (`10` tools) + CLI (`pkg --app`, `--fast`) | Highest-starred Rust DEX→Java decompiler: `javac`-verified Java (DEX 035–041, android-37 `IntDef`, lambda folding), native **XAPK/APKS/APKM** merging, package-grouped `ddc.strings` (`summary=true`), and app-only code export (`ddc pkg --app`) | [`references/java-dex-engines.md`](references/java-dex-engines.md) |
| **P2** | **`rdx`** (203★) | MCP (`62` tools) + GUI/CLI | Built-in security & app-audit queries (`find_network_stacks`, `get_hook_targets`, `get_guard_summary`, `find_config_key_consumers`, `find_webview_chooser_flows`, `list_nav_deeplinks`, `search_kotlin_metadata`, `search_resource_xml`) + built-in analyzer plugins (`retrofit-services`, `webview-sink-tracker`, `intent-redirection-tracker`). Always `close_project` when done with headless projects | [`references/java-dex-engines.md`](references/java-dex-engines.md) |
| **P2** | **`dexdec`** (150★) | MCP (`13` tools) + `/usr/bin/DexDec` GUI | Decompile on demand to **Kotlin or Java**, fault-isolated per-class recovery on heavily obfuscated APKs, `read_archive_resource` (XML/AIDL/JSON), and live desktop editor sync (`get_ui_context`, `reveal_in_ui`) | [`references/java-dex-engines.md`](references/java-dex-engines.md) |
| **P3** | **`jadx`** (52k★) & **`vineflower`** (2.5k★) | CLI (`scripts/decompile.sh`) | Full decoded `resources/` tree required by `find-api-calls.sh`, `find-fragment-injection.sh`, and `find-firebase-config.sh`; AAB (`bundletool`) and JAR/AAR (`vineflower`) | [`references/jadx-usage.md`](references/jadx-usage.md) |

### Pillar 2 — Native `.so` Static Decompilation, JNI Boundary & OLLVM

| Priority | Engine (Stars) | Mode / Tools | Where It Dominates | Playbook |
|---|---|---|---|---|
| **P1** | **`zword`** (7k★, `v0.2.7`) | MCP (`22` compact + `149+` via `discover_tools`) + CLI | Fastest native `.so` (ARM64/ARM32/x86/x86-64) first-pass decompiler: sub-second indexing, highest DecBench score, struct/C++ RTTI/vtable recovery, Android `DT_RELR` & ARM64 C++/Rust exception landing pads, string→vtable `data_references`, `search_constants`, safe IR `emulate_function` for pure decoders, verified `assemble`/`patch-preview`, and Ghidra interop | [`references/zword-workflow.md`](references/zword-workflow.md) |
| **P1** | **`ghidra`** (104k★, `v7.3.0`) + **`rea`** | MCP (`ghidra` live GUI `226` endpoints / `225` lazy-loaded tools + `rea` headless) | `rea`: APK v1–v3.1 signatures, Flutter/Dart AOT, DEX→ELF JNI map, 2-version diffing, ELF hardening/deps, protobuf recovery, headless Ghidra. `ghidra`: resolves inline/SIMD strings (`builtin_strncpy`), interactive CodeBrowser struct/symbol curation (`split_variable`, `adjust_pointer_offset`, in-place `recreate_struct`, atomic batch edits, `recover_unsaved`), P-code emulation, PCode-graph dataflow & live Debugger | [`references/ghidra-mcp-workflow.md`](references/ghidra-mcp-workflow.md) |
| **P2 (Surgical)** | **`jnisleuth`** (20★, `v0.4.0`) | MCP (`9` tools) + CLI (`deobfuscate`, `emulate`, `ui`) | Automated `RegisterNatives` triplet recovery, **OLLVM `CSEL + BR X8` indirect-branch resolver & ELF patcher**, `.init_array`/`JNI_OnLoad` micro-emulation & string extraction, `trace_jni_upcalls`, and 233-slot `JNIEnv*` Ghidra/IDA type sync | [`references/jnisleuth-ollvm.md`](references/jnisleuth-ollvm.md) |

### Pillar 3 — Dynamic Execution (ARM64 & ARM32), Tracing & Visualization

| Priority | Engine (Stars) | Mode / Tools | Where It Dominates | Playbook |
|---|---|---|---|---|
| **P1 (ARM64)** | **`runidbg`** (196★, `v0.8.0-rc.1`) | MCP (`45` tools) + `runidbg-cli` + `runidbg-zygisk` / `librunidbg_agent.so` | **ARM64 (`arm64-v8a`) powerhouse:** `Unicorn`/`Dynarmic`/`KVM` backends, QuickJS + `JNIEnv`, nanosecond virtual clock (`emu_set_time`/`emu_get_time`), 4-stage `.rtrace` funnel, `.rcap` on-device capture & desktop replay, backward/forward taint slicing, slice-to-C (`--fold-rodata --verify-trace --smt2`), VMP analysis, `.rtape` time-travel, `1,141 QPS` HTTP RPC (`serve`), and on-device Zygisk (`ctrl.shm`) + no-Zygisk Frida 16/17 agent | [`references/runidbg/`](references/runidbg/cli-reference.md) |
| **P1 (ARM32 + Low-RAM)** | **`unidroid`** (15★, `v0.8.1`) | CLI (`/usr/bin/unidroid`, `/opt/unidroid/rootfs`) | **ARM32 (`armeabi-v7a`) AND ARM64 (`arm64-v8a`)** in 7–19 MB RSS with bundled bionic `rootfs/lib` & `rootfs/lib64`: `inspect --probe` (crypto constants + `JNI_OnLoad` calls), JSON Lines `serve` + `--policy`, deterministic memory `diff`, and **`fields` (input-field → output-byte sensitivity)** | [`references/unidroid-arm32-arm64.md`](references/unidroid-arm32-arm64.md) |
| **P1 (Live App)** | **`Frida`** | `setup-frida.sh`, `frida-run.sh`, `adb-crash-capture.sh` | Adaptive RASP/root/SSL-pinning bypass, live Java/JNI hooking, runtime key/URL extraction, and triggering `runidbg.withTrace()` on-device | Phase 7 below |
| **P2 (Trace GUI)** | **`trace-ui`** (462★, `v0.5.8`) | Desktop GUI (`/usr/bin/trace-ui`) | Zero-copy `mmap` viewer for huge ARM64 traces from **`GumTrace`** (494★) or **`unidbg`** (5.4k★): backward taint slicing, C-expression DAG, 28 crypto magic scanner, call-tree folding | [`references/trace-ui-workflow.md`](references/trace-ui-workflow.md) |

### End-to-End Multi-MCP Attack Chain

1. **Zero-index APK triage (`rust_asc` + `ddc` + `rea`):** Map manifest, `mainactivity`, package tree, `System.loadLibrary`, URLs/strings, APK signatures, Flutter/Dart AOT, and DEX→ELF JNI bindings in <2 seconds.
2. **Java/Kotlin & security audit (`rdx` + `dexdec` + `ddc`):** Run `rdx` built-in detectors (`find_network_stacks`, `get_guard_summary`, `list_nav_deeplinks`, `webview-sink-tracker`, `intent-redirection-tracker`, `retrofit-services`), read clean Java (`ddc`) or Kotlin (`dexdec`) for target classes, and escalate to `decompile.sh` (`jadx`/`vineflower`) only when full decoded resources or bash scripts (`find-api-calls.sh`, Fragment Injection, Firebase) are required.
3. **JNI boundary & OLLVM cleanup (`jnisleuth` + `zword`):** Resolve dynamic `RegisterNatives` (`jnisleuth.resolve_apk_jni_map` / `emulate_jni_onload`), auto-patch ARM64 OLLVM `CSEL + BR X8` dispatchers (`jnisleuth deobfuscate --patch-out ...`), and stage the clean `.so` into `$HOME/zword/samples/` for sub-second `zword` C decompilation, struct/RTTI recovery, crypto constant search, and pure-decoder IR `emulate_function`.
4. **Static cross-check (`rea` / `ghidra`):** Apply 233-slot `JNIEnv*` types (`jnisleuth.sync_ghidra_jni_types`), resolve inline/SIMD strings (`builtin_strncpy`) that appear as `&g_...` in Zword, audit ELF hardening/protobufs, and sync names via `zword interop-import`/`interop-export`.
5. **Dynamic execution, tracing & verification (`runidbg` ARM64 · `unidroid` ARM32/ARM64 · `Frida` · `trace-ui`):** Pre-harvest required Java callbacks via `jnisleuth.trace_jni_upcalls`, run **`runidbg`** (ARM64 offline / `dynarmic` RPC / on-device Zygisk-Agent + Frida) or **`unidroid`** (ARM32/ARM64 + `fields`/`diff`), pierce OLLVM/VMP via the 4-stage `.rtrace` funnel (or visualize GumTrace/unidbg traces in `trace-ui`), and prove bit-exact parity in an independent Python script across `>=2` captures.

## Workflow

### Fast-Path Workflow Router

Route directly based on the input artifact before running unnecessary phases:

| Target Artifact / Goal | Workflow Route |
|---|---|
| Fast APK/XAPK/APKS/DEX triage, manifest, string/xref search, or single-class Java/Kotlin read (especially 50–400 MB APKs) | **Phase 0 (`rust_asc` + `ddc` + `dexdec`):** `rust_asc.findrefs` for fastest raw xrefs; `ddc.getclass` / `ddc pkg --app` for `javac`-verified Java & XAPK/APKS; `dexdec.decompile_class` for Kotlin output or live DexDec GUI |
| Deep APK audit: network stacks, WebView/Intent/deeplink sinks, Retrofit services, guard summary, or resources/XML | **Phase 0 (`rdx` MCP):** `open_apk` → `find_network_stacks`, `get_guard_summary`, `list_nav_deeplinks`, `run_plugin_analysis`, `search_resource_xml` → `close_project` |
| APK signing check, Flutter/Dart AOT, DEX→ELF JNI map, or 2-version APK diff | **Phase 0 (`rea` MCP):** `inspect_apk_signature`, `identify_flutter_build`, `inspect_dart_aot`, `inspect_android_jni_bindings`, `compare_application_versions` |
| Full APK / XAPK / AAB / DEX / JAR / AAR audit with automated bash scripts (`find-api-calls.sh`, Fragment Injection, Firebase) | **Phase 0** (`rust_asc` + `ddc` + `rdx` + `rea`), then **Phases 1–9**, escalating to **Phase 10** whenever `loadLibrary` / `native` JNI / `.so` appears |
| Native `.so` (ARM64 or ARM32), `RegisterNatives`, OLLVM `BR X8` / VMP, `.rtrace`/`.rtape`/GumTrace capture, or dynamic signature generation | Jump directly to **Phase 10** — Tier 1 **`zword`** → Tier 2 **`jnisleuth`** (OLLVM/JNI) + **`rea`/`ghidra`** → Tier 3 **`runidbg`** (ARM64) / **`unidroid`** (ARM32+ARM64) → Tier 4 **`trace-ui`** |

### Phase 0: Fast Zero-Index Triage (`rust_asc` · `ddc` · `rdx` · `dexdec` · `rea` · `zword`)

Map the full Java/Kotlin, resource, and native attack surface in seconds before running a full `jadx` decompilation:

- **Millisecond xrefs & manifest (`rust_asc` + `ddc`):**
  - `rust_asc.getmanifest` or `ddc.manifest` + `ddc.mainactivity` → package, launcher, exported components, `debuggable`, `networkSecurityConfig`.
  - `rust_asc.findrefs` (`loadLibrary`, `"https://"`, Retrofit/OkHttp/cert-pinning types) + `ddc.strings` (`summary: true`) to pinpoint app packages vs SDK noise.
  - Read hit classes cleanly with `ddc.getclass` (`javac`-verified Java), `dexdec.decompile_class` (Kotlin or Java), or `rust_asc.getclass`.
  - CLI shortcuts: `rust_ASC findrefs --thread 16 <apk> extends android.preference.PreferenceActivity` / `impl javax.net.ssl.X509TrustManager`; `ddc pkg <apk> --app -o ./own-src/`.
- **Automated security & structure plugins (`rdx`):**
  - `rdx.open_apk` → run `find_network_stacks`, `get_guard_summary`, `get_hook_targets`, `list_nav_deeplinks`, `find_webview_chooser_flows`, and `run_plugin_analysis` (`retrofit-services`, `webview-sink-tracker`, `intent-redirection-tracker`) → `rdx.close_project`.
- **Signing, Flutter, JNI map & version diff (`rea` + `jnisleuth`):**
  - `rea.inspect_artifact` (`detail: "summary"`), `inspect_apk_signature`, `identify_flutter_build` + `inspect_dart_aot` (if Flutter), `inspect_android_jni_bindings`, `compare_application_versions`.
  - If dynamic `RegisterNatives` or OLLVM `JNI_OnLoad` is suspected, run `jnisleuth.resolve_apk_jni_map` and `jnisleuth.extract_jni_onload_strings`.
- **Sub-second native `.so` preview (`zword`):**
  - Stage extracted `.so` into `$HOME/zword/samples/`, call `zword.import_artifact` → reuse `binary_id` for `find_function`, `find_string` (`text` param), `search_constants`, and `decompile`.

**Completion criterion for Phase 0:** Manifest posture, framework (Java/Kotlin/Flutter/native), app-owned packages, network/security hotspots, all `.so` ABIs (`arm64-v8a` vs `armeabi-v7a`), and JNI targets are mapped; decide whether targeted MCP queries + Phase 10 already solve the task or full decoded resources (Phases 1–9) are required.

### Phase 1: Verify and Install Dependencies

Before decompiling, confirm that the required tools are available — and install any that are missing.

**Action**: Run the dependency check script.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/check-deps.sh
```

The output contains machine-readable lines:
- `INSTALL_REQUIRED:<dep>` — must be installed before proceeding
- `INSTALL_OPTIONAL:<dep>` — recommended but not blocking

**If required dependencies are missing** (exit code 1), install them automatically:

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/install-dep.sh <dep>
```

The install script detects the OS and package manager, then:
- Installs without sudo when possible (downloads to `~/.local/share/`, symlinks in `~/.local/bin/`)
- Uses sudo and the system package manager when necessary (apt, dnf, pacman)
- If sudo is needed but unavailable or the user declines, it prints the exact manual command and exits with code 2 — show these instructions to the user

**For optional dependencies**, ask the user if they want to install them. Vineflower and dex2jar are recommended for best results.

After installation, re-run `check-deps.sh` to confirm everything is in place. Do not proceed to Phase 2 until all required dependencies are OK.

### Phase 2: Decompile

Use the decompile wrapper script to process the target file. The script supports three engines: `jadx`, `fernflower`, and `both`.

**Action**: Choose the engine and run the decompile script. The script handles APK, XAPK, AAB, DEX, JAR, and AAR files.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/decompile.sh [OPTIONS] <file>
```

For **XAPK** files (ZIP bundles containing multiple APKs, used by APKPure and similar stores): the script automatically extracts the archive, identifies all APK files inside (base + split APKs), and decompiles each one into a separate subdirectory. The XAPK manifest is copied to the output for reference.

For **AAB** files (Android App Bundles): the script uses bundletool to generate a universal APK from the bundle, then decompiles it. bundletool must be installed (run `install-dep.sh bundletool`).

For **DEX** files: jadx handles them natively. For Fernflower, dex2jar is used as an intermediate step (same as APK files).

Options:
- `-o <dir>` — Custom output directory (default: `<filename>-decompiled`)
- `--deobf` — Enable deobfuscation (recommended for obfuscated apps)
- `--no-res` — Skip resources, decompile code only (faster)
- `--engine ENGINE` — `jadx` (default), `fernflower`, or `both`

**Engine selection strategy** (prefer zero-JVM Rust engines first; use `decompile.sh` when full decoded resources or bash scripts are required):

| Situation | Engine |
|---|---|
| Millisecond cross-DEX xrefs, manifest, or single-class read (0 MB cache) | **`rust_asc` MCP** (`findrefs`, `getmanifest`, `getclass`) |
| `javac`-verified Java output, XAPK/APKS/APKM merging, or app-only code export | **`ddc` MCP / CLI** (`ddc.getclass`, `ddc pkg <apk> --app -o own/`, `ddc --fast <xapk>`) |
| Fastest full-APK Java pseudocode dump (50–400 MB APK, code only) | **`rust_ASC export --thread 16 <app.apk> <out_dir>`** (`radguard` engine) |
| Kotlin-native apps, fault-isolated heavy obfuscation, or live desktop UI sync | **`dexdec` MCP / GUI** (`decompile_class` Kotlin/Java, `get_ui_context`, `reveal_in_ui`) |
| Resource XML, deeplinks, Kotlin metadata, network stacks & security plugins | **`rdx` MCP** (`open_apk` → plugins/queries → `close_project`) |
| Full decoded `resources/` tree for `find-api-calls.sh`, Fragment Injection, Firebase, or AAB | `decompile.sh` with `jadx` |
| JAR/AAR library analysis or complex Java lambdas/generics/streams | `decompile.sh` with `fernflower` (Vineflower) or `--engine both` |

When using `--engine both`, the outputs go into `<output>/jadx/` and `<output>/fernflower/` respectively, with a comparison summary at the end showing file counts and jadx warning counts. Review classes with jadx warnings in the Fernflower output for better code.

For APK files with Fernflower, the script automatically uses dex2jar as an intermediate step. dex2jar must be installed for this to work.

See `$HOME/.agents/skills/android-reverse-engineering/references/jadx-usage.md` and `$HOME/.agents/skills/android-reverse-engineering/references/fernflower-usage.md` for the full CLI references.

### Phase 3: Analyze Structure

Navigate the decompiled output to understand the app's architecture.

**Actions**:

1. **Read AndroidManifest.xml** from `<output>/resources/AndroidManifest.xml`:
   - Identify the main launcher Activity
   - List all Activities, Services, BroadcastReceivers, ContentProviders
   - Note permissions (especially `INTERNET`, `ACCESS_NETWORK_STATE`)
   - Find the application class (`android:name` on `<application>`)

2. **Survey the package structure** under `<output>/sources/`:
   - Identify the main app package and sub-packages
   - Distinguish app code from third-party libraries
   - Look for packages named `api`, `network`, `data`, `repository`, `service`, `retrofit`, `http` — these are where API calls live

3. **Identify the architecture pattern**:
   - MVP: look for `Presenter` classes
   - MVVM: look for `ViewModel` classes and `LiveData`/`StateFlow`
   - Clean Architecture: look for `domain`, `data`, `presentation` packages
   - This informs where to look for network calls in the next phases

### Phase 4: Trace Call Flows

Follow execution paths from user-facing entry points down to network calls.

**Actions**:

1. **Start from entry points**: Read the main Activity or Application class identified in Phase 3.

2. **Follow the initialization chain**: Application.onCreate() often sets up the HTTP client, base URL, and DI framework. Read this first.

3. **Trace user actions**: From an Activity, follow:
   - `onCreate()` → view setup → click listeners
   - Click handler → ViewModel/Presenter method
   - ViewModel → Repository → API service interface
   - API service → actual HTTP call

4. **Map DI bindings** (if Dagger/Hilt is used): Find `@Module` classes to understand which implementations are provided for which interfaces.

5. **Handle obfuscated code**: When class names are mangled, use string literals and library API calls as anchors (Retrofit annotations and URL strings are never obfuscated). For rapid cross-DEX caller tracing on large APKs without grepping gigabytes of files, query `rust_asc.findrefs` (`kind: "string"`, `"method"`, `"field"`, or `"type"`) and `rust_asc.getclass` directly.

See `$HOME/.agents/skills/android-reverse-engineering/references/call-flow-analysis.md` for detailed techniques and grep commands.

### Phase 5: Extract and Document APIs

Find all API endpoints and produce structured documentation.

**Action**: Run the API search script for a broad sweep.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/
```

Additional options:
- `--context N` — Show N lines of context around each match (recommended: `--context 3`)
- `--report FILE` — Export results as a structured Markdown report
- `--dedup` — Deduplicate results by endpoint/URL

Targeted searches:
```bash
# Only Retrofit
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --retrofit

# Only hardcoded URLs
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --urls

# Only auth patterns
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --auth

# Only Kotlin coroutines/Flow patterns
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --kotlin

# Only RxJava patterns
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --rxjava

# Only GraphQL patterns
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --graphql

# Only WebSocket patterns
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --websocket

# Only security patterns (cert pinning, exposed secrets, debug flags)
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --security

# Full analysis with context and Markdown report
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --context 3 --dedup --report report.md
```

Then, for each discovered endpoint, read the surrounding source code to extract:
- HTTP method and path
- Base URL
- Path parameters, query parameters, request body
- Headers (especially authentication)
- Response type
- Where it's called from (the call chain from Phase 4)

**Document each endpoint** using this format:

```markdown
### `METHOD /path`

- **Source**: `com.example.api.ApiService` (ApiService.java:42)
- **Base URL**: `https://api.example.com/v1`
- **Path params**: `id` (String)
- **Query params**: `page` (int), `limit` (int)
- **Headers**: `Authorization: Bearer <token>`
- **Request body**: `{ "email": "string", "password": "string" }`
- **Response**: `ApiResponse<User>`
- **Called from**: `LoginActivity → LoginViewModel → UserRepository → ApiService`
```

See `$HOME/.agents/skills/android-reverse-engineering/references/api-extraction-patterns.md` for library-specific search patterns and the full documentation template.

### Phase 6: Security Patterns Scan

Run the automated security sweep over the decompiled source to surface security-relevant patterns. This is the static baseline that Phase 8 (Security Analysis & Vulnerability Audit) later synthesizes together with the runtime findings from Phase 7.

**Action**: Run the security-focused search:

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-api-calls.sh <output>/sources/ --security --context 3
```

Look for and flag:
- **Disabled certificate pinning** — custom `TrustManager` that trusts all certs, `ALLOW_ALL_HOSTNAME_VERIFIER`
- **Exposed secrets** — hardcoded passwords, API keys, encryption keys in source code
- **Debug flags left on** — `BuildConfig.DEBUG` checks, staging URLs, verbose logging
- **Weak crypto** — MD5 hashing, ECB mode encryption, hardcoded IVs/salts
- **Network Security Config** — check `res/xml/network_security_config.xml` for `cleartextTrafficPermitted="true"` or overly broad trust anchors

These raw findings feed Phase 8. Targeted vulnerability hunting (e.g. Fragment Injection) and the RASP/anti-tamper synthesis from Phase 7's dynamic analysis happen in Phase 8.

### Phase 7: Dynamic Analysis with Frida (Adaptive Loop)

Use Frida to observe and modify app behavior at runtime. **Do not use pre-built generic bypass scripts.** Instead, generate custom Frida scripts based on what the static analysis (Phases 3–6) revealed in the decompiled code, then iterate based on crash logs and runtime behavior.

This phase requires a connected device/emulator. The user likely already has frida-server on their device — detect it first before offering to install anything.

#### Step 7.1: Setup Frida Environment

**Action**: Run the Frida setup script. It detects the existing environment before changing anything.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/setup-frida.sh
```

The script performs these checks in order:
1. **adb connectivity** — is a device/emulator connected?
2. **frida-server on device** — checks common paths (`/data/local/tmp/frida-server`, etc.) and running processes
3. **frida-server version** — extracts version from the binary on device
4. **Python 3 + venv module** — required for frida-tools
5. **Creates/reuses venv** — at `~/.local/share/frida-re/venv`, installs `frida-tools` matching the device's frida-server version
6. **Version match validation** — warns if client/server versions diverge
7. **Connectivity test** — runs `frida-ps -U` to verify end-to-end

If frida-server is missing from the device, the script prints instructions. To auto-install:
```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/setup-frida.sh --install-server
```

**Important**: The venv ensures frida-tools never pollutes the global Python environment. The version matching ensures client and server are compatible. If the user already has a working frida-server, the script adapts to their version instead of forcing an upgrade.

Read the machine-readable output lines (`FRIDA_VENV=`, `FRIDA_SERVER_VERSION=`, `FRIDA_DEVICE=`, `FRIDA_STATUS=`) to configure subsequent steps.

#### Step 7.2: Baseline Crash Check (Before Any Hooks)

Before writing any Frida script, check if the app even runs on this device. Many apps with RASP will crash immediately on rooted devices/emulators.

**Action**: Launch the app and capture crash diagnostics.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/adb-crash-capture.sh -p <package>
```

Options:
- `-t <seconds>` — monitoring window (default: 10)
- `-a <activity>` — launch specific activity instead of auto-detect
- `-o <dir>` — save logcat/crash logs to directory
- `-v` — include full logcat in output

Read the machine-readable output:
- `APP_STATUS=running` — app is fine, proceed to runtime analysis
- `APP_STATUS=crashed` — check `CRASH_SIGNAL`, `CRASH_EXCEPTION`, `CRASH_MESSAGE`
- `APP_STATUS=exited` — app quit without a visible crash (common RASP pattern: `System.exit()` or `Process.killProcess()`)

The script also outputs:
- **JAVA CRASH** section — full stack trace from `FATAL EXCEPTION`
- **NATIVE CRASH** section — signal info and native backtrace
- **RASP/SECURITY INDICATORS** — log lines mentioning security, root, frida, tamper, integrity, debug, hook
- **APP LOG** — last 50 lines from the app's PID

If the app runs fine (status=running), skip to Step 7.4 for runtime analysis.
If the app crashes or exits, proceed to Step 7.3.

#### Step 7.3: Adaptive Bypass Loop

This is the core of dynamic analysis. Use the decompiled code from previous phases combined with crash logs to understand WHY the app is dying, then generate a targeted Frida script to bypass that specific check.

**The loop**:

```
1. Read crash output from Step 7.2 (or previous iteration)
2. Identify the protection mechanism:
   - Cross-reference crash class/method with decompiled code
   - Follow the stack trace back to the triggering check
   - Look for the RASP/security indicators in logs
3. Read the relevant decompiled source to understand the check logic
4. Generate a Frida script that specifically disables that check
5. Run the script and capture new crash output
6. If still crashing: repeat from step 1 (new crash = new check to bypass)
7. If running: proceed to Step 7.4
```

**How to identify protection mechanisms from crash data**:

| Crash Pattern | Likely Cause | Where to Look in Decompiled Code |
|---|---|---|
| `System.exit(0)` in stack trace | RASP calling `System.exit()` | Search for `System.exit` and `Process.killProcess` calls |
| `SecurityException` | Permission or integrity check | Search for the exception class in decompiled code |
| `SIGABRT` from native code | Native anti-tamper (frida detection, lib integrity) | Check `.so` libraries loaded by the app, search for `dlopen`, `ptrace`, `frida` strings |
| App starts then immediately closes (no crash) | `finish()` called on Activity, or `System.exit()` in `onCreate` | Read the launcher Activity's `onCreate()`, look for conditional `finish()` calls |
| `RootBeer`, `SafetyNet`, `Play Integrity` in logs | Root/integrity detection SDK | Search for the SDK's package in decompiled code |
| `ssl`, `certificate`, `pin` in crash | SSL pinning preventing traffic inspection | Search for `CertificatePinner`, `TrustManager`, network security config |
| `frida`, `xposed`, `substrate` in logs | Instrumentation framework detection | Search for string constants checking process names, ports, or loaded modules |

**How to generate the bypass script**:

Read the decompiled source of the method that performs the check. Understand:
- What does the method return? (boolean, int, void)
- Is it Java or native?
- Does it run once (in `onCreate`) or continuously (background thread)?
- What is the expected "safe" return value?

Then write a Frida script that hooks that specific method. Examples of patterns (adapt to actual code):

For a Java method returning boolean:
```javascript
Java.perform(function() {
    var cls = Java.use('com.example.security.RootChecker');
    cls.isDeviceRooted.implementation = function() {
        console.log('[bypass] RootChecker.isDeviceRooted() called, returning false');
        return false;
    };
});
```

For a native function:
```javascript
var funcAddr = Module.findExportByName("libsecurity.so", "Java_com_example_NativeCheck_verify");
if (funcAddr) {
    Interceptor.replace(funcAddr, new NativeCallback(function() {
        console.log('[bypass] native verify() called, returning 0');
        return 0;
    }, 'int', []));
}
```

For `System.exit()` prevention (when you don't know the exact check yet):
```javascript
Java.perform(function() {
    var System = Java.use('java.lang.System');
    System.exit.implementation = function(code) {
        console.log('[bypass] System.exit(' + code + ') blocked');
        // Don't call the original — app stays alive
        // Check the stack trace to find who's calling this:
        console.log(Java.use("android.util.Log").getStackTraceString(
            Java.use("java.lang.Throwable").$new()
        ));
    };
});
```

**Action**: Save the generated script to a temp file and run it:

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/frida-run.sh \
  -p <package> -l /tmp/bypass.js -t 15
```

Options:
- `-t <seconds>` — timeout (default: 30)
- `--pause` — suspend app on spawn, useful for early hooks before any app code runs
- `--attach` — attach to running process instead of spawning
- `-e "<code>"` — inline JavaScript instead of a file
- `--output-dir <dir>` — save stdout/stderr/crash to files

Read the output:
- `FRIDA_RESULT=success` — bypass worked, app is running
- `FRIDA_RESULT=crash` — check the CRASH LOG section, identify the next check to bypass
- `FRIDA_RESULT=connection_failed` — frida-server issue, re-run setup-frida.sh
- `FRIDA_RESULT=timeout` — app ran for the full timeout window (usually means success)

**If the app crashes again**: read the new crash log, cross-reference with decompiled code, identify the NEXT protection check, add another hook to the script, and run again. Each iteration should bypass one more check. Common pattern: apps have 3–5 layered checks.

**Important considerations**:
- Use `--pause` (spawn gating) when the check runs in `Application.onCreate()` — this ensures hooks are in place before any app code executes
- If the app uses a background thread for continuous checks, hook `Thread.start()` or the specific `Runnable` to neutralize it
- If native checks use `ptrace(PTRACE_TRACEME)`, hook `ptrace` via `Interceptor.replace`
- If the app checks for frida-server's default port (27042), the frida-server can be started on a different port: `frida-server -l 0.0.0.0:1337`
- Log stack traces in your hooks — they reveal the call chain leading to the check, which helps find related checks

#### Step 7.4: Runtime Analysis

Once the app is running (with or without bypass scripts), use Frida for the actual analysis goals.

**Generate analysis scripts based on what static analysis found.** Do not use generic scripts — target the specific classes, methods, and patterns identified in Phases 3–6.

Common analysis patterns (adapt to the actual code found):

**Intercept HTTP traffic** — hook the specific HTTP client the app uses (identified in Phase 5):
```javascript
// Example: if static analysis found OkHttp usage
Java.perform(function() {
    var OkHttpClient = Java.use('okhttp3.OkHttpClient');
    var RealCall = Java.use('okhttp3.internal.connection.RealCall');
    // Hook based on actual classes found in the decompiled code
});
```

**Monitor crypto operations** — hook the specific encryption methods found in Phase 6:
```javascript
// Example: if static analysis found AES usage in com.example.crypto.CryptoHelper
Java.perform(function() {
    var helper = Java.use('com.example.crypto.CryptoHelper');
    // Hook the specific encrypt/decrypt methods found
});
```

**Trace method calls** — when static analysis shows a call flow but you need to verify it at runtime:
```bash
# Use frida-trace for quick method tracing (uses the venv)
$FRIDA_VENV/bin/frida-trace -U -f <package> -j 'com.example.api.*!*'
```

**Action**: Write the analysis script, run it, and interpret results:

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/frida-run.sh \
  -p <package> -l /tmp/analysis.js -t 60 --output-dir ./frida-output/
```

If bypass hooks are needed alongside analysis hooks, combine them in a single script — bypass hooks first, then analysis hooks.

#### Step 7.5: Iterate and Document

After each Frida run, document:
- What protection was found and how it was bypassed
- What runtime behavior was observed that static analysis couldn't show
- Any new endpoints, keys, or tokens discovered at runtime

Feed runtime findings back into the API documentation from Phase 5 — runtime analysis often reveals:
- Dynamically constructed URLs that don't appear in static code
- Encryption keys loaded from server responses
- Token refresh flows that are only triggered under specific conditions
- Feature flags that change API behavior

### Phase 8: Security Analysis & Vulnerability Audit

Synthesize the automated sweep from Phase 6 with the runtime findings from Phase 7, then run targeted vulnerability detectors for issues the generic sweep does not catch.

**Carry forward from Phase 6**: review every flag the `find-api-calls.sh --security` sweep produced (disabled certificate pinning, exposed secrets, debug flags, weak crypto, Network Security Config) and confirm each by reading the surrounding decompiled code — raw grep hits are leads, not findings, until you read the code.

**Carry forward from Phase 7**:
- **RASP/Anti-tamper** — document what protections were found, how robust they are, and what was needed to bypass them

**Targeted vulnerability hunting**: combine **`rdx` MCP built-in security plugins** (`get_guard_summary`, `find_webview_chooser_flows`, `list_nav_deeplinks`, `find_config_key_consumers`, `run_plugin_analysis` with `webview-sink-tracker`, `intent-redirection-tracker`, `dependency-confusion-auditor`) with the issue-specific bash detectors below. Each has its own playbook in `references/`.

#### Fragment Injection (exported PreferenceActivity)

Android `PreferenceActivity` honours an Intent extra (`:android:show_fragment`) that selects which Fragment class to instantiate. An exported (or launchable) activity that does this without a restrictive `isValidFragment()` override lets an attacker instantiate arbitrary internal fragments inside the victim's process/UID — bypassing UI gating and access controls.

**Action**: Run the detector against the decompiled output.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-fragment-injection.sh \
  <output>/ --report <output>/fragment-injection-report.md --json <output>/fragment-injection.json
```

Read the machine-readable output:
- `TARGET_SDK_VERSION=<n>` — drives the `isValidFragment` gate (see below).
- `FRAG_INJECTION_CANDIDATE=<class>` — an exported/launchable `PreferenceActivity` that is injectable: `always_true` override, OR `missing` override with `targetSdk < 19` (or unknown). Exit 0 if any candidate exists, exit 2 if none.
- `FRAG_INJECTION_BROKEN=<class>` — `missing` override with `targetSdk ≥ 19`: the app crashes on injection instead of being exploited. Broken, not vulnerable — report as a robustness issue.
- `IS_VALID_FRAGMENT=<class>:<status>` — `missing`, `always_true`, or `whitelist` (only `whitelist` is safe).
- `SHOW_FRAGMENT_READER` / `DYNAMIC_FRAGMENT_LOAD` — code that reads the extra or does `Fragment.instantiate`/`FragmentFactory`/`Class.forName` from Intent extras. `DYNAMIC_FRAGMENT_LOAD` is the relevant surface for modern AndroidX apps (which don't use `PreferenceActivity`); `ANDROIDX_PREFERENCE` flags when the modern preference API is in use.

For each candidate, confirm dynamically: launch the activity via adb with the `:android:show_fragment` extra set to an internal fragment, and observe logcat/Frida for the fragment instantiating (lifecycle logs or a fragment-stack crash). Use `--pause` Frida spawn gating to hook the **candidate subclass's** `isValidFragment`/`Fragment.instantiate` before `onCreate`.

See `$HOME/.agents/skills/android-reverse-engineering/references/android-fragment-injection.md` for the full detection-→-exploitation-→-classification playbook, adb and Frida commands, and remediation guidance.

### Phase 9: Firebase & Google API Testing (Conditional)

**Only run this phase if the decompiled app contains Google API keys or Firebase configuration.** If none are present, skip it entirely — do not invent keys, do not hit Google endpoints speculatively.

This phase is strictly for apps the user is authorized to test (their own apps, signed engagements, or bug-bounty programs that explicitly permit it). Confirm authorization before running write/create probes (Realtime DB `PUT`, Dynamic Links creation, FCM send) or billable probes (Maps, Vision, Translate, etc.).

#### Step 9.1: Detect Firebase/Google configuration (gatekeeper)

**Action**: Run the detection script against the decompiled output. Its exit code drives the rest of the phase.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/find-firebase-config.sh \
  <output>/ --env /tmp/fb-env.sh --json /tmp/fb-env.json
```

The script scans `res/values/strings.xml`, `AndroidManifest.xml`, `assets/google-services.json`, `assets/appsettings.json`, and the full decompiled tree for values matching `AIza[0-9A-Za-z_\-]{35}` and known Firebase keys (`google_api_key`, `project_id`, `firebase_database_url`, `gcm_defaultSenderId`, `google_app_id`, `google_storage_bucket`, `default_web_client_id`).

Read the machine-readable output:
- `FIREBASE_FOUND=true` or `GOOGLE_API_KEY_FOUND=true` (exit 0) → proceed to Step 9.2.
- Both `false` (exit 2) → **skip the rest of Phase 9 entirely** and move on to the final deliverables.

The `--env` file produced on success is ready to `source` before running any Firebase/Google request (`API_KEY`, `PROJECT_ID`, `DB_URL`, `APP_ID`, `GCM_SENDER_ID`, `PACKAGE`, `OAUTH_CLIENT_ID`, `STORAGE_BUCKET`, plus an `API_KEYS` array for apps that ship multiple keys).

#### Step 9.2: Confirm authorization

Before running any probe, confirm with the user that the app is in scope for Firebase/Google API testing. If the user has not authorized this, stop and report the configuration findings only. Do not proceed to Step 9.3.

#### Step 9.3: Run the test matrix

**Action**: Run the automated matrix against the extracted configuration.

```bash
bash $HOME/.agents/skills/android-reverse-engineering/scripts/test-firebase-google.sh \
  --env /tmp/fb-env.sh --report <output>/firebase-google-report.md
```

Useful flags:
- `--skip-billable` — skip Section 9 (Maps/AI/YouTube) to avoid billable calls on the target project.
- `--skip-writes` — skip Realtime DB `PUT`, Dynamic Links creation, and FCM `send` (use when authorization covers reads only).
- `--only auth,rtdb,firestore` — restrict to specific sections (`auth`, `rtdb`, `firestore`, `remoteconfig`, `storage`, `dynamiclinks`, `fcm`, `gemini`, `billable`).
- `--api-key <KEY>` — override the key (useful when iterating through multiple keys from `API_KEYS`).

The script runs the full playbook in `$HOME/.agents/skills/android-reverse-engineering/references/firebase-google-api-testing.md` — Firebase Auth (signup, signin, OIDC providers, phone, OOB codes, enumeration), Realtime DB (unauth and authenticated reads, rules, write test), Firestore (list root, common collections, authenticated Bearer), Remote Config (`firebase:fetch`), Cloud Storage (both bucket conventions), Dynamic Links (open redirect / phishing check), FCM legacy send, Gemini (`/files`, `/models`, `/cachedContents`, `gemini-pro:generateContent` — TruffleSecurity vector), and billable Maps/AI/YouTube/Cloud Functions probes.

Each probe is classified as `VULNERABLE`, `SAFE`, `BLOCKED`, `NOT_FOUND`, `OK`, `ERROR-200`, `INFO`, or `NETWORK_ERROR`. When Firebase Auth returns an `idToken` (anonymous or email signup open), the script captures it and reuses it as `$JWT` for the authenticated Realtime DB / Firestore / lookup probes in the same run.

Read the final machine-readable output:
- `PROBE_COUNT=<n>` — how many endpoints were exercised.
- `VULN_COUNT=<n>` — how many returned exploitable data.
- `REPORT_FILE=<path>` — Markdown report with per-probe status, verdict, and response excerpt.

#### Step 9.4: Iterate across multiple keys

If `find-firebase-config.sh` reported `API_KEY_COUNT > 1`, re-run `test-firebase-google.sh` with each additional key (`source /tmp/fb-env.sh && test-firebase-google.sh --api-key "${API_KEYS[1]}" --report <output>/firebase-google-report-key2.md`). Different keys often belong to different GCP projects with different APIs enabled — a key that looks safe on project A may be wide open on project B.

#### Interpreting results

See `$HOME/.agents/skills/android-reverse-engineering/references/firebase-google-api-testing.md` for the full response-interpretation table (`SERVICE_DISABLED`, `PERMISSION_DENIED`, `ADMIN_ONLY_OPERATION`, `OPERATION_NOT_ALLOWED`, `NO_TEMPLATE`, etc.) and for the raw curl commands to re-run any single probe manually.

### Phase 10: Native `.so` Static Decompilation (`zword` · `jnisleuth` · `rea` · `ghidra`) & ARM64/ARM32 Emulation, Tracing & Visualization (`runidbg` · `unidroid` · `trace-ui`)

Run this phase for standalone native `.so` reversing (**ARM64 `arm64-v8a` and ARM32 `armeabi-v7a`**, plus x86/x86-64), existing `.rtrace`/`.trace`/`.rtape`/GumTrace/unidbg captures, or any `native` JNI / native crypto / OLLVM / VMP subsystem surfaced during Phases 0–7.

#### Step 10.1: Select Tooling Tier & Acquisition Mode

Escalate across four complementary native tiers — start with the fastest static engine and escalate only when obfuscation, ARM32/ARM64 dynamic state, or on-device OS checks demand it:

- **Tier 1 — Fast Static Decompilation & Pure-Function IR Emulation (`zword` 7k★, MCP / CLI):**
  - Stage the `.so` into `$HOME/zword/samples/` and call `zword.import_artifact` (reuse `binary_id` across all calls; or run `zword` CLI with `--store $HOME/zword/store`).
  - Use `find_function`, `list_functions`, `find_string` (param `text`, returns code callers + `.data.rel.ro` vtable/relocation `data_references`), `search_constants` (e.g., `"crc32"`, `"aes"`), `decompile`, `callers`/`callees`/`caller_args`/`xrefs`, and `read_class` (C++ RTTI/vtables) — supports Android `DT_RELR`/`DT_ANDROID_RELR`/`DT_ANDROID_RELA` and ARM64 C++/Rust exception landing pads.
  - Run `zword.emulate_function` (`hex:...` / `buf:<len>` args) on pure decoders/checksums, and `discover_tools` → `invoke_tool` (or CLI) for `android-jni-binding`, `assemble`, `patch-preview`, and Ghidra interop.
- **Tier 2 — JNI Boundary, OLLVM `BR X8` Patching & Deep Static Cross-Check (`jnisleuth` · `rea` · `ghidra` 104k★):**
  - **`jnisleuth` MCP / CLI:** When dynamic `RegisterNatives` hides native targets or OLLVM `CSEL + BR X8` dispatchers break static C output, run `resolve_apk_jni_map`, `emulate_jni_onload`, `extract_jni_onload_strings`, `trace_jni_upcalls`, and **`resolve_ollvm_indirect_branches` / `jnisleuth deobfuscate --offset auto --patch-out <clean.so>`** — then feed the patched `.so` back into `zword` or `ghidra`. Call `sync_ghidra_jni_types` to apply all 233 `JNIEnv*` vtable slots into Ghidra.
  - **`rea` (headless Ghidra) & `ghidra` (live GUI `v7.3.0`):** Cross-check inline/SIMD string constants (`builtin_strncpy` that appear as raw `&g_...` in Zword), audit ELF hardening/deps (`inspect_binary_hardening`, `inspect_elf_dependencies`), recover protobuf descriptors, and curate structs/variables in CodeBrowser (`get_variable_instances`/`split_variable`, `adjust_pointer_offset`, in-place `recreate_struct`, atomic batch renames, P-code `analysis`/`emulation`/`debugger` groups, plus `zword interop-export`/`interop-import`).
- **Tier 3 — Dynamic Native Emulation, On-Device Hybrid Tracing & Deobfuscation (`runidbg` v0.8.0-rc.1 ARM64 · `unidroid` v0.8.1 ARM32+ARM64):**
  - **ARM64 (`arm64-v8a`) primary — `runidbg` MCP (`45` tools) / `runidbg-cli` / `runidbg-zygisk`:** Full ARM64 + `JNIEnv` emulation (`unicorn` for trace/GDB, `dynarmic` for fast compute / `1,141 QPS` `serve` RPC, `kvm` on ARM64 hosts), nanosecond virtual clock (`emu_set_time`/`emu_get_time`), backward/forward taint slicing, slice-to-C (`--fold-rodata --verify-trace --smt2`), VMP analysis, `.rtape` time-travel, and on-device `runidbg-zygisk` (`ctrl.shm` 0ms) or no-Zygisk `librunidbg_agent.so` + Frida 16/17 bridge.
  - **ARM32 (`armeabi-v7a`) & low-RAM ARM64 — `unidroid` (`/usr/bin/unidroid`, `/opt/unidroid/rootfs`):** Always run `unidroid inspect --rootfs /opt/unidroid/rootfs --probe <lib.so>` first (surfaces arch, `Java_`/`RegisterNatives`, crypto constants, and first Java calls), then drive via JSON Lines `serve` + `--policy`, map input→output byte sensitivity with `unidroid fields`, or diff deterministic memory snapshots with `unidroid diff`.
- **Tier 4 — Large-Scale Trace Visualization (`runidbg-cli ui` · `trace-ui` 462★):**
  - Open `.rtrace`/`.rtape` in `runidbg-cli ui <file> --open`; open massive `GumTrace` (494★) or `unidbg` (5.4k★) ARM64 traces in `/usr/bin/trace-ui` for zero-copy `mmap` browsing, backward taint DAG → C expressions, and 28-algorithm crypto scanning.

| Target Characteristics | Recommended Tier / Mode | Playbook Reference |
|---|---|---|
| Fast first-pass `.so` triage, clean typed C, struct/RTTI recovery, string→vtable xrefs, crypto constants, or pure-function decoder testing | **Tier 1: `zword` MCP / CLI** (`import_artifact` → `find_string` / `decompile` / `emulate_function`) | [`references/zword-workflow.md`](references/zword-workflow.md) |
| Hidden `RegisterNatives`, encrypted `JNI_OnLoad`, OLLVM `CSEL + BR X8` dispatchers, or 233-slot `JNIEnv*` Ghidra typing | **Tier 2: `jnisleuth` MCP / CLI** (`resolve_apk_jni_map`, `resolve_ollvm_indirect_branches`, `emulate_jni_onload`, `sync_ghidra_jni_types`) | [`references/jnisleuth-ollvm.md`](references/jnisleuth-ollvm.md) |
| Inline/SIMD string resolution, ELF hardening/deps, protobuf recovery, or live CodeBrowser struct/variable curation & P-code dataflow | **Tier 2: `rea` (headless Ghidra) or `ghidra` (live GUI `v7.3.0`)** (`open_binary` / `open_program` → `force_decompile`, `split_variable`, `adjust_pointer_offset`, `load_tool_group`) | [`references/ghidra-mcp-workflow.md`](references/ghidra-mcp-workflow.md) |
| **ARM64 (`arm64-v8a`)** `.so` with OLLVM, VMP, JNI calls, runtime crypto, or high-QPS RPC generation | **Tier 3: `runidbg` Offline QuickJS / MCP Emulation** (`runidbg-cli run --freeze-layout` or MCP `emu_create` + `emu_load`; `unicorn` for trace, `dynarmic` + `serve` for compute) | [`references/runidbg/js-emulation.md`](references/runidbg/js-emulation.md) |
| **ARM32 (`armeabi-v7a`)** `.so`, ultra-low-RAM multi-instance execution, input-field byte sensitivity (`fields`), or memory `diff` | **Tier 3: `unidroid` CLI** (`unidroid inspect --rootfs /opt/unidroid/rootfs --probe`, `serve`, `fields`, `diff`) | [`references/unidroid-arm32-arm64.md`](references/unidroid-arm32-arm64.md) |
| Coupled to `libsscronet.so`, Binder, Keystore/TEE, live ART objects, or kernel signal stacks (`SIGRTMAX` + `siglongjmp`) | **Tier 3: On-Device Hybrid Tracing** (`runidbg-zygisk` `ctrl.shm` or `librunidbg_agent.so` + Frida + `scripts/zygisk-trace.sh`) | [`references/runidbg/zygisk-ondevice.md`](references/runidbg/zygisk-ondevice.md) |
| Existing `.rtrace`/`.rtape` captures vs massive `GumTrace`/`unidbg` captures | **Tier 3/4:** 4-Stage Trace Funnel (`runidbg-cli` / `runidbg` MCP) or **`trace-ui`** desktop visualizer | [`references/runidbg/cli-reference.md`](references/runidbg/cli-reference.md) · [`references/trace-ui-workflow.md`](references/trace-ui-workflow.md) |

#### Step 10.2: Execute the 4-Stage Trace Funnel

Follow these four stages in order rather than reading assembly linearly from sequence `#0`:

1. **Stage 1 — Macro Triage (build the execution map)**:
   ```bash
   runidbg-cli triage ./traces/ --top 20
   runidbg-cli crypto-scan target.rtrace
   runidbg-cli calltree target.rtrace --max-depth 5 --min-insns 2000
   runidbg-cli funcs target.rtrace --elf ./libtarget.so --sort insns --top 25
   runidbg-cli strings target.rtrace --only-writes --min-len 4 --limit 100
   ```
   Complete Stage 1 once every trace window, crypto candidate, and decrypted runtime buffer is mapped.

2. **Stage 2 — Denoise & Falsify Labels**:
   - Treat `crypto-scan` tags as leads: inspect candidate input/output buffers with `mem --addr <addr> --len <N> --at <seq> --hexdump` to separate real ciphertext from stack RC4 string decryption or lookup noise.
   - Skip init string decryptors (one-shot `.bss` loops or 256B ascending `0x20..0x7e` stack tables); inspect final output buffers with `strings --final-only --dedup-addr`.
   - Collapse quadratic opaque predicates and MBA arithmetic (`2*(a|b)-(a^b)`) automatically via dynamic traces and `decompile --fold-rodata`.
   - Check inline `SVC #0` syscalls and `.text` `MEM_READ` self-CRC loops via `dump --seq-range a..b`.

3. **Stage 3 — Targeted Deep-Dive Router**:

   | Finding | Deep-Dive Technique |
   |---|---|
   | **Custom Bytecode VM / VMP** | Frame 1 VM call or 1 round (`--from-seq`..`--at`) and pierce first with `decompile --fold-rodata --verify-trace <ref.rtrace>`; use `vm --seq-range a..b --merge-by-bcmem` when indirect `br` branches require ISA / `--base-reg` / VM-Exit recovery |
   | **Unknown Protocol / Framing** | Capture `>=3` traces across varying inputs/timestamps, locate the encoding boundary (`search --pc libtarget.so+0xoff` + `regs --at <seq>`), and run `batch-diff` to segment bytes into `CONST` / `MONO` / `ENUM` / `DYN` |
   | **Output Origin or Key/Input Flow** | Find the last write via `search --addr <out> --only-writes` (avoids heap-reuse tail ghosts), then run `taint --mode backward` (or `--mode forward` from a key/input) |
   | **Modified Standard Crypto** | Find state-array overwrite cadence via `search --addr <state> --only-writes`, frame **1 single round**, and run `dump` + `decompile --fold-rodata --smt2` |
   | **Unreached Static Subsystems** | Extract one confirmed runtime constant/instruction fingerprint (cipher key pattern, VMP dispatcher address, or inline `svc #0` / `br Xn` bytes) and batch-scan `.rodata`/`.text` offline |

   Full command recipes live in `$HOME/.agents/skills/android-reverse-engineering/references/runidbg/reversing-playbooks.md`.

4. **Stage 4 — Bit-Exact Verification Gate**:
   - Cross-check dynamic variables vs. true constants across `>=2` captures using `--verify-trace` or `batch-diff` so counters (`seq`) and per-request masks are identified reliably.
   - Verify the final recovered algorithm in an independent read-only Python script asserting bit-exact byte equality against concrete outputs dumped from `>=2` distinct traces before reporting success.

#### Step 10.3: Critical `v0.7.0+` / `v0.8.0-rc.1` Guardrails

- Use 64-bit `BigInt` register APIs (`ctx.reg64`, `emu.regs.get64`, `value64`) in QuickJS hooks to keep full precision above `2^53 - 1`.
- Pass `--freeze-layout` (or `freezeLayout: true`) for reproducible probes/diffs so guest heap allocations remain deterministic across runs.
- Record with `level: "full"` whenever `.ext` memory/HLE events are needed (`taint`, `decompile`, `mem`, `vm`, `strings`, `search --addr/--bytes`); check `stats.truncated` and raise `capacity` when saturated.
- Qualify module-relative `--pc libtarget.so+0xoff` in multi-module traces (`+0xoff` defaults to the first entry in `.modules`).
- Pair `decompile --fold-rodata` with `--verify-trace <second.rtrace>` and `--elf <lib.so>` so per-request runtime values stay symbolic instead of folding into false constants.
- Pull on-device captures with `bash $HOME/.agents/skills/android-reverse-engineering/scripts/zygisk-trace.sh pull` (or `su -c 'cp ... /data/local/tmp/'` + `adb pull`) to keep `.rtrace` archives binary-clean without PTY `\r\n` corruption.
- Select `unicorn` (for trace/GDB) or `dynarmic` (for fast compute) on `x86_64` Linux hosts (`kvm` backend applies only to ARM64 hosts).

---

At the end of the workflow, deliver:

1. **Decompiled source** in the output directory
2. **Architecture summary** — app structure, main packages, pattern used
3. **API documentation** — all discovered endpoints in the format above
4. **Call flow map** — key paths from UI to network (especially authentication and main features)
5. **Security findings** — certificate pinning status, exposed secrets, debug flags, crypto issues, Fragment Injection exposure (candidates, `isValidFragment` status, adb/Frida confirmation)
6. **Dynamic analysis results** (if Phase 7 was performed):
   - Protection mechanisms found and bypass scripts generated
   - Runtime-only discoveries (dynamic URLs, keys, tokens, feature flags)
   - Frida scripts used (saved in the output directory for reproducibility)
7. **Firebase & Google API findings** (if Phase 9 was performed):
   - Extracted configuration values (`find-firebase-config.sh` output / env file)
   - Per-probe verdicts from `test-firebase-google.sh` (the Markdown report)
   - Highlighted `VULNERABLE` findings with the response excerpt and impact
   - Any additional keys tested and their separate reports
8. **Native `.so` & Multi-MCP Triage Results** (if Phase 0 / Phase 10 was performed):
   - Zero-index Java/Kotlin & APK triage (`rust_asc` / `ddc` / `dexdec` hits, `rdx` security plugin findings, `rea` APK signature posture & Flutter/Dart AOT provenance)
   - JNI & OLLVM recovery (`jnisleuth` `RegisterNatives` map, patched OLLVM `.so`, `JNIEnv*` upcall map)
   - Static native analysis (`zword` `binary_id`, recovered structs/RTTI/landing pads, IR `emulate_function` outputs, plus `rea`/`ghidra` cross-checked inline strings & annotations)
   - Dynamic execution & tracing artifacts (`runidbg` QuickJS/RPC script or `runidbg-zygisk`/`librunidbg_agent.so` config for ARM64; `unidroid` `inspect`/`policy`/`fields`/`diff` for ARM32 & ARM64; `.rtrace` / `trace-ui` triage summary)
   - Recovered algorithm (verified pseudo-C slice + independent bit-exact Python verification result across `>=2` captures)

Use `--report report.md` on find-api-calls.sh to generate a structured Markdown report automatically.

## References

- `$HOME/.agents/skills/android-reverse-engineering/references/java-dex-engines.md` — Priority playbook for `ddc` (459★, 10 MCP tools), `rust_asc` (`ASC` 2.8k★ / `rust_ASC` 231★), `rdx` (203★, 62 MCP tools & security plugins), and `dexdec` (150★, Kotlin+Java & live GUI)
- `$HOME/.agents/skills/android-reverse-engineering/references/rust-asc-workflow.md` — `rust_asc` MCP (6 stateless tools) and CLI (`export`, `findrefs extends/impl`) zero-index APK/DEX workflow
- `$HOME/.agents/skills/android-reverse-engineering/references/zword-workflow.md` — `zword` (7k★) MCP (22 compact tools + 149+ specialist tools) and CLI native `.so` static decompilation, `--import-root` staging, IR `emulate_function`, and Ghidra interop
- `$HOME/.agents/skills/android-reverse-engineering/references/ghidra-mcp-workflow.md` — `ghidra` MCP `v7.3.0` (Ghidra 12.2, 226 endpoints, 225 lazy-loaded tools): crash recovery (`recover_unsaved`), `split_variable`, `adjust_pointer_offset`, in-place `recreate_struct`, atomic batches, P-code emulation & live Debugger
- `$HOME/.agents/skills/android-reverse-engineering/references/jnisleuth-ollvm.md` — `jnisleuth` MCP (9 tools) and CLI: `RegisterNatives` recovery, OLLVM `CSEL + BR X8` patching, `.init_array`/`JNI_OnLoad` micro-emulation, and 233-slot `JNIEnv*` Ghidra/IDA sync
- `$HOME/.agents/skills/android-reverse-engineering/references/unidroid-arm32-arm64.md` — `unidroid` (`v0.8.1`) ARM32 `armeabi-v7a` + ARM64 low-memory emulation using `/opt/unidroid/rootfs`, `inspect --probe`, `serve`/`--policy`, `fields`, and `diff`
- `$HOME/.agents/skills/android-reverse-engineering/references/trace-ui-workflow.md` — `trace-ui` (462★) large-trace `mmap` visualizer for `GumTrace` (494★) & `unidbg` captures: backward taint DAG & 28 crypto scanner
- `$HOME/.agents/skills/android-reverse-engineering/references/setup-guide.md` — Installing Java, jadx, Fernflower/Vineflower, dex2jar, and optional tools (plus Frida venv/server setup)
- `$HOME/.agents/skills/android-reverse-engineering/references/jadx-usage.md` — jadx CLI options and workflows
- `$HOME/.agents/skills/android-reverse-engineering/references/fernflower-usage.md` — Fernflower/Vineflower CLI options, when to use, APK workflow
- `$HOME/.agents/skills/android-reverse-engineering/references/api-extraction-patterns.md` — Library-specific search patterns and documentation template
- `$HOME/.agents/skills/android-reverse-engineering/references/call-flow-analysis.md` — Techniques for tracing call flows in decompiled code
- `$HOME/.agents/skills/android-reverse-engineering/references/firebase-google-api-testing.md` — Phase 9 playbook: Firebase Auth, Realtime DB, Firestore, Remote Config, Storage, Dynamic Links, FCM, Gemini, billable Maps/AI probes
- `$HOME/.agents/skills/android-reverse-engineering/references/android-fragment-injection.md` — Phase 8 playbook: detecting and exploiting Fragment Injection via exported PreferenceActivity, adb/Frida confirmation, result classification, remediation
- `$HOME/.agents/skills/android-reverse-engineering/references/runidbg/cli-reference.md` — Phase 10 reference: `runidbg-cli` subcommands, `--json` contracts, `.rtrace` packing, and 45 MCP tools
- `$HOME/.agents/skills/android-reverse-engineering/references/runidbg/js-emulation.md` — Phase 10 reference: QuickJS offline emulation, `EnvDiag`, hooks, `good64` patching, HTTP RPC serving, and `.rtape` time-travel debugging
- `$HOME/.agents/skills/android-reverse-engineering/references/runidbg/zygisk-ondevice.md` — Phase 10 reference: `runidbg-zygisk` Unicorn/QBDI module setup, register/mem/string filters, live probe hot-control, and `$HOME/.agents/skills/android-reverse-engineering/scripts/zygisk-trace.sh`
- `$HOME/.agents/skills/android-reverse-engineering/references/runidbg/reversing-playbooks.md` — Phase 10 playbooks: VMP piercing & `vm --merge-by-bcmem`, custom crypto round slicing & SMT-LIB2, `batch-diff` protocol segmentation, and anti-debug triage
