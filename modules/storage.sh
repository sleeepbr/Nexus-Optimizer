trim_status() {
    run "Descarte anunciado por camada" lsblk -o NAME,TYPE,ROTA,DISC-GRAN,DISC-MAX,FSTYPE,MOUNTPOINTS
    run "Agendamento de TRIM" systemctl show fstrim.timer -p LoadState -p UnitFileState -p ActiveState -p NextElapseUSecRealtime
    run "Última execução registrada" systemctl show fstrim.service -p Result -p ExecMainExitTimestamp
    log "DISC-MAX zero indica ausência de descarte anunciado nessa camada. Em LVM misto, o timer ativo não garante TRIM em todos os segmentos. Nenhum descarte solicitado."
}

storage() {
    run "Uso por montagem" df -hT -x tmpfs -x devtmpfs
    run "Discos físicos e grupos" lsblk -o NAME,MODEL,SIZE,TYPE,FSTYPE,MOUNTPOINTS
}

smart_read() {
    local dev=$1 output rc
    output=$(LC_ALL=C pkexec /usr/bin/smartctl -H -A "$dev" 2>&1)
    rc=$?
    log "$dev
$output"
    if ((rc == 126 || rc == 127)) && [[ $output != *smartctl* ]]; then
        fail "SMART sem autorização ou indisponível em $dev ($rc)"
        return
    fi
    if ((rc & 7)); then fail "Leitura SMART incompleta ou negada em $dev ($rc)"
    else done_op "Consulta SMART $dev"; fi
    if ((rc & 248)) && [[ $output == *smartctl* || $output == *SMART* ]]; then log "ALERTA • SMART sinalizou falha ou histórico de erros em $dev ($rc). Confira os dados e faça backup."; fi
    log "$(awk '
        ($1==5 || $1==197 || $1==198) && $10 ~ /^[0-9]+$/ {
            name=($1==5?"Realocados":($1==197?"Pendentes":"Incorrigíveis"))
            print name, $10
            if ($10+0>0) warn=1
            seen++
        }
        /^(Critical Warning|Media and Data Integrity Errors):/ {
            v=$NF; gsub(/,/,"",v)
            if (v !~ /^(0x)?0+$/) warn=1
            nvme=1
        }
        END {
            if (warn) print "ALERTA • Indicadores de possível falha. Faça backup e investigue o disco."
            if (seen<3 && !nvme) print "Dados de setores incompletos. Saúde não confirmada."
        }' <<< "$output")"
}

disk_health() {
    local name kind list count=0
    admin "Volumes físicos LVM" pvs --readonly -o pv_name,vg_name,pv_attr,pv_size,pv_free
    admin "Segmentos LVM" lvs --readonly -a -o vg_name,lv_name,lv_attr,lv_size,devices
    if ! has pkexec || [[ ! -x /usr/bin/smartctl ]]; then skip "SMART requer smartctl e pkexec"; return; fi
    list=$(lsblk -dnro NAME,TYPE) || { fail "Enumeração de discos"; return; }
    while read -r name kind; do
        [[ $kind == disk && $name =~ ^(sd[a-z]+|nvme[0-9]+n[0-9]+)$ ]] || continue
        smart_read "/dev/$name"
        ((++count))
    done <<< "$list"
    ((count)) || skip "Nenhum disco SATA/SCSI ou NVMe detectado"
}
