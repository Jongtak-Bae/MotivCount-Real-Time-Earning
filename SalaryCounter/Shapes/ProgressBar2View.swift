import SwiftUI

// MARK: - Indicator Type
enum ProgressBarIndicator {
    case circle(strokeColor: Color, fillColor: Color, size: CGFloat)
    case arrow(color: Color, size: CGFloat)
    case none
}

// MARK: - Unified Progress Bar
struct ProgressBar2: View {
    var width: CGFloat
    var progress: CGFloat // Value between 0 and 1
    var backgroundHeight: CGFloat = 2
    var progressHeight: CGFloat = 4
    var backgroundColor: Color = Color.white.opacity(0.2)
    var progressColor: Color = .white
    var indicator: ProgressBarIndicator = .circle(strokeColor: .white, fillColor: Color(hex: 0xFFA487), size: 5)
    var enableAnimation: Bool = true

    var body: some View {
        ZStack(alignment: .leading) {
            // Background bar
            Rectangle()
                .frame(width: width, height: backgroundHeight)
                .foregroundColor(backgroundColor)
                .cornerRadius(10)

            // Foreground bar (progress)
            if progress > 0 {
                Rectangle()
                    .frame(width: max(progress * width, 0), height: progressHeight)
                    .cornerRadius(10)
                    .foregroundColor(progressColor)
                    .animation(enableAnimation ? .linear : nil, value: progress)
            }

            // Indicator at the end
            if progress > 0 {
                indicatorView
                    .offset(x: max(progress * width - indicatorOffset, 0))
                    .animation(enableAnimation ? .linear : nil, value: progress)
            }
        }
        .transaction { transaction in
            if !enableAnimation {
                transaction.animation = nil
            }
        }
    }

    @ViewBuilder
    private var indicatorView: some View {
        switch indicator {
        case .circle(let strokeColor, let fillColor, let size):
            Circle()
                .stroke(strokeColor, lineWidth: 5)
                .fill(fillColor)
                .frame(width: size, height: size)
                .foregroundColor(strokeColor)

        case .arrow(let color, let size):
            Image(systemName: "arrowtriangle.right.fill")
                .font(.system(size: size))
                .foregroundColor(color)

        case .none:
            EmptyView()
        }
    }

    private var indicatorOffset: CGFloat {
        switch indicator {
        case .circle(_, _, let size):
            return size / 2
        case .arrow(_, let size):
            return size / 2
        case .none:
            return 0
        }
    }
}


#Preview {
    ProgressBar2(width: 75, progress: 0.5)
        .preferredColorScheme(.dark)
}

