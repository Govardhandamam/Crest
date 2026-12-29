import SwiftUI

// A test app: two icons crossfade on a glass capsule, drawn in several ways,
// over a white page, a grey page with a blue button, and a busy one.
@main struct FadeApp: App { var body: some Scene { WindowGroup { Fades() } } }

struct Fades: View {
    @State private var stop = false
    let ways = ["plain", "menu", "group", "drawn", "color", "each"]
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { page in
                VStack(spacing: 26) {
                    ForEach(ways, id: \.self) { way in
                        ZStack {
                            if page > 0 { Color(white: 0.96) }
                            if page == 1 { Capsule().fill(.blue).frame(width: 60, height: 34).offset(x: -28, y: 12); Text("Buy").foregroundStyle(.blue).offset(x: 20, y: 12) }
                            if page == 2 { HStack(spacing: 4) { ForEach(0..<9, id: \.self) { Color(hue: Double($0) / 9, saturation: 0.8, brightness: 0.8) } } }
                            HStack(spacing: 4) {
                                Icon(stop: stop, way: way)
                                if way == "menu" { Menu { Button("One") {} } label: { Image(systemName: "chevron.down").font(.system(size: 8)) } }
                            }
                            .foregroundStyle(Color.secondary)
                            .frame(width: 96, height: 48)
                            .glassEffect(.regular.interactive(), in: .capsule)
                        }
                        .frame(width: 130, height: 84)
                        .overlay(alignment: .topLeading) { Text(way).font(.system(size: 9)) }
                    }
                }
            }
        }
        .background(.white)
        .task {
            try? await Task.sleep(for: .seconds(4))
            while !Task.isCancelled {
                withAnimation(.linear(duration: 1)) { stop.toggle() }
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }
}

struct Icon: View {
    let stop: Bool, way: String
    var body: some View {
        switch way {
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
