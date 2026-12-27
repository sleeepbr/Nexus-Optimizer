# Nexus Optimizer 2.0.0

Desktop local de manutenção e monitoramento por **sleepbr**. Em desenvolvimento na branch `feature/windows-support`. Os alvos são Windows 10/11 e Nobara Linux. A edição Bash/KDialog original continua disponível de forma independente e está documentada abaixo.

## Executar o desktop

Use Node 24 ou superior, npm e Rust estável. No Windows, instale o WebView2 Runtime e o workload C++ do Visual Studio com Windows SDK. No Nobara, confira as bibliotecas de desenvolvimento antes de compilar. Execute o aplicativo como usuário comum.

```sh
# Dependências de compilação no Nobara, se ausentes
sudo dnf install webkit2gtk4.1-devel openssl-devel librsvg2-devel libappindicator-gtk3-devel gcc-c++ rpm-build patchelf
# Ferramentas para os testes originais e diagnósticos opcionais no Nobara
sudo dnf install desktop-file-utils util-linux smartmontools pciutils
```

Na raiz do repositório, execute os comandos abaixo. No PowerShell, use `npm.cmd` se a execução de `npm.ps1` estiver bloqueada.

```sh
npm ci
npm run tauri dev
```

`npm run dev` inicia apenas o Vite. O monitoramento nativo e as operações requerem o Tauri. A interface inicia em português e em simulação a cada abertura. Em Preferências, altere idioma, tema, notificações e intervalo. O gráfico aguarda amostras reais. A GPU atualiza no mínimo a cada 20 segundos. O percentual de uso de GPU no Windows corresponde ao motor mais ocupado entre os adaptadores e a VRAM mostra o uso dedicado agregado. Nome e driver identificam o primeiro adaptador. No Linux os dados gráficos dependem de DRM, sysfs e lspci.

## Escopo do desktop

| Área | Windows | Nobara |
| --- | --- | --- |
| Monitoramento | CPU, RAM, volumes, sensores expostos e processos por memória | Mesmo conjunto conforme o hardware |
| Limpeza | Arquivos .tmp de LocalAppData/Temp e .bin de D3DSCache | probe.???????? do Nobara Optimizer e PNG em ~/.cache/thumbnails/normal |
| Jogos | Planos do powercfg e Modo de Jogo do usuário | Perfis disponíveis pelo powerprofilesctl |
| Windows | Transparência, restrição de apps UWP em segundo plano e serviços automáticos parados | Oculto |
| Debloat | Appx do usuário, remoção permitida apenas para Solitaire, BingWeather, ZuneMusic e ZuneVideo da Microsoft | Oculto |
| Inicialização | Run de HKCU com estado StartupApproved reconhecido | Oculto |
| Backup | Valores de registro alterados, plano e acesso ao painel Proteção do Sistema | Perfil anterior |

A limpeza aceita arquivos regulares com mais de sete dias diretamente nas pastas previstas. Revise a seleção, pois arquivos antigos ainda podem estar em uso. O relatório soma bytes lógicos removidos. O espaço físico recuperado pode ser diferente. Há um limite de 200 itens por lote. Remoções de arquivos e aplicativos são permanentes para o Nexus. Não há promessa de aumento de FPS.

## Segurança e recuperação

1. Selecione os itens, use **Revisar** e confira valores e reversibilidade. A simulação consulta o inventário e grava o histórico local.
2. Para uma alteração real, alterne o botão de simulação, revise e confirme. O Rust revalida o inventário e salva a intenção antes da primeira gravação. A interface não fornece código de shell. Uma falha interrompe o lote e as alterações anteriores podem permanecer.
3. Em **Backups**, escolha uma operação bem-sucedida reversível. O estado atual precisa coincidir com o resultado salvo. A restauração de um valor antes ausente remove o valor e pode manter a chave vazia. Pontos de restauração são criados manualmente no painel do Windows, se a proteção estiver ativa. Abrir o painel pode pedir elevação.
4. **Atividade** mostra o caminho de `activity.json` no diretório local da aplicação e exporta JSON para Downloads. O histórico contém nomes e caminhos privados. O SHA-256 detecta corrupção acidental. Quem pode alterar o arquivo também pode recalcular a soma. Preserve uma cópia antes de investigar falhas. Um registro pending após interrupção exige conferir o sistema manualmente. A simulação, o erro ou a interrupção não comprovam o estado final. Consultas de monitoramento e preferências locais não entram no histórico.

## Desenvolvimento e distribuição

`src/main.tsx` controla navegação, seleção e confirmação. `src/Telemetry.tsx` renderiza os gráficos e `src/model.ts` reúne tipos e transformações. Em `src-tauri/src`, `monitor.rs` consulta sysinfo, `platform.rs` escolhe os adaptadores embarcados `windows.ps1` e `nobara.sh`, `clean.rs` restringe os arquivos e `engine.rs` coordena validação, histórico e recuperação.

```sh
npm test
npm run build
cargo test --locked --manifest-path src-tauri/Cargo.toml
# Apenas em ambiente Linux compatível
bash tests/run.sh
# Windows
npm run tauri build -- --bundles nsis,msi
# Linux
npm run tauri build -- --bundles appimage,rpm
```

Saída em `src-tauri/target/release/bundle/`. Para depuração, acrescente `--debug` e procure em `target/debug/bundle/` dentro de `src-tauri`. O workflow manual `desktop.yml` armazena artefatos no Actions. Não há publicação automática nem assinatura configurada. Antes de distribuir, validar operações em máquinas descartáveis, testar instalação e reversão em cada plataforma, assinar os pacotes e definir uma licença. Nenhum arquivo de licença foi encontrado no projeto original.

---

## Edição original para KDE

<div align="center">

# Nobara Optimizer

**System maintenance and gaming diagnostics for Nobara Linux.**

Uma ferramenta gráfica para manutenção, diagnóstico e gerenciamento de perfis de energia no Nobara.

[![Release](https://img.shields.io/github/v/release/sleeepbr/nobara-optimizer?style=flat-square&label=release&color=2563eb)](https://github.com/sleeepbr/nobara-optimizer/releases/latest)
![Platform](https://img.shields.io/badge/platform-Linux-1793D1?style=flat-square&logo=linux&logoColor=white)
![Desktop](https://img.shields.io/badge/desktop-KDE_Plasma-1D99F3?style=flat-square&logo=kde&logoColor=white)
![Language](https://img.shields.io/badge/language-Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![Interface](https://img.shields.io/badge/interface-PT--BR-green?style=flat-square)
[![GitHub stars](https://img.shields.io/github/stars/sleeepbr/nobara-optimizer?style=flat-square)](https://github.com/sleeepbr/nobara-optimizer/stargazers)

[Download latest release](https://github.com/sleeepbr/nobara-optimizer/releases/latest) · [English](#english) · [Português brasileiro](#português-brasileiro) · [Report a bug](https://github.com/sleeepbr/nobara-optimizer/issues)

</div>

> [!NOTE]
> Independent project by **[sleepbr](https://github.com/sleeepbr)**. Designed for Nobara Linux with KDE Plasma; not affiliated with the Nobara Project. The application interface is currently in Brazilian Portuguese.
>
> Projeto independente, sem vínculo oficial com o Nobara Project. A interface do aplicativo está atualmente em português brasileiro.

## English

Nobara Optimizer brings routine Linux maintenance, hardware diagnostics and gaming environment checks together in one lightweight Bash + KDialog application. It is intended to reduce repetitive terminal work after installation.

### Features

| Feature | What it offers |
| --- | --- |
| System maintenance | Selective DNF cache and archived journal cleanup; optional unused user Flatpak runtime removal |
| Gaming diagnostics | GPU, driver, Mesa, Vulkan, GameMode and power profile checks |
| Power profiles | Request performance mode and restore the saved previous profile when supported |
| Hardware and storage | CPU, RAM, temperatures, services, TRIM status and optional read-only LVM/SMART reports |
| Activity history | Local reports with command output, errors, duration and free-space changes |
| Desktop integration | KDE dialogs and a per-user application launcher |

### Quick start

Download and extract the [v1.0.0 release](https://github.com/sleeepbr/nobara-optimizer/releases/tag/v1.0.0), or clone the repository with Git:

```bash
git clone https://github.com/sleeepbr/nobara-optimizer.git
cd nobara-optimizer
```

Review the [requirements](#requirements) and scripts before running them. Then, as a regular user:

```bash
bash nobara-optimizer.sh --dry-run
bash install.sh
```

The first command lists actions only. The installer creates `~/.local/share/nobara-optimizer/` and a launcher in `~/.local/share/applications/`. Answer the desktop shortcut prompt or pass `--desktop` or `--no-desktop` to the installer. Existing destinations block installation. Uninstall before reinstalling.

Open **Nobara Optimizer** from the applications menu. Check the executable path before trusting a desktop shortcut. To run directly from the source directory, use `bash nobara-optimizer.sh`.

> [!WARNING]
> Cleanup operations permanently remove selected data. Performance mode can increase heat and power usage. No FPS improvement is guaranteed. Never run the entire application as root.

### Requirements

- Use a regular account in a Plasma session with D-Bus, KDialog with progress dialogs, one of `qdbus-qt6`, `qdbus6` or `qdbus`, and `flock`.
- Use Bash 4+ and standard GNU/Linux tools including coreutils, awk, grep, sed, findutils, util-linux, procps-ng and systemd. Uninstallation uses `cmp` from diffutils. The optional desktop shortcut uses `xdg-user-dir` or falls back to `$HOME/Desktop`.
- Administrative actions require `pkexec` and a Polkit authentication agent. The scripts look for `dnf`, `journalctl`, `pvs`, `lvs` and `smartctl` specifically under `/usr/bin/`.
- Other feature dependencies include `flatpak`, `lspci`, `sensors`, `rpm`, `gamemoded`, `vulkaninfo` and `powerprofilesctl` with a compatible power service. Missing tools can cause skipped actions or errors. The installer does not install dependencies.

### Using the menus

| Menu | What happens |
| --- | --- |
| Otimização segura | After confirmation, clears downloaded DNF packages and vacuums archived journal files older than 30 days. Checks TRIM status and resource usage. |
| Otimização personalizada | Select individual actions from the preset, unused user Flatpak runtimes or old application samples matching `tmp/probe.????????` with `find -mtime +7`. |
| Gaming Mode | Checks GPU and driver, Mesa RPMs, Vulkan, GameMode and power profiles. **Ativar desempenho** saves `balanced` or `power-saver` and requests `performance` if available. **Restaurar perfil anterior** restores the saved profile. |
| Diagnóstico completo | Reports kernel, CPU, RAM, temperatures, failed units, processes, services, mounts, TRIM and gaming checks. Choose **Não** for basic diagnostics or **Sim** to include read-only LVM and SMART queries. |
| Histórico de otimizações | Opens local reports, newest first, with command output, errors, duration and free space changes. |

### Distribution compatibility

These are code-based estimates for v1.0.0. No distribution has been verified end to end. The scripts check commands, not distribution identity.

| Distribution | Assessment | Reason |
| --- | --- | --- |
| Nobara Linux with KDE Plasma | Potentially compatible (intended target) | Designed for Plasma, DNF, RPM, systemd and Polkit. Check optional tools locally. |
| Fedora KDE Plasma Desktop | Potentially compatible | Similar desktop and package stack. Check KDialog, Qt D-Bus tools and administrative paths. |
| [Fedora Workstation](https://fedoraproject.org/workstation/) | Partially compatible | GNOME users need KDE dialog and Qt D-Bus tools. DNF and RPM checks may work. |
| [Bazzite](https://docs.bazzite.gg/General/FAQ/) | Partially compatible | The KDE image may support diagnostics. DNF cache cleanup does not manage image deployments. Avoid the preset. |
| [Ultramarine Linux](https://wiki.ultramarine-linux.org/en/release/errata/) | Potentially compatible with KDE Plasma | Fedora-style DNF/RPM stack. Other desktops may lack the GUI tools. |
| Arch Linux | Unsupported | Plasma may run the interface, but there is no pacman integration or equivalent package query. |
| Ubuntu | Unsupported | No APT/dpkg integration. KDE tools are also required. |
| Linux Mint | Unsupported | APT/dpkg and Cinnamon do not provide the expected RPM package checks and Plasma toolset by default. |
| Windows 10/11 (including WSL as a Windows optimizer) | Unsupported | Requires Linux desktop and package-management tools; it does not optimize the Windows host. |
| macOS | Unsupported | Does not provide the expected Linux system and packaging tools. |

### Safety and limitations

- Never run as root. Review each Polkit request, including separate disk queries. Even the preset permanently deletes data. The active journal is excluded. Packages and runtimes may require downloading again. There is no general personal file or system temporary directory cleanup.
- Performance mode may persist and increase heat and power use. Restore the profile before uninstalling. A failed switch can leave `previous-profile` in place. GameMode is queried only. There is no automatic tuning, overclocking or FPS guarantee.
- Reports under `~/.local/state/nobara-optimizer/` may include paths, process names and hardware identifiers. They stay local without automatic expiration. Redact before sharing.
- Space figures measure net change on `/` only, including concurrent writes. CPU is a lifetime average. RSS can count shared memory multiple times. Alerts at 80% of one core or 10% of RAM are estimates.
- TRIM checks inspect discard support and systemd scheduling only. A timer cannot confirm coverage of every LVM segment. SMART checks target `sdX` and `nvmeXnY` disks and may wake them. USB bridges, RAID and vendor formats can obscure results. Missing data does not establish drive health.

### Uninstall

Restore the power profile, close the application and run the installed uninstaller. Enter `s` to confirm. Reports, extra files and modified launchers remain.

```bash
bash "$HOME/.local/share/nobara-optimizer/uninstall.sh"
```

## Português brasileiro

O Nobara Optimizer reúne manutenção do Linux, diagnóstico de hardware e verificações do ambiente de jogos em um aplicativo leve feito com Bash e KDialog. A proposta é reduzir o uso repetitivo do terminal após a instalação.

### Funcionalidades

| Recurso | O que oferece |
| --- | --- |
| Manutenção | Limpeza seletiva de cache DNF e journal arquivado; remoção opcional de runtimes Flatpak do usuário sem uso |
| Diagnóstico gamer | Consultas de GPU, driver, Mesa, Vulkan, GameMode e perfis de energia |
| Perfis de energia | Solicitação do modo desempenho e restauração do perfil anterior salvo, quando suportado |
| Hardware e armazenamento | CPU, RAM, temperaturas, serviços, status do TRIM e relatórios opcionais LVM/SMART somente leitura |
| Histórico | Relatórios locais com saídas de comandos, erros, duração e variação de espaço livre |
| Integração desktop | Diálogos KDE e lançador instalado por usuário |

### Instalação rápida

Baixe e extraia a [versão v1.0.0](https://github.com/sleeepbr/nobara-optimizer/releases/tag/v1.0.0), ou clone o repositório com o Git:

```bash
git clone https://github.com/sleeepbr/nobara-optimizer.git
cd nobara-optimizer
```

Revise os [requisitos](#requisitos) e os scripts antes de executá-los. Depois, como usuário comum:

```bash
bash nobara-optimizer.sh --dry-run
bash install.sh
```

O primeiro comando apenas lista as ações. O instalador cria `~/.local/share/nobara-optimizer/` e um lançador em `~/.local/share/applications/`. Responda à pergunta sobre o atalho na área de trabalho ou passe `--desktop` ou `--no-desktop` ao instalador. Destinos existentes bloqueiam a instalação. Desinstale antes de reinstalar.

Abra **Nobara Optimizer** pelo menu de aplicativos. Confira o caminho do executável antes de confiar em um atalho. Para abrir diretamente na pasta do projeto, use `bash nobara-optimizer.sh`.

> [!WARNING]
> As limpezas excluem dados selecionados permanentemente. O modo desempenho pode aumentar a temperatura e o consumo de energia. Não há garantia de ganho de FPS. Nunca execute todo o aplicativo como root.

### Requisitos

- Conta comum em uma sessão Plasma com D-Bus, KDialog com diálogos de progresso, uma das ferramentas `qdbus-qt6`, `qdbus6` ou `qdbus` e `flock`.
- Bash 4+ e utilitários GNU/Linux, incluindo coreutils, awk, grep, sed, findutils, util-linux, procps-ng e systemd. A desinstalação usa `cmp` do diffutils. O atalho opcional usa `xdg-user-dir` ou, na ausência dele, `$HOME/Desktop`.
- As operações administrativas exigem `pkexec` e um agente de autenticação Polkit. Os scripts procuram `dnf`, `journalctl`, `pvs`, `lvs` e `smartctl` especificamente em `/usr/bin/`.
- Conforme a função, são necessários `flatpak`, `lspci`, `sensors`, `rpm`, `gamemoded`, `vulkaninfo` e `powerprofilesctl` com serviço de energia compatível. Ferramentas ausentes podem gerar operações ignoradas ou erros. O instalador não instala dependências.

### Utilização

| Menu | Comportamento |
| --- | --- |
| Otimização segura | Após confirmação, limpa pacotes baixados pelo DNF e arquivos do journal arquivados há mais de 30 dias. Consulta TRIM e consumo de recursos. |
| Otimização personalizada | Permite escolher ações da opção anterior, remover runtimes Flatpak sem uso do usuário e excluir amostras antigas do aplicativo que correspondam a `tmp/probe.????????` e `find -mtime +7`. |
| Gaming Mode | Consulta GPU, driver, pacotes RPM do Mesa, Vulkan, GameMode e perfis. **Ativar desempenho** salva `balanced` ou `power-saver` e solicita `performance` se disponível. **Restaurar perfil anterior** recupera o perfil salvo. |
| Diagnóstico completo | Consulta kernel, CPU, RAM, temperaturas, unidades com falhas, processos, serviços, montagens, TRIM e recursos para jogos. Escolha **Não** para o diagnóstico básico ou **Sim** para incluir consultas de leitura de LVM e SMART. |
| Histórico de otimizações | Abre relatórios locais dos mais recentes aos antigos, com saídas dos comandos, erros, duração e variação de espaço livre. |

### Compatibilidade por distribuição

Estimativas baseadas no código da v1.0.0. Nenhuma distribuição foi validada de ponta a ponta. Os scripts verificam comandos, sem identificar a distribuição.

| Distribuição | Classificação | Motivo |
| --- | --- | --- |
| Nobara Linux com KDE Plasma | Potencialmente compatível (plataforma-alvo) | Projeto voltado ao Plasma, DNF, RPM, systemd e Polkit. Confira as ferramentas opcionais. |
| Fedora KDE Plasma Desktop | Potencialmente compatível | Ambiente e gerenciador de pacotes semelhantes. Confira KDialog, ferramentas Qt para D-Bus e caminhos administrativos. |
| [Fedora Workstation](https://fedoraproject.org/workstation/) | Parcialmente compatível | No GNOME, é preciso garantir KDialog e ferramentas Qt para D-Bus. As consultas RPM e a limpeza DNF podem funcionar. |
| [Bazzite](https://docs.bazzite.gg/General/FAQ/) | Parcialmente compatível | A imagem KDE pode permitir diagnósticos. A limpeza DNF não gerencia as imagens do sistema. Evite a otimização segura. |
| [Ultramarine Linux](https://wiki.ultramarine-linux.org/en/release/errata/) | Potencialmente compatível com KDE Plasma | Usa DNF/RPM como o Fedora. Outros ambientes podem não incluir as ferramentas gráficas. |
| Arch Linux | Não suportada | O Plasma pode abrir a interface, mas falta integração com pacman e consulta equivalente de pacotes. |
| Ubuntu | Não suportada | Falta integração com APT/dpkg. A interface também exige ferramentas KDE. |
| Linux Mint | Não suportada | APT/dpkg e Cinnamon não oferecem por padrão as consultas RPM e ferramentas Plasma esperadas. |
| Windows 10/11 (inclusive WSL como otimizador do Windows) | Não suportado | Depende de ferramentas de desktop e gerenciamento de pacotes Linux; não otimiza o Windows hospedeiro. |
| macOS | Não suportado | Não fornece as ferramentas de sistema e pacotes Linux esperadas. |

### Segurança e limitações

- Nunca execute como root. Confira cada pedido do Polkit, inclusive por disco. Até a otimização segura exclui dados permanentemente. O journal ativo é preservado. Pode ser necessário baixar pacotes e runtimes novamente. Não há limpeza geral de arquivos pessoais ou temporários do sistema.
- O perfil de desempenho pode persistir e elevar o consumo e a temperatura. Restaure o perfil antes de desinstalar. Se a troca falhar, o registro `previous-profile` pode permanecer. O aplicativo apenas consulta o GameMode. Não faz ajustes automáticos nem overclock e não garante ganhos de FPS.
- Os relatórios em `~/.local/state/nobara-optimizer/` podem conter caminhos, nomes de processos e identificadores de hardware. Ficam armazenados localmente sem expiração automática. Remova informações sensíveis antes de compartilhar.
- A medição de espaço mostra a variação líquida apenas em `/` e inclui gravações simultâneas. A CPU reflete a média desde o início do processo. O RSS pode contar memória compartilhada várias vezes. Os alertas de 80% de um núcleo ou 10% da RAM são indicativos.
- A consulta de TRIM verifica suporte a descarte e agendamento do systemd. Não executa TRIM. O timer não confirma cobertura de todos os segmentos LVM. A leitura SMART abrange discos `sdX` e `nvmeXnY` e pode acordá-los. Adaptadores USB, RAID e formatos de fabricante podem limitar os resultados. Dados ausentes não confirmam a saúde do disco.

### Desinstalação

Restaure o perfil de energia, feche o aplicativo e execute o desinstalador instalado. Digite `s` para confirmar. Relatórios, arquivos extras e atalhos modificados são preservados.

```bash
bash "$HOME/.local/share/nobara-optimizer/uninstall.sh"
```

## Project structure / Estrutura do projeto

| Path / Caminho | English | Português brasileiro |
| --- | --- | --- |
| `nobara-optimizer.sh` | Menus, confirmations and instance lock | Menus, confirmações e bloqueio de instâncias |
| `nobara-optimizer.desktop` | Launcher template | Modelo do lançador |
| `install.sh`, `uninstall.sh` | Per-user installation and removal | Instalação e remoção por usuário |
| `modules/cleanup.sh` | Cleanup actions | Ações de limpeza |
| `modules/diagnostics.sh` | Hardware and resource analysis | Análise de hardware e consumo |
| `modules/storage.sh` | Storage, TRIM, LVM and SMART | Armazenamento, TRIM, LVM e SMART |
| `modules/gaming.sh` | Graphics checks and power profiles | Verificações gráficas e perfis de energia |
| `modules/logger.sh` | Command execution and reports | Execução de comandos e relatórios |
| `tests/run.sh` | Simulation suite | Suíte de simulação |
| `CHANGELOG.md` | Release history | Histórico de versões |

## Tests / Testes

```bash
bash tests/run.sh
```

Run from a checkout with executable scripts. The suite uses a temporary home directory, checks Bash syntax and launchers, and simulates cleanup, privileged commands, power changes and dialogs. It requires `desktop-file-validate` and executable paths for DNF, journalctl and smartctl. It does not validate real Polkit prompts or Plasma rendering.

Execute em uma cópia com scripts executáveis. A suíte usa uma pasta pessoal temporária, valida a sintaxe Bash e os lançadores e simula limpeza, comandos privilegiados, mudanças de perfil e diálogos. Exige `desktop-file-validate` e os caminhos executáveis de DNF, journalctl e smartctl. Não valida solicitações reais do Polkit nem a interface no Plasma.

## Feedback & contributions / Feedback e contribuições

Testing, bug reports, documentation improvements and suggestions are welcome.

- [Open an issue](https://github.com/sleeepbr/nobara-optimizer/issues/new) to report a bug or suggest an improvement.
- Include your distribution, desktop session, application version, steps to reproduce and relevant error messages. Redact sensitive information from logs.
- Suggestions for documentation and code improvements can also be discussed in [pull requests](https://github.com/sleeepbr/nobara-optimizer/pulls).

Testes, relatos de bugs e sugestões são bem-vindos. Ao abrir uma issue, informe sua distribuição, sessão gráfica, versão do aplicativo, passos para reproduzir e erros relevantes. Remova informações sensíveis dos relatórios.

## Proposed roadmap / Ideias para o futuro

These are suggested directions, not committed release dates or features already implemented. / São sugestões, não datas de lançamento nem recursos já implementados.

- [ ] Improve documentation with interface screenshots / Melhorar a documentação com capturas de tela.
- [ ] Add an English interface / Adicionar interface em inglês.
- [ ] Expand real-world testing on Nobara and Fedora KDE / Ampliar testes reais no Nobara e Fedora KDE.
- [ ] Improve diagnostics and reports based on user feedback / Aprimorar diagnósticos e relatórios conforme o feedback.

---

<div align="center">

Developed by **[sleepbr](https://github.com/sleeepbr)**

If you find this project useful, consider leaving a star on GitHub. ⭐

Se o projeto for útil, considere deixar uma estrela no GitHub. ⭐

</div>
