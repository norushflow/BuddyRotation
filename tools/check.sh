#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
lua_bin=${WOW_LUA:-$(command -v luajit || command -v lua5.1 || command -v lua)}
luac_bin=${WOW_LUAC:-$(command -v luac5.1 || command -v luac)}
while IFS= read -r file; do "$luac_bin" -p "${file//\\//}"; done < <(grep -v -e '^#' -e '^$' BuddyRotation.toc)
"$lua_bin" tests/startup.lua
"$lua_bin" tests/presets.lua
"$lua_bin" tests/brand.lua
"$lua_bin" tests/locales.lua
"$lua_bin" tests/elvui.lua
"$lua_bin" tests/ellesmereui.lua
python3 -B tests/test_sync.py
python3 tools/sync.py --check
[[ -s Media/Icon.tga ]]
echo 'BuddyRotation OK'
