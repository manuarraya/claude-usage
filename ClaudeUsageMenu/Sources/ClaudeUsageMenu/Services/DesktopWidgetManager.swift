import AppKit
import SwiftUI

enum WidgetType: String, CaseIterable {
    case planUsage = "widget.planUsage"
    case summary = "widget.summary"
    case activity = "widget.activity"

    var displayName: String {
        switch self {
        case .planUsage: return "Plan Usage"
        case .summary: return "Stats Summary"
        case .activity: return "Activity Chart"
        }
    }

    var icon: String {
        switch self {
        case .planUsage: return "gauge.with.dots.needle.33percent"
        case .summary: return "number"
        case .activity: return "chart.bar.fill"
        }
    }

    var defaultSize: NSSize {
        switch self {
        case .planUsage: return NSSize(width: 300, height: 210)
        case .summary: return NSSize(width: 320, height: 90)
        case .activity: return NSSize(width: 340, height: 200)
        }
    }
}

@MainActor
final class DesktopWidgetManager: ObservableObject {
    static let shared = DesktopWidgetManager()

    @Published var visibleWidgets: Set<WidgetType> = []

    private var windows: [WidgetType: NSWindow] = [:]
    private var dataLoader: StatsDataLoader?
    private var planUsage: PlanUsageLoader?
    private var configured = false

    func configure(dataLoader: StatsDataLoader, planUsage: PlanUsageLoader) {
        guard !configured else { return }
        self.dataLoader = dataLoader
        self.planUsage = planUsage
        self.configured = true

        for type in WidgetType.allCases {
            if UserDefaults.standard.bool(forKey: type.rawValue) {
                visibleWidgets.insert(type)
                showWidget(type)
            }
        }
    }

    func toggle(_ type: WidgetType) {
        if visibleWidgets.contains(type) {
            hideWidget(type)
            visibleWidgets.remove(type)
        } else {
            visibleWidgets.insert(type)
            showWidget(type)
        }
        UserDefaults.standard.set(visibleWidgets.contains(type), forKey: type.rawValue)
    }

    func isVisible(_ type: WidgetType) -> Bool {
        visibleWidgets.contains(type)
    }

    private func showWidget(_ type: WidgetType) {
        guard configured, windows[type] == nil else { return }
        guard let dataLoader, let planUsage else { return }

        let size = type.defaultSize
        let window = createWindow(size: size, key: type.rawValue)

        let rootView: AnyView
        switch type {
        case .planUsage:
            rootView = AnyView(PlanUsageDesktopWidget(planUsage: planUsage))
        case .summary:
            rootView = AnyView(StatsDesktopWidget(dataLoader: dataLoader))
        case .activity:
            rootView = AnyView(ActivityDesktopWidget(dataLoader: dataLoader))
        }

        let hostingView = NSHostingView(rootView:
            rootView
                .frame(width: size.width, height: size.height)
                .preferredColorScheme(.dark)
        )
        hostingView.layer?.backgroundColor = .clear

        window.contentView = hostingView
        window.orderFront(nil)
        windows[type] = window
    }

    private func hideWidget(_ type: WidgetType) {
        windows[type]?.close()
        windows[type] = nil
    }

    private func createWindow(size: NSSize, key: String) -> NSWindow {
        let origin: NSPoint
        if UserDefaults.standard.object(forKey: "\(key).x") != nil {
            origin = NSPoint(
                x: UserDefaults.standard.double(forKey: "\(key).x"),
                y: UserDefaults.standard.double(forKey: "\(key).y")
            )
        } else {
            origin = defaultPosition(for: key, size: size)
        }

        let window = WidgetWindow(
            contentRect: NSRect(origin: origin, size: size),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.isMovableByWindowBackground = true

        NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification,
            object: window,
            queue: .main
        ) { notification in
            guard let w = notification.object as? NSWindow else { return }
            UserDefaults.standard.set(w.frame.origin.x, forKey: "\(key).x")
            UserDefaults.standard.set(w.frame.origin.y, forKey: "\(key).y")
        }

        return window
    }

    private func defaultPosition(for key: String, size: NSSize) -> NSPoint {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1920, height: 1080)
        let x = screen.maxX - size.width - 40
        let typeIndex = WidgetType.allCases.firstIndex { $0.rawValue == key } ?? 0
        let y = screen.maxY - CGFloat(typeIndex) * 240 - size.height - 40
        return NSPoint(x: x, y: y)
    }
}

// Borderless window that accepts mouse events for dragging
private class WidgetWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
