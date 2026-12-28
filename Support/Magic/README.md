# Optional visuals • Efeitos opcionais

This add-on supports the December 24 preview and the v0.2.1 macOS engine. The two switches are off by default and independent of texture sharpening. The launcher shows them only when its helper supports the mod. Turn all three off to run the original engine.

**Efeitos de magia** acrescenta uma estrela pulsante, um arco em rotação e cinco faíscas ao brilho da varinha. Projéteis e impactos de emissores compatíveis ganham espirais e ondas de luz. A cor, a posição e a duração seguem o emissor do jogo. Partículas genéricas e retângulos recortados ficam com a aparência original.

**Suavizar movimentos** filtra pequenas variações na rotação local dos ossos durante o desenho do modelo 3D. A resposta de 16 ms pode dar uma leve sensação de atraso. A posição da raiz, a física e as consultas de ossos feitas pelo jogo continuam originais. A opção não aumenta o FPS. Desative-a se notar desalinhamento de acessórios ou preferir a resposta original.

Feche o jogo para trocar as opções. Elas ficam nas preferências do launcher. Cada partida continua usando a mesma pasta de saves. Com os três controles desligados, o launcher abre o motor original.

## Compilar no macOS

Para a prévia de 24 de dezembro, siga o [guia padrão](../../README.md#compilar-a-partir-do-código). O script aplica `preview.patch` e testa os dois mods. Se você já tinha compilado a v1.1.0, execute `./script/build_engine.sh` de novo antes de montar o launcher.

### Motor v0.2.1

Requer Apple Silicon, macOS 15+, ferramentas de linha de comando do Xcode, Rust via rustup, SDL 2.32.10 estática e o app original v0.2.1 com OpenAL. O script confere a revisão do motor e aplica os patches em uma cópia nova. Execute a partir da raiz deste projeto. Substitua os caminhos de exemplo pelos seus.

```sh
export HP2_STOCK_APP="/Volumes/Games/HP2/Applications/HarryPotter2.app"
export HP2_BUILD_ROOT="/Volumes/Games/Build/HP2"
export SDL2_CONFIG=/opt/homebrew/opt/sdl2/bin/sdl2-config
./script/build_magic.sh
HP2_BINARY="$HP2_BUILD_ROOT/target/release/hp2_game_rust" HP2_PORTABLE=1 HP2_DIRECT_CAMPAIGN=1 ./script/build_and_run.sh --build-only
```

Para a instalação padrão da v0.2.1, omita as duas opções finais de modo portátil e campanha direta. Guarde uma cópia do launcher anterior antes de instalar o novo. Os arquivos de mídia e os saves não são incluídos.

Os [prompts de geração](prompts.md) e os PNGs originais ficam nesta pasta. O motor cria as texturas aditivas em memória e só desenha as camadas extras em emissores selecionados. O patch não edita os arquivos do jogo.

Para distribuir o pacote v0.2.1, defina `HP2_LEGACY_NOTICES` com a pasta dos avisos de licença. A lista de arquivos fica em [build_and_run.sh](../../script/build_and_run.sh). A release inclui esses avisos em `Contents/Helpers/HP2Nitido.app/Contents/Resources/licenses` e oferece o código-fonte do OpenAL Soft 1.25.2 em separado.
