# Changelog

[English](#unreleased) · [Português](#ainda-sem-release)

## Unreleased

### 2026-12-28

- Added optional portable storage. Both engines use the game folder beside the launcher, even on drives with spaces in their names. The launcher checks absolute save paths and disables automatic removal in portable builds.
- Added optional direct campaign startup for editions that close the opening menu. **Continue** loads the most recently modified nonempty `SaveN.usa`. **Play** opens `PrivetDr.unr` when no eligible slot exists.
- Added packaging support for an existing filtered v0.2.1 binary and its matching OpenAL library. The default build still targets the December 24 preview.
- Added tests for both launch modes, stale paths, save selection and localization. Documented a windowed workaround for the in-game menu. The cause of the fullscreen issue remains open.

## Ainda sem release

### 28/12/2026

- O modo portátil opcional mantém os dados e as partidas na pasta do launcher nos dois modos de textura. Ele verifica caminhos absolutos de saves e desativa a desinstalação automática.
- A abertura direta da campanha é opcional para edições em que o menu inicial fecha sozinho. **Continuar** carrega o arquivo `SaveN.usa` não vazio modificado mais recentemente. Sem uma partida elegível, **Jogar** abre `PrivetDr.unr`.
- O empacotamento aceita um binário filtrado já compilado da v0.2.1 e a biblioteca OpenAL correspondente. A compilação padrão continua na prévia de 24 de dezembro.
- Os testes cobrem os modos de abertura, caminhos antigos, seleção de partidas e idioma. O guia apresenta uma alternativa em janela para o menu durante a partida. A causa do problema em tela cheia segue em aberto.

## Releases

- [v1.1.0](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/tag/v1.1.0) · English and Brazilian Portuguese launcher / Launcher em inglês e português do Brasil
- [v1.0.0](https://github.com/guilhermemarketing/harry-potter-2-chamber-of-secrets-macos/releases/tag/v1.0.0) · Apple Silicon launcher and texture filter / Launcher para Apple Silicon e filtro de nitidez
