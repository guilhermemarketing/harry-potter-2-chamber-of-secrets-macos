import Foundation

@main
struct RemovalTest {
    static func main() throws {
        let fm = FileManager.default
        let base = fm.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent("hp2-tests-" + UUID().uuidString)
        let apps = base.appendingPathComponent("Applications")
        let mock = Installation(home:base.appendingPathComponent("Home"), launcher:apps.appendingPathComponent("Harry Potter 2 PT-BR.app"), applications:apps)
        let bin = "Contents/MacOS/HarryPotter2"
        func put(_ url: URL, _ bytes: Data = Data("test".utf8)) throws {
            try fm.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
            try bytes.write(to:url)
        }
        func bundle(_ url: URL, _ id:String) throws {
            try put(url.appendingPathComponent("Contents/Info.plist"),PropertyListSerialization.data(fromPropertyList:["CFBundleIdentifier":id],format:.xml,options:0))
            try put(url.appendingPathComponent(bin))
            try fm.setAttributes([.posixPermissions:0o755],ofItemAtPath:url.appendingPathComponent(bin).path)
        }
        try bundle(mock.launcher,Installation.launcherID)
        try bundle(mock.enhanced,Installation.detailID)
        try bundle(mock.original,"unrelated")
        let save = mock.saves.appendingPathComponent("Slot0/Save0.usa")
        let ini = mock.support.appendingPathComponent("User/HP.ini")
        let mod = mock.support.appendingPathComponent("Data/Other/slot")
        for file in [save,ini,mod] {try put(file)}
        for f in ["overlay-manifest.json","System/HGame.u","Maps/Adv1Willow.unr"] {try put(mock.data.appendingPathComponent(f))}
        func reject() {
            do { try mock.remove { _ in fatalError("Moved before validating") };fatalError("Unexpected authorization") }
            catch {}
        }
        reject()
        try bundle(mock.original,Installation.stockID)
        let redirected = base.appendingPathComponent("Redirect")
        try fm.moveItem(at:mock.data,to:redirected)
        try fm.createSymbolicLink(at:mock.data,withDestinationURL:redirected)
        reject()
        try fm.removeItem(at:mock.data)
        try fm.moveItem(at:redirected,to:mock.data)
        let stock = try mock.game(detail:false), detail = try mock.game(detail:true)
        precondition(stock == mock.original && detail == mock.enhanced)
        let trash = base.appendingPathComponent("FakeTrash")
        try fm.createDirectory(at:trash,withIntermediateDirectories:true)
        var moved = [URL]()
        try mock.remove {
            precondition($0.path.hasPrefix(base.path+"/"))
            try fm.moveItem(at:$0,to:trash.appendingPathComponent($0.lastPathComponent))
            moved.append($0)
        }
        precondition(moved.map(\.path) == [mock.data.path,mock.original.path,mock.launcher.path])
        for file in [save,ini,mod] { let bytes = try Data(contentsOf:file);precondition(bytes == Data("test".utf8)) }
        print("OK • original, filter, unexpected bundle ID, redirected path, removal order, saves, settings and other profiles")
        if CommandLine.arguments.contains("--check-install") {
            let app = Installation(home:fm.homeDirectoryForCurrentUser,launcher:URL(fileURLWithPath:"/Applications/Harry Potter 2 PT-BR.app"),applications:URL(fileURLWithPath:"/Applications"))
            print("Installed game paths verified:",try app.game(detail:true).path,try app.game(detail:false).path)
            print("Read-only plan:",try app.removalPlan().map(\.path))
        }
    }
}
