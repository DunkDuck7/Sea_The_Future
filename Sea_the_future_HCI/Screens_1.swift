import SwiftUI

// MARK: - Shared styles

struct PrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Theme.ink, in: RoundedRectangle(cornerRadius: 16))
            .foregroundColor(.white)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct OutlineButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 54)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.ink, lineWidth: 1.5))
            .foregroundColor(Theme.ink)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

/// Button look for a NavigationLink label.
struct LinkLabel: View {
    let text: String
    var style: Kind = .primary
    enum Kind { case primary, outline, onDark, onDarkOutline }

    var body: some View {
        Text(text)
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(fill, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(stroke, lineWidth: strokeWidth))
            .foregroundColor(textColour)
    }
    private var fill: Color {
        switch style {
        case .primary: return Theme.ink
        case .onDark: return .white
        default: return .clear
        }
    }
    private var stroke: Color {
        switch style {
        case .outline: return Theme.ink
        case .onDarkOutline: return .white.opacity(0.8)
        default: return .clear
        }
    }
    private var strokeWidth: CGFloat { (style == .outline || style == .onDarkOutline) ? 1.5 : 0 }
    private var textColour: Color {
        switch style {
        case .primary, .onDarkOutline: return .white
        case .onDark: return Theme.ink
        case .outline: return Theme.ink
        }
    }
}

extension View {
    /// White rounded card with a soft shadow.
    func card() -> some View {
        self.padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: Theme.ink.opacity(0.08), radius: 12, y: 4)
    }
}

struct Page<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) { content }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.foam.ignoresSafeArea())
        .foregroundColor(Theme.ink)
    }
}

struct Wave: Shape {
    var amplitude: CGFloat
    var phase: CGFloat
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        var x: CGFloat = 0
        while x <= rect.width {
            let y = rect.midY + sin(x / rect.width * 2 * .pi * 1.5 + phase) * amplitude
            p.addLine(to: CGPoint(x: x, y: y))
            x += 4
        }
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - S1 Home

struct HomeView: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.ink, Theme.teal], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack {
                Spacer()
                Wave(amplitude: 14, phase: 0).fill(Color.white.opacity(0.08)).frame(height: 160)
                    .offset(y: 40)
            }
            .ignoresSafeArea()
            VStack {
                Spacer()
                Wave(amplitude: 10, phase: 2).fill(Color.white.opacity(0.08)).frame(height: 120)
                    .offset(y: 30)
            }
            .ignoresSafeArea()

            VStack(spacing: 14) {
                Spacer()
                Text(SiteData.appName)
                    .font(Theme.display(44))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text(SiteData.tagline)
                    .font(.title3)
                    .foregroundColor(Theme.seafoam)
                Spacer()
                NavigationLink(value: Screen.safety) { LinkLabel(text: "Live AR View", style: .onDark) }
                NavigationLink(value: Screen.howItWorks) { LinkLabel(text: "How it works?", style: .onDarkOutline) }
                NavigationLink(value: Screen.settings) { LinkLabel(text: "Settings", style: .onDarkOutline) }
                Spacer().frame(height: 20)
            }
            .padding(24)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - S2 Safety

struct SafetyView: View {
    @State private var checks = [false, false, false]
    private let items = [
        "I'm at least 5 m from the edge",
        "I'll look where I'm walking",
        "I won't lean over for a better view"
    ]

    var body: some View {
        Page {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 34))
                .foregroundColor(Theme.coral)
                .accessibilityHidden(true)
            Text("Before you start").font(Theme.display(30))
            Text("Cliff edges crumble without warning. Stay at least 5 m back.")
                .foregroundColor(Theme.mid)
            VStack(spacing: 0) {
                ForEach(items.indices, id: \.self) { i in
                    Button {
                        checks[i].toggle()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checks[i] ? "checkmark.circle.fill" : "circle")
                                .font(.title2)
                                .foregroundColor(checks[i] ? Theme.teal : Theme.mid)
                            Text(items[i]).multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .frame(minHeight: 52)
                        .foregroundColor(Theme.ink)
                    }
                    .accessibilityAddTraits(checks[i] ? .isSelected : [])
                    if i < items.count - 1 { Divider() }
                }
            }
            .card()
            DisclosureGroup("Why am I seeing this?") {
                Text("The edge is often closer than it looks on screen, so we ask every time.")
                    .foregroundColor(Theme.mid)
                    .padding(.top, 4)
            }
            .tint(Theme.ink)
            let ready = !checks.contains(false)
            NavigationLink(value: Screen.live) {
                LinkLabel(text: "Start AR View")
            }
            .disabled(!ready)
            .opacity(ready ? 1 : 0.4)
        }
        .navigationTitle("Safety")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - S3 Live AR view (+ S8 edge warning)

struct RailLabel: View {
    let icon: String
    let text: String
    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: icon).font(.system(size: 19, weight: .semibold))
            Text(text).font(.caption.bold()).minimumScaleFactor(0.8).lineLimit(1)
        }
        .frame(width: 68, height: 58)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .foregroundColor(Theme.ink)
    }
}

struct TimeSlider: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        VStack(spacing: 2) {
            GeometryReader { geo in
                let stops = Epoch.allCases.count
                let inset = geo.size.width / 8      // matches the equal-width labels below
                let usable = geo.size.width - inset * 2
                let midY = geo.size.height / 2
                let handleX = inset + usable * CGFloat(app.epoch.rawValue) / CGFloat(stops - 1)
                ZStack {
                    Capsule().fill(Theme.ink.opacity(0.18))
                        .frame(width: usable, height: 6)
                        .position(x: geo.size.width / 2, y: midY)
                    Capsule().fill(Theme.teal)
                        .frame(width: max(handleX - inset, 0), height: 6)
                        .position(x: inset + max(handleX - inset, 0) / 2, y: midY)
                    ForEach(Epoch.allCases) { e in
                        Circle().fill(Color.white)
                            .overlay(Circle().stroke(Theme.ink.opacity(0.35), lineWidth: 1.5))
                            .frame(width: 12, height: 12)
                            .position(x: inset + usable * CGFloat(e.rawValue) / CGFloat(stops - 1), y: midY)
                    }
                    Circle().fill(Theme.ink)
                        .overlay(Circle().stroke(Color.white, lineWidth: 3))
                        .frame(width: 32, height: 32)
                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                        .position(x: handleX, y: midY)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0).onChanged { v in
                        let frac = min(max((v.location.x - inset) / usable, 0), 1)
                        let idx = Int((frac * CGFloat(stops - 1)).rounded())
                        if let e = Epoch(rawValue: idx), e != app.epoch {
                            withAnimation(.easeInOut(duration: 0.25)) { app.epoch = e }
                            if app.vibrate { Haptics.tick() }
                        }
                    }
                )
            }
            .frame(height: 44)
            HStack(spacing: 0) {
                ForEach(Epoch.allCases) { e in
                    Text(e.label)
                        .font(.subheadline.weight(e == app.epoch ? .bold : .regular))
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .foregroundColor(Theme.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Time slider")
        .accessibilityValue(app.epoch.label)
        .accessibilityAdjustableAction { direction in
            let next = app.epoch.rawValue + (direction == .increment ? 1 : -1)
            if let e = Epoch(rawValue: next) { app.epoch = e }
        }
    }
}

struct LiveARView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var baseShift: CGFloat = 0

    var body: some View {
        ZStack {
            LiveBackdrop().ignoresSafeArea()
            OverlayStack()
                .offset(y: app.useCamera ? app.overlayShift : 0)
                .ignoresSafeArea()

            // With the real camera on, dragging the background moves the lines up or down
            // so you can line them up with the real horizon (manual registration).
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { v in
                            if app.useCamera { app.overlayShift = baseShift + v.translation.height }
                        }
                        .onEnded { _ in baseShift = app.overlayShift }
                )

            VStack(alignment: .leading, spacing: 10) {
                // Top bar
                HStack(spacing: 4) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").font(.headline).frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Back")
                    Text(SiteData.site).font(.headline)
                    Spacer()
                    HStack(spacing: 5) {
                        Circle().fill(Theme.teal).frame(width: 8, height: 8)
                        Text("Matched to site").font(.caption).foregroundColor(Theme.mid)
                    }
                    .padding(.trailing, 10)
                }
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .foregroundColor(Theme.ink)

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        // Long-press = facilitator trigger for the S8 edge warning
                        Text("Edge: \(SiteData.edgeDistance) \(app.unit) ahead")
                            .font(.subheadline.bold())
                            .padding(.horizontal, 14).frame(minHeight: 38)
                            .background(Theme.ink, in: Capsule())
                            .foregroundColor(.white)
                            .onLongPressGesture(minimumDuration: 0.6) {
                                app.showEdgeWarning = true
                                if app.vibrate { Haptics.warn() }
                            }
                            .accessibilityHint("Press and hold to show the edge warning")
                        Text("If emissions are:")
                            .font(.caption.bold())
                            .padding(.horizontal, 8).padding(.vertical, 2)
                            .background(.regularMaterial, in: Capsule())
                            .foregroundColor(Theme.ink)
                        Picker("Emissions", selection: $app.emissions) {
                            ForEach(Emissions.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 180)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    }
                    Spacer()
                    VStack(spacing: 8) {
                        NavigationLink(value: Screen.explain) { RailLabel(icon: "info.circle", text: "Explain") }
                        NavigationLink(value: Screen.addPhoto) { RailLabel(icon: "camera", text: "Log photo") }
                        NavigationLink(value: Screen.howSure) { RailLabel(icon: "scope", text: "How sure?") }
                    }
                }
                Spacer()
                if app.useCamera {
                    Text("Drag up or down to match the lines to the real horizon")
                        .font(.caption.bold())
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(.regularMaterial, in: Capsule())
                        .foregroundColor(Theme.ink)
                        .frame(maxWidth: .infinity)
                }
                TimeSlider()
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)

            if app.showEdgeWarning { EdgeWarning() }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// S8
struct EdgeWarning: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(Theme.coral)
                Text("Step back").font(Theme.display(28))
                Text("You're about \(SiteData.warnDistance) \(app.unit) from the edge. Cliffs can give way without warning.")
                    .multilineTextAlignment(.center)
                Button("I've moved back") { app.showEdgeWarning = false }
                    .buttonStyle(PrimaryButton())
            }
            .padding(22)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
            .foregroundColor(Theme.ink)
            .padding(24)
        }
        .accessibilityAddTraits(.isModal)
    }
}

// MARK: - S4 Explain

struct ExplainView: View {
    private let reasons: [(String, String, String)] = [
        ("water.waves", "Waves eat the bottom", "Waves chip away at the foot of the cliff until the top has nothing left to sit on."),
        ("cloud.rain", "Rain makes it heavy", "Wet soil gets heavy and slippery, so chunks slump off the edge."),
        ("arrow.up.right", "Seas are creeping up", "Higher water means waves hit higher and more often.")
    ]

    var body: some View {
        Page {
            Text("Why cliffs retreat").font(Theme.display(30))
            ForEach(reasons.indices, id: \.self) { i in
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: reasons[i].0)
                        .font(.title2)
                        .foregroundColor(Theme.teal)
                        .frame(width: 36)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(reasons[i].1).font(.headline)
                        Text(reasons[i].2).foregroundColor(Theme.mid)
                    }
                }
                .card()
            }
            Text(SiteData.source).font(.footnote).foregroundColor(Theme.mid)
        }
        .navigationTitle("Explain")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - S5 Add today's photo

struct AddPhotoView: View {
    @EnvironmentObject var app: AppState
    @State private var tide: Tide = .low
    @State private var waves: Waves = .calm
    @State private var note = ""

    var body: some View {
        Page {
            ZStack {
                LiveBackdrop()
                // Faint outline of the earlier photo to line up with
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 130))
                    p.addLine(to: CGPoint(x: 420, y: 110))
                }
                .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 2.5, dash: [8, 6]))
                VStack {
                    Text("Line up with the old photo")
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(.regularMaterial, in: Capsule())
                    Spacer()
                    Circle().stroke(Color.white, lineWidth: 4).frame(width: 54, height: 54)
                }
                .padding(10)
            }
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: 20))

            Text("Tide").font(.subheadline.bold())
            Picker("Tide", selection: $tide) { ForEach(Tide.allCases) { Text($0.rawValue).tag($0) } }
                .pickerStyle(.segmented)
            Text("Waves").font(.subheadline.bold())
            Picker("Waves", selection: $waves) { ForEach(Waves.allCases) { Text($0.rawValue).tag($0) } }
                .pickerStyle(.segmented)
            Text("Anything new? (optional)").font(.subheadline.bold())
            TextField("e.g. a fresh rockfall", text: $note)
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 14))

            Button("Send to scientists") {
                app.submit(tide: tide, waves: waves, note: note)
            }
            .buttonStyle(PrimaryButton())
        }
        .navigationTitle("Add today's photo")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - S6 How sure?

struct HowSureView: View {
    @EnvironmentObject var app: AppState
    @State private var showSources = false

    var body: some View {
        let higher = app.emissions == .higher
        let r = SiteData.range(app.emissions)
        Page {
            Text("By 2050 the edge could be about")
                .foregroundColor(Theme.mid)
            Text("\(r.a) to \(r.b) \(app.unit) closer")
                .font(Theme.display(38))
            Text("\(app.emissions.rawValue) emissions scenario")
                .font(.subheadline.bold())
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Theme.seafoam, in: Capsule())
            
            // Ruler: today on the left, further inland to the right
            GeometryReader { geo in
                let from: CGFloat = higher ? 0.42 : 0.28
                let to: CGFloat = higher ? 0.84 : 0.60
                ZStack(alignment: .topLeading) {
                    Capsule().fill(Theme.ink.opacity(0.15)).frame(height: 10).offset(y: 30)
                    Capsule().fill(Theme.teal)
                        .frame(width: geo.size.width * (to - from), height: 10)
                        .offset(x: geo.size.width * from, y: 30)
                    Text("Probably here").font(.caption.bold()).foregroundColor(Theme.teal)
                        .offset(x: geo.size.width * from, y: 6)
                    Text("Today").font(.caption.bold()).offset(y: 52)
                    Text(r.a).font(.caption.bold()).offset(x: geo.size.width * from, y: 52)
                    Text(r.b).font(.caption.bold()).offset(x: geo.size.width * to, y: 52)
                }
            }
            .frame(height: 76)
            .animation(.easeInOut, value: app.emissions)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Ruler from today to further inland, with the likely range highlighted")
            
            Text("What could change this").font(.headline)
            Label("How much carbon we emit", systemImage: "circle.fill").labelStyle(BulletStyle())
            Label("Big storms", systemImage: "circle.fill").labelStyle(BulletStyle())
            Label("The rock and soil here", systemImage: "circle.fill").labelStyle(BulletStyle())
            Text("\(SiteData.source) A best guess, not a promise.")
                .font(.footnote).foregroundColor(Theme.mid)
        }
        .navigationTitle("How sure?")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button("See sources") { showSources = true }
                .buttonStyle(OutlineButton())
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
                .padding(.top, 8)
                .background(Theme.foam)
        }
        .sheet(isPresented: $showSources) {
            Page {
                Text("Sources").font(Theme.display(28))
                Text(SiteData.source)
                Button("Close") { showSources = false }.buttonStyle(PrimaryButton())
            }
            .presentationDetents([.medium])
        }
    }
}

struct BulletStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            configuration.icon.font(.system(size: 6)).foregroundColor(Theme.teal)
            configuration.title
        }
    }
}

// MARK: - S7 Your contribution

struct ContributionView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        let last = app.contributions.first
        Page {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(Theme.teal)
                VStack(alignment: .leading) {
                    Text("Photo sent").font(Theme.display(28))
                    Text("Tide \(last?.tide.rawValue ?? "") · Waves \(last?.waves.rawValue ?? "")")
                        .font(.footnote).foregroundColor(Theme.mid)
                }
            }
            Text("It's now part of the record.").foregroundColor(Theme.mid)
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    CliffScene().frame(height: 100).clipShape(RoundedRectangle(cornerRadius: 14))
                    Text("Earlier, \(SiteData.earlierYear)").font(.caption).foregroundColor(Theme.mid)
                }
                VStack(alignment: .leading, spacing: 4) {
                    CliffScene().frame(height: 100).clipShape(RoundedRectangle(cornerRadius: 14))
                    Text("You, today").font(.caption.bold())
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("How scientists use it").font(.headline)
                Text(SiteData.usedSentence).foregroundColor(Theme.mid)
            }
            .card()
            HStack(spacing: 8) {
                StatBox(value: "\(app.contributions.count)", label: "your photos")
                StatBox(value: SiteData.photosAtSite, label: "at this site")
                StatBox(value: SiteData.photosUsed, label: "used by scientists")
            }
            NavigationLink(value: Screen.myContributions) { LinkLabel(text: "See all my contributions", style: .outline) }
            Button("Back to AR view") { app.goToLive() }.buttonStyle(PrimaryButton())
        }
        .navigationTitle("Your contribution")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StatBox: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(Theme.display(24)).foregroundColor(Theme.teal)
            Text(label).font(.caption).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: Theme.ink.opacity(0.08), radius: 8, y: 3)
    }
}

// MARK: - S9 How it works?

struct HowItWorksView: View {
    private let steps: [(String, String)] = [
        ("Stand back", "Keep clear of the edge, then open the camera view."),
        ("Slide through time", "Drag between Past, Present and Future to see how the edge move."),
        ("Add a photo", "Send what you see to scientists, then check back to see how it was used.")
    ]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Page {
            ForEach(steps.indices, id: \.self) { i in
                HStack(alignment: .top, spacing: 14) {
                    Text("\(i + 1)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Theme.teal))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(steps[i].0).font(.headline)
                        Text(steps[i].1).foregroundColor(Theme.mid)
                    }
                }
                .card()
            }
            Text("Future predicitions are best guesses, not promises. Tap How sure? to see the range.")
                .font(.footnote)
                .foregroundColor(Theme.mid)
            Button("Got it") { dismiss() }.buttonStyle(PrimaryButton())
        }
        .navigationTitle("How it works?")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - S10 Settings

struct SettingsView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        Form {
            Section("Units") {
                Picker("Units", selection: $app.useMetres) {
                    Text("Metres").tag(true)
                    Text("Feet").tag(false)
                }.pickerStyle(.segmented)
            }
            Section("Text size") {
                Picker("Text size", selection: $app.textSizeIndex) {
                    Text("Small").tag(0)
                    Text("Medium").tag(1)
                    Text("Large").tag(2)
                }.pickerStyle(.segmented)
            }
            Section {
                Toggle("Use the camera", isOn: $app.useCamera)
                Toggle("Vibrate near the edge", isOn: $app.vibrate)
                Toggle("Blur faces in photos", isOn: $app.blurFaces)
                HStack { Text("Data sources"); Spacer(); Image(systemName: "chevron.right").foregroundColor(Theme.mid) }
            } footer: {
                Text("With the camera on, the lines sit over what your phone sees. Drag up or down on the live view to line them up with the horizon.")
            }
        }
        .tint(Theme.teal)
        .scrollContentBackground(.hidden)
        .background(Theme.foam.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - S11 My contributions

struct MyContributionsView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        Page {
            HStack(spacing: 8) {
                StatBox(value: "\(app.contributions.count)", label: "photos sent")
                StatBox(value: "\(app.contributions.filter { $0.used }.count)", label: "used by scientists")
            }
            ForEach(app.contributions) { c in
                HStack(spacing: 12) {
                    CliffScene().frame(width: 64, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(c.date) · \(c.site)").font(.subheadline.bold())
                        Text("Tide \(c.tide.rawValue) · Waves \(c.waves.rawValue)")
                            .font(.footnote).foregroundColor(Theme.mid)
                    }
                    Spacer()
                    Text(c.used ? "Used" : "Pending")
                        .font(.footnote.bold())
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(c.used ? Theme.seafoam : Theme.sand, in: Capsule())
                }
                .card()
            }
            Text("Used means scientists have included it in their review.")
                .font(.footnote).foregroundColor(Theme.mid)
            Button("Back to AR view") { app.goToLive() }.buttonStyle(PrimaryButton())
        }
        .navigationTitle("My contributions")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews (shows in Xcode's Canvas: Editor > Canvas, or Option-Command-Return)
// Each screen gets its own tab at the top of the Canvas. The camera is off in previews,
// so the live view shows the drawn cliff scene.

#Preview("Home") {
    NavigationStack { HomeView() }
        .environmentObject(AppState())
}

#Preview("Safety check") {
    NavigationStack { SafetyView() }
        .environmentObject(AppState())
}

#Preview("Live AR view") {
    NavigationStack { LiveARView() }
        .environmentObject(AppState())
}

#Preview("Explain") {
    NavigationStack { ExplainView() }
        .environmentObject(AppState())
}

#Preview("Log photo") {
    NavigationStack { AddPhotoView() }
        .environmentObject(AppState())
}

#Preview("How sure?") {
    NavigationStack { HowSureView() }
        .environmentObject(AppState())
}

#Preview("Your contribution") {
    NavigationStack { ContributionView() }
        .environmentObject(AppState())
}

#Preview("How it works") {
    NavigationStack { HowItWorksView() }
        .environmentObject(AppState())
}

#Preview("Settings") {
    NavigationStack { SettingsView() }
        .environmentObject(AppState())
}

#Preview("My contributions") {
    NavigationStack { MyContributionsView() }
        .environmentObject(AppState())
}
