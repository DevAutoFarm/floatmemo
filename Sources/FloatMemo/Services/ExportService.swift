import AppKit
import UniformTypeIdentifiers

@MainActor
struct ExportService {
    /// Export memo as .md (raw markdown)
    static func exportAsMarkdown(_ memo: Memo) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.init(filenameExtension: "md")!]
        panel.nameFieldStringValue = "\(memo.displayTitle).md"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }

        let content = memo.title.isEmpty ? memo.content : "# \(memo.title)\n\n\(memo.content)"
        try? content.write(to: url, atomically: true, encoding: .utf8)
    }

    /// Export memo as .txt (plain text, markdown stripped)
    static func exportAsText(_ memo: Memo) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "\(memo.displayTitle).txt"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? memo.content.write(to: url, atomically: true, encoding: .utf8)
    }

    /// Export memo as .pdf
    static func exportAsPDF(_ memo: Memo) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        panel.nameFieldStringValue = "\(memo.displayTitle).pdf"
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }

        // Render content via NSTextView -> PDF
        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 500, height: 700))
        textView.string = memo.content
        textView.font = NSFont.systemFont(ofSize: 13)
        textView.sizeToFit()

        let printInfo = NSPrintInfo.shared
        printInfo.topMargin = 36
        printInfo.bottomMargin = 36
        printInfo.leftMargin = 36
        printInfo.rightMargin = 36

        let printOp = NSPrintOperation(view: textView, printInfo: printInfo)
        printOp.showsPrintPanel = false
        printOp.showsProgressPanel = false
        printOp.pdfPanel = NSPDFPanel()

        // Use dataWithPDF approach
        if let pdfData = textView.dataWithPDF(inside: textView.bounds) as NSData? {
            try? (pdfData as Data).write(to: url, options: .atomic)
        }
    }
}
