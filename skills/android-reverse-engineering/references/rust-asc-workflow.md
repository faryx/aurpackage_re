# `rust_asc` Workflow Reference (Stateless Millisecond APK/DEX Analysis)

`rust_asc` (`/usr/bin/rust_ASC`, MCP server `rust_asc`) queries APKs directly via memory-mapped DEX scanning with zero preprocessing, zero disk cache, and millisecond latency. Use it as the **first-pass Java/Kotlin/DEX engine** before committing to a full `jadx` decompilation, especially on large APKs (50–400 MB) or multi-APK triage.

## MCP Tools (`call_mcp_tool`, server: `rust_asc`)

All 6 MCP tools are stateless and accept an absolute `apk_path` on the local filesystem.

| Tool | Purpose | Key Arguments |
|---|---|---|
| `getmanifest` | Decode `AndroidManifest.xml` to formatted XML | `apk_path`, optional `output` |
| `listclass` | List class descriptors across all DEX files | `apk_path`, optional `prefix` (case-sensitive), `thread`, `output` |
| `listmethod` | List defined method descriptors without decompiling | `apk_path`, optional `class_name`, `filter` (case-insensitive), `thread`, `output` |
| `liststring` | Search string pools across all DEX files | `apk_path`, optional `filter` (case-insensitive), `thread`, `output` |
| `findrefs` | Cross-DEX code xref search (string / type / method / field) | `apk_path`, `query` (see below), `thread`, `output` |
| `getclass` | Extract minimal in-memory DEX and decompile one class to Java | `apk_path`, `class_name` (dotted or Dalvik `L...;`), `thread`, `output` |

### `findrefs` Query Shapes (MCP)

`query` is a tagged object (`kind`):
- **String xref** (case-sensitive substring): `{"kind": "string", "value": "https://"}`
- **Type xref** (case-sensitive Dalvik descriptor substring): `{"kind": "type", "value": "Lokhttp3/CertificatePinner;"}`
- **Method call xref**: `{"kind": "method", "name": "loadLibrary", "class_name": "java.lang.System", "fuzzy_class": false}` (`name`, `class_name`, or both)
- **Field access xref**: `{"kind": "field", "name": "apiKey", "class_name": "com.example.Config", "fuzzy_class": false}`

### Output Redirection Gotcha

- When `output` is set on `listclass`, `listmethod`, or `liststring`, stdout returns empty and results go only to the file (existing files are overwritten). Use `output` for large lists to keep context clean, then grep/read slices of the file.
- `getclass`, `getmanifest`, and `findrefs` return content directly even when `output` is set.

## CLI-Only Capabilities (`/usr/bin/rust_ASC`)

Two workflows are CLI-only (not exposed in the 6 MCP tools) and run directly via `run_command`:

1. **Full-APK parallel pseudocode export (`radguard` engine)** — exports every class to `.java` in seconds instead of minutes:
   ```bash
   rust_ASC export --thread 16 app.apk ./exported-src
   ```
   *(Put `--thread <N>` immediately after the subcommand.)*

2. **Inheritance & interface implementation search (`extends` / `impl`)** — critical for finding `PreferenceActivity` subclasses (Fragment Injection), `X509TrustManager` implementations (SSL pinning), `Interceptor` classes (OkHttp), or native bridge classes:
   ```bash
   rust_ASC findrefs --thread 16 app.apk extends android.preference.PreferenceActivity
   rust_ASC findrefs --thread 16 app.apk impl javax.net.ssl.X509TrustManager
   rust_ASC findrefs --thread 16 app.apk impl okhttp3.Interceptor
   ```

## Recommended Zero-Index Triage Sequence

1. `getmanifest` → identify package name, exported components, `Application` subclass, `networkSecurityConfig`, `debuggable`.
2. `findrefs` (`kind: "method"`, `name: "loadLibrary"`) → find every native `.so` loader and JNI bridge class in milliseconds.
3. `findrefs` (`kind: "string"`, `value: "https://"`) + `liststring` (`filter: "api"` / `"AIza"` / `"firebaseio"`) → locate network layers, Retrofit/OkHttp clients, and exposed credentials.
4. `getclass` on each hit → read decompiled Java/Kotlin immediately and trace callers via `findrefs` (`kind: "method"`).

## When to Fall Back to `jadx` / `vineflower`

Switch to `decompile.sh` (`jadx` / `vineflower`) when you need:
- Decoded Android resources (`res/values/strings.xml`, `res/xml/network_security_config.xml`, layouts, `assets/`) for `find-firebase-config.sh` or `find-fragment-injection.sh`.
- XAPK / AAB / JAR / AAR inputs (`rust_ASC` targets `.apk` directly).
- Deep deobfuscation renaming (`jadx --deobf`) or higher-fidelity lambda/generics recovery (`vineflower`) on a class where `radguard` pseudocode is unclear.
