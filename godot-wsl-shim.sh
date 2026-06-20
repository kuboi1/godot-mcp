#!/usr/bin/env bash
# godot-wsl-shim: bridge the WSL -> Windows-exe path boundary for godot-mcp.
#
# godot-mcp runs in WSL but drives the native Windows Godot binary, which only
# understands Windows paths. Any absolute Linux path passed as an argument
# (/mnt/c project paths, /home WSL-side ops script) is translated to its Windows
# form (C:\... or \\wsl.localhost\...) before the real binary is invoked.
# Godot flags (-foo), operation names, JSON params and res:// paths never start
# with '/', so a leading-slash test is a safe discriminator.
set -euo pipefail

readonly GODOT_EXE="${GODOT_WIN_BIN:-/mnt/c/stuff/programs/Godot/4.7/Godot_v4.7-stable_win64_console.exe}"

args=()
for a in "$@"; do
	if [[ "$a" == /* ]]; then
		if w="$(wslpath -w "$a" 2>/dev/null)"; then
			args+=("$w")
		else
			args+=("$a")
		fi
	else
		args+=("$a")
	fi
done

exec "$GODOT_EXE" "${args[@]}"
