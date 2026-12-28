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
    @StateObject private var ui = WindowState()
    private let files = Installation.current
    private var activeGame: NSRunningApplication? {
        [Installation.detailID, Installation.stockID].lazy.compactMap {
            NSRunningApplication.runningApplications(withBundleIdentifier:$0).first { !$0.isTerminated }
        }.first
    }
    private var launchTitle: String {
        if ui.busy {return String(localized:"Abrindo…")}
        return ui.inGame ? String(localized:"Voltar ao jogo") : String(localized:"Jogar")
    }
    var body: some View {
        VStack(spacing:0) {
            Night().frame(height:194)
            VStack(spacing:20) {
                Toggle(isOn:$detail) {
                    VStack(alignment:.leading,spacing:5) {
                        Text("Realçar texturas").font(.system(size:16,weight:.semibold))
                        Text(ui.inGame ? "Feche o jogo para trocar o visual." : detail ? "Mais nitidez nos cenários e objetos." : "Texturas originais, sem filtro.")
                            .font(.system(size:13)).foregroundStyle(.white.opacity(0.72))
                    }.frame(maxWidth:.infinity,alignment:.leading)
                }
                .toggleStyle(.switch)
                .tint(Color(red:0.11,green:0.59,blue:0.51))
                .disabled(ui.busy || ui.inGame)
                Button(action:play) {
                    HStack(spacing:9) {
                        Image(systemName:"play.fill").font(.system(size:14))
                        Text(launchTitle).font(.system(size:17,weight:.semibold))
                    }
                    .frame(maxWidth:.infinity,minHeight:48).contentShape(Rectangle())
                }
                .buttonStyle(PlayStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(ui.busy)
                HStack {
                    Button { revealSaves() } label: {
                        Label("Partidas salvas", systemImage:"folder")
                    }.foregroundStyle(.white.opacity(0.85))
                    Spacer()
                    Button { ui.confirm = true } label: {
                        Label("Desinstalar…", systemImage:"trash")
                    }.foregroundStyle(Color(red:1,green:0.65,blue:0.6))
                        .disabled(ui.busy || ui.inGame)
                        .help(ui.inGame ? "Feche o jogo antes de desinstalar." : "Mover o jogo e o atalho para a Lixeira")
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
        .alert("Desinstalar Harry Potter 2?",isPresented:$ui.confirm) {
            Button("Cancelar",role:.cancel) {}
            Button("Mover para a Lixeira",role:.destructive) { uninstall() }
        } message: {
            Text("O jogo original, os dados instalados, o filtro e este atalho irão para a Lixeira. Suas partidas salvas e preferências ficarão no Mac.")
        }
        .alert("Harry Potter 2",isPresented:Binding(get:{ui.errorText != nil},set:{if !$0 {ui.errorText = nil}})) {
            Button("OK",role:.cancel) {}
        } message: { Text(ui.errorText ?? "") }
    }
    private func revealSaves() {
        let path = FileManager.default.fileExists(atPath:files.saves.path) ? files.saves : files.support.appendingPathComponent("User")
        if !NSWorkspace.shared.open(path) {ui.errorText = String(localized:"A pasta das partidas ainda não existe.")}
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
            let target = try files.game(detail:detail)
            ui.busy = true
            let config = NSWorkspace.OpenConfiguration()
            config.activates = true
            NSWorkspace.shared.openApplication(at:target,configuration:config) { app,error in
                DispatchQueue.main.async {
                    ui.busy = false
                    guard let app else {ui.errorText = error?.localizedDescription ?? String(localized:"Falha ao abrir o jogo.");return}
                    app.activate(options:[.activateAllWindows])
                    NSApp.terminate(nil)
                }
            }
        } catch {ui.errorText = error.localizedDescription}
    }
    private func uninstall() {
        guard !ui.busy, activeGame == nil else {ui.errorText = String(localized:"Feche o jogo antes de desinstalar."); return}
        do {
            try files.remove { try FileManager.default.trashItem(at:$0,resultingItemURL:nil) }
            NSApp.terminate(nil)
        } catch {
            ui.errorText = String(localized:"A desinstalação não foi concluída. \(error.localizedDescription)")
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
