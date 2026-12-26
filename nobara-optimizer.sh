#!/usr/bin/env bash
set -u
umask 077
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
for module in logger cleanup storage diagnostics gaming; do
    source "$base/modules/$module.sh" || exit 1
done
state=$HOME/.local/state/nobara-optimizer
scratch=$state/tmp
saved=$state/previous-profile
declare -A labels=(
    [dnf]="Limpar pacotes em cache do DNF (administrador)"
    [journal]="Apagar journal arquivado com mais de 30 dias (administrador)"
    [flatpak]="Remover runtimes Flatpak sem uso do usuário"
    [temp]="Excluir temporários do Optimizer com mais de 7 dias"
    [trim]="Verificar TRIM e agendamento"
    [usage]="Analisar processos e serviços"
    [hardware]="Hardware, temperaturas e falhas"
    [storage]="Uso do armazenamento"
    [disks]="Consultar LVM e SMART por disco (administrador)"
    [game]="Verificar perfis, GPU, GameMode, Vulkan e Mesa"
    [boost]="Salvar o perfil atual e ativar performance"
    [restore]="Restaurar o perfil de energia salvo"
)
ui() { kdialog --title "Nobara Optimizer" --icon preferences-system-performance "$@"; }
service='' object='' bus=''
close_progress() {
    if [[ -n $service ]]; then
        "$bus" "$service" "$object" close >/dev/null 2>&1 || :
        service=''
    fi
}
progress() {
    if [[ -z $service ]]; then
        read -r service object < <(ui --progressbar "$2" 100) || :
        [[ -n $service && -n $object ]] || { ui --error "Falha ao abrir o progresso."; exit 1; }
    fi
    "$bus" "$service" "$object" setLabelText "$2" >/dev/null 2>&1 || :
    "$bus" "$service" "$object" Set org.kde.kdialog.ProgressDialog value "$1" >/dev/null 2>&1 || :
}
confirm() {
    local title=$1 op message='' warning='A exclusão de dados é permanente. '
    if [[ $title == "Gaming Mode" ]]; then warning='A mudança pode persistir até a restauração. '; fi
    shift
    (($#)) || return
    for op in "$@"; do message+="• ${labels[$op]}"$'\n'; done
    ui --yesno "$title

$message
${warning}O relatório será salvo localmente. Continuar?" || return
    execute "$title" "$@"
}
custom() {
    local op items=() selected=() choices
    for op in dnf journal flatpak temp trim usage; do items+=("$op" "${labels[$op]}" off); done
    choices=$(ui --separate-output --checklist "Selecione as operações" "${items[@]}") || return
    while read -r op; do
        case $op in dnf|journal|flatpak|temp|trim|usage) selected+=("$op");; esac
    done <<< "$choices"
    confirm "Otimização personalizada" "${selected[@]}"
}
history() {
    local files=("$state"/*.log) items=() i choice title
    for ((i=${#files[@]}-1;i>=0;i--)); do
        [[ -f ${files[i]} && ! -L ${files[i]} ]] || continue
        title=$(sed -n '2p' "${files[i]}")
        items+=("$i" "$title")
    done
    if (("${#items[@]}"==0)); then ui --msgbox "Nenhum relatório disponível."; return; fi
    choice=$(ui --menu "Relatórios recentes primeiro" "${items[@]}") || return
    [[ $choice =~ ^[0-9]+$ ]] && ui --textbox "${files[choice]}" 880 640
}
gaming() {
    local choice
    choice=$(ui --menu "Perfil atual • $(powerprofilesctl get 2>/dev/null || echo indisponível)
O desempenho pode aumentar consumo e temperatura." game "Verificar compatibilidade" boost "Ativar desempenho" restore "Restaurar perfil anterior") || return
    case $choice in
        game) execute "Gaming Mode" game;;
        boost|restore) confirm "Gaming Mode" "$choice";;
    esac
}
main() {
    local choice
    if ((EUID==0)); then echo "Execute como usuário comum." >&2; exit 1; fi
    if [[ ${1:-} == --dry-run ]]; then
        printf 'Simulação • nenhuma ação executada\n'
        printf '%s\n' "${labels[@]}"
        return
    fi
    has kdialog || { echo "Instale kdialog." >&2; exit 1; }
    bus=$(command -v qdbus-qt6 || command -v qdbus6 || command -v qdbus) || { ui --error "qdbus ausente."; exit 1; }
    has flock || { ui --error "flock ausente."; exit 1; }
    [[ ! -L $state ]] && mkdir -p "$state" && [[ -O $state ]] || exit 1
    exec 9< "$state" || exit 1
    flock -n 9 || { ui --sorry "Outra instância está ativa."; exit 1; }
    trap close_progress EXIT
    trap 'exit 130' INT TERM HUP
    while choice=$(ui --menu "Manutenção e desempenho   •   v1.0.0" safe "Otimização segura" custom "Otimização personalizada" game "Gaming Mode" diag "Diagnóstico completo" history "Histórico de otimizações" about "Sobre" exit "Sair"); do
        case $choice in
            safe) confirm "Otimização segura" dnf journal trim usage;;
            custom) custom;;
            game) gaming;;
            diag)
                if ui --yesno "Incluir consultas administrativas de LVM e SMART? Cada disco pode solicitar autorização. Escolha Não para diagnóstico básico."; then
                    execute "Diagnóstico completo" hardware usage storage trim disks game
                else execute "Diagnóstico básico" hardware usage storage trim game; fi;;
            history) history;;
            about) ui --msgbox "Nobara Optimizer 1.0.0
Criado por sleepbr

Manutenção local para Nobara e KDE Plasma.
Relatórios em $state";;
            *) break;;
        esac
    done
    return 0
}
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then main "$@"; fi
