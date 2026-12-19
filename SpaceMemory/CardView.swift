import UIKit

// Своя view карты: всё рисуется в draw(_:) через Core Graphics.
final class CardView: UIView {

    var symbol = "" { didSet { setNeedsDisplay() } }
    var isFaceUp = false { didSet { setNeedsDisplay() } }
    var isHinted = false { didSet { setNeedsDisplay() } }

    private static let stars: [(x: CGFloat, y: CGFloat, r: CGFloat)] = [
        (0.20, 0.18, 1.5), (0.78, 0.14, 1.0), (0.52, 0.46, 2.5), (0.28, 0.72, 1.0),
        (0.82, 0.62, 1.5), (0.14, 0.90, 1.0), (0.62, 0.86, 1.2), (0.40, 0.30, 0.8)
    ]

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) не используется")
    }

    override func draw(_ rect: CGRect) {
        let cornerRadius = min(bounds.width, bounds.height) * 0.18
        let shape = UIBezierPath(roundedRect: bounds.insetBy(dx: 2, dy: 2), cornerRadius: cornerRadius)

        if let context = UIGraphicsGetCurrentContext() {
            context.saveGState()
            shape.addClip()
            if isFaceUp {
                SpaceColors.face.setFill()
                shape.fill()
                drawSymbol()
            } else {
                drawBack(in: context)
            }
            context.restoreGState()
        }

        shape.lineWidth = isHinted ? 4 : 1.5
        (isHinted ? SpaceColors.gold : SpaceColors.gold.withAlphaComponent(0.45)).setStroke()
        shape.stroke()
    }

    private func drawSymbol() {
        let fontSize = min(bounds.width, bounds.height) * 0.5
        let text = NSAttributedString(string: symbol, attributes: [
            .font: UIFont.systemFont(ofSize: fontSize, weight: .bold),
            .foregroundColor: SpaceColors.backBottom
        ])
        let size = text.size()
        text.draw(at: CGPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2))
    }

    private func drawBack(in context: CGContext) {
        let colors = [SpaceColors.backTop.cgColor, SpaceColors.backBottom.cgColor] as CFArray
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
            context.drawLinearGradient(gradient,
                                       start: CGPoint(x: bounds.minX, y: bounds.minY),
                                       end: CGPoint(x: bounds.maxX, y: bounds.maxY),
                                       options: [])
        }
        UIColor.white.withAlphaComponent(0.85).setFill()
        for star in CardView.stars {
            let center = CGPoint(x: bounds.width * star.x, y: bounds.height * star.y)
            UIBezierPath(ovalIn: CGRect(x: center.x - star.r, y: center.y - star.r,
                                        width: star.r * 2, height: star.r * 2)).fill()
        }
    }
}
