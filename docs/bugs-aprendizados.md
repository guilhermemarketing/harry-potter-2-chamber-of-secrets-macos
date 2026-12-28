# Harry Potter 2 para macOS

## 28/12/2026 — Realce de texturas sem trocar o perfil

O motor compiled-rust-player-preview-2026-12-24 separa os perfis de conteúdo dos mods. Para usar o mesmo progresso, o filtro em Support/nitidez.patch atua na amostragem dos materiais no renderizador WGPU. Não altera os pacotes de jogo. Os modos original e filtrado mantiveram o mesmo identificador de perfil e carregaram uma cópia da mesma partida.

Ao mudar de versão, revalidar os shaders com cargo test --release --locked -p hp2-wgpu --lib every_wgsl_shader_parses_and_validates. Comparar quadros com a mesma semente, passo fixo e HOME temporário. No Mac M5 em 800 × 600, quatro testes em segundo plano de 300 ciclos, sem captura e sem som, tiveram intervalos medianos de 7,57 e 7,59 ms sem filtro, 7,55 e 7,55 ms com filtro. Essa medida exclui a experiência de apresentação da janela em primeiro plano.

Para testar a desinstalação, compilar `Services/*.swift` e `Tests/RemovalTest.swift` juntos. O teste usa uma Lixeira simulada em pasta temporária. A opção --check-install apenas confere os caminhos reais, sem movê-los.

## 28/12/2026 — Idioma principal e idiomas secundários

Com francês em primeiro lugar e português em segundo, `Bundle.main.preferredLocalizations` escolheu `pt-BR` por ser o primeiro idioma disponível no app. Para usar inglês sempre que o idioma principal for diferente de português, o launcher lê apenas o primeiro valor de `Locale.preferredLanguages`. Teste também a ordem dos idiomas com `./script/test.sh`. Na captura com `-AppleLanguages '("fr-FR","pt-BR")'`, a janela ficou idêntica à de `en-US`.
