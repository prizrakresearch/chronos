//
//  LogPaneView.swift
//  chronos
//

import SwiftUI
import Combine

// MARK: - Log Entry Model

struct LogEntry: Identifiable {
    let id = UUID()
    let timestamp: String
    let level: String
    let name: String
    let message: String
}

// MARK: - Log Pane ViewModel

class LogPaneViewModel: ObservableObject {
    @Published var entries: [LogEntry] = []
    @Published var autoScroll: Bool = true
    @Published var logFilter: String = "ALL"

    private var timer: Timer?
    private var seenLineCount: Int = 0
    private let logPath = "/Volumes/Tesseract/chronos/engine/log_manager/logs/chronos_ops.log"

    init() {
        print("[LogPane] init, path: \(logPath)")
        print("[LogPane] file exists: \(FileManager.default.fileExists(atPath: logPath))")
        fetchLogs()
        DispatchQueue.main.async {
            let t = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
                self?.fetchLogs()
            }
            RunLoop.main.add(t, forMode: .common)
            self.timer = t
        }
    }

    deinit {
        timer?.invalidate()
    }

    func fetchLogs() {
        print("[LogPane] fetchLogs called")
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard let self = self else { return }
            do {
                let content = try String(contentsOfFile: self.logPath, encoding: .utf8)
                let lines = content.components(separatedBy: "\n").filter { !$0.isEmpty }
                print("[LogPane] read \(lines.count) lines")
                guard lines.count != self.seenLineCount else { return }
                self.seenLineCount = lines.count
                let parsed = lines.suffix(200).map { self.parseLine($0) }
                DispatchQueue.main.async { self.entries = parsed }
            } catch {
                print("[LogPane] read error: \(error)")
            }
        }
    }
    func clearLogs() {
        entries = []
        seenLineCount = 0
    }

    var filteredEntries: [LogEntry] {
        switch logFilter {
        case "WARN":  return entries.filter { $0.level == "WARNING" }
        case "ERROR": return entries.filter { $0.level == "ERROR" || $0.level == "CRITICAL" }
        default:      return entries
        }
    }

    private func parseLine(_ raw: String) -> LogEntry {
        let parts = raw.components(separatedBy: " | ")
        guard parts.count >= 4 else {
            return LogEntry(timestamp: "", level: "INFO", name: "", message: raw.trimmingCharacters(in: .whitespaces))
        }
        return LogEntry(
            timestamp: String(parts[0].trimmingCharacters(in: .whitespaces).suffix(12)),
            level:     parts[1].trimmingCharacters(in: .whitespaces),
            name:      parts[2].trimmingCharacters(in: .whitespaces),
            message:   parts[3...].joined(separator: " | ").trimmingCharacters(in: .whitespaces)
        )
    }
}

// MARK: - Log Pane View

struct LogPaneView: View {
    @StateObject private var vm = LogPaneViewModel()
    @Binding var paneHeight: CGFloat
    @State private var isDragging = false

    var body: some View {
        VStack(spacing: 0) {
            dragHandle
            logHeader
            logScroll
        }
        .frame(height: paneHeight)
        .background(OptionChainTheme.background)
    }

    // MARK: - Drag Handle
    private var dragHandle: some View {
        Rectangle()
            .fill(isDragging ? OptionChainTheme.highlightGreen : Color.white.opacity(0.05))
            .frame(height: 4)
            .cursor(.resizeUpDown)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        isDragging = true
                        let newHeight = paneHeight - value.translation.height
                        paneHeight = min(max(newHeight, 60), 500)
                    }
                    .onEnded { _ in isDragging = false }
            )
    }

    // MARK: - Log Header
    private var logHeader: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Circle()
                    .fill(OptionChainTheme.highlightGreen)
                    .frame(width: 5, height: 5)
                Text("System Log Viewer - chronos_ops.log")
                    .font(.system(size: 10))
                    .foregroundColor(OptionChainTheme.textSecondary)
            }

            Spacer()

            HStack(spacing: 6) {
                logFilterBtn("ALL",   active: vm.logFilter == "ALL")   { vm.logFilter = "ALL" }
                logFilterBtn("WARN",  active: vm.logFilter == "WARN")  { vm.logFilter = "WARN" }
                logFilterBtn("ERROR", active: vm.logFilter == "ERROR") { vm.logFilter = "ERROR" }
                logFilterBtn(vm.autoScroll ? "AUTO ↓" : "AUTO ↓", active: vm.autoScroll) {
                    vm.autoScroll.toggle()
                }
                logFilterBtn("CLEAR", active: false) { vm.clearLogs() }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
        .background(OptionChainTheme.secondaryBackground)
    }

    // MARK: - Log Scroll
    private var logScroll: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(vm.filteredEntries) { entry in
                        LogLineView(entry: entry)
                            .id(entry.id)
                    }
                }
                .padding(.vertical, 6)
            }
            .onChange(of: vm.filteredEntries.count) { _, _ in
                if vm.autoScroll, let last = vm.filteredEntries.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
            .onChange(of: vm.entries.isEmpty) { _, isEmpty in
                if !isEmpty, let last = vm.filteredEntries.last {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
            .onAppear {
                if let last = vm.filteredEntries.last {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private func logFilterBtn(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Text(label)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(active ? OptionChainTheme.highlightGreen : OptionChainTheme.textSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
            .onTapGesture { action() }
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(active ? OptionChainTheme.highlightGreen : OptionChainTheme.border, lineWidth: 1)
            )
    }
}

// MARK: - Log Line View

struct LogLineView: View {
    let entry: LogEntry

    var levelColor: Color {
        switch entry.level {
        case "WARNING":  return Color(red: 0.96, green: 0.77, blue: 0.26)
        case "ERROR":    return Color(red: 1.0,  green: 0.30, blue: 0.42)
        case "CRITICAL": return Color(red: 1.0,  green: 0.30, blue: 0.42)
        default:         return Color(white: 0.4)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text(entry.timestamp)
                .frame(width: 100, alignment: .leading)
                .foregroundColor(Color(white: 0.35))

            Text(entry.level.padding(toLength: 8, withPad: " ", startingAt: 0))
                .frame(width: 72, alignment: .leading)
                .foregroundColor(levelColor)

            Text(String(entry.name.prefix(22)).padding(toLength: 22, withPad: " ", startingAt: 0))
                .frame(width: 160, alignment: .leading)
                .foregroundColor(Color(red: 0.30, green: 0.65, blue: 1.0))

            Text(entry.message)
                .foregroundColor(Color(white: 0.78))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.system(size: 11, design: .monospaced))
        .padding(.horizontal, 14)
        .padding(.vertical, 1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .background(Color.clear)
        .hoverBackground()
    }
}

// MARK: - Helpers

extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        self.onHover { inside in
            if inside { cursor.push() } else { NSCursor.pop() }
        }
    }

    func hoverBackground() -> some View {
        self.modifier(HoverBackgroundModifier())
    }

    func border(width: CGFloat, edges: [Edge], color: Color) -> some View {
        overlay(EdgeBorder(width: width, edges: edges).foregroundColor(color))
    }
}

struct HoverBackgroundModifier: ViewModifier {
    @State private var isHovered = false
    func body(content: Content) -> some View {
        content
            .background(isHovered ? Color(white: 0.07) : Color.clear)
            .onHover { isHovered = $0 }
    }
}

struct EdgeBorder: Shape {
    var width: CGFloat
    var edges: [Edge]
    func path(in rect: CGRect) -> Path {
        edges.map { edge -> Path in
            switch edge {
            case .top:     return Path(CGRect(x: rect.minX, y: rect.minY,          width: rect.width,  height: width))
            case .bottom:  return Path(CGRect(x: rect.minX, y: rect.maxY - width,  width: rect.width,  height: width))
            case .leading: return Path(CGRect(x: rect.minX, y: rect.minY,          width: width,       height: rect.height))
            case .trailing:return Path(CGRect(x: rect.maxX - width, y: rect.minY,  width: width,       height: rect.height))
            }
        }.reduce(into: Path()) { $0.addPath($1) }
    }
}
