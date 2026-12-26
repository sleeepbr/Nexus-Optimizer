# Nobara Optimizer

![Version v1.0.0](https://img.shields.io/badge/version-v1.0.0-blue)
![Nobara Linux with KDE Plasma](https://img.shields.io/badge/Nobara_Linux-KDE_Plasma-165DAD)
![Bash](https://img.shields.io/badge/language-Bash-428813)

**sleepbr** · **v1.0.0** · [English](#english) · [Português brasileiro](#português-brasileiro)

## English

Nobara Optimizer is a desktop maintenance and diagnostics tool developed specifically for **Nobara Linux with KDE Plasma**. It brings selective cleanup, hardware and resource reports, and reversible power profile changes into a Bash and KDialog interface. The interface is in Brazilian Portuguese.

This is an independent project by **sleepbr**, with no official affiliation with the Nobara Project.

### Requirements

- Use a regular account in a Plasma session with D-Bus, KDialog with progress dialogs, one of `qdbus-qt6`, `qdbus6` or `qdbus`, and `flock`.
- Use Bash 4+ and standard GNU/Linux tools including coreutils, awk, grep, sed, findutils, util-linux, procps-ng and systemd. Uninstallation uses `cmp` from diffutils. The optional desktop shortcut uses `xdg-user-dir` or falls back to `$HOME/Desktop`.
- Administrative actions require `pkexec` and a Polkit authentication agent. The scripts look for `dnf`, `journalctl`, `pvs`, `lvs` and `smartctl` specifically under `/usr/bin/`.
- Other feature dependencies include `flatpak`, `lspci`, `sensors`, `rpm`, `gamemoded`, `vulkaninfo` and `powerprofilesctl` with a compatible power service. Missing tools can cause skipped actions or errors. The installer does not install dependencies.

### Install and launch

Extract the release or clone the repository. From its root directory, review the scripts and run as your own user.

```bash
bash nobara-optimizer.sh --dry-run
bash install.sh
```

The first command lists actions only. The installer creates `~/.local/share/nobara-optimizer/` and a launcher in `~/.local/share/applications/`. Answer the desktop shortcut prompt or pass `--desktop` or `--no-desktop` to the installer. Existing destinations block installation. Uninstall before reinstalling.

Open **Nobara Optimizer** from the applications menu. Check the executable path before trusting a desktop shortcut. To run directly from the source directory, use `bash nobara-optimizer.sh`.

### Using the menus

| Menu | What happens |
| --- | --- |
| Otimização segura | After confirmation, clears downloaded DNF packages and vacuums archived journal files older than 30 days. Checks TRIM status and resource usage. |
| Otimização personalizada | Select individual actions from the preset, unused user Flatpak runtimes or old application samples matching `tmp/probe.????????` with `find -mtime +7`. |
| Gaming Mode | Checks GPU and driver, Mesa RPMs, Vulkan, GameMode and power profiles. **Ativar desempenho** saves `balanced` or `power-saver` and requests `performance` if available. **Restaurar perfil anterior** restores the saved profile. |
| Diagnóstico completo | Reports kernel, CPU, RAM, temperatures, failed units, processes, services, mounts, TRIM and gaming checks. Choose **Não** for basic diagnostics or **Sim** to include read-only LVM and SMART queries. |
| Histórico de otimizações | Opens local reports, newest first, with command output, errors, duration and free space changes. |

### Safety and limitations

- Never run as root. Review each Polkit request, including separate disk queries. Even the preset permanently deletes data. The active journal is excluded. Packages and runtimes may require downloading again. There is no general personal file or system temporary directory cleanup.
- Performance mode may persist and increase heat and power use. Restore the profile before uninstalling. A failed switch can leave `previous-profile` in place. GameMode is queried only. There is no automatic tuning, overclocking or FPS guarantee.
- Reports under `~/.local/state/nobara-optimizer/` may include paths, process names and hardware identifiers. They stay local without automatic expiration. Redact before sharing.
- Space figures measure net change on `/` only, including concurrent writes. CPU is a lifetime average. RSS can count shared memory multiple times. Alerts at 80% of one core or 10% of RAM are estimates.
- TRIM checks inspect discard support and systemd scheduling only. A timer cannot confirm coverage of every LVM segment. SMART checks target `sdX` and `nvmeXnY` disks and may wake them. USB bridges, RAID and vendor formats can obscure results. Missing data does not establish drive health.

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

### Uninstall

Restore the power profile, close the application and run the installed uninstaller. Enter `s` to confirm. Reports, extra files and modified launchers remain.

```bash
bash "$HOME/.local/share/nobara-optimizer/uninstall.sh"
```

## Português brasileiro

O Nobara Optimizer é um aplicativo de manutenção e diagnóstico desenvolvido especificamente para **Nobara Linux com KDE Plasma**. Reúne limpeza seletiva, relatórios de hardware e consumo de recursos e troca reversível de perfis de energia em uma interface em português brasileiro feita com Bash e KDialog.

Projeto independente de **sleepbr**, sem afiliação oficial com o Nobara Project.

### Requisitos

- Conta comum em uma sessão Plasma com D-Bus, KDialog com diálogos de progresso, uma das ferramentas `qdbus-qt6`, `qdbus6` ou `qdbus` e `flock`.
- Bash 4+ e utilitários GNU/Linux, incluindo coreutils, awk, grep, sed, findutils, util-linux, procps-ng e systemd. A desinstalação usa `cmp` do diffutils. O atalho opcional usa `xdg-user-dir` ou, na ausência dele, `$HOME/Desktop`.
- As operações administrativas exigem `pkexec` e um agente de autenticação Polkit. Os scripts procuram `dnf`, `journalctl`, `pvs`, `lvs` e `smartctl` especificamente em `/usr/bin/`.
- Conforme a função, são necessários `flatpak`, `lspci`, `sensors`, `rpm`, `gamemoded`, `vulkaninfo` e `powerprofilesctl` com serviço de energia compatível. Ferramentas ausentes podem gerar operações ignoradas ou erros. O instalador não instala dependências.

### Instalação e abertura

Extraia o arquivo da versão ou clone o repositório. Na pasta raiz do projeto, revise os scripts e execute como usuário comum.

```bash
bash nobara-optimizer.sh --dry-run
bash install.sh
```

O primeiro comando apenas lista as ações. O instalador cria `~/.local/share/nobara-optimizer/` e um lançador em `~/.local/share/applications/`. Responda à pergunta sobre o atalho na área de trabalho ou passe `--desktop` ou `--no-desktop` ao instalador. Destinos existentes bloqueiam a instalação. Desinstale antes de reinstalar.

Abra **Nobara Optimizer** pelo menu de aplicativos. Confira o caminho do executável antes de confiar em um atalho. Para abrir diretamente na pasta do projeto, use `bash nobara-optimizer.sh`.

### Utilização

| Menu | Comportamento |
| --- | --- |
| Otimização segura | Após confirmação, limpa pacotes baixados pelo DNF e arquivos do journal arquivados há mais de 30 dias. Consulta TRIM e consumo de recursos. |
| Otimização personalizada | Permite escolher ações da opção anterior, remover runtimes Flatpak sem uso do usuário e excluir amostras antigas do aplicativo que correspondam a `tmp/probe.????????` e `find -mtime +7`. |
| Gaming Mode | Consulta GPU, driver, pacotes RPM do Mesa, Vulkan, GameMode e perfis. **Ativar desempenho** salva `balanced` ou `power-saver` e solicita `performance` se disponível. **Restaurar perfil anterior** recupera o perfil salvo. |
| Diagnóstico completo | Consulta kernel, CPU, RAM, temperaturas, unidades com falhas, processos, serviços, montagens, TRIM e recursos para jogos. Escolha **Não** para o diagnóstico básico ou **Sim** para incluir consultas de leitura de LVM e SMART. |
| Histórico de otimizações | Abre relatórios locais dos mais recentes aos antigos, com saídas dos comandos, erros, duração e variação de espaço livre. |

### Segurança e limitações

- Nunca execute como root. Confira cada pedido do Polkit, inclusive por disco. Até a otimização segura exclui dados permanentemente. O journal ativo é preservado. Pode ser necessário baixar pacotes e runtimes novamente. Não há limpeza geral de arquivos pessoais ou temporários do sistema.
- O perfil de desempenho pode persistir e elevar o consumo e a temperatura. Restaure o perfil antes de desinstalar. Se a troca falhar, o registro `previous-profile` pode permanecer. O aplicativo apenas consulta o GameMode. Não faz ajustes automáticos nem overclock e não garante ganhos de FPS.
- Os relatórios em `~/.local/state/nobara-optimizer/` podem conter caminhos, nomes de processos e identificadores de hardware. Ficam armazenados localmente sem expiração automática. Remova informações sensíveis antes de compartilhar.
- A medição de espaço mostra a variação líquida apenas em `/` e inclui gravações simultâneas. A CPU reflete a média desde o início do processo. O RSS pode contar memória compartilhada várias vezes. Os alertas de 80% de um núcleo ou 10% da RAM são indicativos.
- A consulta de TRIM verifica suporte a descarte e agendamento do systemd. Não executa TRIM. O timer não confirma cobertura de todos os segmentos LVM. A leitura SMART abrange discos `sdX` e `nvmeXnY` e pode acordá-los. Adaptadores USB, RAID e formatos de fabricante podem limitar os resultados. Dados ausentes não confirmam a saúde do disco.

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
