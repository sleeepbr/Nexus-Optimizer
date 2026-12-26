log() { printf '%s\n' "$*" >> "$report" || exit 1; }
skip() { ((++skipped)); log "[Ignorada] $*"; }
fail() { ((++errors)); log "[Erro] $*"; }
done_op() { ((++completed)); log "[Concluída] $*"; }
has() { command -v "$1" >/dev/null 2>&1; }

run() {
    local label=$1
    shift
    if ! has "$1"; then skip "$label — falta $1"; return 1; fi
    log "▸ $label"
    if "$@" </dev/null >> "$report" 2>&1; then done_op "$label"
    else fail "$label (código $?)"; return 1; fi
}

admin() {
    local label=$1 bin=/usr/bin/$2
    shift 2
    if [[ ! -x $bin ]]; then skip "$label — falta $bin"; return 1; fi
    run "$label" pkexec "$bin" "$@"
}

available() {
    local result
    result=$(LC_ALL=C df -B1 --output=avail /) || return 1
    result=${result##*$'\n'}
    [[ $result =~ ^[[:space:]]*([0-9]+)$ ]] && echo "${BASH_REMATCH[1]}"
}

measure() {
    local tag=$1 a=$2 b=$3
    if [[ -n $a && -n $b ]]; then
        log "$tag — antes $a B • depois $b B"
        log "$(awk -v d="$((b-a))" 'BEGIN {printf "Liberado (líquido) %.2f MiB • variação %+.0f B", (d>0?d:0)/1048576,d}')"
    else skip "Medição de espaço em $tag indisponível"; fi
}

execute() {
    local title=$1 start=$SECONDS before after op i=0
    shift
    completed=0 skipped=0 errors=0
    report=$(mktemp "$state/$(date +%Y%m%d-%H%M%S)-XXXXXX.log") || exit 1
    log "Nobara Optimizer 1.0.0 • sleepbr
$title • $(date '+%d/%m/%Y %T')
"
    before=$(available)
    for op in "$@"; do
        progress "$((100*i/$#))" "${labels[$op]}"
        log "
━━ ${labels[$op]} ━━"
        case $op in
            dnf|journal|flatpak|temp) cleanup "$op";;
            trim) trim_status;;
            usage) usage_report;;
            hardware) hardware;;
            storage) storage;;
            disks) disk_health;;
            game) game_info;;
            boost|restore) switch_profile "$op";;
        esac || :
        ((++i))
    done
    after=$(available)
    log "
━━ Resumo ━━"
    measure "Raiz (/)" "$before" "$after"
    log "A variação inclui outras gravações no mesmo sistema de arquivos.
Concluídas $completed • Ignoradas $skipped • Erros $errors
Duração $((SECONDS-start)) s
Arquivo $report"
    progress 100 "Relatório concluído"
    close_progress
    ui --textbox "$report" 880 640
}
