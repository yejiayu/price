import SwiftUI

struct QueryPanelView: View {
    @ObservedObject var viewModel: QueryViewModel
    @FocusState private var isInputFocused: Bool

    var body: some View {
        ZStack {
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()

            LinearGradient(
                colors: [Color.white.opacity(0.10), Color.clear, Color.black.opacity(0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 12) {
                header
                inputBar
                resultSection
                errorRow
                Spacer(minLength: 0)
                footerRow
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 14)
        }
        .frame(width: 620, height: 340)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.23), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.30), radius: 30, x: 0, y: 14)
        .onAppear {
            isInputFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .focusQueryInput)) { _ in
            DispatchQueue.main.async {
                isInputFocused = true
            }
        }
    }

    private var header: some View {
        HStack(spacing: 6) {
            ProductMarkView()
            Text("Price")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.95))

            Spacer()

            Text("Market Command Palette")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.62))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.10))
                .clipShape(Capsule())
        }
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.white.opacity(0.67))

            TextField("Search by symbol (e.g. BTC) or contract address", text: $viewModel.query)
                .focused($isInputFocused)
                .textFieldStyle(.plain)
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .onSubmit {
                    viewModel.search()
                }
                .onChange(of: viewModel.query) { _ in
                    viewModel.scheduleAutoSearch()
                }

            Spacer(minLength: 6)

            if viewModel.isLoading {
                ProgressView()
                    .controlSize(.small)
                    .tint(.white)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(Color.white.opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var resultSection: some View {
        if let quote = viewModel.quote {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center, spacing: 10) {
                        TokenIconView(iconURL: quote.iconURL)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(quote.title)  \(quote.symbol)")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Source: \(quote.source)   Chart: \(viewModel.preferredChartLabel())")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.62))
                        }
                        Spacer()
                    }

                    HStack(alignment: .lastTextBaseline, spacing: 12) {
                        Text(viewModel.formattedPrice(quote.priceUSD))
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                        if let change = quote.change24h {
                            Text(String(format: "24h %@%.2f%%", change >= 0 ? "+" : "", change))
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(change >= 0 ? Color.green.opacity(0.92) : Color.red.opacity(0.92))
                        }
                    }

                    Button("Open Chart in \(viewModel.preferredChartLabel()) (Browser)") {
                        viewModel.showOpenConfirm = true
                    }
                    .keyboardShortcut(.return, modifiers: [.command])
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.18, green: 0.52, blue: 0.97))
                    .alert("Open chart?", isPresented: $viewModel.showOpenConfirm) {
                        Button("Cancel", role: .cancel) {}
                        Button("Open") {
                            viewModel.openChartInBrowser()
                        }
                    } message: {
                        Text("This will open in your default browser.")
                    }
                }

                SparklineView(points: quote.sparkline24h ?? [], isPositive: (quote.change24h ?? 0) >= 0)
                    .frame(width: 190, height: 86)
                    .padding(.top, 4)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
            .animation(.easeOut(duration: 0.16), value: quote.symbol)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ready")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.86))
                Text("Type to auto-load quotes. Works for crypto now and can expand to stocks/indexes.")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.62))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
    }

    @ViewBuilder
    private var errorRow: some View {
        if let error = viewModel.errorMessage {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color.orange.opacity(0.95))
                Text(error)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.orange.opacity(0.98))
            }
        }
    }

    private var footerRow: some View {
        HStack {
            Spacer()
            HStack(spacing: 6) {
                Text("Open chart")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.58))
                Keycap("⌘")
                Text("+")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.52))
                Keycap("↩")
                Text("in browser")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.58))
            }
        }
    }
}

private struct Keycap: View {
    private let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.white.opacity(0.90))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.14))
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
    }
}

private struct TokenIconView: View {
    let iconURL: URL?

    var body: some View {
        AsyncImage(url: iconURL) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            Circle()
                .fill(Color.white.opacity(0.22))
        }
        .frame(width: 30, height: 30)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(0.16), lineWidth: 1))
    }
}

private struct SparklineView: View {
    let points: [Double]
    let isPositive: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.06))

            if points.count > 1 {
                GeometryReader { geo in
                    let minY = points.min() ?? 0
                    let maxY = points.max() ?? 1
                    let range = max(maxY - minY, 0.0000001)

                    Path { path in
                        for (idx, point) in points.enumerated() {
                            let x = geo.size.width * CGFloat(idx) / CGFloat(points.count - 1)
                            let y = geo.size.height * CGFloat(1 - (point - minY) / range)
                            if idx == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(
                        isPositive ? Color.green.opacity(0.92) : Color.red.opacity(0.92),
                        style: StrokeStyle(lineWidth: 2.1, lineCap: .round, lineJoin: .round)
                    )
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
            } else {
                Text("24h trend unavailable")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.50))
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}
