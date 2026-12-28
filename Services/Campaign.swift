import Foundation

extension Installation {
    // The legacy engine also persists absolute paths. Changing HOME alone
    // cannot safely move an existing profile to a different mount point.
    func validateSavePaths() throws {
        let ini = support.appendingPathComponent("User/HP.ini")
        let fm = FileManager.default
        let error = Failure(LauncherLanguage.current.checkSavePaths)
        guard saves.resolvingSymlinksInPath().path == saves.standardizedFileURL.path else { throw error }
        guard fm.fileExists(atPath: ini.path) else { return }
        let bytes = try Data(contentsOf: ini)
        let utf16 = bytes.starts(with: [0xff, 0xfe]) || bytes.starts(with: [0xfe, 0xff])
        guard let text = String(data: bytes, encoding: utf16 ? .utf16 : .utf8) else { throw error }
        for line in text.split(whereSeparator: \.isNewline) {
            let fields = line.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard fields.count == 2 else { continue }
            let key = fields[0].trimmingCharacters(in: .whitespaces).lowercased()
            let value = fields[1].trimmingCharacters(in: .whitespaces)
            if key == "savepath" && value.hasPrefix("/") {
                guard URL(fileURLWithPath: value).standardizedFileURL.path == saves.standardizedFileURL.path else { throw error }
            } else if key == "paths" && value.hasPrefix("/") && value.lowercased().hasSuffix("/*.usa") {
                guard URL(fileURLWithPath: value).deletingLastPathComponent().standardizedFileURL.path == saves.standardizedFileURL.path else { throw error }
            }
        }
    }

    func latestSave() throws -> Int? {
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey, .contentModificationDateKey]
        let entries: [URL]
        do {
            entries = try FileManager.default.contentsOfDirectory(at: saves, includingPropertiesForKeys: Array(keys))
        } catch CocoaError.fileReadNoSuchFile {
            return nil
        }
        var newest: (date: Date, slot: Int)?
        for file in entries {
            let name = file.deletingPathExtension().lastPathComponent.lowercased()
            guard file.pathExtension.lowercased() == "usa", name.hasPrefix("save"),
                  let slot = Int(name.dropFirst(4)), (0...9999).contains(slot),
                  name == "save" + String(slot) else { continue }
            let info = try file.resourceValues(forKeys: keys)
            guard info.isSymbolicLink != true, info.isRegularFile == true,
                  (info.fileSize ?? 0) > 0, let date = info.contentModificationDate else { continue }
            if let best = newest, date < best.date || (date == best.date && slot > best.slot) { continue }
            newest = (date, slot)
        }
        return newest?.slot
    }

    func launchArguments() throws -> [String] {
        guard directCampaign else { return [] }
        if let slot = try latestSave() { return ["-LOAD=\(slot)"] }
        guard FileManager.default.isReadableFile(atPath: data.appendingPathComponent("Maps/PrivetDr.unr").path)
        else { throw Failure(LauncherLanguage.current.missingData) }
        return ["PrivetDr.unr"]
    }
}
