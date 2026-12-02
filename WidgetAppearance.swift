import AppKit

extension ThemeColor {
    var appKitColor: NSColor {
        NSColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                green: CGFloat((rgb >> 8) & 255) / 255,
                blue: CGFloat(rgb & 255) / 255, alpha: 1)
    }
}

extension WidgetSettings {
    func displayFont(ofSize size: CGFloat, weight defaultWeight: NSFont.Weight, digits: Bool = false) -> NSFont {
        let weights: [String: NSFont.Weight] = [
            "light": .light, "regular": .regular, "medium": .medium, "semibold": .semibold, "bold": .bold
        ]
        let weight = fontWeight.flatMap { weights[$0] } ?? defaultWeight
        let fixed = type == "command" || type == "network" || type == "metrics" || (type == "clock" && clockStyle == "text")
        let fallback: NSFont = digits
            ? .monospacedDigitSystemFont(ofSize: size, weight: weight)
            : .monospacedSystemFont(ofSize: size, weight: weight)
        guard let family = fontFamily?.trimmed, !family.isEmpty else { return fallback }
        switch family.lowercased() {
        case "auto": return fallback
        case "monospace": return .monospacedSystemFont(ofSize: size, weight: weight)
        case "system":
            if fixed { return fallback }
            return digits ? .monospacedDigitSystemFont(ofSize: size, weight: weight) : .systemFont(ofSize: size, weight: weight)
        default:
            let manager = NSFontManager.shared
            let target = weight.rawValue < 0 ? 3 : weight.rawValue >= 0.4 ? 9 : weight.rawValue >= 0.2 ? 8 : weight.rawValue > 0 ? 6 : 5
            guard let font = manager.font(withFamily: family, traits: [], weight: target, size: size),
                  !fixed || font.isFixedPitch else { return fallback }
            return font
        }
    }
}

@MainActor
final class WidgetSurface: NSView {
    let block = NSView()
    private struct Effect {
        let color: CGColor
        let blur: CGFloat
        let offset: CGFloat
    }

    private let effects: [Effect]
    private var outline: CGPath?
    let padding: CGFloat

    init(decoration: WidgetDecoration, tint: NSColor, fill: NSColor) {
        var effects: [Effect] = []
        var padding: CGFloat = 0
        func addEffect(_ color: NSColor, _ opacity: Double, _ blur: Double, _ offset: Double) {
            guard opacity > 0 else { return }
            effects.append(Effect(color: color.withAlphaComponent(opacity).cgColor, blur: blur, offset: offset))
            padding = max(padding, ceil(blur * 3 + abs(offset) + 2))
        }
        if decoration.effect == .shadow || decoration.effect == .both {
            addEffect(decoration.shadowColor.appKitColor, decoration.shadowOpacity, decoration.shadowBlur, decoration.shadowOffset)
        }
        if decoration.effect == .glow || decoration.effect == .both {
            addEffect(decoration.glowColor?.appKitColor ?? tint, decoration.glowOpacity, decoration.glowBlur, 0)
        }
        self.effects = effects
        self.padding = padding
        super.init(frame: .zero)
        wantsLayer = true
        block.wantsLayer = true
        block.layer?.backgroundColor = fill.cgColor
        block.layer?.masksToBounds = true
        block.layer?.borderWidth = decoration.borderWidth
        block.layer?.borderColor = (decoration.borderColor?.appKitColor ?? tint)
            .withAlphaComponent(decoration.borderOpacity).cgColor
        addSubview(block)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func positionBlock(width: CGFloat, height: CGFloat, radius: CGFloat) {
        block.frame = NSRect(x: padding, y: padding, width: width, height: height)
        block.layer?.cornerRadius = radius
        outline = CGPath(roundedRect: block.frame, cornerWidth: radius, cornerHeight: radius, transform: nil)
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        if let context = NSGraphicsContext.current?.cgContext { drawEffects(in: context) }
    }

    func drawEffects(in context: CGContext) {
        guard let outline, !effects.isEmpty else { return }
        context.saveGState()
        defer { context.restoreGState() }
        // Clip out the widget so the effects never tint translucent backgrounds.
        context.addRect(bounds)
        context.addPath(outline)
        context.clip(using: .evenOdd)
        context.setFillColor(NSColor.black.cgColor)
        for effect in effects {
            context.setShadow(offset: CGSize(width: 0, height: -effect.offset),
                              blur: effect.blur, color: effect.color)
            context.addPath(outline)
            context.fillPath()
        }
    }
}
