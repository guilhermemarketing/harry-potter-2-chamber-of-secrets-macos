import Foundation

@main
struct LanguageTest {
    static func main() {
        for primary in ["pt", "pt-BR", "pt-PT", "PT_ao", "pt-Latn-BR"] {
            let language = LauncherLanguage(preferredLanguages: [primary, "en-US"])
            precondition(language == .portuguese)
            precondition(language.continueGame == "Continuar")
            precondition(language.locale.identifier == "pt-BR")
            precondition(language.play == "Jogar" && language.sharpen == "Realçar texturas")
        }
        for preferences in [[], ["en-US"], ["fr-FR", "pt-BR"], ["es"], ["ptx"], ["zh-Hant-TW"]] {
            let language = LauncherLanguage(preferredLanguages: preferences)
            precondition(language == .english)
            precondition(language.continueGame == "Continue")
            precondition(language.locale.identifier == "en")
            precondition(language.play == "Play" && language.sharpen == "Sharpen textures")
        }
        print("OK • Portuguese variants, English fallback and primary language precedence")
    }
}
