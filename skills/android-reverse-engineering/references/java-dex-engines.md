# Java / Kotlin / APK / DEX Multi-Engine Playbook (`ddc` · `rust_asc` · `rdx` · `dexdec` · `jadx`)

Use the fastest, highest-fidelity engine for each Java/Kotlin/DEX question instead of waiting minutes for a monolithic `jadx` dump. All four Rust engines below run without a JVM and are installed globally with MCP servers.

## Priority Selection Matrix (Ordered by Community Adoption & Strength)

| Priority / Role | Tool (Stars) | Best Used For | Speed / Format Edge |
|---|---|---|---|
| **1. Millisecond Xref & Export** | **`rust_asc`** (`ASC` 2.8k★ / `rust_ASC` 231★) | Fastest raw cross-DEX `findrefs` (string/type/method/field, 55–136 ms on 59–318 MB APKs), instant `getmanifest`, CLI `extends`/`impl`, and fastest full-APK Java export (`rust_ASC export --thread 16`) | Memory-mapped APK, 0 MB disk cache; see [`rust-asc-workflow.md`](rust-asc-workflow.md) |
| **2. Quality-First Rust Decompiler** | **`ddc`** (459★) | Cleanest `javac`-verified Java output (DEX 035–041, `IntDef` android-37 constants, lambda/string-concat folding), prefix class tree, package-grouped string hotspots, app-only code export (`ddc pkg --app`), and native **XAPK / APKS / APKM** merging | 10 stateless MCP tools (`ddc.*`), handles multi-APK splits natively |
| **3. Deep APK Audit, Resources & Plugins** | **`rdx`** (203★) | Built-in security & architecture queries (`find_network_stacks`, `get_hook_targets`, `get_guard_summary`, `find_config_key_consumers`, `find_webview_chooser_flows`, `list_nav_deeplinks`, `search_kotlin_metadata`, `search_resource_xml`) + built-in analyzer plugins (`retrofit-services`, `webview-sink-tracker`, `intent-redirection-tracker`, `dependency-confusion-auditor`) | 62 MCP tools, supports APK/XAPK/APKS/DEX + resources + GUI/headless projects |
| **4. Kotlin Output & Hard Obfuscation** | **`dexdec`** (150★) | Decompile on demand to **Kotlin or Java**, isolate broken/obfuscated classes without failing the project, read decoded XML/AIDL/resources, and sync directly with live **DexDec GUI** (`get_ui_context`, `reveal_in_ui`) | 13 MCP tools + `/usr/bin/DexDec` Tauri workbench |
| **5. Full Resource Tree & Scripts** | **`jadx`** (52k★) + **`vineflower`** (2.5k★) | Full decoded `resources/` tree required by `find-api-calls.sh`, `find-fragment-injection.sh`, `find-firebase-config.sh`; AAB (`bundletool`) and JAR/AAR (`vineflower`) | Use via `scripts/decompile.sh` when scripts or full decoded resources are needed |

---

## `ddc` Playbook (`/usr/bin/ddc`, MCP server: `ddc`)

### MCP Tools (`10` stateless tools)
- **Survey first:** `ddc.info` → `ddc.mainactivity` → `ddc.manifest` → `ddc.listclasses` (returns prefix frontier with counts; set `full: true` for raw names).
- **Hunt targets:** `ddc.strings` (`summary: true` groups string reference sites by package so app code stands out from SDKs), `ddc.findrefs` (owner-class frontier by default; `full: true` for exact hit rows), `ddc.hierarchy` (super/subtypes).
- **Read clean code:** `ddc.getclass` (includes nested/anonymous classes), `ddc.getmethod` (all overloads), `ddc.disasm` (raw Dalvik bytecode).

### High-Value CLI Commands
```bash
# Export ONLY the app's own packages (strips third-party SDK bloat)
ddc pkg app.apk --app -o ./own-src/

# Decompile XAPK/APKS/APKM or merged split APKs directly (halve time with --fast)
ddc base.apk split_config.arm64_v8a.apk -o ./decompiled/
ddc --fast app.xapk -o ./decompiled/

# Single class to stdout or file, or string search with exact locations
ddc app.apk -c com.example.auth.Signer -o -
ddc strings app.apk -f "https://" --with-locations
ddc callers app.apk sendSignedRequest
```

---

## `rdx` Playbook (`/usr/bin/rdx`, MCP server: `rdx`)

### Session Lifecycle (Follow Strictly)
1. Check `rdx.list_instances` first and reuse an already-loaded matching project before opening a duplicate.
2. Open headlessly via `rdx.open_apk` passing **`path`**, **`headless: true`**, and a unique **`request_key`** (e.g., `"audit-app-1"`), then poll `rdx.get_instance_info(instance_id)` until `state == "Running"` and capture `project_id`; pass both `instance_id` and `project_id` to every project tool.
3. Pass exact returned `class_id` (or unique short name) to class tools; if `SYMBOL_NOT_FOUND` returns `candidates`, retry with the exact suggested FQCN.
4. When finished with a headless project you opened, call `rdx.close_project(instance_id, project_id)` to release workers and memory (GUI windows and files on disk remain untouched).

### High-Signal MCP Queries (62 Tools)
- **Network & APIs:** `find_network_stacks`, `run_plugin_analysis` with `retrofit-services`, `find_config_key_consumers`.
- **Security & Attack Surface:** `get_manifest_summary`, `get_manifest_components`, `get_guard_summary`, `get_hook_targets`, `find_webview_chooser_flows`, `list_nav_deeplinks`, `list_analysis_plugins` (`webview-sink-tracker`, `intent-redirection-tracker`, `dependency-confusion-auditor`, `semantic-guard-summary`).
- **Kotlin & Resources:** `search_kotlin_metadata`, `search_resource_xml`, `get_resource_value`, `find_layout_references`, `get_all_resource_file_names`, `get_resource_file`.
- **Obfuscated Code & Call Graphs:** `find_integer_references`, `resolve_switch_case_callers`, `get_lambda_branch`, `get_call_graph`, `get_call_graph_batch`, `find_implementations`, `find_direct_subclasses`, `start_source_search` → `get_source_search_results` → `release_source_search`.

---

## `dexdec` Playbook (`/usr/bin/dexdec`, `/usr/bin/DexDec`, MCP server: `dexdec`)

### MCP Tools (`13` tools)
- **Root requirement:** `dexdec-mcp` enforces `--allow-root <DIR>` (configured with `--allow-root $HOME --allow-root /tmp` in all agent harnesses).
- **Live GUI sync (when user has DexDec desktop open):** call `get_ui_context` first → `open_active_project` / `decompile_active_class` without asking for paths, and use `reveal_in_ui` to highlight findings directly in the user's editor.
- **Headless project flow:** `open_project` (returns `projectId`) → `search_symbols` → `inspect_class` (hierarchy, fields, exact DEX method descriptors without decompiling bodies) → `decompile_class` (pass `projectId`, Dalvik `descriptor` like `"Lcom/example/Foo;"`, and `language: "kotlin"` or `"java"`) / `decompile_method` (pass exact descriptor for overloads) → `find_references` (exact class/field/method refs) → `read_archive_resource` (decoded `AndroidManifest.xml`, XML layouts, AIDL, JSON, images) → `close_project`.
- **Fault isolation:** When `jadx` or `rust_asc` throws decompilation errors on a heavily obfuscated class, query that exact class with `dexdec.decompile_class` (and compare Java vs Kotlin output).
