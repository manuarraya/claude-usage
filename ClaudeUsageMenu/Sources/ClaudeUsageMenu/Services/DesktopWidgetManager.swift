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

// MARK: - Grid Config

private enum Grid {
    static let cellSize: CGFloat = 20
    static let edgePadding: CGFloat = 20
    static let widgetGap: CGFloat = 14
    static let edgeSnapThreshold: CGFloat = 30
    static let widgetSnapThreshold: CGFloat = 20
}

// MARK: - Widget Manager

@MainActor
final class DesktopWidgetManager: ObservableObject {
    static let shared = DesktopWidgetManager()

    @Published var visibleWidgets: Set<WidgetType> = []

    private var windows: [WidgetType: NSWindow] = [:]
    private var dataLoader: StatsDataLoader?
    private var planUsage: PlanUsageLoader?
    private var configured = false

    private var snapWorkItems: [WidgetType: DispatchWorkItem] = [:]
    private var isSnapping: Set<WidgetType> = []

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

    // MARK: - Show / Hide

    private func showWidget(_ type: WidgetType) {
        guard configured, windows[type] == nil else { return }
        guard let dataLoader, let planUsage else { return }

        let size = type.defaultSize
        let window = createWindow(type: type, size: size)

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
        snapWorkItems[type]?.cancel()
        snapWorkItems[type] = nil
        windows[type]?.close()
        windows[type] = nil
    }

    // MARK: - Window Creation

    private func createWindow(type: WidgetType, size: NSSize) -> NSWindow {
        let key = type.rawValue
        let origin: NSPoint
        if UserDefaults.standard.object(forKey: "\(key).x") != nil {
            origin = NSPoint(
                x: UserDefaults.standard.double(forKey: "\(key).x"),
                y: UserDefaults.standard.double(forKey: "\(key).y")
            )
        } else {
            origin = defaultPosition(for: type, size: size)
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
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, !self.isSnapping.contains(type) else { return }
                self.snapWorkItems[type]?.cancel()
                let work = DispatchWorkItem { [weak self] in
                    Task { @MainActor in self?.snapToGrid(type: type) }
                }
                self.snapWorkItems[type] = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: work)
            }
        }

        return window
    }

    // MARK: - Grid Snapping

    private func snapToGrid(type: WidgetType) {
        guard let window = windows[type] else { return }
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1920, height: 1080)
        let frame = window.frame

        // Start with grid-aligned position
        var x = round(frame.origin.x / Grid.cellSize) * Grid.cellSize
        var y = round(frame.origin.y / Grid.cellSize) * Grid.cellSize

        // Edge snapping — snap to screen edges with padding
        if abs(x - screen.minX) < Grid.edgeSnapThreshold {
            x = screen.minX + Grid.edgePadding
        }
        if abs(x + frame.width - screen.maxX) < Grid.edgeSnapThreshold {
            x = screen.maxX - frame.width - Grid.edgePadding
        }
        if abs(y - screen.minY) < Grid.edgeSnapThreshold {
            y = screen.minY + Grid.edgePadding
        }
        if abs(y + frame.height - screen.maxY) < Grid.edgeSnapThreshold {
            y = screen.maxY - frame.height - Grid.edgePadding
        }

        // Widget-to-widget snapping — align with other visible widgets
        for (otherType, otherWindow) in windows where otherType != type {
            let other = otherWindow.frame

            // Align left edges
            if abs(x - other.origin.x) < Grid.widgetSnapThreshold {
                x = other.origin.x
            }
            // Align right edges
            if abs((x + frame.width) - (other.origin.x + other.width)) < Grid.widgetSnapThreshold {
                x = other.origin.x + other.width - frame.width
            }
            // Stack below (this widget's top edge near other's bottom edge)
            if abs((y + frame.height) - (other.origin.y - Grid.widgetGap)) < Grid.widgetSnapThreshold {
                y = other.origin.y - Grid.widgetGap - frame.height
            }
            // Stack above (this widget's bottom edge near other's top edge)
            if abs(y - (other.origin.y + other.height + Grid.widgetGap)) < Grid.widgetSnapThreshold {
                y = other.origin.y + other.height + Grid.widgetGap
            }
        }

        // Clamp to screen bounds
        x = max(screen.minX, min(x, screen.maxX - frame.width))
        y = max(screen.minY, min(y, screen.maxY - frame.height))

        let snapped = NSPoint(x: x, y: y)

        // Animate snap
        isSnapping.insert(type)
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            window.animator().setFrameOrigin(snapped)
        }, completionHandler: { [weak self] in
            self?.isSnapping.remove(type)
            let key = type.rawValue
            UserDefaults.standard.set(snapped.x, forKey: "\(key).x")
            UserDefaults.standard.set(snapped.y, forKey: "\(key).y")
        })
    }

    // MARK: - Default Positions (stacked on right edge)

    private func defaultPosition(for type: WidgetType, size: NSSize) -> NSPoint {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1920, height: 1080)
        let x = screen.maxX - size.width - Grid.edgePadding

        // Stack from top-right, each widget below the previous
        var y = screen.maxY - size.height - Grid.edgePadding
        for t in WidgetType.allCases {
            if t == type { break }
            if windows[t] != nil || visibleWidgets.contains(t) {
                y -= t.defaultSize.height + Grid.widgetGap
            }
        }

        // Grid-align the default position
        let snappedX = round(x / Grid.cellSize) * Grid.cellSize
        let snappedY = round(y / Grid.cellSize) * Grid.cellSize
        return NSPoint(x: snappedX, y: snappedY)
    }
}

// MARK: - Widget Window

private class WidgetWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
