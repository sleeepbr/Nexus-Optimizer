game_info() {
    gpu
    run "Perfis disponíveis" powerprofilesctl list
    run "Perfil atual" powerprofilesctl get
    run "Estado do GameMode" gamemoded -s
    run "Vulkan e dispositivos" vulkaninfo --summary
    run "Mesa, RADV e GameMode instalados" rpm -q mesa-dri-drivers mesa-vulkan-drivers gamemode
}

switch_profile() {
    local current target profiles
    if ! has powerprofilesctl; then skip "powerprofilesctl ausente"; return; fi
    current=$(powerprofilesctl get 2>>"$report") || { fail "Perfil atual"; return; }
    profiles=$(LC_ALL=C powerprofilesctl list 2>>"$report") || { fail "Perfis disponíveis"; return; }
    if [[ $1 == boost ]]; then
        [[ $current != performance ]] || { skip "Desempenho já ativo"; return; }
        [[ $current == balanced || $current == power-saver ]] || { skip "Perfil de origem desconhecido"; return; }
        target=performance
    else
        [[ -f $saved && ! -L $saved ]] || { skip "Nenhum perfil salvo"; return; }
        read -r target < "$saved"
        [[ $target == balanced || $target == power-saver ]] || { fail "Registro inválido"; return; }
    fi
    if ! grep -Eq "^[*[:space:]]*$target:" <<< "$profiles"; then skip "Perfil $target indisponível"; return; fi
    if [[ $1 == boost ]]; then
        if ! (set -C; echo "$current" > "$saved") 2>>"$report"; then
            skip "Restaure o perfil salvo antes de ativar novamente"; return
        fi
    fi
    log "Perfil anterior à operação • $current"
    run "Aplicar $target" powerprofilesctl set "$target" || return
    if [[ $(powerprofilesctl get) != "$target" ]]; then fail "Perfil não confirmado"; return; fi
    done_op "Perfil confirmado • $target"
    if [[ $1 == restore ]]; then unlink "$saved" || fail "Remoção do registro"; fi
}
