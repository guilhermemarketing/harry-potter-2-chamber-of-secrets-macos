import Foundation

struct VisualOptions {
    static let available = Bundle.main.object(forInfoDictionaryKey: "HP2VisualMods") as? Bool == true

    let detail: Bool
    let magic: Bool
    let smoothing: Bool

    init(detail: Bool, magic: Bool, smoothing: Bool, available: Bool = Self.available) {
        self.detail = detail
        self.magic = available && magic
        self.smoothing = available && smoothing
    }

    var needsHelper: Bool { detail || magic || smoothing }

    func environment(for installation: Installation) -> [String: String] {
        var env = installation.gameEnvironment
        if needsHelper {
            env["HP2_SPELL_FX"] = magic ? "1" : "0"
            env["HP2_SMOOTH_POSE"] = smoothing ? "1" : "0"
            env["HP2_MATERIAL_DETAIL"] = detail ? "1" : "0"
        }
        return env
    }
}
