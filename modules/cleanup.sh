cleanup() {
    case $1 in
        dnf) admin "Cache de pacotes baixados" dnf clean packages;;
        journal) admin "Journal arquivado há mais de 30 dias" journalctl --vacuum-time=30d;;
        flatpak) run "Runtimes Flatpak sem uso" flatpak uninstall --user --unused --noninteractive -y;;
        temp)
            if [[ -d $scratch && ! -L $scratch ]]; then
                run "Temporários antigos do aplicativo" find "$scratch" -maxdepth 1 -type f -name 'probe.????????' -mtime +7 -print -delete
            else skip "Sem área temporária segura"; fi;;
    esac
}
