#!/usr/bin/env bash
# Checks that can run on any machine without installing or changing anything.
set -u
cd "$(dirname "$(readlink -f "$0")")/.." || exit 1
fail=0
check() { if "${@:2}" >/dev/null 2>&1; then echo "ok    $1"; else echo "FAIL  $1"; fail=1; fi; }

while IFS= read -r f; do
    case $(head -n 1 "$f") in
        '#!/bin/sh'*) check "$f" sh -n "$f" ;;
        *bash*) check "$f" bash -n "$f" ;;
        *python3*) check "$f" python3 -I -c 'import sys; compile(open(sys.argv[1]).read(), "", "exec")' "$f" ;;
    esac
done < <(find . -path ./.git -prune -o -type f -perm -u+x -print)

if command -v fish >/dev/null; then
    for f in config/fish/*/*.fish; do check "$f" fish --no-execute "$f"; done
fi
for f in config/waybar/config.jsonc config/fastfetch/config.jsonc; do
    check "$f" python3 -I -c 'import json, sys; json.load(open(sys.argv[1]))' "$f"
done

# nothing tied to one machine or person
check 'no home paths, UUIDs or monitor names' bash -c \
    '! grep -rnE "/home/[a-z]|UUID=[0-9a-fA-F-]{8}|^[^#]*output +(DP|HDMI)-[0-9]" config local system install.sh'
# the Sway configuration, loaded from a throwaway home
if command -v sway >/dev/null; then
    tmp=$(mktemp -d); mkdir -p "$tmp/.config" "$tmp/run"; chmod 700 "$tmp/run"
    cp -r config/sway "$tmp/.config/"
    report=$(env -i HOME="$tmp" XDG_RUNTIME_DIR="$tmp/run" PATH="$PATH" WLR_BACKENDS=headless \
        WLR_LIBINPUT_NO_DEVICES=1 sway -C --unsupported-gpu 2>&1) || report+=' Error(s) loading config'
    check 'sway configuration' bash -c '! grep -qE "Error on line|Error\(s\) loading config" <<<"$1"' _ "$report"
    rm -rf "$tmp"
fi
exit $fail
