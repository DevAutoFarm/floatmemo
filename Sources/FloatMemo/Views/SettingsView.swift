import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()

    var body: some View {
        TabView {
            GeneralSettingsView(viewModel: viewModel)
                .tabItem { Label("General", systemImage: "gear") }

            AppearanceSettingsView(viewModel: viewModel)
                .tabItem { Label("Appearance", systemImage: "paintbrush") }

            ShortcutsSettingsView()
                .tabItem { Label("Shortcuts", systemImage: "keyboard") }
        }
        .frame(width: 450, height: 300)
    }
}

struct GeneralSettingsView: View {
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        Form {
            Toggle("Show in Dock", isOn: $viewModel.showInDock)

            Toggle("Launch at Login", isOn: $viewModel.launchAtLogin)

            Picker("Space Behavior", selection: $viewModel.spaceBehavior) {
                Text("All Spaces").tag(SpaceBehavior.allSpaces.rawValue)
                Text("Follow User").tag(SpaceBehavior.followUser.rawValue)
                Text("Stay on Space").tag(SpaceBehavior.stayOnSpace.rawValue)
            }
        }
        .padding()
    }
}

struct AppearanceSettingsView: View {
    @Bindable var viewModel: SettingsViewModel

    var body: some View {
        Form {
            Picker("Appearance", selection: $viewModel.appearance) {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }

            HStack {
                Text("Default Opacity")
                Slider(value: $viewModel.defaultOpacity, in: 0.2...1.0, step: 0.05)
                Text("\(Int(viewModel.defaultOpacity * 100))%")
                    .frame(width: 40)
            }

            Picker("Default Color", selection: $viewModel.defaultColor) {
                ForEach(MemoColor.allCases, id: \.rawValue) { color in
                    Text(color.rawValue.capitalized).tag(color.rawValue)
                }
            }

            Stepper("Font Size: \(viewModel.defaultFontSize)pt", value: $viewModel.defaultFontSize, in: 12...24)

            Toggle("Show Line Numbers", isOn: $viewModel.showLineNumbers)
        }
        .padding()
    }
}

struct ShortcutsSettingsView: View {
    var body: some View {
        Form {
            HStack {
                Text("New Memo:")
                Spacer()
                Text("⌘⇧N")
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
            HStack {
                Text("Toggle All:")
                Spacer()
                Text("⌘⇧M")
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
        }
        .padding()
    }
}
