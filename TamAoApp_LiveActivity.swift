import SwiftUI
import UIKit
import ActivityKit

// MARK: - Ứng dụng

@main
struct TamAoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Kiểu tâm và bảng màu

enum CrosshairStyle: String, CaseIterable, Identifiable {
    case dot, plus, plusGap, circle, circleDot, circlePlus, cross, tee, brackets, chevron

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dot: return "Chấm"
        case .plus: return "Chữ thập"
        case .plusGap: return "Thập hở tâm"
        case .circle: return "Vòng tròn"
        case .circleDot: return "Vòng + chấm"
        case .circlePlus: return "Vòng + thập"
        case .cross: return "Chữ X"
        case .tee: return "Chữ T"
        case .brackets: return "Góc vuông"
        case .chevron: return "Mũi nhọn"
        }
    }
}

struct PaletteColor: Identifiable {
    let id: Int
    let color: Color
}

let palette: [PaletteColor] = [
    PaletteColor(id: 0, color: Color(red: 1.0, green: 0.2, blue: 0.2)),   // đỏ
    PaletteColor(id: 1, color: Color(red: 0.2, green: 1.0, blue: 0.3)),   // xanh lá
    PaletteColor(id: 2, color: Color(red: 0.1, green: 0.9, blue: 1.0)),   // xanh lơ
    PaletteColor(id: 3, color: Color(red: 1.0, green: 0.9, blue: 0.1)),   // vàng
    PaletteColor(id: 4, color: Color.white),                               // trắng
    PaletteColor(id: 5, color: Color(red: 1.0, green: 0.3, blue: 0.8)),   // hồng
    PaletteColor(id: 6, color: Color(red: 1.0, green: 0.55, blue: 0.1))   // cam
]

// MARK: - Các hình vẽ tâm

struct PlusShape: Shape {
    var gap: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        p.move(to: CGPoint(x: rect.minX, y: c.y))
        p.addLine(to: CGPoint(x: c.x - gap, y: c.y))
        p.move(to: CGPoint(x: c.x + gap, y: c.y))
        p.addLine(to: CGPoint(x: rect.maxX, y: c.y))
        p.move(to: CGPoint(x: c.x, y: rect.minY))
        p.addLine(to: CGPoint(x: c.x, y: c.y - gap))
        p.move(to: CGPoint(x: c.x, y: c.y + gap))
        p.addLine(to: CGPoint(x: c.x, y: rect.maxY))
        return p
    }
}

struct TeeShape: Shape {
    var gap: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        p.move(to: CGPoint(x: rect.minX, y: c.y))
        p.addLine(to: CGPoint(x: c.x - gap, y: c.y))
        p.move(to: CGPoint(x: c.x + gap, y: c.y))
        p.addLine(to: CGPoint(x: rect.maxX, y: c.y))
        p.move(to: CGPoint(x: c.x, y: c.y + gap))
        p.addLine(to: CGPoint(x: c.x, y: rect.maxY))
        return p
    }
}

struct CrossShape: Shape {
    var gap: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let reach = min(rect.width, rect.height) / 2 * 0.7071
        let near = gap * 0.7071
        let dirs: [(CGFloat, CGFloat)] = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        for d in dirs {
            p.move(to: CGPoint(x: c.x + d.0 * near, y: c.y + d.1 * near))
            p.addLine(to: CGPoint(x: c.x + d.0 * reach, y: c.y + d.1 * reach))
        }
        return p
    }
}

struct BracketShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let l = min(rect.width, rect.height) * 0.3
        let corners: [(CGPoint, CGFloat, CGFloat)] = [
            (CGPoint(x: rect.minX, y: rect.minY), 1, 1),
            (CGPoint(x: rect.maxX, y: rect.minY), -1, 1),
            (CGPoint(x: rect.maxX, y: rect.maxY), -1, -1),
            (CGPoint(x: rect.minX, y: rect.maxY), 1, -1)
        ]
        for (pt, dx, dy) in corners {
            p.move(to: CGPoint(x: pt.x + dx * l, y: pt.y))
            p.addLine(to: pt)
            p.addLine(to: CGPoint(x: pt.x, y: pt.y + dy * l))
        }
        return p
    }
}

struct ChevronShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let w = min(rect.width, rect.height) * 0.4
        p.move(to: CGPoint(x: c.x - w, y: c.y + w))
        p.addLine(to: c)
        p.addLine(to: CGPoint(x: c.x + w, y: c.y + w))
        return p
    }
}

struct CrosshairView: View {
    let style: CrosshairStyle
    let color: Color
    let size: CGFloat
    let thickness: CGFloat

    private var line: StrokeStyle {
        StrokeStyle(lineWidth: thickness, lineCap: .round, lineJoin: .round)
    }
    private var dotSize: CGFloat { thickness * 2.5 }
    private var gap: CGFloat { size * 0.16 }

    var body: some View {
        ZStack {
            switch style {
            case .dot:
                Circle().fill(color).frame(width: dotSize, height: dotSize)
            case .plus:
                PlusShape().stroke(color, style: line)
            case .plusGap:
                PlusShape(gap: gap).stroke(color, style: line)
            case .circle:
                Circle().stroke(color, style: line)
            case .circleDot:
                Circle().stroke(color, style: line)
                Circle().fill(color).frame(width: dotSize, height: dotSize)
            case .circlePlus:
                Circle().stroke(color, style: line)
                PlusShape(gap: gap).stroke(color, style: line)
            case .cross:
                CrossShape(gap: gap).stroke(color, style: line)
            case .tee:
                TeeShape(gap: gap).stroke(color, style: line)
            case .brackets:
                BracketShape().stroke(color, style: line)
            case .chevron:
                ChevronShape().stroke(color, style: line)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.55), radius: 1)
    }
}

// MARK: - Màn hình chính

struct ContentView: View {
    // Mọi cài đặt được lưu lại, mở app lần sau vẫn giữ nguyên (kể cả HUD đang bật).
    @AppStorage("hudOn") private var hudOn = false
    @AppStorage("crosshairOn") private var crosshairOn = true
    @AppStorage("styleRaw") private var styleRaw = CrosshairStyle.plus.rawValue
    @AppStorage("colorIndex") private var colorIndex = 0
    @AppStorage("size") private var size = 40.0
    @AppStorage("thickness") private var thickness = 2.0
    @AppStorage("alpha") private var alpha = 1.0
    @AppStorage("offsetX") private var offsetX = 0.0
    @AppStorage("offsetY") private var offsetY = 0.0

    @State private var hudActivity: Activity<HUDAttributes>?
    @State private var collapsed = false
    @State private var panelOffset = CGSize.zero
    @GestureState private var dragDelta = CGSize.zero

    private var style: CrosshairStyle { CrosshairStyle(rawValue: styleRaw) ?? .plus }
    private var color: Color { palette[min(max(colorIndex, 0), palette.count - 1)].color }

    var body: some View {
        VStack(spacing: 0) {
            hudButton
            Spacer(minLength: 0)
            if hudOn { menuPanel }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backdrop)
        .overlay(crosshairLayer)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = hudOn
            restoreLiveActivity()
        }
        .onChange(of: styleRaw) { _ in updateLiveActivity() }
        .onChange(of: crosshairOn) { _ in updateLiveActivity() }
    }

    // Nền tối toàn màn hình
    private var backdrop: some View {
        ZStack {
            Color(white: 0.06)
            if !hudOn {
                Text("Bật HUD để hiện tâm ảo\nở giữa màn hình")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
            }
        }
        .ignoresSafeArea()
    }

    // Tâm nằm trên cùng, đúng giữa màn hình (không tính vùng tai thỏ), không chặn thao tác chạm
    private var crosshairLayer: some View {
        ZStack {
            Color.clear
            if hudOn && crosshairOn {
                CrosshairView(style: style, color: color,
                              size: CGFloat(size), thickness: CGFloat(thickness))
                    .opacity(alpha)
                    .offset(x: CGFloat(offsetX), y: CGFloat(offsetY))
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // Nút bật/tắt HUD
    private var hudButton: some View {
        HStack {
            Button(action: toggleHUD) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(hudOn ? Color.green : Color.gray)
                        .frame(width: 10, height: 10)
                    Text(hudOn ? "HUD bật" : "HUD tắt")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.white.opacity(0.15)))
            }
            .buttonStyle(PlainButtonStyle())
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    // Menu nổi: kéo bằng tay cầm bên trái, thu gọn bằng mũi tên
    private var menuPanel: some View {
        VStack(spacing: 10) {
            panelHeader
            if !collapsed {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        styleGrid
                        colorRow
                        sliders
                    }
                    .padding(.bottom, 4)
                }
                .frame(maxHeight: 280)
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(white: 0.13).opacity(0.96)))
        .foregroundColor(.white)
        .frame(maxWidth: 420)
        .padding(.horizontal, 10)
        .padding(.bottom, 8)
        .offset(x: panelOffset.width + dragDelta.width,
                y: panelOffset.height + dragDelta.height)
    }

    private var panelHeader: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "line.3.horizontal")
                Text("Tâm ảo").font(.system(size: 17, weight: .bold))
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(coordinateSpace: .global)
                    .updating($dragDelta) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in
                        panelOffset.width += value.translation.width
                        panelOffset.height += value.translation.height
                    }
            )

            Text("Hiện tâm").font(.system(size: 13))
            Toggle("", isOn: $crosshairOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: Color.green))

            Button {
                withAnimation { collapsed.toggle() }
            } label: {
                Image(systemName: collapsed ? "chevron.up" : "chevron.down")
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }

    // Danh sách các tâm: chạm vào là hiện ngay giữa màn hình
    private var styleGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 8)], spacing: 8) {
            ForEach(CrosshairStyle.allCases) { item in
                Button {
                    styleRaw = item.rawValue
                    crosshairOn = true
                } label: {
                    VStack(spacing: 2) {
                        CrosshairView(style: item, color: .white, size: 28, thickness: 1.6)
                            .frame(width: 40, height: 40)
                        Text(item.title)
                            .font(.system(size: 10))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(item == style ? 0.25 : 0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(item == style ? color : Color.clear, lineWidth: 1.5)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    private var colorRow: some View {
        HStack(spacing: 10) {
            ForEach(palette) { item in
                Button {
                    colorIndex = item.id
                } label: {
                    Circle()
                        .fill(item.color)
                        .frame(width: 28, height: 28)
                        .overlay(
                            Circle().stroke(Color.white, lineWidth: colorIndex == item.id ? 3 : 0)
                        )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var sliders: some View {
        VStack(spacing: 6) {
            sliderRow("Kích cỡ", value: $size, range: 16...120, text: "\(Int(size))")
            sliderRow("Độ dày", value: $thickness, range: 1...8, text: "\(Int(thickness))")
            sliderRow("Độ đậm", value: $alpha, range: 0.2...1, text: "\(Int(alpha * 100))%")
            sliderRow("Dịch ngang", value: $offsetX, range: -200...200, text: "\(Int(offsetX))")
            sliderRow("Dịch dọc", value: $offsetY, range: -200...200, text: "\(Int(offsetY))")
            Button("Đặt lại", action: resetAll)
                .font(.system(size: 13, weight: .semibold))
                .padding(.top, 4)
        }
    }

    private func sliderRow(_ title: String, value: Binding<Double>,
                           range: ClosedRange<Double>, text: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 13))
                .frame(width: 80, alignment: .leading)
            Slider(value: value, in: range)
            Text(text)
                .font(.system(size: 12).monospacedDigit())
                .frame(width: 44, alignment: .trailing)
        }
    }

    // MARK: Hành động

    private func toggleHUD() {
        hudOn.toggle()
        if hudOn {
            collapsed = false
            panelOffset = .zero
            startLiveActivity()
        } else {
            endLiveActivity()
        }
        // Giữ màn hình sáng khi HUD đang bật trong ứng dụng
        UIApplication.shared.isIdleTimerDisabled = hudOn
    }

    // MARK: Live Activity

    private func currentActivityState(isEnabled: Bool) -> HUDAttributes.ContentState {
        HUDAttributes.ContentState(
            isEnabled: isEnabled,
            crosshairEnabled: crosshairOn,
            styleName: style.title,
            updatedAt: Date()
        )
    }

    private func restoreLiveActivity() {
        hudActivity = Activity<HUDAttributes>.activities.first
        if hudOn {
            if hudActivity == nil {
                startLiveActivity()
            } else {
                updateLiveActivity()
            }
        }
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            return
        }

        if let existing = Activity<HUDAttributes>.activities.first {
            hudActivity = existing
            updateLiveActivity()
            return
        }

        let attributes = HUDAttributes(appName: "WhiteHex HUD")
        let content = ActivityContent(
            state: currentActivityState(isEnabled: true),
            staleDate: nil
        )

        do {
            hudActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
        } catch {
            print("Không thể khởi chạy Live Activity: \\(error.localizedDescription)")
        }
    }

    private func updateLiveActivity() {
        guard hudOn, let activity = hudActivity else { return }

        let content = ActivityContent(
            state: currentActivityState(isEnabled: true),
            staleDate: nil
        )

        Task {
            await activity.update(content)
        }
    }

    private func endLiveActivity() {
        guard let activity = hudActivity else { return }

        let finalContent = ActivityContent(
            state: currentActivityState(isEnabled: false),
            staleDate: nil
        )

        Task {
            await activity.end(
                finalContent,
                dismissalPolicy: .immediate
            )
        }

        hudActivity = nil
    }

    private func resetAll() {
        styleRaw = CrosshairStyle.plus.rawValue
        colorIndex = 0
        size = 40
        thickness = 2
        alpha = 1
        offsetX = 0
        offsetY = 0
    }
}
