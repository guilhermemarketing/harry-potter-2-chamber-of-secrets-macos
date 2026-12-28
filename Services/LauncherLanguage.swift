import Foundation

enum LauncherLanguage {
    case english, portuguese

    // Only the primary language counts, even when Portuguese is a fallback.
    static let current = LauncherLanguage(preferredLanguages: Locale.preferredLanguages)

    init(preferredLanguages: [String]) {
        let primary = preferredLanguages.first ?? ""
        let code = primary.prefix { $0 != "-" && $0 != "_" }
        self = code.lowercased() == "pt" ? .portuguese : .english
    }

    var locale: Locale { Locale(identifier: self == .portuguese ? "pt-BR" : "en") }

    private func text(_ english: String, _ portuguese: String) -> String {
        self == .portuguese ? portuguese : english
    }

    var subtitle: String { text("AND THE CHAMBER OF SECRETS", "E A CÂMARA SECRETA") }
    var play: String { text("Play", "Jogar") }
    var continueGame: String { text("Continue", "Continuar") }
    var checkSavePaths: String {
        text("Check the Save folder and the SavePath and Paths entries in User/HP.ini before playing from this drive.",
             "Confira a pasta Save e as entradas SavePath e Paths em User/HP.ini antes de jogar neste disco.")
    }
    var opening: String { text("Opening…", "Abrindo…") }
    var resume: String { text("Return to game", "Voltar ao jogo") }
    var magic: String { text("Spell effects", "Efeitos de magia") }
    var magicHelp: String { text("Animated wand light, projectiles and impacts.", "Luz da varinha, projéteis e impactos animados.") }
    var smoothing: String { text("Smooth character motion", "Suavizar movimentos") }
    var smoothingHelp: String { text("Soften pose changes without slowing play.", "Suaviza as poses sem mudar a velocidade do jogo.") }
    var sharpen: String { text("Sharpen textures", "Realçar texturas") }
    var filterOn: String { text("Sharper scenery and objects.", "Mais nitidez nos cenários e objetos.") }
    var filterOff: String { text("Original textures, no filter.", "Texturas originais, sem filtro.") }
    var quitToSwitch: String { text("Quit the game to switch modes.", "Feche o jogo para trocar o visual.") }
    var saves: String { text("Saved games", "Partidas salvas") }
    var uninstall: String { text("Uninstall…", "Desinstalar…") }
    var quitToUninstall: String { text("Quit the game before uninstalling.", "Feche o jogo antes de desinstalar.") }
    var uninstallHelp: String { text("Move the game and launcher to the Trash", "Mover o jogo e o launcher para a Lixeira") }
    var confirmUninstall: String { text("Uninstall Harry Potter 2?", "Desinstalar Harry Potter 2?") }
    var cancel: String { text("Cancel", "Cancelar") }
    var moveToTrash: String { text("Move to Trash", "Mover para a Lixeira") }
    var uninstallDetails: String {
        text("The original game, imported game files, filter and launcher will move to the Trash. Your saved games and preferences will stay on this Mac.",
             "O jogo original, os dados importados, o filtro e o launcher irão para a Lixeira. Suas partidas salvas e preferências ficarão no Mac.")
    }

    var missingSaves: String { text("The saved games folder doesn’t exist yet.", "A pasta das partidas ainda não existe.") }
    var launchFailed: String { text("Couldn’t open the game.", "Falha ao abrir o jogo.") }
    var uninstallFailed: String { text("Uninstall failed.", "A desinstalação não foi concluída.") }
    var missingData: String {
        text("No game files were found for this Mac user.", "Os dados do jogo não foram encontrados nesta conta do Mac.")
    }
    var missingEngine: String {
        text("This version of the game is missing. Try switching the texture setting.",
             "Não encontrei essa versão do jogo. Tente mudar a opção de texturas.")
    }
    var invalidInstallation: String {
        text("Couldn’t verify the installation paths. All files were left in place.",
             "Não foi possível confirmar os caminhos da instalação. Os arquivos foram mantidos.")
    }
}
