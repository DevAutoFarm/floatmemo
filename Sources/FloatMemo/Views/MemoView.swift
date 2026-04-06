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
            VisualEffectView(material: .popover, blendingMode: .behindWindow)
                .allowsHitTesting(false)
            viewModel.memo.memoColor.tintColor(for: colorScheme)
                .opacity(0.25)
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                MemoTitleBar(viewModel: viewModel)

                Divider()
                    .opacity(0.2)

                if !viewModel.memo.isCompact {
                    if viewModel.isPreviewMode {
                        MemoPreviewView(content: viewModel.memo.content)
                    } else {
                        TextEditor(text: $viewModel.content)
                            .font(.system(size: CGFloat(viewModel.memo.fontSize)))
                            .scrollContentBackground(.hidden)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .onChange(of: viewModel.content) { viewModel.markDirty() }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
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
