#!/bin/bash
# Report every tool the labs need that is missing or too old, in one run.
#
#   tools/check-env.sh              check the tools of the whole book
#   tools/check-env.sh --part VIII  check only the tools that Part needs
#
# Exit 0 when everything is present, 1 when something is missing or too old,
# 2 on a usage error. The list itself is tools/tools.txt. Only bash builtins
# are used, and nothing newer than the bash 3.2 that macOS ships.

usage() {
    echo "usage: tools/check-env.sh [--part I..XI]" >&2
    exit 2
}

part=""
if [ $# -gt 0 ]; then
    [ "$1" = "--part" ] && [ $# -eq 2 ] || usage
    part="$2"
    case " I II III IV V VI VII VIII IX X XI " in
        *" $part "*) ;;
        *) usage ;;
    esac
fi

# older A B: true when version A is lower than version B, piece by piece.
older() {
    local IFS=.- i a b
    a=($1) b=($2)
    for ((i = 0; i < ${#b[@]}; i++)); do
        ((10#${a[i]:-0} < 10#${b[i]})) && return 0
        ((10#${a[i]:-0} > 10#${b[i]})) && return 1
    done
    return 1
}

case "$0" in
    */*) here="${0%/*}" ;;
    *) here=. ;;
esac
list="$here/tools.txt"
[ -r "$list" ] || { echo "cannot read $list" >&2; exit 2; }

bad=0
checked=0
version='[0-9]+([.-][0-9]+)+'
while IFS=$'\t' read -r name minimum parts command install; do
    case "$name" in '' | '#'*) continue ;; esac
    if [ -n "$part" ] && [ "$parts" != all ]; then
        case ",$parts," in *",$part,"*) ;; *) continue ;; esac
    fi
    checked=$((checked + 1))
    if ! type -P "$name" >/dev/null; then
        printf 'missing  %-20s install: %s\n' "$name" "$install"
        bad=$((bad + 1))
        continue
    fi
    if [ "$minimum" = - ]; then
        printf 'ok       %s\n' "$name"
        continue
    fi
    found="unknown"
    [[ "$($command 2>&1 </dev/null)" =~ $version ]] && found="${BASH_REMATCH[0]}"
    if [ "$found" = unknown ] || older "$found" "$minimum"; then
        # Homebrew installs the version in its own list, so an old list gives an old tool.
        case "$install" in 'brew install '*) install="brew update && $install" ;; esac
        printf 'too old  %-20s found %s, needs %s, install: %s\n' "$name" "$found" "$minimum" "$install"
        bad=$((bad + 1))
    else
        printf 'ok       %-20s %s\n' "$name" "$found"
    fi
done <"$list"

if [ "$bad" -gt 0 ]; then
    echo "$bad of $checked tools need attention"
    exit 1
fi
echo "all $checked tools are ready"
