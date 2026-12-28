# `unidroid` Playbook (Low-Memory ARM32 `armeabi-v7a` & ARM64 `arm64-v8a` Emulator)

`unidroid` (`/usr/bin/unidroid` → `/opt/unidroid/unidroid`, `v0.8.1`, Rust + Unicorn, zero JVM) runs **both 32-bit (`armeabi-v7a`) and 64-bit (`arm64-v8a`)** Android `.so` files at **7–19 MB RSS** (~10×–15× less RAM than Java `unidbg`) with **built-in Android bionic `rootfs`** already installed at `/opt/unidroid/rootfs/` (`lib/` for ARM32 and `lib64/` for ARM64: `libc.so`, `libdl.so`, `libm.so`, `libc++.so`, `libcrypto.so`, `libssl.so`, `libz.so`, `liblog.so`, `libstdc++.so`).

Use **`unidroid`** whenever:
- The target `.so` is **ARM32 (`armeabi-v7a`)** (`runidbg` is ARM64-only).
- You need **input-field sensitivity mapping (`fields`)**, **deterministic memory snapshot diffing (`diff`)**, or **ultra-low-memory multi-instance signing/crypto execution** (`serve` / `batch`) across ARM32 or ARM64.
- You want to cross-verify an ARM64 `.so` output against `runidbg` on a second independent runtime.

*(Full upstream docs live on disk at `/opt/unidroid/README.md`, `/opt/unidroid/DEBUGGING.md`, `/opt/unidroid/ENVIRONMENT.md`, and `/opt/unidroid/skills/unidroid/SKILL.md`.)*

## Step 1: Always `inspect` Before Writing a Driver

Run `inspect` and `inspect --probe` with the bundled rootfs first:

```bash
unidroid inspect --rootfs /opt/unidroid/rootfs /path/to/libtarget.so
unidroid inspect --rootfs /opt/unidroid/rootfs --probe /path/to/libtarget.so
```

Read from the output:
- **Architecture** (auto-detected from the ELF: ARM32 vs ARM64) and `DT_NEEDED` dependency warnings (keep app-private sibling `.so` files in the same directory so the loader resolves them).
- **`Java_` exports** and **`RegisterNatives` bindings** discovered during `JNI_OnLoad`.
- **`Crypto constants`** section — surfaces standard crypto tables both statically and dynamically built during `JNI_OnLoad`.
- **First Java calls** reached during `JNI_OnLoad` (`--probe` answers null/0/false/void, so treat it as a lower bound; a null can short-circuit `JNI_OnLoad` early).

**Done when:** you have the architecture, entry point + JNI signature, missing dependencies, crypto leads, and the first Java calls reached.

## Step 2: Drive Calls via JSON Lines `serve` & `--policy`

Start `unidroid serve` over stdin/stdout (works cleanly from Python stdlib, no Rust build required):

```bash
unidroid serve --rootfs /opt/unidroid/rootfs --process-name com.example.app
```

Protocol rules:
- Send one JSON command per line and flush; read stdout until the command completes with `ok` or `error` (drain stderr separately).
- A `jni` question suspends execution: inspect `op`, `class`, `name`, `sig`, and arguments, build the return value, and send `answer`. Finish innermost nested questions first.
- For an unknown Java call, send `unhandled` to capture the exact crash/stack context, inspect the Java implementation with `rust_asc` / `ddc` / `dexdec`, then add the exact answer.
- Once Java answers stabilize, extract them into a JSON **policy file** and pass `--policy policy.json` to `serve` or `inspect` (use `values` arrays to replay sequential calls in order; uncovered calls still forward to your driver).
- When passing an APK, `unidroid` exposes it zero-copy at `/data/app/<package>-1/base.apk`, maps guest library paths to `/data/app/<package>-1/lib/arm64/<name>` (or `arm/<name>`), and creates `/data/data/<package>/{files,cache}` overlays automatically.

## Step 3: Unique Power Subcommands (`fields` · `diff` · `batch` · `replay`)

- **`unidroid fields`** — automatically mutates input fields across deterministic runs (`--fixed-clock` + `--random-seed`) to report **which input fields affect which exact output bytes** (ideal for black-box signature/token packet segmentation).
- **`unidroid diff`** — compares two deterministic guest memory snapshots to pinpoint exact changed buffers, keys, or state structs.
- **`unidroid batch`** — executes independent JSON Lines jobs in parallel and emits a structured JSON report.
- **`unidroid replay`** — replays a recorded `serve` session and verifies every response stays bit-identical after policy/environment edits.

## Step 4: Crash Triage Rules

1. Save the full error JSON before changing setup. Read `crash.message`, thread ID, backtrace, and registers together.
2. Check ARM32 64-bit argument alignment (AAPCS splits 64-bit `jlong`/`double` across aligned register pairs `r0:r1` / `r2:r3`) when calling plain C exports.
3. For deterministic debugging, pin both clock (`fixed_clock`) and RNG (`random_seed`); address layout, `mmap`/`brk`, thread switching, and futex virtual time are already deterministic in `unidroid`.
