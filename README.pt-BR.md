<div align="center">
  <img src="public/mark.svg" width="88" height="88" alt="Nexus Optimizer">
  <h1>Nexus Optimizer</h1>
  <p>Monitore o hardware, revise opções de limpeza e gerencie perfis de energia.</p>
  <p><a href="README.md">English (US)</a> · <a href="README.pt-BR.md">Português (Brasil)</a></p>

  <a href="https://github.com/sleeepbr/nobara-optimizer/releases"><img alt="Latest release" src="https://img.shields.io/github/v/release/sleeepbr/nobara-optimizer?include_prereleases&amp;label=latest%20release&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <a href="https://github.com/sleeepbr/nobara-optimizer/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/sleeepbr/nobara-optimizer/total?label=downloads&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <a href="https://github.com/sleeepbr/nobara-optimizer/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/sleeepbr/nobara-optimizer?label=stars&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <a href="https://github.com/sleeepbr/nobara-optimizer/issues"><img alt="Issues" src="https://img.shields.io/github/issues/sleeepbr/nobara-optimizer?label=issues&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <img alt="Windows 10 / 11 · Nobara Linux" src="https://img.shields.io/badge/Windows_10_%C2%B7_11-Nobara_Linux-efc578?style=flat-square&amp;labelColor=141518">

  <p><a href="https://github.com/sleeepbr/nobara-optimizer/releases/tag/v2.0.0-alpha.1"><img alt="Baixar a versão alpha v2.0.0-alpha.1" src="https://img.shields.io/badge/Baixar-v2.0.0--alpha.1-efc578?style=for-the-badge&amp;labelColor=141518&amp;logo=github&amp;logoColor=efc578"></a></p>

**[Windows x64 · EXE](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64-setup.exe)** · **[Windows x64 · MSI](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64_en-US.msi)** · [Todas as versões](https://github.com/sleeepbr/nobara-optimizer/releases)

</div>

[![Painel do Nexus Optimizer](docs/images/dashboard.png)](docs/images/dashboard.png)

> [!IMPORTANT]
> **v2.0.0-alpha.1 · Alpha** — Há instaladores para Windows. O suporte desktop ao Nobara é experimental. Comece pela simulação e revise cada mudança.

## O que é o Nexus Optimizer?

O Nexus Optimizer reúne monitoramento de hardware, limpeza e configurações de energia em um aplicativo desktop. Comece pelo painel, confira as mudanças propostas e faça uma simulação antes de decidir se quer aplicá-las. A interface está disponível em inglês americano e português brasileiro.

Antes chamado **Nobara Optimizer**, o projeto começou como um utilitário em Bash e KDialog para KDE Plasma. A [edição original](docs/nobara-optimizer.pt-BR.md) continua disponível com instalador, diagnósticos e relatórios próprios.

## Funcionalidades

### Implementadas na versão alpha

| Área | O que você pode fazer |
| --- | --- |
| Painel e hardware | Acompanhe CPU, RAM, armazenamento, tempo de atividade, frequência da CPU e operações recentes. Consulte uso da GPU, memória dedicada, drivers e temperaturas quando disponíveis. |
| Limpeza | Revise os arquivos por categoria ou individualmente. Compare a estimativa com o tamanho lógico dos arquivos excluídos. |
| Jogos | Consulte os perfis de energia e os dez processos que mais ocupam memória. No Windows, confira o Modo de Jogo. |
| Ferramentas do Windows | Consulte serviços automáticos parados, pacotes Appx do usuário e entradas de inicialização reconhecidas. Um serviço parado, por si só, não indica falha. |
| Histórico e preferências | Exporte o histórico em JSON, alterne tema e idioma, ajuste notificações e pause ou altere o intervalo de monitoramento. |

Leituras ausentes aparecem como indisponíveis. No Windows, o uso de GPU reflete o mecanismo mais ocupado entre os adaptadores, e a memória dedicada em uso é somada. O modelo e o driver exibidos correspondem ao primeiro adaptador. O intervalo entre consultas à GPU é de pelo menos 20 segundos.

### Alterações experimentais

Estas ações já estão implementadas e podem modificar o sistema. Revise a seleção no modo **Simulação** antes de aplicá-la.

- **Limpeza** considera arquivos regulares com pelo menos sete dias, diretamente nas pastas abaixo. Selecione até 200 itens por lote. O tamanho lógico pode diferir do espaço recuperado no disco.
- **Perfis de energia** usam `powercfg` no Windows e `powerprofilesctl` no Nobara. Perfis de desempenho podem aumentar a temperatura e o consumo. Não há garantia de ganho de FPS.
- **Configurações do Windows** incluem Modo de Jogo, transparência, acesso de aplicativos UWP em segundo plano e entradas `Run` do usuário com estado reconhecido em `StartupApproved`. Restrições em segundo plano podem atrasar notificações.
- **Debloat** permite remover apenas os pacotes Microsoft elegíveis listados abaixo. Os demais permanecem protegidos. A remoção pode apagar dados locais do aplicativo.

<details>
<summary>Pastas de limpeza e identificadores dos pacotes removíveis</summary>

| Sistema | Temporários | Cache |
| --- | --- | --- |
| Windows | `%LOCALAPPDATA%\Temp\*.tmp` | `%LOCALAPPDATA%\D3DSCache\*.bin` |
| Nobara | `~/.local/state/nobara-optimizer/tmp/probe.????????` | `~/.cache/thumbnails/normal/*.png` |

- `Microsoft.MicrosoftSolitaireCollection`
- `Microsoft.BingWeather`
- `Microsoft.ZuneMusic`
- `Microsoft.ZuneVideo`

</details>

## Capturas de tela

Selecione uma captura para vê-la na resolução original (1440 × 900).

<table>
  <tr>
    <td align="center" width="50%">
      <strong>Monitor de hardware</strong><br>
      <a href="docs/images/hardware.png"><img src="docs/images/hardware.png" alt="Monitor de hardware" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Limpeza do sistema</strong><br>
      <a href="docs/images/cleaner.png"><img src="docs/images/cleaner.png" alt="Limpeza do sistema" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Otimização para jogos</strong><br>
      <a href="docs/images/gaming.png"><img src="docs/images/gaming.png" alt="Otimização para jogos" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Configurações do Windows</strong><br>
      <a href="docs/images/windows.png"><img src="docs/images/windows.png" alt="Configurações do Windows" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Debloat · Aplicativos opcionais</strong><br>
      <a href="docs/images/debloat.png"><img src="docs/images/debloat.png" alt="Debloat · Aplicativos opcionais" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Gerenciador de inicialização</strong><br>
      <a href="docs/images/startup.png"><img src="docs/images/startup.png" alt="Gerenciador de inicialização" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Backup e restauração</strong><br>
      <a href="docs/images/backups.png"><img src="docs/images/backups.png" alt="Backup e restauração" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Histórico de atividades</strong><br>
      <a href="docs/images/activity.png"><img src="docs/images/activity.png" alt="Histórico de atividades" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <strong>Sobre o Nexus Optimizer</strong><br>
      <a href="docs/images/about.png"><img src="docs/images/about.png" alt="Sobre o Nexus Optimizer" width="50%"></a>
    </td>
  </tr>
</table>

## Compatibilidade e requisitos

| Plataforma | Estado | Dependências de execução |
| --- | --- | --- |
| Windows 10 / 11 x64 | Alpha · EXE e MSI disponíveis | WebView2, Windows PowerShell e as ferramentas do Windows usadas por cada recurso |
| Nobara Linux | Experimental · compilação local | WebKitGTK 4.1 e Bash. Os perfis exigem um serviço de energia compatível. Os dados da GPU dependem de `lspci`, DRM e sysfs. |

O aplicativo desktop identifica o Nobara pelo ID da distribuição. Outras distribuições Linux e o macOS estão fora dos alvos de suporte. Esta versão alpha não tem requisitos mínimos estabelecidos de CPU, RAM ou espaço em disco.

## Instalação

### Windows

1. Escolha **um** instalador x64 na [pré-release](https://github.com/sleeepbr/nobara-optimizer/releases/tag/v2.0.0-alpha.1). Os nomes dos arquivos usam a versão interna `2.0.0`.
2. Execute o [instalador EXE](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64-setup.exe) ou o [pacote MSI](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64_en-US.msi) e siga as instruções.
3. Abra o **Nexus Optimizer** como usuário comum. Confira se **Simulação** está ativa antes de revisar uma alteração.

### Nobara Linux

Esta pré-release oferece instaladores apenas para Windows. Para usar a edição desktop no Nobara, siga as instruções de compilação abaixo e escolha **um** formato, AppImage ou RPM. Na raiz do repositório, substitua o nome de exemplo pelo arquivo gerado.

**AppImage**

```bash
cd src-tauri/target/release/bundle/appimage
chmod +x "./Nexus.AppImage"
"./Nexus.AppImage"
```

**RPM**

```bash
cd src-tauri/target/release/bundle/rpm
sudo dnf install "./nexus.rpm"
```

Para a edição clássica do KDE, siga o [guia do Nobara Optimizer](docs/nobara-optimizer.pt-BR.md). O `install.sh` na raiz instala apenas essa edição.

## Desenvolvimento e compilação

O desktop usa **Tauri 2**, **Rust** e **sysinfo** com adaptadores em PowerShell e Bash. A interface usa **React**, **TypeScript**, **Vite**, **Tailwind CSS** e **Lucide**.

Use Git, Node.js 24 com npm e Rust estável com Cargo para seguir o [fluxo de compilação](.github/workflows/desktop.yml). No Windows, instale as ferramentas de compilação C++ do Visual Studio e o Windows SDK. No Nobara, instale os pacotes de desenvolvimento do WebKitGTK 4.1, OpenSSL, librsvg e AppIndicator, além de um compilador C++, `patchelf` e ferramentas de criação de RPM.

```sh
git clone --branch v2.0.0-alpha.1 https://github.com/sleeepbr/nobara-optimizer.git
cd nobara-optimizer
npm ci
npm run tauri dev
```

O comando acima seleciona a tag da alpha. Para acompanhar o desenvolvimento, use a [branch de desenvolvimento](https://github.com/sleeepbr/nobara-optimizer/tree/feature/windows-support). Executar apenas `npm run dev` inicia a interface web sem o backend nativo.

### Verificações

```sh
npm test
npm run build
cargo test --locked --manifest-path src-tauri/Cargo.toml
```

### Pacotes

Execute o comando correspondente no sistema de destino. Os arquivos ficam em `src-tauri/target/release/bundle/`. O fluxo manual do GitHub Actions armazena os artefatos sem publicar uma release.

```sh
# Windows
npm run tauri build -- --bundles nsis,msi

# Nobara Linux
npm run tauri build -- --bundles appimage,rpm
```

## Segurança, privacidade e recuperação

> [!WARNING]
> **O Nexus não consegue desfazer a exclusão de arquivos nem a remoção de aplicativos.** Faça uma cópia dos dados importantes antes de aplicar mudanças.

1. **Prévia.** Cada sessão começa em simulação. Selecione os itens e escolha **Revisar**. A simulação grava o histórico local sem aplicar as mudanças selecionadas.
2. **Execução.** Saia do modo de simulação, revise os valores e confirme. O Rust confere a seleção com o inventário atual e registra os valores anteriores. Uma falha interrompe o lote. Mudanças anteriores podem permanecer.
3. **Restauração.** Em **Backups**, selecione uma operação reversível concluída com sucesso. O estado atual precisa coincidir com o resultado registrado. No Windows, crie pontos de restauração manualmente na Proteção do Sistema, se habilitada. O Windows pode solicitar elevação.

**Registros locais.** A página Atividade mostra o caminho de `activity.json` e exporta JSON para Downloads. Uma soma SHA-256 ajuda a detectar corrupção acidental. Se uma entrada permanecer como `pending` após uma interrupção, confira o estado do sistema antes de tentar novamente. Remova caminhos privados, nomes e identificadores antes de compartilhar os registros.

## Próximos passos

Planos sujeitos a mudanças.

- [ ] Validar instalação, desinstalação e recuperação no Windows 10 e 11.
- [ ] Testar os pacotes AppImage e RPM no Nobara antes da distribuição.
- [ ] Ampliar a cobertura de sensores e documentar o comportamento com várias GPUs.
- [x] Publicar o painel e a galeria de funcionalidades nos dois READMEs.

## Como contribuir

[Relate um problema](https://github.com/sleeepbr/nobara-optimizer/issues/new) com a versão, o sistema, os passos para reprodução, o comportamento esperado e mensagens de erro sem dados privados. Informe a sessão gráfica no Linux e se a simulação estava ativa. Em [pull requests](https://github.com/sleeepbr/nobara-optimizer/pulls), descreva as plataformas afetadas e as verificações realizadas. Use simulações nos testes que modificariam um sistema real.

Esta versão alpha não inclui um arquivo de licença.

---

<div align="center">

Desenvolvido por <strong><a href="https://github.com/sleeepbr">sleepbr</a></strong> · Projeto independente, sem vínculo com o Nobara Project

</div>
