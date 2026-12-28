<p align="center">
  <img src="docs/icon.png" width="104" height="104" alt="Launcher icon with a golden moon above pine trees">
</p>

# Harry Potter and the Chamber of Secrets for macOS

**English** · [Português (Brasil)](#português-brasil)

Play the 2002 PC game on an **Apple Silicon Mac running macOS 15 or later**. This SwiftUI launcher lets you switch between the original textures and a sharper look while keeping the same saves. It uses the [native hp2 engine](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc), which renders through wgpu and Metal.

[**Download the launcher**](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/latest) · [Compare textures](#texture-comparison) · [Install](#install) · [Build from source](#build-from-source) · [Shader patch](Support/nitidez.patch)

> **You need your own copy of the PC game.** The download includes the launcher and the engine with the filter. You supply the original game files, including maps, textures, music and voices.

## Launcher

The launcher checks your Mac’s primary language each time it opens. It uses **Brazilian Portuguese** for all variants of Portuguese and **English** for every other language. This setting only affects the launcher.

Switch **Sharpen textures** on or off, then click **Play**. Quit the game and reopen the launcher to change modes.

| Original textures | Sharpening enabled |
| :---: | :---: |
| [![Launcher with texture sharpening switched off](docs/capturas/launcher-original-en.png)](docs/capturas/launcher-original-en.png?raw=true) | [![Launcher with texture sharpening switched on](docs/capturas/launcher-filtro-en.png)](docs/capturas/launcher-filtro-en.png?raw=true) |

## Texture comparison

Look at the blue stone floor between the torches, then at the mortar between the stones in the courtyard wall. Each pair shows the same frame at **800 × 600** with the same camera position and lighting. Click any image to see it at full size.

| Original | Sharpening enabled |
| :---: | :---: |
| [![Torchlit corridor with the original stone floor](docs/capturas/corredor-original.png)](docs/capturas/corredor-original.png?raw=true) | [![Same corridor with sharper detail on the floor and walls](docs/capturas/corredor-filtro.png)](docs/capturas/corredor-filtro.png?raw=true) |
| [![Close-up of the courtyard wall with the original textures](docs/capturas/muro-original.png)](docs/capturas/muro-original.png?raw=true) | [![Same wall with sharper stone edges and surface detail](docs/capturas/muro-filtro.png)](docs/capturas/muro-filtro.png?raw=true) |

## Install

If you already have the compatible engine in `~/Applications/` and have imported your game files, skip to step 3.

1. Download `HP2-macOS-arm64.zip` from the [compatible engine release](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/releases/tag/compiled-rust-player-preview-2026-12-24). Unzip it and move `HarryPotter2.app` to `~/Applications/`, the Applications folder **inside your home folder**. In Finder, press **⌘⇧G** and paste the path.
2. Open `HarryPotter2.app` and follow the [import guide](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/blob/b799437e143908c0ab05b1545b640e62d84fb321/RETAIL_IMPORT.md) to import your PC installation. Quit when you reach the main menu.
3. Download `HP2-Launcher-macOS-arm64.zip` from [Releases](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/latest). Unzip it and drag **Harry Potter 2 PT-BR.app** to `/Applications/`, the **system-wide Applications folder**. Keep the filename unchanged in both languages so the uninstaller can verify the installation path.
4. Open **Harry Potter 2 PT-BR**, choose your texture setting and click **Play**.

Voice language depends on the files you import and the editions the engine supports. In-game menus may appear in English. The apps are ad hoc signed and have not been notarized by Apple. The release includes a SHA-256 checksum for the launcher ZIP.

## How the filter works

The [WGSL shader patch](Support/nitidez.patch) samples neighboring texels to bring out fine details. It reduces sharpening in the distance and near high-contrast edges, leaving the HUD unchanged. The filter runs in real time at the original texture resolution. No separate HD texture pack is needed.

| Launcher control | What it does |
| --- | --- |
| Sharpen textures · On | Starts the bundled engine with the sharpening filter. |
| Sharpen textures · Off | Starts the original engine at `~/Applications/HarryPotter2.app`. |
| Return to game | Brings the running game to the foreground. |
| Saved games | Opens the save folder in Finder. |
| Uninstall | Asks for confirmation before moving the launcher, the original app and `Data/Retail` to the Trash. Disabled while the game is running. |

## Saves and controls

Both modes share `~/Library/Application Support/Harry Potter 2/User/`. Uninstalling keeps this folder, including `Save/` and your preferences. To remove **only the launcher and filter**, use Finder to move just `/Applications/Harry Potter 2 PT-BR.app` to the Trash.

**Cast spells with the trackpad.** If the primary click does not activate aiming, quit the game and back up `User/User.ini`. Under `[Engine.Input]`, add `AltFire` to the `LeftMouse=` line and keep your other actions. For example, `LeftMouse=AltFire | Button bVendorReply` also lets you respond to vendors. Press and hold to aim, then release to cast. The launcher leaves your key bindings unchanged.

## Build from source

Keep the original app from step 1 installed. You will need the Xcode command line tools with SwiftUI, Git and Rust via rustup. The engine pins Rust to `1.99.1`. The first build downloads the engine source and Cargo dependencies.

```sh
git clone https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos.git
cd harry-potter-2-chamber-of-secrets-macos
./script/test.sh
./script/build_and_run.sh --build-only
```

The app is built at `dist/Harry Potter 2 PT-BR.app`. The engine build uses two parallel jobs by default.

- To fetch the engine source and check the patch without compiling, run `./script/build_engine.sh --prepare-only`.
- After editing the shader patch, run `./script/build_engine.sh`, then repeat the last build command above.
- To use an existing `hp2_game_rust` binary compiled with the filter, set `HP2_BINARY` to its full path.

The [engine build script](script/build_engine.sh) verifies the [pinned revision](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/commit/b799437e143908c0ab05b1545b640e62d84fb321), applies the patch and tests the shaders. The [language tests](Tests/LanguageTest.swift) check Portuguese variants and the English fallback. The [launcher tests](Tests/RemovalTest.swift) use a mock installation to check paths and verify that saved games survive removal. See the [local performance measurements in Portuguese](docs/bugs-aprendizados.md).

## Credits

This independent project is unaffiliated with EA or Warner Bros. The game and franchise names belong to their respective owners. The hp2 engine code is covered by the [upstream MIT license](Support/HP2-MIT.txt). The engine’s resources include notices for the engine, fonts and dependencies.

---

## Português (Brasil)

[English](#harry-potter-and-the-chamber-of-secrets-for-macos) · **Português (Brasil)**

### Harry Potter e a Câmara Secreta para macOS

Launcher bilíngue para o jogo de PC de 2002, com um filtro opcional que realça os detalhes dos cenários e objetos. Feito em SwiftUI para **Mac com Apple Silicon e macOS 15 ou posterior**. O motor nativo [hp2](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc) renderiza o jogo com wgpu e Metal.

[**Baixar o launcher**](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/latest) · [Comparar texturas](#comparativo-de-texturas) · [Instalar](#instalar) · [Como compilar](#compilar-a-partir-do-código) · [Código do filtro](Support/nitidez.patch)

> **Você precisa de uma cópia própria do jogo de PC.** O download contém o launcher e o motor com o filtro. Os mapas, texturas, músicas, vozes, executáveis de Windows e partidas do jogo ficam fora deste projeto.

### Tela do launcher

A cada abertura, o launcher verifica o idioma principal do Mac. Se for qualquer variante do português, inclusive o de Portugal, a interface abre em **português do Brasil**. Em todos os outros idiomas, abre em **inglês**. Essa escolha vale só para o launcher.

Escolha o visual em **Realçar texturas** antes de clicar em **Jogar**. Os dois modos usam as mesmas partidas salvas.

| Texturas originais | Realçar texturas |
| :---: | :---: |
| [![Launcher com a opção Realçar texturas desligada](docs/capturas/launcher-original.png)](docs/capturas/launcher-original.png?raw=true) | [![Launcher com a opção Realçar texturas ligada](docs/capturas/launcher-filtro.png)](docs/capturas/launcher-filtro.png?raw=true) |

### Comparativo de texturas

Observe o piso azul entre as tochas e, na segunda cena, os relevos e as juntas entre as pedras do muro. Cada par mostra o mesmo quadro a **800 × 600**, com a mesma câmera e iluminação. Clique nas imagens para abrir em tamanho original.

| Sem filtro | Com filtro |
| :---: | :---: |
| [![Corredor das tochas com o piso de pedra original](docs/capturas/corredor-original.png)](docs/capturas/corredor-original.png?raw=true) | [![Mesmo corredor com o relevo do piso e das paredes realçado](docs/capturas/corredor-filtro.png)](docs/capturas/corredor-filtro.png?raw=true) |
| [![Muro do pátio visto de perto, sem filtro](docs/capturas/muro-original.png)](docs/capturas/muro-original.png?raw=true) | [![Mesmo muro com os contornos e a textura das pedras realçados](docs/capturas/muro-filtro.png)](docs/capturas/muro-filtro.png?raw=true) |

### Instalar

1. Baixe `HP2-macOS-arm64.zip` na [versão compatível do motor](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/releases/tag/compiled-rust-player-preview-2026-12-24). Extraia e coloque `HarryPotter2.app` em `~/Applications/`, a pasta Aplicativos do seu usuário. No Finder, use **⌘⇧G** para abrir esse caminho.
2. Abra o app original e importe sua instalação de PC seguindo o [guia de importação](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/blob/b799437e143908c0ab05b1545b640e62d84fb321/RETAIL_IMPORT.md). Quando chegar ao menu, feche o jogo. Se já instalou essa versão e importou os dados, pule para o próximo passo.
3. Baixe `HP2-Launcher-macOS-arm64.zip` em [Releases](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/latest), extraia e arraste **Harry Potter 2 PT-BR.app** para `/Applications/`, a pasta Aplicativos do Mac. Mantenha o mesmo nome de arquivo nos dois idiomas para que o desinstalador consiga verificar o caminho da instalação.
4. Abra **Harry Potter 2 PT-BR**, escolha **Realçar texturas** e clique em **Jogar**. Para trocar o visual, encerre o jogo e reabra o launcher.

A dublagem depende dos dados importados e da compatibilidade da edição com o motor. Os menus internos podem aparecer em inglês. Os aplicativos usam assinatura local ad hoc, sem notarização da Apple. A página da versão inclui o SHA-256 do ZIP.

### O que o filtro faz

O [patch WGSL](Support/nitidez.patch) usa as amostras vizinhas de cada textura para aumentar o contraste de detalhes finos. O efeito diminui à distância e em bordas de alto contraste. A interface mantém o desenho original. O filtro funciona durante a renderização e preserva a resolução dos arquivos de origem. Não há um pacote de texturas HD para baixar ou instalar à parte.

| Opção | Comportamento |
| --- | --- |
| Realçar texturas ligado | Abre o motor com o filtro incorporado ao launcher. |
| Realçar texturas desligado | Abre o motor original de `~/Applications/HarryPotter2.app`. |
| Voltar ao jogo | Traz a partida já aberta para frente. |
| Partidas salvas | Abre a pasta de progresso no Finder. |
| Desinstalar | Pede confirmação antes de mover o launcher, o app original e a pasta de dados `Data/Retail` para a Lixeira. Fica indisponível durante o jogo. |

### Partidas e controles

Os dois modos usam o mesmo perfil em `~/Library/Application Support/Harry Potter 2/User/`. A desinstalação preserva essa pasta, incluindo `Save/` e as preferências. Para remover **apenas o launcher e o filtro**, mova somente `/Applications/Harry Potter 2 PT-BR.app` para a Lixeira pelo Finder.

**Feitiço no trackpad.** Se o clique principal não ativar a mira, feche o jogo e faça uma cópia de `User/User.ini`. Na seção `[Engine.Input]`, inclua `AltFire` na linha `LeftMouse=`, preservando as outras ações que já usa. Por exemplo, para conservar a resposta aos vendedores, use `LeftMouse=AltFire | Button bVendorReply`. Segure o clique para mirar e solte para lançar o feitiço. O launcher não altera seu arquivo de controles.

### Compilar a partir do código

Mantenha o app original do passo 1 instalado. Você precisa das ferramentas de linha de comando do Xcode com SwiftUI, Git e Rust via rustup. O motor fixa o toolchain em `1.99.1`. O primeiro build usa a rede para baixar os fontes do motor e as dependências do Cargo.

```sh
git clone https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos.git
cd harry-potter-2-chamber-of-secrets-macos
./script/test.sh
./script/build_and_run.sh --build-only
```

O aplicativo sai em `dist/Harry Potter 2 PT-BR.app`. O build usa dois trabalhos simultâneos por padrão. Para preparar somente os fontes e verificar o patch, execute `./script/build_engine.sh --prepare-only`. Para recompilar após editar o filtro, execute `./script/build_engine.sh` e repita o último comando de montagem. A variável `HP2_BINARY` permite apontar para um `hp2_game_rust` já compilado com o filtro.

O [script do motor](script/build_engine.sh) confere a [revisão exata](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/commit/b799437e143908c0ab05b1545b640e62d84fb321), aplica o patch e testa os shaders. Os [testes de idioma](Tests/LanguageTest.swift) verificam as variantes de português e o uso do inglês nos demais casos. Os [testes do launcher](Tests/RemovalTest.swift) usam uma instalação fictícia para verificar os caminhos e a preservação das partidas. Veja também as [medições locais](docs/bugs-aprendizados.md).

### Créditos

Projeto independente, sem vínculo com a EA ou a Warner Bros. Os nomes do jogo e da franquia pertencem aos respectivos titulares. Os trechos do motor hp2 seguem a [licença MIT do projeto de origem](Support/HP2-MIT.txt). Os avisos do motor, fontes e dependências acompanham o aplicativo na pasta de recursos do motor.
