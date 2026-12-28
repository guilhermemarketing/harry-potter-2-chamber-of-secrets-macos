import Foundation

@main
struct CampaignTest {
    static func main() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent("External Drive " + UUID().uuidString)
        let home = root.appendingPathComponent("Home")
        let apps = root.appendingPathComponent("Game")
        let url = apps.appendingPathComponent("Harry Potter 2 PT-BR.app")
        let normal = Installation(home: home, launcher: url, applications: apps)
        let portable = Installation(home: home, launcher: url, applications: apps, portable: true)
        let direct = Installation(home: home, launcher: url, applications: apps, portable: true, directCampaign: true)
        func put(_ file: URL, _ value: String = "test") throws {
            try fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(value.utf8).write(to: file)
        }
        func expect(_ app: Installation, _ args: [String]) throws {
            let actual = try app.launchArguments()
            precondition(actual == args, "Expected \(args), got \(actual)")
        }
        func rejected(_ action: () throws -> Void) {
            do { try action(); fatalError("Expected rejection") } catch is Installation.Failure {}
            catch { fatalError("Unexpected error: \(error)") }
        }
        let plist = try PropertyListSerialization.data(fromPropertyList: ["CFBundleIdentifier": Installation.launcherID], format: .xml, options: 0)
        let info = url.appendingPathComponent("Contents/Info.plist")
        try put(info)
        try plist.write(to: info)
        precondition(normal.home == home && normal.gameEnvironment.isEmpty)
        precondition(portable.home.path == apps.path && portable.gameEnvironment == ["HOME": apps.path])
        for bits in 0..<8 {
            let detail = bits & 1 != 0, fx = bits & 2 != 0, smooth = bits & 4 != 0
            let visual = VisualOptions(detail: detail, magic: fx, smoothing: smooth, available: true)
            let env = visual.environment(for: portable)
            precondition(visual.needsHelper == (bits != 0))
            precondition(env["HOME"] == apps.path)
            if bits == 0 { precondition(env == portable.gameEnvironment) }
            else {
                precondition(env["HP2_SPELL_FX"] == (fx ? "1" : "0"))
                precondition(env["HP2_SMOOTH_POSE"] == (smooth ? "1" : "0"))
                precondition(env["HP2_MATERIAL_DETAIL"] == (detail ? "1" : "0"))
            }
            let old = VisualOptions(detail: detail, magic: fx, smoothing: smooth, available: false)
            precondition(old.needsHelper == detail && !old.magic && !old.smoothing)
        }
        print("OK • all eight visual combinations, legacy helpers and external storage")
        rejected { _ = try portable.removalPlan() }
        try expect(normal, [])
        try expect(portable, [])
        rejected { _ = try direct.launchArguments() }
        try put(direct.data.appendingPathComponent("Maps/PrivetDr.unr"))
        try expect(direct, ["PrivetDr.unr"])
        try put(normal.saves.appendingPathComponent("Save5.usa"))
        for name in ["Save00.usa", "Save-1.usa", "Save10000.usa", "Save1.usa.bak", "Slot0/Save0.usa", "Save3.usa/file"] {
            try put(direct.saves.appendingPathComponent(name))
        }
        try put(direct.saves.appendingPathComponent("Save0.usa"), "")
        try fm.createSymbolicLink(at: direct.saves.appendingPathComponent("Save4.usa"), withDestinationURL: info)
        try expect(direct, ["PrivetDr.unr"])
        func save(_ slot: Int, _ seconds: TimeInterval) throws {
            let file = direct.saves.appendingPathComponent("Save\(slot).usa")
            try put(file)
            try fm.setAttributes([.modificationDate: Date(timeIntervalSince1970: seconds)], ofItemAtPath: file.path)
        }
        try save(2, 2000)
        try save(7, 1000)
        try expect(direct, ["-LOAD=2"])
        try save(7, 3000)
        try expect(direct, ["-LOAD=7"])
        try save(0, 3000)
        try expect(direct, ["-LOAD=0"])
        try expect(portable, [])
        try expect(normal, [])
        let ini = direct.support.appendingPathComponent("User/HP.ini")
        try put(ini, "[Core.System]\r\nSavePath=\(direct.saves.path)\r\nPaths=\(direct.saves.path)/*.usa\r\n")
        try direct.validateSavePaths()
        for entry in ["SavePath=/old/Save", "Paths=/old/Save/*.usa"] {
            try put(ini, entry)
            rejected { try direct.validateSavePaths() }
        }
        print("OK • portable isolation, stale paths, direct campaign, slot validation and tie-breaking")
    }
}
