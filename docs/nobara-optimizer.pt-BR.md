# Nobara Optimizer v1.0.0

[← Nexus Optimizer](../README.pt-BR.md) · [English](nobara-optimizer.md) · [Português](nobara-optimizer.pt-BR.md)

Este guia cobre a edição clássica em Bash e KDialog. Os menus estão em português brasileiro.

O Nobara Optimizer reúne manutenção do Linux, diagnóstico de hardware e verificações do ambiente de jogos em um aplicativo leve feito com Bash e KDialog. A proposta é reduzir o uso repetitivo do terminal após a instalação.

## Funcionalidades

| Recurso | O que oferece |
| --- | --- |
| Manutenção | Limpeza seletiva de cache DNF e journal arquivado; remoção opcional de runtimes Flatpak do usuário sem uso |
| Diagnóstico gamer | Consultas de GPU, driver, Mesa, Vulkan, GameMode e perfis de energia |
| Perfis de energia | Solicitação do modo desempenho e restauração do perfil anterior salvo, quando suportado |
| Hardware e armazenamento | CPU, RAM, temperaturas, serviços, status do TRIM e relatórios opcionais LVM/SMART somente leitura |
| Histórico | Relatórios locais com saídas de comandos, erros, duração e variação de espaço livre |
| Integração desktop | Diálogos KDE e lançador instalado por usuário |

## Instalação rápida

Baixe e extraia a [versão v1.0.0](https://github.com/sleeepbr/nobara-optimizer/archive/refs/tags/v1.0.0.zip), ou clone o repositório com o Git:

```bash
git clone --branch v1.0.0 https://github.com/sleeepbr/nobara-optimizer.git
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

## Requisitos

- Conta comum em uma sessão Plasma com D-Bus, KDialog com diálogos de progresso, uma das ferramentas `qdbus-qt6`, `qdbus6` ou `qdbus` e `flock`.
- Bash 4+ e utilitários GNU/Linux, incluindo coreutils, awk, grep, sed, findutils, util-linux, procps-ng e systemd. A desinstalação usa `cmp` do diffutils. O atalho opcional usa `xdg-user-dir` ou, na ausência dele, `$HOME/Desktop`.
- As operações administrativas exigem `pkexec` e um agente de autenticação Polkit. Os scripts procuram `dnf`, `journalctl`, `pvs`, `lvs` e `smartctl` especificamente em `/usr/bin/`.
- Conforme a função, são necessários `flatpak`, `lspci`, `sensors`, `rpm`, `gamemoded`, `vulkaninfo` e `powerprofilesctl` com serviço de energia compatível. Ferramentas ausentes podem gerar operações ignoradas ou erros. O instalador não instala dependências.

## Utilização

| Menu | Comportamento |
| --- | --- |
| Otimização segura | Após confirmação, limpa pacotes baixados pelo DNF e arquivos do journal arquivados há mais de 30 dias. Consulta TRIM e consumo de recursos. |
| Otimização personalizada | Permite escolher ações da opção anterior, remover runtimes Flatpak sem uso do usuário e excluir amostras antigas do aplicativo que correspondam a `tmp/probe.????????` e `find -mtime +7`. |
| Gaming Mode | Consulta GPU, driver, pacotes RPM do Mesa, Vulkan, GameMode e perfis. **Ativar desempenho** salva `balanced` ou `power-saver` e solicita `performance` se disponível. **Restaurar perfil anterior** recupera o perfil salvo. |
| Diagnóstico completo | Consulta kernel, CPU, RAM, temperaturas, unidades com falhas, processos, serviços, montagens, TRIM e recursos para jogos. Escolha **Não** para o diagnóstico básico ou **Sim** para incluir consultas de leitura de LVM e SMART. |
| Histórico de otimizações | Abre relatórios locais dos mais recentes aos antigos, com saídas dos comandos, erros, duração e variação de espaço livre. |

## Compatibilidade por distribuição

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

## Segurança e limitações

- Nunca execute como root. Confira cada pedido do Polkit, inclusive por disco. Até a otimização segura exclui dados permanentemente. O journal ativo é preservado. Pode ser necessário baixar pacotes e runtimes novamente. Não há limpeza geral de arquivos pessoais ou temporários do sistema.
- O perfil de desempenho pode persistir e elevar o consumo e a temperatura. Restaure o perfil antes de desinstalar. Se a troca falhar, o registro `previous-profile` pode permanecer. O aplicativo apenas consulta o GameMode. Não faz ajustes automáticos nem overclock e não garante ganhos de FPS.
- Os relatórios em `~/.local/state/nobara-optimizer/` podem conter caminhos, nomes de processos e identificadores de hardware. Ficam armazenados localmente sem expiração automática. Remova informações sensíveis antes de compartilhar.
- A medição de espaço mostra a variação líquida apenas em `/` e inclui gravações simultâneas. A CPU reflete a média desde o início do processo. O RSS pode contar memória compartilhada várias vezes. Os alertas de 80% de um núcleo ou 10% da RAM são indicativos.
- A consulta de TRIM verifica suporte a descarte e agendamento do systemd. Não executa TRIM. O timer não confirma cobertura de todos os segmentos LVM. A leitura SMART abrange discos `sdX` e `nvmeXnY` e pode acordá-los. Adaptadores USB, RAID e formatos de fabricante podem limitar os resultados. Dados ausentes não confirmam a saúde do disco.

## Desinstalação

Restaure o perfil de energia, feche o aplicativo e execute o desinstalador instalado. Digite `s` para confirmar. Relatórios, arquivos extras e atalhos modificados são preservados.

```bash
bash "$HOME/.local/share/nobara-optimizer/uninstall.sh"
```

## Testes

```bash
bash tests/run.sh
```

Execute em uma cópia com scripts executáveis. A suíte usa uma pasta pessoal temporária, valida a sintaxe Bash e os lançadores e simula limpeza, comandos privilegiados, mudanças de perfil e diálogos. Exige `desktop-file-validate` e os caminhos executáveis de DNF, journalctl e smartctl. Não valida solicitações reais do Polkit nem a interface no Plasma.
