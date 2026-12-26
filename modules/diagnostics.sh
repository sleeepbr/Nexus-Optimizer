gpu() {
    local info
    if ! has lspci; then skip "GPU requer lspci"; return; fi
    info=$(LC_ALL=C lspci -nnk) || { fail "Consulta PCI"; return; }
    log "$(awk '/^[^[:space:]]/ {show=/VGA compatible|3D controller|Display controller/} show' <<< "$info")"
    done_op "GPU e módulos PCI (procure amdgpu em Kernel driver in use)"
}

hardware() {
    run "Kernel" uname -sr
    run "Processador" lscpu
    run "Memória" free -h
    gpu
    run "Temperaturas" sensors
    run "Unidades com falhas" systemctl --failed --no-pager
    run "Falhas na sessão" systemctl --user --failed --no-pager
}

highlight() {
    local total
    total=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
    log "Atenção • CPU média ≥ 80% de um núcleo ou RSS ≥ 10% da RAM (limites indicativos)"
    LC_ALL=C awk -v total="$total" -v service="$2" '
        {cpu=service?$1:$2; rss=service?$2*1024:$3}
        cpu>=80 || (total>0 && rss>=total/10) {print; n++}
        END {if (!n) print "Nenhum acima desses limites."}' <<< "$1" >> "$report"
}

usage_report() {
    local data tmp
    if ! has ps || ! has sort; then skip "Análise requer ps e sort"; return; fi
    data=$(LC_ALL=C ps -eo pid=,pcpu=,rss=,comm= --sort=-pcpu) || { fail "Processos"; return; }
    log "Maiores médias de CPU desde o início • PID / CPU % / RSS KiB / processo
$(head -n 10 <<< "$data")
Maior RAM residente
$(LC_ALL=C sort -k3,3nr <<< "$data" | head -n 10)"
    highlight "$data" 0
    if ! mkdir -p "$scratch" || [[ -L $scratch ]]; then fail "Área temporária"; return; fi
    tmp=$(mktemp "$scratch/probe.XXXXXXXX") || { fail "Amostra temporária"; return; }
    if LC_ALL=C ps -eo unit:100=,pcpu=,rss= > "$tmp"; then
        data=$(LC_ALL=C awk '$1 ~ /\.service$/ {c[$1]+=$2; m[$1]+=$3}
            END {for (s in c) printf "%.1f %.1f %s\n",c[s],m[s]/1024,s}' "$tmp")
        if [[ -n $data ]]; then
            log "Serviços por CPU % / RSS MiB / unidade
$(LC_ALL=C sort -nr <<< "$data" | head -n 10)
Serviços por RAM
$(LC_ALL=C sort -k2,2nr <<< "$data" | head -n 10)
Somas aproximadas. Memória compartilhada pode aparecer mais de uma vez."
            highlight "$data" 1
            done_op "Análise de consumo"
        else skip "Sem associação de processos a serviços"; fi
    else fail "Consulta de serviços"; fi
    unlink "$tmp" || fail "Remoção da amostra"
}
