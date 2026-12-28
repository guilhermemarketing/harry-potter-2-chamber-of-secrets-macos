<p align="center">
  <img src="docs/icon.png" width="104" height="104" alt="Ícone do launcher com lua dourada e pinheiros">
</p>

# Harry Potter e a Câmara Secreta para macOS

Launcher em português para o jogo de PC de 2002, com um filtro opcional que realça os detalhes dos cenários e objetos. Feito em SwiftUI para **Mac com Apple Silicon e macOS 15 ou posterior**. O motor nativo [hp2](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc) renderiza o jogo com wgpu e Metal.

[**Baixar o launcher**](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/latest) · [Comparar texturas](#comparativo-de-texturas) · [Instalar](#instalar) · [Como compilar](#compilar-a-partir-do-código) · [Código do filtro](Support/nitidez.patch)

> **Você precisa de uma cópia própria do jogo de PC.** O download contém o launcher e o motor com o filtro. Os mapas, texturas, músicas, vozes, executáveis de Windows e partidas do jogo ficam fora deste projeto.

## Launcher

Escolha o visual em **Realçar texturas** antes de clicar em **Jogar**. Os dois modos usam as mesmas partidas salvas.

| Texturas originais | Realçar texturas |
| :---: | :---: |
| [![Launcher com a opção Realçar texturas desligada](docs/capturas/launcher-original.png)](docs/capturas/launcher-original.png?raw=true) | [![Launcher com a opção Realçar texturas ligada](docs/capturas/launcher-filtro.png)](docs/capturas/launcher-filtro.png?raw=true) |

## Comparativo de texturas

Observe o piso azul entre as tochas e, na segunda cena, os relevos e as juntas entre as pedras do muro. Cada par mostra o mesmo quadro a **800 × 600**, com a mesma câmera e iluminação. Clique nas imagens para abrir em tamanho original.

| Sem filtro | Com filtro |
| :---: | :---: |
| [![Corredor das tochas com o piso de pedra original](docs/capturas/corredor-original.png)](docs/capturas/corredor-original.png?raw=true) | [![Mesmo corredor com o relevo do piso e das paredes realçado](docs/capturas/corredor-filtro.png)](docs/capturas/corredor-filtro.png?raw=true) |
| [![Muro do pátio visto de perto, sem filtro](docs/capturas/muro-original.png)](docs/capturas/muro-original.png?raw=true) | [![Mesmo muro com os contornos e a textura das pedras realçados](docs/capturas/muro-filtro.png)](docs/capturas/muro-filtro.png?raw=true) |

## Instalar

1. Baixe `HP2-macOS-arm64.zip` na [versão compatível do motor](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/releases/tag/compiled-rust-player-preview-2026-12-24). Extraia e coloque `HarryPotter2.app` em `~/Applications/`, a pasta Aplicativos do seu usuário. No Finder, use **⌘⇧G** para abrir esse caminho.
2. Abra o app original e importe sua instalação de PC seguindo o [guia de importação](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/blob/b799437e143908c0ab05b1545b640e62d84fb321/RETAIL_IMPORT.md). Quando chegar ao menu, feche o jogo. Se já instalou essa versão e importou os dados, pule para o próximo passo.
3. Baixe `HP2-Launcher-macOS-arm64.zip` em [Releases](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/latest), extraia e arraste **Harry Potter 2 PT-BR.app** para `/Applications/`, a pasta Aplicativos do Mac. Preserve o nome do aplicativo.
4. Abra **Harry Potter 2 PT-BR**, escolha **Realçar texturas** e clique em **Jogar**. Para trocar o visual, encerre o jogo e reabra o launcher.

O launcher tem interface em português. A dublagem depende dos dados importados e da compatibilidade da edição com o motor. Os menus internos podem aparecer em inglês. Os aplicativos usam assinatura local ad hoc, sem notarização da Apple. A página da versão inclui o SHA-256 do ZIP.

## O que o filtro faz

O [patch WGSL](Support/nitidez.patch) usa as amostras vizinhas de cada textura para aumentar o contraste de detalhes finos. O efeito diminui à distância e em bordas de alto contraste. A interface mantém o desenho original. O filtro funciona durante a renderização e preserva a resolução dos arquivos de origem. Não há um pacote de texturas HD para baixar ou instalar à parte.

| Opção | Comportamento |
| --- | --- |
| Realçar texturas ligado | Abre o motor com o filtro incorporado ao launcher. |
| Realçar texturas desligado | Abre o motor original de `~/Applications/HarryPotter2.app`. |
| Voltar ao jogo | Traz a partida já aberta para frente. |
| Partidas salvas | Abre a pasta de progresso no Finder. |
| Desinstalar | Pede confirmação antes de mover o launcher, o app original e a pasta de dados `Data/Retail` para a Lixeira. Fica indisponível durante o jogo. |

## Partidas e controles

Os dois modos usam o mesmo perfil em `~/Library/Application Support/Harry Potter 2/User/`. A desinstalação preserva essa pasta, incluindo `Save/` e as preferências. Para remover **apenas o launcher e o filtro**, mova somente `/Applications/Harry Potter 2 PT-BR.app` para a Lixeira pelo Finder.

**Feitiço no trackpad.** Se o clique principal não ativar a mira, feche o jogo e faça uma cópia de `User/User.ini`. Na seção `[Engine.Input]`, inclua `AltFire` na linha `LeftMouse=`, preservando as outras ações que já usa. Por exemplo, para conservar a resposta aos vendedores, use `LeftMouse=AltFire | Button bVendorReply`. Segure o clique para mirar e solte para lançar o feitiço. O launcher não altera seu arquivo de controles.

## Compilar a partir do código

Mantenha o app original do passo 1 instalado. Você precisa das ferramentas de linha de comando do Xcode com SwiftUI, Git e Rust via rustup. O motor fixa o toolchain em `1.99.1`. O primeiro build usa a rede para baixar os fontes do motor e as dependências do Cargo.

```sh
git clone https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos.git
cd harry-potter-2-chamber-of-secrets-macos
./script/test.sh
./script/build_and_run.sh --build-only
```

O aplicativo sai em `dist/Harry Potter 2 PT-BR.app`. O build usa dois trabalhos simultâneos por padrão. Para preparar somente os fontes e verificar o patch, execute `./script/build_engine.sh --prepare-only`. Para recompilar após editar o filtro, execute `./script/build_engine.sh` e repita o último comando de montagem. A variável `HP2_BINARY` permite apontar para um `hp2_game_rust` já compilado com o filtro.

O [script do motor](script/build_engine.sh) confere a [revisão exata](https://github.com/cefege/harry-potter-2-chamber-of-secrets-pc/commit/b799437e143908c0ab05b1545b640e62d84fb321), aplica o patch e testa os shaders. Os [testes do launcher](Tests/RemovalTest.swift) usam uma instalação fictícia para verificar os caminhos e a preservação das partidas. Veja também as [medições locais](docs/bugs-aprendizados.md).

## Créditos

Projeto independente, sem vínculo com a EA ou a Warner Bros. Os nomes do jogo e da franquia pertencem aos respectivos titulares. Os trechos do motor hp2 seguem a [licença MIT do projeto de origem](Support/HP2-MIT.txt). Os avisos do motor, fontes e dependências acompanham o aplicativo na pasta de recursos do motor.
