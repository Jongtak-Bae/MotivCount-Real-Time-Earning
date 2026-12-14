import SwiftUI
import UIKit

struct ChristmasWidgetFace: View {
    let currencySymbol: String
    let wholeAmount: String
    let decimalAmount: String
    let isDayOff: Bool
    let isFinished: Bool
    let textColor: Color

    private let fontName = "Lobster-Regular"
    private let tilt = -7.0

    var body: some View {
        GeometryReader { geometry in
            // Positions and font sizes are expressed on Figma's 158-point square.
            let side = min(geometry.size.width, geometry.size.height)
            let scale = side / 158

            ZStack(alignment: .topLeading) {
                if isDayOff {
                    dayOff(scale: scale)
                } else {
                    if isFinished {
                        decoration("branch-up", width: 119 * scale)
                            .position(x: 72.5 * scale, y: 31 * scale)
                        decoration("branch-down", width: 124 * scale)
                            .position(x: 82 * scale, y: 127 * scale)
                    }

                    amount(scale: scale)
                        .position(x: (isFinished ? 74 : 77) * scale, y: (isFinished ? 76 : 82) * scale)
                }
            }
            .foregroundStyle(textColor)
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func amount(scale: CGFloat) -> some View {
        let wholeFont = UIFont(name: fontName, size: 43.27) ?? .systemFont(ofSize: 43.27)
        let decimalFont = UIFont.systemFont(ofSize: 14.64, weight: .bold)
        let wholeWidth = ("\(currencySymbol)\(wholeAmount)" as NSString).size(withAttributes: [.font: wholeFont]).width
        let decimalWidth = (decimalAmount as NSString).size(withAttributes: [.font: decimalFont]).width
        // Keep the hat and the type in proportion when the amount needs to shrink.
        let amountScale = scale * min(1, 125 / (wholeWidth + decimalWidth + 3))

        return HStack(alignment: .lastTextBaseline, spacing: 0) {
            Text(verbatim: currencySymbol + String(wholeAmount.dropLast()))

            Text(verbatim: String(wholeAmount.suffix(1)))
                .overlay(alignment: .top) {
                    decoration("santa-hat", width: 36 * amountScale)
                        .rotationEffect(.degrees(-tilt))
                        .offset(x: 5 * amountScale, y: -5 * amountScale)
                }

            Text(verbatim: decimalAmount)
                .font(.system(size: 14.64 * amountScale, weight: .bold, design: .serif).italic())
                .padding(.leading, 2 * amountScale)
                .offset(y: -4 * amountScale)
        }
        .font(.custom(fontName, fixedSize: 43.27 * amountScale))
        .fixedSize()
        .rotationEffect(.degrees(tilt))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: currencySymbol + wholeAmount + decimalAmount))
    }

    private func dayOff(scale: CGFloat) -> some View {
        ZStack {
            Text("Day\nOff", comment: "Christmas widget day-off message on two lines")
                .font(.custom(fontName, fixedSize: 34.74 * scale))
                .multilineTextAlignment(.center)
                .fixedSize()
                .rotationEffect(.degrees(tilt))
                .position(x: 76 * scale, y: 82 * scale)
                .accessibilityLabel(Text("Day Off"))

            decoration("leaf", width: 22.76 * scale)
                .position(x: 38.38 * scale, y: 45.08 * scale)
            decoration("cherry", width: 15.85 * scale)
                .position(x: 114.93 * scale, y: 102.81 * scale)
            decoration("santa-hat", width: 36 * scale)
                .position(x: 100.94 * scale, y: 45.49 * scale)
        }
    }

    private func decoration(_ asset: String, width: CGFloat) -> some View {
        Image(asset)
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .accessibilityHidden(true)
    }
}

#Preview("Christmas - In Progress", traits: .sizeThatFitsLayout) {
    christmasPreview(wholeAmount: "12")
}

#Preview("Christmas - Finished", traits: .sizeThatFitsLayout) {
    christmasPreview(wholeAmount: "831", isFinished: true)
}

#Preview("Christmas - Day Off", traits: .sizeThatFitsLayout) {
    christmasPreview(isDayOff: true)
}

private func christmasPreview(wholeAmount: String = "0", isDayOff: Bool = false, isFinished: Bool = false) -> some View {
    let theme = WidgetTheme.defaultTheme(for: "Christmas").colors(for: "Christmas")

    return ChristmasWidgetFace(
        currencySymbol: "$",
        wholeAmount: wholeAmount,
        decimalAmount: ".34",
        isDayOff: isDayOff,
        isFinished: isFinished,
        textColor: theme.textPrimary
    )
    .frame(width: 158, height: 158)
    .background(theme.backgroundView())
    .clipShape(RoundedRectangle(cornerRadius: 21))
}
