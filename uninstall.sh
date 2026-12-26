#!/usr/bin/env bash
set -eu
((EUID!=0)) || exit 1
dest=$HOME/.local/share/nobara-optimizer
menu=$HOME/.local/share/applications/nobara-optimizer.desktop
[[ -d $dest && ! -L $dest && ! -L $dest/modules ]] || exit 1
ref=$dest/nobara-optimizer.desktop
[[ -f $ref && ! -L $ref ]] && grep -Fxq "Exec=\"$dest/nobara-optimizer.sh\"" "$ref" || exit 1
if [[ ${1:-} != --yes ]]; then
    read -rp "Remover o Nobara Optimizer e manter o histórico? [s/N] " answer
    [[ $answer == [sS] ]] || exit 0
fi
remove_launcher() {
    if [[ -f $1 && ! -L $1 ]] && cmp -s "$ref" "$1"; then unlink "$1"
    elif [[ -e $1 ]]; then echo "Atalho alterado preservado em $1"; fi
}
remove_launcher "$menu"
if [[ -f $dest/desktop-path ]]; then
    read -r shortcut < "$dest/desktop-path"
    if [[ $shortcut == "$HOME/"*/nobara-optimizer.desktop ]]; then remove_launcher "$shortcut"; fi
    unlink "$dest/desktop-path"
fi
for file in "$dest"/modules/{cleanup,diagnostics,gaming,logger,storage}.sh "$dest"/{nobara-optimizer.sh,uninstall.sh,nobara-optimizer.desktop}; do
    if [[ -f $file ]]; then unlink "$file"; fi
done
rmdir "$dest/modules" "$dest" 2>/dev/null || echo "Arquivos adicionais preservados."
echo "Desinstalado. Histórico preservado."
