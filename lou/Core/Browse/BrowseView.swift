import SwiftUI
import WebKit

struct BrowseView: View {
    @State private var model = BrowserModel()
    @State private var addressText = ""
    @State private var isNavExpanded = false
    @FocusState private var addressFocused: Bool
    @Environment(\.openURL) private var openURL

    // Draggable dock placement (free, persisted absolute top-left origin).
    @AppStorage("browserDockX") private var savedX: Double = -1
    @AppStorage("browserDockY") private var savedY: Double = -1
    @State private var dockPosition: CGSize?      // top-left origin; nil = use stored/default
    @State private var dragStartOrigin: CGSize?
    @State private var isDragging = false
    @State private var navSize: CGSize = .zero

    private static let dockMargin: CGFloat = 16
    // The floating tab bar isn't fully reflected in safeAreaInsets.bottom, so reserve
    // explicit clearance to keep the dock above it (and reachable, never trapped behind it).
    private static let tabBarClearance: CGFloat = 70
    
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                addressBar
                progressBar
                WebView(model: model)
            }
            .padding(.top, geo.safeAreaInsets.top)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .overlay {
                dockLayer(in: geo)
            }
        }
        .ignoresSafeArea()
        .onChange(of: model.urlString) { _, newValue in
            // Keep the field in sync with navigation, unless the user is editing.
            if !addressFocused { addressText = newValue }
        }
    }

    // MARK: Address / search bar

    private var addressBar: some View {
        HStack(spacing: 8) {
            Image(systemName: addressFocused ? "magnifyingglass" : "lock.fill")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextField("Search or enter website", text: $addressText)
                .focused($addressFocused)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.webSearch)
                .submitLabel(.go)
                .onSubmit {
                    model.submit(addressText)
                    addressFocused = false
                }
                .onChange(of: addressFocused) { _, focused in
                    // Show the full URL while editing, host when idle.
                    addressText = focused ? model.urlString : model.urlString
                }

            if addressFocused && !addressText.isEmpty {
                Button {
                    addressText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    model.reloadOrStop()
                } label: {
                    Image(systemName: model.isLoading ? "xmark" : "arrow.clockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var progressBar: some View {
        if model.isLoading && model.progress < 1 {
            ProgressView(value: model.progress)
                .progressViewStyle(.linear)
                .tint(.green)
        }
    }

    // MARK: Floating navigation (draggable)

    private func dockLayer(in geo: GeometryProxy) -> some View {
        let pos = dockPosition ?? restingPosition(in: geo)
        return floatingNav
            .background(sizeReader)
            .position(x: pos.width + navSize.width / 2, y: pos.height + navSize.height / 2)
            .gesture(dragGesture(in: geo))
            .onChange(of: navSize) { _, _ in
                // Keep the dock on-screen when it grows/shrinks (expand/collapse) without
                // moving it off the spot the user chose — just re-clamp the current position.
                guard !isDragging else { return }
                let base = dockPosition ?? restingPosition(in: geo)
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    dockPosition = clamp(base, in: geo)
                }
            }
    }

    /// Last placed position (clamped into the valid region), or a default near the bottom-right.
    private func restingPosition(in geo: GeometryProxy) -> CGSize {
        let b = dockBounds(in: geo)
        if savedX >= 0 {
            return clamp(CGSize(width: savedX, height: savedY), in: geo)
        }
        return CGSize(width: b.maxX, height: b.maxY)
    }

    private var sizeReader: some View {
        GeometryReader { proxy in
            Color.clear
                .onAppear { navSize = proxy.size }
                .onChange(of: proxy.size) { _, newValue in navSize = newValue }
        }
    }

    private func dragGesture(in geo: GeometryProxy) -> some Gesture {
        // minimumDistance keeps quick taps flowing to the buttons (expand/collapse, controls).
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                let start = dragStartOrigin ?? dockPosition ?? restingPosition(in: geo)
                if dragStartOrigin == nil { dragStartOrigin = start }
                isDragging = true
                dockPosition = clamp(
                    CGSize(width: start.width + value.translation.width,
                           height: start.height + value.translation.height),
                    in: geo
                )
            }
            .onEnded { _ in
                isDragging = false
                dragStartOrigin = nil
                // Stay exactly where dropped (clamped to the valid region); persist it.
                let final = clamp(dockPosition ?? restingPosition(in: geo), in: geo)
                dockPosition = final
                savedX = final.width
                savedY = final.height
            }
    }

    /// Allowed top-left origin range, kept below the address bar and above the floating tab bar.
    private func dockBounds(in geo: GeometryProxy) -> (minX: CGFloat, maxX: CGFloat, minY: CGFloat, maxY: CGFloat) {
        let m = Self.dockMargin
        let insets = geo.safeAreaInsets
        let minX = m
        let maxX = max(m, geo.size.width - navSize.width - m)
        // Clear the status bar + address bar at the top…
        let minY = insets.top + 64
        // …and the (floating) tab bar at the bottom.
        let maxY = max(minY, geo.size.height - insets.bottom - Self.tabBarClearance - navSize.height - m)
        return (minX, maxX, minY, maxY)
    }

    private func clamp(_ p: CGSize, in geo: GeometryProxy) -> CGSize {
        let b = dockBounds(in: geo)
        return CGSize(
            width: min(max(b.minX, p.width), b.maxX),
            height: min(max(b.minY, p.height), b.maxY)
        )
    }

    @ViewBuilder
    private var floatingNav: some View {
        if isNavExpanded {
            expandedDock
                .transition(.scale(scale: 0.9).combined(with: .opacity))
        } else {
            collapsedButton
                .transition(.scale(scale: 0.9).combined(with: .opacity))
        }
    }

    private var collapsedButton: some View {
        Button {
            setNav(expanded: true)
        } label: {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.green)
                .frame(width: 54, height: 54)
        }
        .glassEffect(in: Circle())
    }

    private var expandedDock: some View {
        HStack(spacing: 16) {
            controlButton("chevron.backward", enabled: model.canGoBack) { model.goBack() }
            controlButton("house") { model.goHome() }
            controlButton(model.isLoading ? "xmark" : "arrow.clockwise") { model.reloadOrStop() }
            controlButton("chevron.forward", enabled: model.canGoForward) { model.goForward() }

            Divider().frame(height: 22)

            controlButton("safari") {
                if let url = model.currentURL { openURL(url) }
            }
            controlButton("chevron.down") { setNav(expanded: false) }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .glassEffect(in: Capsule())
    }

    private func controlButton(_ systemName: String, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 17, weight: .medium))
                .frame(width: 30, height: 30)
        }
        .disabled(!enabled)
        .tint(.green)
    }

    private func setNav(expanded: Bool) {
        withAnimation(.smooth(duration: 0.4)) {
            isNavExpanded = expanded
        }
    }
}

// MARK: - Browser state

@Observable
final class BrowserModel {
    var urlString = ""
    var currentURL: URL?
    var title = ""
    var canGoBack = false
    var canGoForward = false
    var isLoading = false
    var progress: Double = 0

    @ObservationIgnored weak var webView: WKWebView?

    static let home = URL(string: "https://www.google.com")!

    func loadInitialIfNeeded() {
        if currentURL == nil { load(Self.home) }
    }

    func submit(_ text: String) {
        guard let url = Self.makeURL(from: text) else { return }
        load(url)
    }

    func load(_ url: URL) {
        webView?.load(URLRequest(url: url))
    }

    func goBack() { webView?.goBack() }
    func goForward() { webView?.goForward() }
    func goHome() { load(Self.home) }

    func reloadOrStop() {
        if isLoading { webView?.stopLoading() } else { webView?.reload() }
    }

    /// Treats input as a URL when it looks like one, otherwise searches Google.
    static func makeURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let looksLikeURL = !trimmed.contains(" ") && (trimmed.hasPrefix("http") || trimmed.contains("."))
        if looksLikeURL {
            let withScheme = trimmed.hasPrefix("http") ? trimmed : "https://\(trimmed)"
            if let url = URL(string: withScheme) { return url }
        }

        let query = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "https://www.google.com/search?q=\(query)")
    }
}

// MARK: - WKWebView wrapper

private struct WebView: UIViewRepresentable {
    let model: BrowserModel

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.allowsBackForwardNavigationGestures = true
        model.webView = webView
        context.coordinator.observe(webView)
        model.loadInitialIfNeeded()
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(model: model) }

    final class Coordinator: NSObject {
        let model: BrowserModel
        private var observations: [NSKeyValueObservation] = []

        init(model: BrowserModel) { self.model = model }

        func observe(_ webView: WKWebView) {
            observations = [
                webView.observe(\.estimatedProgress, options: .new) { [model] wv, _ in
                    model.progress = wv.estimatedProgress
                },
                webView.observe(\.isLoading, options: .new) { [model] wv, _ in
                    model.isLoading = wv.isLoading
                },
                webView.observe(\.canGoBack, options: .new) { [model] wv, _ in
                    model.canGoBack = wv.canGoBack
                },
                webView.observe(\.canGoForward, options: .new) { [model] wv, _ in
                    model.canGoForward = wv.canGoForward
                },
                webView.observe(\.url, options: .new) { [model] wv, _ in
                    model.currentURL = wv.url
                    model.urlString = wv.url?.absoluteString ?? ""
                },
                webView.observe(\.title, options: .new) { [model] wv, _ in
                    model.title = wv.title ?? ""
                }
            ]
        }
    }
}

#Preview {
    BrowseView()
}
