import SwiftUI

@main
struct FloatMemoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    @State private var dataStore = DataStore()
    @State private var windowManager: WindowManager?
    @AppStorage("appearance") private var appearance = "system"

    private var colorScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some Scene {
        MenuBarExtra("FloatMemo", systemImage: "note.text") {
            if let windowManager = windowManager {
                MenuBarContentView(dataStore: dataStore, windowManager: windowManager)
            } else {
                ProgressView()
                    .onAppear { setupWindowManager() }
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .preferredColorScheme(colorScheme)
        }
    }

    private func setupWindowManager() {
        let wm = WindowManager(dataStore: dataStore)
        windowManager = wm
        appDelegate.setupHotkeyManager(windowManager: wm)
        wm.restoreAllMemos()
    }
}

struct MenuBarContentView: View {
    let dataStore: DataStore
    let windowManager: WindowManager

    var body: some View {
        MemoListView(viewModel: MemoListViewModel(dataStore: dataStore, windowManager: windowManager))
    }
}
