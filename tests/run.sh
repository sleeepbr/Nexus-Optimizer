#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
for file in *.sh modules/*.sh tests/*.sh; do bash -n "$file"; done
desktop-file-validate nobara-optimizer.desktop
export HOME="$(mktemp -d "$PWD/.tests.XXXXXXXX")"
[[ $HOME == "$PWD"/.tests.???????? ]] || exit 1
trap 'rm -rf -- "$HOME"' EXIT
mkdir "$HOME/Área de Trabalho"
xdg-user-dir() { echo "$HOME/Área de Trabalho"; }
export -f xdg-user-dir
./install.sh --desktop
dest=$HOME/.local/share/nobara-optimizer
menu=$HOME/.local/share/applications/nobara-optimizer.desktop
desktop-file-validate "$menu"
cmp "$menu" "$HOME/Área de Trabalho/nobara-optimizer.desktop"
"$dest/nobara-optimizer.sh" --dry-run
[[ ! -d $HOME/.local/state ]]
source "$dest/nobara-optimizer.sh"
mkdir -p "$state"
ui() { return 0; }
progress() { :; }
pkexec() {
    echo "$*" >> "$HOME/admin"
    case $1 in
        */smartctl) echo "197 Current_Pending_Sector 0 100 100 0 Old Always - 2"; return 8;;
        */journalctl) return 126;;
    esac
    return 0
}
flatpak() { echo "$*" > "$HOME/flatpak"; }
find() { echo "$*" > "$HOME/find"; }
lsblk() { printf 'sda disk\nnvme0n1 disk\nzram0 disk\n'; }
systemctl() { :; }
powerprofilesctl() {
    case $1 in
        list) printf '* balanced:\n  %s:\n' "${supported-performance}";;
        get) cat "$HOME/profile";;
        set) echo "$2" > "$HOME/profile";;
    esac
}
echo balanced > "$HOME/profile"
execute Simulação dnf journal flatpak usage temp trim disks
grep -q 'ALERTA' "$report"
grep -q 'Pendentes 2' "$report"
grep -q 'código 126' "$report"
grep -q 'Liberado' "$report"
grep -q 'clean packages' "$HOME/admin"
grep -q -- '--user --unused' "$HOME/flatpak"
grep -q -- '-mtime +7' "$HOME/find"
[[ $(grep -c 'smartctl' "$HOME/admin") == 2 ]]
execute Simulação boost
[[ $(cat "$saved") == balanced && $(cat "$HOME/profile") == performance ]]
execute Simulação restore
[[ ! -e $saved && $(cat "$HOME/profile") == balanced ]]
supported=other
execute Simulação boost
[[ $skipped == 1 && ! -e $saved ]]
ui() { return 1; }
confirm Cancelado dnf || :
[[ $(grep -c 'clean packages' "$HOME/admin") == 1 ]]
(
    kdialog() {
        case " $* " in
            *" --menu "*)
                if [[ -f $HOME/menu ]]; then echo exit
                else touch "$HOME/menu"; echo custom; fi;;
            *" --checklist "*) printf 'trim\nusage\n';;
            *" --progressbar "*) echo 'mock /ProgressDialog';;
            *" --textbox "*) echo "$*" > "$HOME/view";;
        esac
        return 0
    }
    function qdbus-qt6 { echo "$*" >> "$HOME/bus"; }
    source "$dest/nobara-optimizer.sh"
    main
    grep -q 'close' "$HOME/bus"
    grep -q '.log' "$HOME/view"
)
exec 8< "$state"
flock -n 8
kdialog() { echo "$*" >> "$HOME/dialog"; }
export -f kdialog
if "$dest/nobara-optimizer.sh"; then exit 1; fi
grep -q 'Outra instância' "$HOME/dialog"
echo manter > "$dest/pessoal"
echo modificado >> "$menu"
"$dest/uninstall.sh" --yes
[[ -f $menu && -f $dest/pessoal && -f $report && ! -e "$HOME/Área de Trabalho/nobara-optimizer.desktop" && ! -e $dest/nobara-optimizer.sh ]]
echo "Testes aprovados."
