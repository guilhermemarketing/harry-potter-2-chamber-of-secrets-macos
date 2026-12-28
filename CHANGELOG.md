# Changelog

[English](#v120) · [Português](#v120-em-português)

## v1.2.0

### 2026-12-28

#### Optional visual mods for the December 24 preview and v0.2.1

- **Spell effects** adds a pulsing wand light, orbiting sparks, spirals and expanding rings to supported spell emitters. The [mod files](Support/Magic/) include three original sprites and their generation prompts.
- **Smooth character motion** softens transitions between skeletal poses at render time. It preserves root movement and gameplay timing. The 16 ms filter may introduce a slight visual delay.
- Both switches default to off and work independently of texture sharpening. They appear only when the launcher includes a compatible helper. Follow the [build guide](Support/Magic/README.md) to enable them in a source build.
- Tests cover all eight switch combinations, sprite loading, shaders and pose transitions. A 150-frame run at 1440 × 1080 verified walking and aiming on an Apple M4. Individual spell impacts still need testing across the campaign.

#### Storage and startup

- Added optional portable storage. Both engines use the game folder beside the launcher, even on drives with spaces in their names. The launcher checks absolute save paths and disables automatic removal in portable builds.
- Added optional direct campaign startup for editions that close the opening menu. **Continue** loads the most recently modified nonempty `SaveN.usa`. **Play** opens `PrivetDr.unr` when no eligible slot exists.
- Added packaging support for an existing filtered v0.2.1 binary and its matching OpenAL library. The default build still targets the December 24 preview.
- Added tests for both launch modes, stale paths, save selection and localization. Documented a windowed workaround for the in-game menu. The cause of the fullscreen issue remains open.

## v1.2.0 em português

### 28/12/2026

#### Mods visuais opcionais para a prévia de 24 de dezembro e a v0.2.1

- **Efeitos de magia** acrescenta luz pulsante na varinha, faíscas em órbita, espirais e ondas de luz nas magias compatíveis. A [pasta do mod](Support/Magic/) inclui três sprites originais e os prompts de geração.
- **Suavizar movimentos** suaviza as transições entre poses dos personagens 3D durante a renderização. O deslocamento e o ritmo do jogo permanecem iguais. O filtro de 16 ms pode causar um pequeno atraso visual.
- Os dois controles vêm desligados e funcionam independentemente da nitidez. Eles aparecem apenas quando o launcher inclui um motor auxiliar compatível. O [guia de compilação](Support/Magic/README.md) explica como gerar essa versão.
- Os testes cobrem as oito combinações dos controles, o carregamento dos sprites, os shaders e as transições entre poses. O teste de 150 quadros em 1440 × 1080 no Apple M4 verificou caminhada e mira. Ainda falta conferir os impactos de cada feitiço ao longo da campanha.

#### Armazenamento e abertura do jogo

- O modo portátil opcional mantém os dados e as partidas na pasta do launcher nos dois modos de textura. Ele verifica caminhos absolutos de saves e desativa a desinstalação automática.
- A abertura direta da campanha é opcional para edições em que o menu inicial fecha sozinho. **Continuar** carrega o arquivo `SaveN.usa` não vazio modificado mais recentemente. Sem uma partida elegível, **Jogar** abre `PrivetDr.unr`.
- O empacotamento aceita um binário filtrado já compilado da v0.2.1 e a biblioteca OpenAL correspondente. A compilação padrão continua na prévia de 24 de dezembro.
- Os testes cobrem os modos de abertura, caminhos antigos, seleção de partidas e idioma. O guia apresenta uma alternativa em janela para o menu durante a partida. A causa do problema em tela cheia segue em aberto.

## Releases

- [v1.2.0](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/tag/v1.2.0) · Visual mods and portable launcher / Mods visuais e launcher portátil
- [v1.1.0](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/tag/v1.1.0) · English and Brazilian Portuguese launcher / Launcher em inglês e português do Brasil
- [v1.0.0](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/tag/v1.0.0) · Apple Silicon launcher and texture filter / Launcher para Apple Silicon e filtro de nitidez
