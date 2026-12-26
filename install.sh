#!/usr/bin/env bash
set -eu
((EUID!=0)) || exit 1
cd -- "$(dirname -- "$0")"
dest=$HOME/.local/share/nobara-optimizer
menu=$HOME/.local/share/applications/nobara-optimizer.desktop
[[ $HOME =~ ^/[[:alnum:]_./\ -]+$ ]] || { echo "Caminho HOME incompatível com o atalho."; exit 1; }
case ${1:-} in
    --desktop) desktop=yes;;
    --no-desktop) desktop=no;;
    '')
        desktop=no
        if command -v kdialog >/dev/null; then
            if kdialog --yesno "Criar também um atalho na área de trabalho?"; then desktop=yes; fi
        else
            read -rp "Criar atalho na área de trabalho? [s/N] " answer || :
            if [[ $answer == [sS] ]]; then desktop=yes; fi
        fi;;
    *) exit 2;;
esac
if [[ -e $dest || -L $dest || -e $menu || -L $menu ]]; then
    echo "Destino já existente. Desinstale a versão anterior ou verifique os arquivos."; exit 1
fi
if [[ $desktop == yes ]]; then
    folder=$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")
    shortcut=$folder/nobara-optimizer.desktop
    [[ $folder == "$HOME/"* && -d $folder && ! -e $shortcut && ! -L $shortcut ]] || { echo "Área de trabalho indisponível ou atalho existente."; exit 1; }
fi
mkdir -p "${menu%/*}"
mkdir "$dest" "$dest/modules"
install -m 755 nobara-optimizer.sh uninstall.sh "$dest/"
install -m 644 modules/{logger,cleanup,storage,diagnostics,gaming}.sh "$dest/modules/"
awk -v path="$dest/nobara-optimizer.sh" '/^Exec=/ {$0="Exec=\"" path "\""} {print}' nobara-optimizer.desktop > "$dest/nobara-optimizer.desktop"
install -m 755 "$dest/nobara-optimizer.desktop" "$menu"
if [[ $desktop == yes ]]; then
    install -m 755 "$menu" "$shortcut"
    printf '%s\n' "$shortcut" > "$dest/desktop-path"
fi
echo "Instalado em $dest"
