import SwiftUI

struct MemoView: View {
    @Bindable var viewModel: MemoViewModel
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("showLineNumbers") private var showLineNumbers = false

    private var preferredScheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        ZStack {
            // Background with vibrancy + color tint
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
            viewModel.memo.memoColor.tintColor(for: colorScheme).opacity(0.15)
        }
        .overlay {
            VStack(spacing: 0) {
                MemoTitleBar(viewModel: viewModel)

                if !viewModel.memo.isCompact {
                    if viewModel.isPreviewMode {
                        MemoPreviewView(content: viewModel.memo.content)
                    } else {
                        MemoTextView(
                            text: $viewModel.content,
                            font: NSFont.monospacedSystemFont(
                                ofSize: CGFloat(viewModel.memo.fontSize),
                                weight: .regular
                            ),
                            onTextChange: { viewModel.markDirty() },
                            showLineNumbers: showLineNumbers
                        )
                    }
                }
            }
        }
        .contextMenu {
            // Export
            Menu("Export") {
                Button("Markdown (.md)") { ExportService.exportAsMarkdown(viewModel.memo) }
                Button("Plain Text (.txt)") { ExportService.exportAsText(viewModel.memo) }
                Button("PDF (.pdf)") { ExportService.exportAsPDF(viewModel.memo) }
            }

            Divider()

            // Window Size
            Menu("Window Size") {
                ForEach(WindowSizePreset.allCases, id: \.self) { preset in
                    Button {
                        if let window = NSApp.keyWindow {
                            let newFrame = NSRect(
                                origin: window.frame.origin,
                                size: preset.size
                            )
                            window.setFrame(newFrame, display: true, animate: true)
                        }
                    } label: {
                        Label(preset.rawValue, systemImage: preset.icon)
                    }
                }
            }

            Divider()

            // Pin/Unpin
            Button {
                viewModel.togglePin()
            } label: {
                Label(viewModel.memo.isPinned ? "Unpin" : "Pin", systemImage: viewModel.memo.isPinned ? "pin.slash" : "pin")
            }

            // Compact/Expand
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { viewModel.toggleCompact() }
            } label: {
                Label(viewModel.memo.isCompact ? "Expand" : "Compact", systemImage: viewModel.memo.isCompact ? "arrow.up.left.and.arrow.down.right" : "minus")
            }

            Divider()

            // Color
            Menu("Color") {
                ForEach(MemoColor.allCases, id: \.rawValue) { color in
                    Button(color.rawValue.capitalized) {
                        viewModel.setColor(color)
                    }
                }
            }
        }
        .opacity(viewModel.memo.opacity)
        .preferredColorScheme(preferredScheme)
    }
}

// NSVisualEffectView wrapper for vibrancy
struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}
