# Harry Potter 2 para macOS

## 28/12/2026 — Partículas e poses no motor v0.2.1

O mesmo material de brilho pode aparecer em classes diferentes. Identifique o emissor antes de acrescentar uma camada de luz. Na partida testada, a varinha usou `HPParticle.LumosLightFX` e a mira ativou `HPParticle.Skurge_fly`. A chuva usou `RainBasic` e partículas genéricas. O teste com `HP2_FX_TRACE=1` confirmou o envio de Wand, Orb e Impact para a GPU. Isso não comprova que cada feitiço atingiu um alvo.

Em um save, o relógio de ponto flutuante de LevelInfo ficou em 1079865500 durante a reprodução dos comandos. Para animar os efeitos e medir intervalos de poses, use os ticks de ULevel antes de converter para segundos. A suavização opera em uma cópia das rotações locais no desenho da malha. Mantenha a raiz e as consultas de ossos do jogo fora do filtro. Veja o [guia do mod](../Support/Magic/README.md).

## 28/12/2026 — Menu em tela cheia no iMac

Na v0.2.1, o log registrou várias chamadas a `OpenBook INGAME` mesmo quando o menu parecia travado. O perfil indicava tela cheia exclusiva em 3440 × 1440 e `GUIScale=3`. A causa exata ficou em aberto. Em janela de 1440 × 1080, com `GUIScale=1` e `RenderScale=1.5`, a captura mostrou o menu inteiro e o segundo Esc fechou o livro.

<a id="windowed"></a>

**Windowed settings / Configuração em janela** — `User/HP.ini`

Edite as chaves nas seções existentes. Preserve as outras linhas e faça uma cópia antes de testar. Se a janela não couber na tela, escolha um tamanho menor em 4:3.

```ini
[SDLDrv.SDLClient]
StartupFullscreen=False
HP2DisplayMode=Windowed
WindowedViewportX=1440
WindowedViewportY=1080

[UWindow.UWindowRootWindow]
GUIScale=1

[WgpuDrv.WgpuRenderDevice]
RenderScale=1.5
```

Na mesma sessão, o teste usou `UseJoystick=False` em `[SDLDrv.SDLClient]` e `bAutoCenterCamera=False` em `[HGame.Harry]` de `User/User.ini`. A deriva da câmera não foi isolada. Quem joga com controle deve manter o joystick ativo. O launcher não altera esses arquivos.

Para repetir o teste com o filtro ativo, use um `HOME` isolado e redirecione também `SavePath` e `Paths` absolutos do HP.ini para a cópia. Com `-LOAD=0 -NOSOUND -TESTTICKS=345 -fixed-dt=0.0166667`, envie Esc aos 2,2 s via `HP2_INPUT_REPLAY`. Confira o quadro 335 com o menu aberto e teste o segundo Esc aos 3,8 s em outra execução. Confira `Save Slot Path` e `CloseBook` no log.

## 28/12/2026 — Mídia brasileira e falha ao carregar Entry

O importador aceitou os 42 mapas e passou em `--check`, mas o motor compilado de 24/12 falhou com `Failed to browse Entry map`. Dos 11 pacotes de `script_profile.rs`, só `HGame.u` divergiu. O SHA-256 da mídia testada começa com `778c96d134ae` e o esperado com `cd0c8b849c8f`. Confira a versão do pacote antes de diagnosticar o mapa.

No iMac, o motor v0.2.1 carregou essa edição nos dois modos. Como `Startup.unr` fechava o menu sozinho, o launcher local abre `PrivetDr.unr` ou usa `-LOAD=N` para o `SaveN.usa` mais recente. O teste isolado salvou e recarregou o slot 9 em `Adv1Willow`. Para manter os dados e saves no SSD, a cópia local define `HOME` só para o processo do jogo e usa a mesma raiz no launcher. Confirme `Save Slot Path` no log.

O patch `Support/nitidez.patch` aplica sem ajustes na revisão `1055e4d9` da v0.2.1. Ao compilar o auxiliar dessa versão, vincule SDL 2.32.10 estaticamente e inclua a biblioteca `libopenal.1.dylib` do app original em `Contents/Frameworks` com rpath `@executable_path/../Frameworks`. Os dois modos abriram cópias do mesmo save. Para comparar o filtro, o quadro 25 de `Grounds_hub` com semente 423 e passo de 0,0166667 s mostrou o mesmo enquadramento do muro. Confira a câmera antes de comparar quadros de cenas em movimento.

## 28/12/2026 — Realce de texturas sem trocar o perfil

O motor compiled-rust-player-preview-2026-12-24 separa os perfis de conteúdo dos mods. Para usar o mesmo progresso, o filtro em Support/nitidez.patch atua na amostragem dos materiais no renderizador WGPU. Não altera os pacotes de jogo. Os modos original e filtrado mantiveram o mesmo identificador de perfil e carregaram uma cópia da mesma partida.

Ao mudar de versão, revalidar os shaders com cargo test --release --locked -p hp2-wgpu --lib every_wgsl_shader_parses_and_validates. Comparar quadros com a mesma semente, passo fixo e HOME temporário. No Mac M5 em 800 × 600, quatro testes em segundo plano de 300 ciclos, sem captura e sem som, tiveram intervalos medianos de 7,57 e 7,59 ms sem filtro, 7,55 e 7,55 ms com filtro. Essa medida exclui a experiência de apresentação da janela em primeiro plano.

Para testar a desinstalação, compilar `Services/*.swift` e `Tests/RemovalTest.swift` juntos. O teste usa uma Lixeira simulada em pasta temporária. A opção --check-install apenas confere os caminhos reais, sem movê-los.

## 28/12/2026 — Idioma principal e idiomas secundários

Com francês em primeiro lugar e português em segundo, `Bundle.main.preferredLocalizations` escolheu `pt-BR` por ser o primeiro idioma disponível no app. Para usar inglês sempre que o idioma principal for diferente de português, o launcher lê apenas o primeiro valor de `Locale.preferredLanguages`. Teste também a ordem dos idiomas com `./script/test.sh`. Na captura com `-AppleLanguages '("fr-FR","pt-BR")'`, a janela ficou idêntica à de `en-US`.
