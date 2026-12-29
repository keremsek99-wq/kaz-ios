import SwiftUI

enum KazHali { case sakin, bakiyor, isirdi }

/// Kaz, marka kitindeki çizimin aynısı (360 x 520 birimlik alan).
struct KazResmi: View {
    var hal: KazHali

    var body: some View {
        Canvas { c, boyut in
            let k = boyut.width / 360
            c.scaleBy(x: k, y: k)
            let siyah = GraphicsContext.Shading.color(.kazSiyah)
            let gaga = GraphicsContext.Shading.color(.kazGaga)
            c.fill(Self.govde, with: siyah)
            switch hal {
            case .isirdi:
                c.fill(Self.agiz, with: .color(Color(red: 0.48, green: 0.06, blue: 0.13)))
                c.fill(Self.gagaUst, with: gaga)
                c.fill(Self.gagaAlt, with: gaga)
                c.fill(Self.daire(196, 126, 30), with: .color(.white))
                c.fill(Self.daire(184, 128, 13), with: siyah)
            case .bakiyor, .sakin:
                c.fill(Self.gagaKapali, with: gaga)
                c.stroke(Self.gagaCizgi, with: siyah, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                if hal == .bakiyor {
                    c.fill(Self.daire(196, 130, 26), with: .color(.white))
                    c.fill(Self.daire(188, 137, 12), with: siyah)
                    c.fill(Self.kas, with: siyah)
                } else {
                    c.stroke(Self.gozKapali, with: .color(.white), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                }
            }
            c.fill(Self.yanak, with: .color(.white))
        }
        .aspectRatio(360.0 / 520.0, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private static func daire(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r))
    }

    private static let govde = Path { p in
        p.move(to: CGPoint(x: 150, y: 188))
        p.addCurve(to: CGPoint(x: 206, y: 58), control1: CGPoint(x: 120, y: 160), control2: CGPoint(x: 124, y: 62))
        p.addCurve(to: CGPoint(x: 310, y: 180), control1: CGPoint(x: 290, y: 54), control2: CGPoint(x: 318, y: 118))
        p.addCurve(to: CGPoint(x: 262, y: 380), control1: CGPoint(x: 304, y: 240), control2: CGPoint(x: 262, y: 290))
        p.addCurve(to: CGPoint(x: 330, y: 640), control1: CGPoint(x: 262, y: 470), control2: CGPoint(x: 330, y: 500))
        p.addLine(to: CGPoint(x: 150, y: 640))
        p.addCurve(to: CGPoint(x: 150, y: 380), control1: CGPoint(x: 150, y: 520), control2: CGPoint(x: 142, y: 450))
        p.addCurve(to: CGPoint(x: 184, y: 214), control1: CGPoint(x: 156, y: 320), control2: CGPoint(x: 178, y: 270))
        p.addCurve(to: CGPoint(x: 150, y: 188), control1: CGPoint(x: 170, y: 208), control2: CGPoint(x: 160, y: 200))
        p.closeSubpath()
    }

    private static let yanak = Path { p in
        p.move(to: CGPoint(x: 196, y: 186))
        p.addCurve(to: CGPoint(x: 276, y: 186), control1: CGPoint(x: 216, y: 160), control2: CGPoint(x: 262, y: 158))
        p.addCurve(to: CGPoint(x: 226, y: 240), control1: CGPoint(x: 284, y: 214), control2: CGPoint(x: 254, y: 246))
        p.addCurve(to: CGPoint(x: 196, y: 186), control1: CGPoint(x: 204, y: 234), control2: CGPoint(x: 186, y: 208))
        p.closeSubpath()
    }

    private static let gagaKapali = Path { p in
        p.move(to: CGPoint(x: 140, y: 104))
        p.addCurve(to: CGPoint(x: 20, y: 146), control1: CGPoint(x: 104, y: 112), control2: CGPoint(x: 58, y: 138))
        p.addCurve(to: CGPoint(x: 22, y: 172), control1: CGPoint(x: 8, y: 150), control2: CGPoint(x: 8, y: 168))
        p.addCurve(to: CGPoint(x: 152, y: 178), control1: CGPoint(x: 66, y: 184), control2: CGPoint(x: 118, y: 186))
        p.closeSubpath()
    }

    private static let gagaCizgi = Path { p in
        p.move(to: CGPoint(x: 28, y: 160))
        p.addCurve(to: CGPoint(x: 146, y: 154), control1: CGPoint(x: 70, y: 164), control2: CGPoint(x: 108, y: 162))
    }

    private static let gagaUst = Path { p in
        p.move(to: CGPoint(x: 146, y: 104))
        p.addCurve(to: CGPoint(x: 14, y: 88), control1: CGPoint(x: 106, y: 92), control2: CGPoint(x: 52, y: 80))
        p.addCurve(to: CGPoint(x: 140, y: 144), control1: CGPoint(x: 22, y: 120), control2: CGPoint(x: 78, y: 138))
        p.closeSubpath()
    }

    private static let gagaAlt = Path { p in
        p.move(to: CGPoint(x: 136, y: 158))
        p.addCurve(to: CGPoint(x: 44, y: 206), control1: CGPoint(x: 104, y: 164), control2: CGPoint(x: 66, y: 182))
        p.addCurve(to: CGPoint(x: 160, y: 186), control1: CGPoint(x: 82, y: 216), control2: CGPoint(x: 128, y: 206))
        p.closeSubpath()
    }

    private static let agiz = Path { p in
        p.move(to: CGPoint(x: 162, y: 118))
        p.addLine(to: CGPoint(x: 130, y: 151))
        p.addLine(to: CGPoint(x: 162, y: 180))
        p.closeSubpath()
    }

    private static let gozKapali = Path { p in
        p.move(to: CGPoint(x: 172, y: 130))
        p.addQuadCurve(to: CGPoint(x: 220, y: 130), control: CGPoint(x: 196, y: 152))
    }

    private static let kas = Path { p in
        p.move(to: CGPoint(x: 158, y: 124))
        p.addLine(to: CGPoint(x: 232, y: 108))
        p.addLine(to: CGPoint(x: 226, y: 88))
        p.addLine(to: CGPoint(x: 160, y: 96))
        p.closeSubpath()
    }
}
