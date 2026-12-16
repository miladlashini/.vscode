#!/usr/bin/env bash
# Copies the user-level VS Code configuration (settings, shortcuts, snippets) between this
# repository and VS Code's user folder, and installs the extensions of extensions.json.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    cat <<EOF
Usage: $(basename "$0") apply | save | extensions

  apply       copy user/ into VS Code's user folder; files that differ are backed up first
  save        copy the user folder's settings, shortcuts and snippets into user/
  extensions  install every extension listed in extensions.json

The user folder is \$VSCODE_USER_DIR if set, else the default one of the system.
EOF
}

user_dir() {
    if [[ -n "${VSCODE_USER_DIR:-}" ]]; then
        echo "$VSCODE_USER_DIR"
    elif [[ "$(uname)" == Darwin ]]; then
        echo "$HOME/Library/Application Support/Code/User"
    else
        echo "${XDG_CONFIG_HOME:-$HOME/.config}/Code/User"
    fi
}

# Copies settings.json, keybindings.json and snippets/ from $1 to $2. With a third argument, a
# file that would change is first copied into that folder.
copy_config() {
    local from="$1" to="$2" backup="${3:-}" file
    while IFS= read -r file; do
        if cmp -s "$from/$file" "$to/$file"; then
            continue
        fi
        if [[ -n "$backup" && -e "$to/$file" ]]; then
            mkdir -p "$(dirname "$backup/$file")"
            cp "$to/$file" "$backup/$file"
            echo "backup: $backup/$file"
        fi
        mkdir -p "$(dirname "$to/$file")"
        cp "$from/$file" "$to/$file"
        echo "copied: $to/$file"
    done < <(cd "$from" && find . -type f \( -path ./settings.json -o -path ./keybindings.json -o -path './snippets/*' \) | sed 's|^\./||')
}

install_extensions() {
    local extension
    sed -n '/"recommendations"/,/]/p' "$here/extensions.json" | grep -oE '"[^"]+\.[^"]+"' | tr -d '"' | while IFS= read -r extension; do
        code --install-extension "$extension" < /dev/null
    done
}

case "${1:-}" in
    apply) copy_config "$here/user" "$(user_dir)" "$(user_dir)/backup-$(date +%Y%m%d-%H%M%S)" ;;
    save) copy_config "$(user_dir)" "$here/user" ;;
    extensions) install_extensions ;;
    *) usage; exit 2 ;;
esac
