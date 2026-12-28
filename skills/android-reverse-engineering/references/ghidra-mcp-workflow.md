# `ghidra` MCP Playbook (`bethington/ghidra-mcp` v7.3.0 · Ghidra 12.2)

The live **`ghidra`** MCP server (`$HOME/.omp/ghidra-mcp-bridge/bin/bridge-mcp-ghidra`, `v7.3.0`) connects to a running Ghidra 12.2 GUI (`GhidraMCP-7.3.0.jar`, `226` HTTP endpoints on port `8089` / Unix socket) or headless server. Pair it with **`zword`** (fast first-pass C) and **`jnisleuth`** (JNI/OLLVM) when you need inline/SIMD string recovery, full write-back struct/symbol curation, P-code dataflow/emulation, or live CodeBrowser debugging.

## Step 1: Connect & Open Program Safely (Crash-Recovery Aware)

1. Call `ghidra.list_instances` → confirm the running Ghidra GUI (`version: "7.3.0"`, `project`, `open_programs`). If multiple instances run, call `connect_instance`.
2. If `open_programs` is empty, call `list_project_files(folder="/")` → `open_program(path="/libtarget.so")`.
3. **Crash recovery rule (`v7.3.0`):** `open_program` refuses programs that have unsaved crash-recovery edits rather than silently discarding them. Pass `recover_unsaved: true` to restore edits into memory (then `save_program` to keep them, or `close_program(save=false)` to discard).
4. **ARM64 SLEIGH check:** On Android ARM64 `.so` binaries, pass `variant="v8A"` to `force_decompile` if Ghidra warns about `AppleSilicon` vs `v8A` ambiguity.

## Step 2: Lazy Tool-Group Loading (225 Grouped Tools)

On connect, only **3 core groups** load automatically to protect context size:
- **`function` (32 tools, default)** — decompile (`force_decompile`), `rename_function` (single + atomic batch `renames`), `create_function` (`items`), `set_function_prototype`, `set_function_calling_convention`, `set_call_site_prototype`, `set_stack_depth_change`, `get_variable_instances`, `split_variable`, `adjust_pointer_offset`, `rename_variables`, `set_variable_type`.
- **`listing` (13 tools, default)** — `find_functions`, `list_strings`, `search_strings`, `list_globals`, `list_class_members`, `list_data_items_by_xrefs`, `get_entry_points`.
- **`program` (34 tools, default)** — `open_program`, `save_program`, `close_program`, `get_metadata`, `read_memory`, `disassemble_function`, `run_ghidra_script`, `run_script_inline`, `reanalyze`.

Load specialist groups on demand with `load_tool_group(group=...)` (or discover exact names via `search_tools(query=...)`) and unload with `unload_tool_group` when done:

| Group | Tools | When to Load |
|---|---:|---|
| **`datatype`** | 34 | Struct/enum/union CRUD (`create_struct`, `recreate_struct`, `modify_struct_field`, `get_struct_layout`, `apply_data_type` batch `items`, `clear_data`) |
| **`analysis`** | 21 | `analyze_dataflow` (PCode-graph), `analyze_control_flow`, `analyze_function_complete`, `find_similar_functions`, crypto detection, memory inspection |
| **`xref`** | 8 | Cross-references, call graphs, incoming/outgoing calls, data refs |
| **`emulation`** | 2 | Targeted P-code function emulation for hash resolution and isolated crypto paths |
| **`debugger`** | 16 | Live CodeBrowser Debugger integration (attach, breakpoints, step, registers, memory) |
| **`malware`** | 5 | Anti-analysis detection, suspicious instructions, IOC extraction |
| **`decompile-tree`** | 6 | Hierarchical multi-function decompilation trees |
| **`documentation`** | 11 | Function hashing, cross-binary docs, undocumented function discovery |
| **`symbol`** / **`comment`** | 4 / 4 | `create_label` (namespace/primary), `rename_symbol` (batch `renames`, `kind=namespace\|class`), plate/decompiler/disassembly comments |

## Step 3: High-Impact `v7.2.0`–`v7.3.0` Reversing Primitives

- **Fix reused decompiler variables (`split_variable`):** When Ghidra merges unrelated values into one variable (`uVar1`), call `get_variable_instances` to inspect merge groups & defining instructions, then `split_variable` (by `instruction_address` and/or `merge_group`) — GhidraMCP re-decompiles transactionally and rolls back if the split does not persist cleanly.
- **Fix C++ / Rust interior pointers (`adjust_pointer_offset`):** Apply Ghidra's `ADJ()` relative-pointer offset on `this` or container member pointers without corrupting pointer width/storage.
- **Localized overrides without wrecking signatures:** Use `set_call_site_prototype`, `set_stack_depth_change`, and `set_function_calling_convention` instead of rewriting full prototypes.
- **Safe in-place struct edits:** `recreate_struct` (accepts `category`/`category_path` and `description`) updates structs **in place** (`replaced_in_place`) so embedded/referencing structs stay valid instead of decaying into `-BAD-`; `modify_struct_field` preserves field comments; `clear_data` undefines malformed data items cleanly without altering bytes.
- **Atomic bulk refactors:** Prefer batch `renames` / `items` on `rename_function`, `create_function`, `rename_symbol`, and `apply_data_type` — every batch is atomic (rolls back completely on any failure).

## Cross-Tool Synergy

1. **With `zword`:** Use `zword` for sub-second first-pass C and struct skeletons; cross-check raw `&g_...` inline/SIMD strings (`builtin_strncpy`) in `ghidra`, and sync symbols/comments/prototypes bidirectionally with `zword interop-export` / `zword interop-import`.
2. **With `jnisleuth`:** After `jnisleuth.resolve_apk_jni_map` (and `deobfuscate` on OLLVM `BR X8`), run `jnisleuth.sync_ghidra_jni_types` to populate all 233 `JNIEnv*` vtable slots in Ghidra so decompiled JNI calls render as `(*env)->GetStringUTFChars(...)` instead of raw offset calls.
3. **With `runidbg` / `unidroid`:** Once dynamic traces recover decrypted keys, struct layouts, or algorithm names, write them back permanently into the Ghidra database via `datatype` / `function` / `comment` tools and call `save_program`.
