import SwiftUI

// A test app: two icons crossfade on a glass capsule, drawn in several ways,
// over a white page, a grey page with a blue button, and a busy one.
@main struct FadeApp: App { var body: some Scene { WindowGroup { Fades() } } }

struct Fades: View {
    let ways = ["plain", "over", "group", "drawn", "color", "each"]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { page in
                VStack(spacing: 26) {
                    ForEach(ways, id: \.self) { way in
                        ZStack {
                            if page > 0 { Color(white: 0.96) }
                            if page == 1 { Capsule().fill(.blue).frame(width: 60, height: 34).offset(x: -28, y: 12); Text("Buy").foregroundStyle(.blue).offset(x: 20, y: 12) }
                            if page == 2 { HStack(spacing: 4) { ForEach(0..<9, id: \.self) { Color(hue: Double($0) / 9, saturation: 0.8, brightness: 0.8) } } }
                            Bar(way: way)
                        }
                        .frame(width: 130, height: 84)
                        .overlay(alignment: .topLeading) { Text(way).font(.system(size: 9)) }
                    }
                }
            }
        }
        .background(.white)
    }
}

/// A tap lights the glass; the icon crossfades right after it.
struct Bar: View {
    let way: String
    @State private var stop = false
    var body: some View {
        Button {
            Task { try? await Task.sleep(for: .milliseconds(100)); withAnimation(.linear(duration: 0.5)) { stop.toggle() } }
        } label: {
            Icon(stop: stop, way: way == "over" ? "none" : way).frame(width: 96, height: 48).contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.secondary)
        .glassEffect(.regular.interactive(), in: .capsule)
        .overlay { if way == "over" { Icon(stop: stop, way: "plain").foregroundStyle(Color.secondary).allowsHitTesting(false) } }
    }
}

struct Icon: View {
    let stop: Bool, way: String
    var body: some View {
        switch way {
        case "none": Color.clear
        case "group": pair.compositingGroup()
        case "drawn": pair.frame(width: 30, height: 30).drawingGroup()
        case "color":
            ZStack {
                glyph("arrow.clockwise").foregroundStyle(Color.secondary.opacity(stop ? 0 : 1))
                glyph("xmark").foregroundStyle(Color.secondary.opacity(stop ? 1 : 0))
            }
        case "each":
            ZStack {
                glyph("arrow.clockwise").compositingGroup().opacity(stop ? 0 : 1)
                glyph("xmark").compositingGroup().opacity(stop ? 1 : 0)
            }
        default: pair
        }
    }
    var pair: some View {
        ZStack {
            glyph("arrow.clockwise").opacity(stop ? 0 : 1)
            glyph("xmark").opacity(stop ? 1 : 0)
        }
    }
    func glyph(_ name: String) -> some View { Image(systemName: name).font(.system(size: 20)) }
}
