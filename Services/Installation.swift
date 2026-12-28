import Foundation

struct Installation {
    static let launcherID = "local.guilherme.hp2.iniciar"
    static let stockID = "com.hp2.native"
    static let detailID = "local.guilherme.hp2.nitido"
    let home: URL
    let launcher: URL
    let applications: URL
    var original: URL { home.appendingPathComponent("Applications/HarryPotter2.app") }
    var enhanced: URL { launcher.appendingPathComponent("Contents/Helpers/HP2Nitido.app") }
    var support: URL { home.appendingPathComponent("Library/Application Support/Harry Potter 2") }
    var data: URL { support.appendingPathComponent("Data/Retail") }
    var saves: URL { support.appendingPathComponent("User/Save") }
    static let current = Installation(home: FileManager.default.homeDirectoryForCurrentUser, launcher: Bundle.main.bundleURL, applications: URL(fileURLWithPath: "/Applications"))
    struct Failure: LocalizedError {
        let message: String
        var errorDescription: String? { message }
        init(_ message: String) { self.message = message }
    }
    private func id(_ url: URL) -> String? {
        guard let bytes = try? Data(contentsOf: url.appendingPathComponent("Contents/Info.plist")),
              let dict = try? PropertyListSerialization.propertyList(from: bytes, format: nil) as? [String: Any] else {return nil}
        return dict["CFBundleIdentifier"] as? String
    }
    var dataReady: Bool {
        ["overlay-manifest.json", "System/HGame.u", "Maps/Adv1Willow.unr"].allSatisfy {
            FileManager.default.isReadableFile(atPath: data.appendingPathComponent($0).path)
        }
    }
    func game(detail: Bool) throws -> URL {
        guard dataReady else { throw Failure(String(localized:"Os dados do jogo não foram encontrados nesta conta do Mac.")) }
        let target = detail ? enhanced : original
        guard id(target) == (detail ? Self.detailID : Self.stockID),
              FileManager.default.isExecutableFile(atPath: target.appendingPathComponent("Contents/MacOS/HarryPotter2").path) else {
            throw Failure(String(localized:"Não encontrei essa versão do jogo. Tente mudar a opção de texturas."))
        }
        return target
    }
    // Validate every target before the first move. User, Save and other data profiles are never part of this list.
    func removalPlan() throws -> [URL] {
        let fm = FileManager.default
        let expected = applications.appendingPathComponent("Harry Potter 2 PT-BR.app")
        let err = Failure(String(localized:"Não foi possível confirmar os caminhos da instalação. Os arquivos foram mantidos."))
        func exact(_ url: URL) -> Bool {
            url.resolvingSymlinksInPath().path == url.standardizedFileURL.path
        }
        guard launcher.standardizedFileURL.path == expected.standardizedFileURL.path,
              id(launcher) == Self.launcherID, exact(launcher),
              (try fm.attributesOfItem(atPath: launcher.path)[.ownerAccountID] as? NSNumber)?.uint32Value == getuid() else { throw err }
        var plan = [URL]()
        if fm.fileExists(atPath: data.path) {
            guard exact(data), dataReady else { throw err }
            plan.append(data)
        }
        if fm.fileExists(atPath: original.path) {
            guard exact(original), id(original) == Self.stockID else { throw err }
            plan.append(original)
        }
        plan.append(launcher)
        return plan
    }
    func remove(using move: (URL) throws -> Void) throws {
        for url in try removalPlan() { try move(url) }
    }
}
