import SwiftUI

struct MemoTitleBar: View {
    @Bindable var viewModel: MemoViewModel
    @State private var isHovering = false
    @State private var showColorPicker = false
    @State private var showOpacitySlider = false
    @State private var isPulsing = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            // Color dot
            Circle()
                .fill(viewModel.memo.memoColor.tintColor(for: colorScheme))
                .frame(width: 14, height: 14)
                .shadow(color: viewModel.memo.memoColor.tintColor(for: colorScheme).opacity(0.4), radius: 2, y: 1)
                .onTapGesture { showColorPicker.toggle() }
                .popover(isPresented: $showColorPicker) {
                    ColorPickerView(selectedColor: viewModel.memo.memoColor) { color in
                        viewModel.setColor(color)
                        showColorPicker = false
                    }
                    .padding(8)
                }
                .accessibilityLabel("Memo color: \(viewModel.memo.memoColor.rawValue)")

            // Pin indicator (always visible when pinned)
            if viewModel.memo.isPinned {
                Image(systemName: "pin.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.orange.opacity(0.8))
                    .accessibilityLabel("Pinned")
            }

            // Folder badge
            if let folderName = viewModel.folderName {
                Text(folderName)
                    .font(.system(size: 10, weight: .medium))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Capsule().fill(.secondary.opacity(0.2)))
                    .lineLimit(1)
            }

            // Title or display title
            Text(viewModel.memo.displayTitle)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
                .help(viewModel.memo.isCompact ? "Double-click to expand" : "")

            // Save indicator
            if viewModel.isDirty {
                Circle()
                    .fill(.orange.opacity(0.8))
                    .frame(width: 6, height: 6)
                    .scaleEffect(isPulsing ? 1.0 : 0.5)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)
                    .onAppear { isPulsing = true }
                    .onDisappear { isPulsing = false }
                    .accessibilityLabel("Unsaved changes")
            }

            // Controls (visible on hover)
            if isHovering {
                // Edit/Preview toggle
                MarkdownToggle(isPreviewMode: viewModel.isPreviewMode) {
                    viewModel.togglePreview()
                }

                // Opacity
                Button {
                    showOpacitySlider.toggle()
                } label: {
                    Image(systemName: "circle.lefthalf.filled")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                .popover(isPresented: $showOpacitySlider) {
                    OpacitySlider(opacity: Binding(
                        get: { viewModel.memo.opacity },
                        set: { viewModel.setOpacity($0) }
                    ))
                    .padding(8)
                }

                // Window size presets
                Menu {
                    ForEach(WindowSizePreset.allCases, id: \.self) { preset in
                        Button(preset.rawValue) {
                            if let window = NSApp.keyWindow {
                                window.setFrame(NSRect(origin: window.frame.origin, size: preset.size), display: true, animate: true)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "rectangle.arrowtriangle.2.outward").font(.system(size: 12))
                }
                .menuStyle(.borderlessButton)
                .frame(width: 16)

                // Pin
                Button {
                    viewModel.togglePin()
                } label: {
                    Image(systemName: viewModel.memo.isPinned ? "pin.fill" : "pin")
                        .font(.system(size: 12))
                        .foregroundStyle(viewModel.memo.isPinned ? .orange : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(viewModel.memo.isPinned ? "Unpin memo" : "Pin memo")

                // Compact toggle
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.toggleCompact()
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                .help(viewModel.memo.isCompact ? "Expand memo" : "Collapse memo")

                // Close
                Button {
                    viewModel.memo.updatedAt = Date()
                    viewModel.save()
                    // Close is handled by the panel controller
                    NSApp.keyWindow?.close()
                } label: {
                    Image(systemName: "xmark.circle")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: AppConstants.Window.titleBarHeight)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
        .onTapGesture(count: 2) {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.toggleCompact()
            }
        }
    }
}
