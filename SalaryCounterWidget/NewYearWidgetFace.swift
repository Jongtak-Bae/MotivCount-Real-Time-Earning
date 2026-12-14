import SwiftUI

struct NewYearWidgetFace: View {
    let currencySymbol: String
    let wholeAmount: String
    let decimalAmount: String
    let isDayOff: Bool
    let isFinished: Bool
    let textColor: Color

    @Environment(\.locale) private var locale

    private let brushFont = "MaShanZheng-Regular"

    var body: some View {
        GeometryReader { geometry in
            // Artwork positions use the 158-point Figma canvas.
            let side = min(geometry.size.width, geometry.size.height)
            let scale = side / 158

            ZStack(alignment: .topLeading) {
                if isDayOff {
                    dayOff(scale: scale)
                } else {
                    if isFinished {
                        artwork("firework-l", frame: CGRect(x: 100, y: 10, width: 48, height: 56.4), scale: scale)
                        artwork("firework-s", frame: CGRect(x: 7, y: 13, width: 32.5, height: 40.9), scale: scale)
                        artwork("star-l", frame: CGRect(x: 16, y: 111, width: 16, height: 16), scale: scale)
                        artwork("star-s", frame: CGRect(x: 128, y: 109, width: 10, height: 11), scale: scale)
                    }

                    artwork("lanten", frame: CGRect(x: 24, y: 0, width: 106, height: 139), scale: scale)
                    earnings(scale: scale)
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func earnings(scale: CGFloat) -> some View {
        ZStack {
            Text(verbatim: currencySymbol)
                .font(.custom(brushFont, fixedSize: 12.48 * scale))
                .frame(width: 13 * scale)
                .position(x: 35.5 * scale, y: 77.5 * scale)

            Text(verbatim: wholeAmount)
                .font(.custom(brushFont, fixedSize: 31.2 * scale))
                .frame(width: 63 * scale)
                .position(x: 77 * scale, y: 77.5 * scale)

            Text(verbatim: decimalAmount)
                .font(.custom(brushFont, fixedSize: 13.14 * scale))
                .frame(width: 21 * scale)
                .position(x: 118 * scale, y: 77.5 * scale)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.2)
        .foregroundStyle(Color(hex: 0xFBD58A))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: currencySymbol + wholeAmount + decimalAmount))
    }

    private func dayOff(scale: CGFloat) -> some View {
        let isChinese = locale.language.languageCode?.identifier == "zh"

        return ZStack {
            if isChinese {
                Text(verbatim: "不上班")
                    .position(x: 79 * scale, y: 48 * scale)
                Text(verbatim: "快乐")
                    .position(x: 61 * scale, y: 109 * scale)
                artwork("lanten-s", frame: CGRect(x: 111.3, y: 98, width: 13, height: 19.6), scale: scale)
            } else {
                Text(verbatim: "Happy")
                    .frame(width: 126 * scale, alignment: .leading)
                    .position(x: 80 * scale, y: 50 * scale)
                Text(verbatim: "Dayoff")
                    .frame(width: 126 * scale, alignment: .leading)
                    .position(x: 82 * scale, y: 98 * scale)
                artwork("lanten-s", frame: CGRect(x: 127.6, y: 44, width: 13, height: 19.6), scale: scale)
            }
        }
        .font(.custom(isChinese ? brushFont : "Pacifico-Regular", fixedSize: 36 * scale))
        .tracking(1.08 * scale)
        .lineLimit(1)
        .foregroundStyle(textColor)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: isChinese ? "不上班快乐" : "Happy Day Off"))
    }

    private func artwork(_ name: String, frame: CGRect, scale: CGFloat) -> some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(width: frame.width * scale, height: frame.height * scale)
            .position(x: frame.midX * scale, y: frame.midY * scale)
            .accessibilityHidden(true)
    }
}

#Preview("New Year - In Progress", traits: .sizeThatFitsLayout) {
    newYearPreview(wholeAmount: "12")
}

#Preview("New Year - Finished", traits: .sizeThatFitsLayout) {
    newYearPreview(wholeAmount: "243", isFinished: true)
}

#Preview("New Year - Day Off (Chinese)", traits: .sizeThatFitsLayout) {
    newYearPreview(isDayOff: true)
        .environment(\.locale, Locale(identifier: "zh-Hans"))
}

#Preview("New Year - Day Off (English)", traits: .sizeThatFitsLayout) {
    newYearPreview(isDayOff: true)
        .environment(\.locale, Locale(identifier: "en"))
}

private func newYearPreview(wholeAmount: String = "0", isDayOff: Bool = false, isFinished: Bool = false) -> some View {
    let theme = WidgetTheme.defaultTheme(for: "newYear").colors(for: "newYear")

    return NewYearWidgetFace(
        currencySymbol: "$",
        wholeAmount: wholeAmount,
        decimalAmount: ".98",
        isDayOff: isDayOff,
        isFinished: isFinished,
        textColor: theme.textPrimary
    )
    .frame(width: 158, height: 158)
    .background(theme.backgroundView())
    .clipShape(RoundedRectangle(cornerRadius: 21))
}
