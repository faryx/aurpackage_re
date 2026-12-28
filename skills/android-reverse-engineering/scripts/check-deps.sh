#!/usr/bin/env bash
# check-deps.sh — Verify dependencies and report what's missing
# Output includes machine-readable INSTALL:<dep> lines for each missing dependency.
# The install-dep.sh script can install each one.
set -euo pipefail

REQUIRED_JAVA_MAJOR=17
errors=0
missing_required=()
missing_optional=()

echo "=== Android Reverse Engineering: Dependency Check ==="
echo

# --- Java ---
java_ok=false
if command -v java &>/dev/null; then
  java_version_output=$(java -version 2>&1 | head -1)
  java_version=$(echo "$java_version_output" | sed -n 's/.*"\([0-9]*\)\..*/\1/p')
  if [[ -z "$java_version" ]]; then
    java_version=$(echo "$java_version_output" | grep -oE '[0-9]+' | head -1)
  fi
  if [[ "$java_version" == "1" ]]; then
    java_version=$(echo "$java_version_output" | sed -n 's/.*"1\.\([0-9]*\)\..*/\1/p')
  fi

  if [[ -n "$java_version" ]] && (( java_version >= REQUIRED_JAVA_MAJOR )); then
    echo "[OK] Java $java_version detected"
    java_ok=true
  else
    echo "[WARN] Java detected but version $java_version is below $REQUIRED_JAVA_MAJOR"
    errors=$((errors + 1))
    missing_required+=("java")
  fi
else
  echo "[MISSING] Java is not installed or not in PATH"
  errors=$((errors + 1))
  missing_required+=("java")
fi

# --- jadx ---
if command -v jadx &>/dev/null; then
  jadx_version=$(jadx --version 2>/dev/null || echo "unknown")
  echo "[OK] jadx $jadx_version detected"
else
  echo "[MISSING] jadx is not installed or not in PATH"
  errors=$((errors + 1))
  missing_required+=("jadx")
fi

# --- Fernflower / Vineflower ---
ff_found=false
if command -v vineflower &>/dev/null; then
  echo "[OK] vineflower CLI detected"
  ff_found=true
elif command -v fernflower &>/dev/null; then
  echo "[OK] fernflower CLI detected"
  ff_found=true
else
  for candidate in \
    "${FERNFLOWER_JAR_PATH:-}" \
    "$HOME/.local/share/vineflower/vineflower.jar" \
    "$HOME/fernflower/build/libs/fernflower.jar" \
    "$HOME/vineflower/build/libs/vineflower.jar" \
    "$HOME/fernflower/fernflower.jar" \
    "$HOME/vineflower/vineflower.jar"; do
    if [[ -n "$candidate" ]] && [[ -f "$candidate" ]]; then
      echo "[OK] Fernflower/Vineflower JAR found: $candidate"
      ff_found=true
      break
    fi
  done
fi
if [[ "$ff_found" == false ]]; then
  echo "[MISSING] Fernflower/Vineflower not found (optional — better output on complex Java code)"
  missing_optional+=("vineflower")
fi

# --- dex2jar ---
if command -v d2j-dex2jar &>/dev/null || command -v d2j-dex2jar.sh &>/dev/null; then
  echo "[OK] dex2jar detected"
else
  echo "[MISSING] dex2jar not found (optional — needed to use Fernflower on APK/DEX files)"
  missing_optional+=("dex2jar")
fi

# --- Optional: bundletool ---
bt_found=false
if command -v bundletool &>/dev/null; then
  echo "[OK] bundletool detected (optional)"
  bt_found=true
else
  for candidate in \
    "${BUNDLETOOL_JAR_PATH:-}" \
    "$HOME/.local/share/bundletool/bundletool.jar" \
    "$HOME/bundletool/bundletool.jar"; do
    if [[ -n "$candidate" ]] && [[ -f "$candidate" ]]; then
      echo "[OK] bundletool JAR found: $candidate (optional)"
      bt_found=true
      break
    fi
  done
fi
if [[ "$bt_found" == false ]]; then
  echo "[MISSING] bundletool not found (optional — needed to decompile AAB files)"
  missing_optional+=("bundletool")
fi

# --- Optional: apktool ---
if command -v apktool &>/dev/null; then
  echo "[OK] apktool detected (optional)"
else
  echo "[MISSING] apktool not found (optional — useful for resource decoding)"
  missing_optional+=("apktool")
fi

# --- Optional: adb ---
if command -v adb &>/dev/null; then
  echo "[OK] adb detected (optional)"
else
  echo "[MISSING] adb not found (optional — useful for pulling APKs from devices)"
  missing_optional+=("adb")
fi

# --- Optional: Python 3 (needed for Frida) ---
python3_found=false
python3_cmd=""
for cmd in python3 python; do
  if command -v "$cmd" &>/dev/null; then
    py_ver=$("$cmd" --version 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
    py_major=$(echo "$py_ver" | cut -d. -f1)
    if [[ "$py_major" == "3" ]]; then
      python3_found=true
      python3_cmd="$cmd"
      echo "[OK] Python 3 detected: $($cmd --version 2>&1) (optional — needed for Frida)"
      # Check venv module
      if "$cmd" -m venv --help &>/dev/null; then
        echo "[OK] Python venv module available"
      else
        echo "[WARN] Python venv module not available — install python3-venv"
        missing_optional+=("python3-venv")
      fi
      break
    fi
  fi
done
if [[ "$python3_found" == false ]]; then
  echo "[MISSING] Python 3 not found (optional — needed for Frida tools)"
  missing_optional+=("python3")
fi

# --- Optional: Frida venv ---
frida_venv="${FRIDA_VENV_DIR:-$HOME/.local/share/frida-re}/venv"
if [[ -f "$frida_venv/bin/frida" ]]; then
  frida_ver=$("$frida_venv/bin/frida" --version 2>/dev/null | tr -d '\r' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || echo "unknown")
  echo "[OK] Frida tools $frida_ver detected in venv ($frida_venv)"
else
  echo "[MISSING] Frida venv not found (optional — run setup-frida.sh for dynamic analysis)"
  missing_optional+=("frida")
fi

# --- Optional: Frida server on device (via adb) ---
if command -v adb &>/dev/null; then
  device_count=$(adb devices 2>/dev/null | grep -cE '\t(device|emulator)$' || true)
  if (( device_count > 0 )); then
    frida_server_running=false
    if adb shell "su -c 'ps -A 2>/dev/null || ps'" 2>/dev/null | grep -qiE 'frida'; then
      frida_server_running=true
    fi
    if [[ "$frida_server_running" == true ]]; then
      echo "[OK] frida-server process running on device"
    else
      # Check if binary exists even if not running
      frida_on_device=$(adb shell "ls /data/local/tmp/frida-server 2>/dev/null" 2>/dev/null | tr -d '\r' || true)
      if [[ -n "$frida_on_device" && "$frida_on_device" != *"No such file"* ]]; then
        echo "[OK] frida-server binary found on device (not running)"
      else
        echo "[MISSING] frida-server not found on device (optional — run setup-frida.sh --install-server)"
      fi
    fi
  fi
fi

# --- Optional: rust_ASC (stateless millisecond APK/DEX analyzer & radguard exporter) ---
if command -v rust_ASC &>/dev/null; then
  echo "[OK] rust_ASC detected ($(command -v rust_ASC)) (optional — stateless millisecond APK/DEX analysis & MCP)"
else
  echo "[MISSING] rust_ASC not found (optional — stateless millisecond APK/DEX analysis & MCP)"
  missing_optional+=("rust_ASC")
fi

# --- Optional: ddc (javac-verified Rust DEX->Java decompiler & XAPK/APKS merger) ---
if command -v ddc &>/dev/null; then
  ddc_ver=$(ddc --version 2>/dev/null | head -1 || echo "ddc")
  echo "[OK] $ddc_ver detected ($(command -v ddc))"
else
  echo "[MISSING] ddc not found (optional — javac-verified Rust DEX->Java decompiler & MCP)"
  missing_optional+=("ddc")
fi

# --- Optional: rdx (Rust APK/XAPK/APKS/DEX workbench, resources & security plugins) ---
if command -v rdx &>/dev/null; then
  echo "[OK] rdx detected ($(command -v rdx)) (optional — Rust APK/XAPK/resources & 62 MCP tools)"
else
  echo "[MISSING] rdx not found (optional — Rust APK/XAPK/resources & MCP)"
  missing_optional+=("rdx")
fi

# --- Optional: dexdec (Rust Kotlin+Java decompiler, GUI & MCP) ---
if command -v dexdec &>/dev/null; then
  dexdec_ver=$(dexdec --version 2>/dev/null | head -1 || echo "dexdec")
  echo "[OK] $dexdec_ver detected ($(command -v dexdec)) (GUI: $(command -v DexDec 2>/dev/null || echo none), MCP: $(command -v dexdec-mcp 2>/dev/null || echo none))"
else
  echo "[MISSING] dexdec not found (optional — Rust Kotlin+Java decompiler & MCP)"
  missing_optional+=("dexdec")
fi

# --- Optional: jnisleuth (JNI RegisterNatives & OLLVM BR X8 deobfuscator) ---
if command -v jnisleuth &>/dev/null; then
  echo "[OK] jnisleuth detected ($(command -v jnisleuth)) (MCP: $(command -v jnisleuth-mcp 2>/dev/null || echo none))"
else
  echo "[MISSING] jnisleuth not found (optional — JNI RegisterNatives & OLLVM BR X8 deobfuscator)"
  missing_optional+=("jnisleuth")
fi

# --- Optional: zword & zword-mcp (fast Rust native .so static decompiler & IR emulator) ---
if command -v zword &>/dev/null; then
  zword_ver=$(zword --version 2>/dev/null | head -1 || echo "unknown")
  echo "[OK] $zword_ver detected ($(command -v zword)) (optional — sub-second native .so static analysis)"
else
  echo "[MISSING] zword not found (optional — sub-second native .so static analysis)"
  missing_optional+=("zword")
fi
if command -v zword-mcp &>/dev/null; then
  echo "[OK] zword-mcp detected ($(command -v zword-mcp))"
fi

# --- Optional: rea (headless Ghidra + Android triage) ---
if command -v rea &>/dev/null; then
  echo "[OK] rea detected ($(command -v rea)) (optional — APK signature, Flutter/Dart AOT, JNI mapping, headless Ghidra)"
else
  echo "[MISSING] rea not found (optional — APK signature, Flutter/Dart AOT, JNI mapping, headless Ghidra)"
  missing_optional+=("rea")
fi

# --- Optional: runidbg (native ARM64 .so emulator & trace analyzer) ---
runidbg_bin=""
if command -v runidbg-cli &>/dev/null; then
  runidbg_bin=$(command -v runidbg-cli)
elif [[ -x /opt/runidbg/runidbg-cli ]]; then
  runidbg_bin="/opt/runidbg/runidbg-cli"
fi
if [[ -n "$runidbg_bin" ]]; then
  echo "[OK] runidbg-cli detected ($runidbg_bin) (optional — native ARM64 .so emulation & trace analysis)"
else
  echo "[MISSING] runidbg-cli not found (optional — native ARM64 .so emulation & trace analysis)"
  missing_optional+=("runidbg")
fi

# --- Optional: unidroid (low-memory ARM32 + ARM64 .so emulator with bundled bionic rootfs) ---
if command -v unidroid &>/dev/null; then
  rootfs_status="missing"
  [[ -d /opt/unidroid/rootfs/lib && -d /opt/unidroid/rootfs/lib64 ]] && rootfs_status="/opt/unidroid/rootfs (ARM32+ARM64)"
  echo "[OK] unidroid detected ($(command -v unidroid), rootfs: $rootfs_status)"
else
  echo "[MISSING] unidroid not found (optional — low-memory ARM32+ARM64 .so emulator)"
  missing_optional+=("unidroid")
fi

# --- Optional: trace-ui (large-scale ARM64 trace visualizer for GumTrace & unidbg) ---
if command -v trace-ui &>/dev/null; then
  echo "[OK] trace-ui detected ($(command -v trace-ui)) (optional — GumTrace/unidbg trace visualizer & taint DAG)"
else
  echo "[MISSING] trace-ui not found (optional — GumTrace/unidbg trace visualizer)"
  missing_optional+=("trace-ui")
fi

# --- MCP Server Registration Check (Antigravity, OMP, Copilot) ---
echo
echo "--- MCP Server Registrations ---"
for mcp_entry in "Antigravity:${HOME}/.gemini/config/mcp_config.json" "OMP:${HOME}/.omp/agent/mcp.json" "Copilot:${HOME}/.copilot/mcp-config.json"; do
  client_name="${mcp_entry%%:*}"
  mcp_cfg="${mcp_entry#*:}"
  if [[ -f "$mcp_cfg" ]]; then
    configured=()
    for srv in rust_asc dexdec ddc rdx jnisleuth zword rea ghidra runidbg; do
      if grep -q "\"${srv}\"" "$mcp_cfg" 2>/dev/null; then
        configured+=("$srv")
      fi
    done
    if [[ ${#configured[@]} -gt 0 ]]; then
      echo "[OK] ${client_name} MCP (${mcp_cfg}): ${configured[*]}"
    else
      echo "[INFO] ${client_name} MCP (${mcp_cfg}): no RE MCP servers configured"
    fi
  fi
done

# --- Machine-readable summary ---
echo
if [[ ${#missing_required[@]} -gt 0 ]]; then
  for dep in "${missing_required[@]}"; do
    echo "INSTALL_REQUIRED:$dep"
  done
fi
if [[ ${#missing_optional[@]} -gt 0 ]]; then
  for dep in "${missing_optional[@]}"; do
    echo "INSTALL_OPTIONAL:$dep"
  done
fi

echo
if (( errors > 0 )); then
  echo "*** ${#missing_required[@]} required dependency/ies missing. ***"
  echo "Run install-dep.sh <name> to install, or see references/setup-guide.md."
  exit 1
else
  if [[ ${#missing_optional[@]} -gt 0 ]]; then
    echo "Required dependencies OK. ${#missing_optional[@]} optional dependency/ies missing."
    echo "Run install-dep.sh <name> to install optional tools."
  else
    echo "All dependencies are installed. Ready to decompile."
  fi
  exit 0
fi
