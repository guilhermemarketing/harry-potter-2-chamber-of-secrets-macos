import SwiftUI
import AppKit

@MainActor
final class WindowState: ObservableObject {
    @Published var busy = false
    @Published var inGame = false
    @Published var confirm = false
    @Published var errorText: String?
}

struct LauncherView: View {
    @AppStorage("detail") private var detail = true
    @AppStorage("spellFX") private var magic = false
    @AppStorage("smoothPose") private var smoothing = false
    @StateObject private var ui = WindowState()
    private let files = Installation.current
    private let language = LauncherLanguage.current
    private var activeGame: NSRunningApplication? {
        [Installation.detailID, Installation.stockID].lazy.compactMap {
            NSRunningApplication.runningApplications(withBundleIdentifier:$0).first { !$0.isTerminated }
        }.first
    }
    private var launchTitle: String {
        if ui.busy {return language.opening}
        if ui.inGame { return language.resume }
        if files.directCampaign, (try? files.latestSave()) != nil { return language.continueGame }
        return language.play
    }
    var body: some View {
        VStack(spacing:0) {
            Night().frame(height:194)
            VStack(spacing:20) {
                option($detail, language.sharpen, detail ? language.filterOn : language.filterOff)
                if VisualOptions.available {
                    option($magic, language.magic, language.magicHelp)
                    option($smoothing, language.smoothing, language.smoothingHelp)
                }
                Button(action:play) {
                    HStack(spacing:9) {
                        Image(systemName:"play.fill").font(.system(size:14)).accessibilityHidden(true)
                        Text(launchTitle).font(.system(size:17,weight:.semibold))
                    }
                    .frame(maxWidth:.infinity,minHeight:48).contentShape(Rectangle())
                }
                .buttonStyle(PlayStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(ui.busy)
                HStack {
                    Button { revealSaves() } label: {
                        Label(language.saves, systemImage:"folder")
                    }.foregroundStyle(.white.opacity(0.85))
                    Spacer()
                    if !files.portable {
                        Button { ui.confirm = true } label: {
                            Label(language.uninstall, systemImage:"trash")
                        }.foregroundStyle(Color(red:1,green:0.65,blue:0.6))
                            .disabled(ui.busy || ui.inGame)
                            .help(ui.inGame ? language.quitToUninstall : language.uninstallHelp)
                    }
                }.buttonStyle(.plain).font(.system(size:13,weight:.medium))
            }
            .padding(.horizontal,32).padding(.top,9).padding(.bottom,28)
        }
        .frame(width:460)
        .background(Night.ink.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear { ui.inGame = activeGame != nil }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for:NSWorkspace.didLaunchApplicationNotification)) { _ in ui.inGame = activeGame != nil }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for:NSWorkspace.didTerminateApplicationNotification)) { _ in ui.inGame = activeGame != nil }
        .alert(language.confirmUninstall,isPresented:$ui.confirm) {
            Button(language.cancel,role:.cancel) {}
            Button(language.moveToTrash,role:.destructive) { uninstall() }
        } message: {
            Text(language.uninstallDetails)
        }
        .alert("Harry Potter 2",isPresented:Binding(get:{ui.errorText != nil},set:{if !$0 {ui.errorText = nil}})) {
            Button("OK",role:.cancel) {}
        } message: { Text(ui.errorText ?? "") }
    }
    private func option(_ state: Binding<Bool>, _ title: String, _ help: String) -> some View {
        Toggle(isOn: state) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 16, weight: .semibold))
                Text(ui.inGame ? language.quitToSwitch : help)
                    .font(.system(size: 13)).foregroundStyle(.white.opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(.switch)
        .tint(Color(red: 0.11, green: 0.59, blue: 0.51))
        .disabled(ui.busy || ui.inGame)
    }

    private func revealSaves() {
        let path = FileManager.default.fileExists(atPath:files.saves.path) ? files.saves : files.support.appendingPathComponent("User")
        if !NSWorkspace.shared.open(path) {ui.errorText = language.missingSaves}
    }
    private func play() {
        guard !ui.busy else {return}
        if let app = activeGame {
            app.unhide()
            app.activate(options:[.activateAllWindows])
            NSApp.terminate(nil)
            return
        }
        do {
            let options = VisualOptions(detail: detail, magic: magic, smoothing: smoothing)
            let target = try files.game(detail: options.needsHelper)
            let config = NSWorkspace.OpenConfiguration()
            config.arguments = try files.launchArguments()
            let environment = options.environment(for: files)
            if !environment.isEmpty { config.environment = environment }
            ui.busy = true
            config.activates = true
            NSWorkspace.shared.openApplication(at:target,configuration:config) { app,error in
                DispatchQueue.main.async {
                    ui.busy = false
                    guard let app else {
                        ui.errorText = language.launchFailed + (error.map { " " + $0.localizedDescription } ?? "")
                        return
                    }
                    app.activate(options:[.activateAllWindows])
                    NSApp.terminate(nil)
                }
            }
        } catch {ui.errorText = error.localizedDescription}
    }
    private func uninstall() {
        guard !ui.busy, activeGame == nil else {ui.errorText = language.quitToUninstall; return}
        do {
            try files.remove { try FileManager.default.trashItem(at:$0,resultingItemURL:nil) }
            NSApp.terminate(nil)
        } catch {
            ui.errorText = language.uninstallFailed + " " + error.localizedDescription
        }
    }
}
struct PlayStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.foregroundStyle(Night.ink)
            .background(RoundedRectangle(cornerRadius:13).fill(LinearGradient(colors:[Night.gold,Color(red:0.89,green:0.67,blue:0.34)], startPoint:.top,endPoint:.bottom)))
            .opacity(configuration.isPressed ? 0.78 : 1.0)
    }
}
