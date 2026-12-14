//
//  SalaryCounterWidgetView.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-25.
//

import SwiftUI
import WidgetKit
import TrapezoidShapes

// MARK: - Static Cents View (Shows actual earned cents)
struct AnimatedCentsView: View {
    let dollarAmount: Int
    let baseCents: Int
    let startTime: Date
    let endTime: Date
    let isOff: Bool
    let font: Font
    let fontWeight: Font.Weight
    let foregroundColor: Color
    let currencySymbol: String

    var body: some View {
        // Widget shows actual earned cents
        // TimerSecondsExtractor commented out

        (Text(currencySymbol)
            .font(font)
            .fontWeight(fontWeight)
            .foregroundColor(foregroundColor)
        + Text("\(dollarAmount).")
            .font(font)
            .fontWeight(fontWeight)
            .foregroundColor(foregroundColor)
        + Text(String(format: "%02d", baseCents))
            .font(font)
            .fontWeight(fontWeight)
            .foregroundColor(foregroundColor))
        .minimumScaleFactor(0.5)
        .lineLimit(1)
    }
}

// MARK: - Timer Seconds Extractor
 struct TimerSecondsExtractor: View {
     let font: Font
     let fontWeight: Font.Weight
     let foregroundColor: Color

     var body: some View {
         let size: CGFloat = 40
         
         ZStack{
             Text(Date(),style: .timer)
                     .font(font)
                     .fontWeight(fontWeight)
                     .foregroundColor(foregroundColor)
                     .monospacedDigit()
                     .frame(width: size * 9, height: size)
                     .multilineTextAlignment(.trailing)
                     .offset(x: -size * 4)
         }
         .frame(width: 40, height: 40)
         .clipped()
         
        
         
                 
         }
     
 }

// MARK: - Salary Counter Widget View
struct SalaryCounterWidgetView: View,Identifiable {

    var entry: SalaryCounterWidgetEntry
    var id = UUID()

    // MARK: - Scaled Metrics for Responsive Sizing
    @ScaledMetric(relativeTo: .body) var dotSize: CGFloat = 12
    @ScaledMetric(relativeTo: .body) var gameIconSize: CGFloat = 31
    @ScaledMetric(relativeTo: .body) var gameButton1Size: CGFloat = 17
    @ScaledMetric(relativeTo: .body) var gameButton2Size: CGFloat = 18
    @ScaledMetric(relativeTo: .body) var progressBarWidth: CGFloat = 75
    @ScaledMetric(relativeTo: .body) var progressBarWidthSmall: CGFloat = 60
    @ScaledMetric(relativeTo: .caption) var decorativeBarWidth: CGFloat = 15
    @ScaledMetric(relativeTo: .caption) var decorativeBarHeight: CGFloat = 3


    // MARK: - Body
    var body: some View {
        VStack {
            switch entry.widgetFace.id {
            case "Progress Ring":
                progressRingView()
            case "Money Money":
                moneyMoneyView()
            case "Progress Dot":
                progressDotView()
            case "Progress Circle":
                progressCircleView()
            case "Progress Bar Glass":
                progressBarGlassView()
            case "Progress Bar":
                progressBarView()
            case "Gold Coin":
                goldCoinView()
            case "Dollars":
                dollarsView()
            case "Vintage":
                vintageView()
            case "Game Life":
                gameLifeView()
            case "CLI":
                cliView()
            case "Digi Pet":
                digiPetView()
            case "Scale":
                scaleView()
            case "Calculator":
                calculatorView()
            case "Radio":
                radioView()
            case "Minimal":
                minimalView()
            case "FIFA26 USA":
                fifa26USAView()
            case "FIFA26 CA":
                fifa26CAView()
            case "FIFA26 ARG":
                fifa26ARGView()
            case "FIFA26 GER":
                fifa26GERView()
            case "FIFA26 ITA":
                fifa26ITAView()
            case "Christmas":
                ChristmasWidgetFace(
                    currencySymbol: localCurrencySymbol ?? "$",
                    wholeAmount: currentEarnedInt,
                    decimalAmount: ".\(currentEarnedDecimal)",
                    isDayOff: entry.isOff,
                    isFinished: entry.showCongratulations,
                    textColor: getThemeColors().textPrimary
                )
            case "newYear":
                NewYearWidgetFace(
                    currencySymbol: localCurrencySymbol ?? "$",
                    wholeAmount: currentEarnedInt,
                    decimalAmount: ".\(currentEarnedDecimal)",
                    isDayOff: entry.isOff,
                    isFinished: entry.showCongratulations,
                    textColor: getThemeColors().textPrimary
                )

            default:
                progressRingView()
            }
        }


    }

    // MARK: - Helper Functions
    /// Retrieves theme colors for the current widget
    private func getThemeColors() -> WidgetThemeColors {
        let widgetName = entry.widgetFace.id

        // If forceDefaultTheme is true, always use the first theme
        if entry.forceDefaultTheme {
            return WidgetTheme.theme1.colors(for: widgetName)
        }

        // Check if user has selected a theme
        if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetName)"),
           let theme = WidgetTheme(rawValue: themeRawValue) {
            return theme.colors(for: widgetName)
        }

        // No theme selected - return default theme colors
        let defaultTheme = WidgetTheme.defaultTheme(for: widgetName)
        return defaultTheme.colors(for: widgetName)
    }

  

    // MARK: - Progress Ring View
    @ViewBuilder
    private func progressRingView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack(spacing: 4) {
                if !entry.isOff {
                    if entry.showCongratulations {
                        progressRingCongratulationsView(themeColors: themeColors)
                    } else {
                        progressRingInProgressView(themeColors: themeColors)
                    }
                } else {
                    progressRingOffDayView(themeColors: themeColors)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func progressRingInProgressView(themeColors: WidgetThemeColors) -> some View {
        GeometryReader { geo in
            VStack{
                Spacer()
                Text(NSLocalizedString("You have earned", comment: ""))
                    .font(.subheadline)
                    .foregroundColor(themeColors.textSecondary)

                earnedTextView(font: .system(size: geo.size.width * 0.2), textColor: themeColors.textPrimary)
                    .padding(.bottom,-2)

                progressRing(ringColor: themeColors.ringColor, trackColor: themeColors.trackColor)
            }
            .frame(width: geo.size.width, height: geo.size.height)
           
        }
        
       
    }
        

    @ViewBuilder
    private func progressRingCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func progressRingOffDayView(themeColors: WidgetThemeColors) -> some View {
        ZStack {
            Text(NSLocalizedString("Off Day", comment: ""))
                .foregroundColor(themeColors.textSecondary)
                .font(.title2)
                .fontWeight(.semibold)
                .offset(y: -10)
            Circle()
                .stroke(themeColors.textSecondary.opacity(0.3), lineWidth: 5)
            Image(systemName: "face.smiling.inverse")
                .foregroundColor(themeColors.textSecondary)
                .offset(y: 24)
        }
        .padding()
    }

    // MARK: - Money Money View
    @ViewBuilder
    private func moneyMoneyView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geo in
            VStack {
                if !entry.isOff {
                    if entry.showCongratulations {
                        moneyMoneyCongratulationsView(themeColors: themeColors)
                    } else {
                        moneyMoneyInProgressView(themeColors: themeColors)
                    }
                } else {
                    moneyMoneyOffDayView(themeColors: themeColors)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    @ViewBuilder
    private func moneyMoneyInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("You have earned", comment: ""))
                .foregroundColor(themeColors.textSecondary)
                .font(.caption)

            earnedTextView(font: .title, textColor: themeColors.textPrimary)
                .padding(.bottom, 8)

            moneyMoneyEmojiGrid()
        }
    }

    @ViewBuilder
    private func moneyMoneyCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func moneyMoneyOffDayView(themeColors: WidgetThemeColors) -> some View {
        offdayView(textColor: themeColors.textSecondary)
    }

    @ViewBuilder
    private func moneyMoneyEmojiGrid() -> some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 0) {
            ForEach(0..<2) { row in
                GridRow {
                    ForEach(0..<4) { col in
                        let index = row * 4 + col
                        Text("💵")
                            .font(.title2)
                            .opacity(index < Int((entry.progress * 8).rounded()) ? 1.0 : 0.2)
                    }
                }
            }
        }
    }

    // MARK: - Progress Dot View
    @ViewBuilder
    private func progressDotView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack {
                if !entry.isOff {
                    if entry.showCongratulations {
                        progressDotCongratulationsView(themeColors: themeColors)
                    } else {
                        progressDotInProgressView(themeColors: themeColors)
                    }
                } else {
                    progressDotOffDayView(themeColors: themeColors)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func progressDotInProgressView(themeColors: WidgetThemeColors) -> some View {
        let dotColor = themeColors.dotColor ?? .white
        GeometryReader { geo in
            VStack{
                Spacer()
                Text(NSLocalizedString("You have earned", comment: ""))
                    .font(.subheadline)
                    .foregroundColor(themeColors.textSecondary)
                
                earnedTextView(font: .system(size: geo.size.width * 0.2), textColor: themeColors.textPrimary)
                
                Grid(horizontalSpacing: 6, verticalSpacing: 12) {
                    ForEach(0..<2, id: \.self) { row in
                        GridRow {
                            ForEach(0..<6, id: \.self) { col in
                                let index = row * 6 + col
                                Circle()
                                    .foregroundColor(index < Int(entry.progress * 12.rounded()) ? dotColor : dotColor.opacity(0.2))
                                    .frame(width: dotSize, height: dotSize)
                            }
                        }
                    }
                }
                .padding(.bottom, 20)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            }
            
       

        
    }

    @ViewBuilder
    private func progressDotCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func progressDotOffDayView(themeColors: WidgetThemeColors) -> some View {
        let dotColor = themeColors.dotColor ?? .white

        VStack(spacing: 12) {
            Spacer()
            Text(NSLocalizedString("Off Day", comment: ""))
                .foregroundColor(themeColors.textSecondary)
                .fontWeight(.semibold)
            SimleDot(dotColor: dotColor.opacity(0.2))
        }
        .padding(.bottom)
    }

    // MARK: - Progress Circle View
    @ViewBuilder
    private func progressCircleView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack {
                if !entry.isOff {
                    if entry.showCongratulations {
                        progressCircleCongratulationsView(themeColors: themeColors)
                    } else {
                        progressCircleInProgressView(themeColors: themeColors)
                    }
                } else {
                    progressCircleOffDayView(themeColors: themeColors)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func progressCircleInProgressView(themeColors: WidgetThemeColors) -> some View {
        let ringColor = themeColors.ringColor ?? Color.blue
        let trackColor = themeColors.trackColor ?? Color.blue.opacity(0.2)

        GeometryReader { geo in
            ZStack {
                // Full circular track (background)
                Circle()
                    .stroke(trackColor, lineWidth: 4)
                    .frame(width: geo.size.width * 0.9, height: geo.size.width * 0.9)

                // Full circular progress
                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: geo.size.width * 0.9, height: geo.size.width * 0.9)
                    .rotationEffect(.degrees(-90))

                // Center content
                VStack(spacing: 4) {
                    Text(NSLocalizedString("Earning...", comment: ""))
                        .font(.system(size: geo.size.width * 0.09))
                        .foregroundColor(themeColors.textSecondary)

                    earnedTextView(font: .system(size: geo.size.width * 0.18, weight: .medium), textColor: themeColors.textPrimary)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    @ViewBuilder
    private func progressCircleCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func progressCircleOffDayView(themeColors: WidgetThemeColors) -> some View {
        let trackColor = themeColors.trackColor ?? Color.gray.opacity(0.2)

        GeometryReader { geo in
            ZStack {
                // Full circular track only
                Circle()
                    .stroke(trackColor, lineWidth: 4)
                    .frame(width: geo.size.width * 0.9, height: geo.size.width * 0.9)

                // Center content
                VStack(spacing: 8) {
                    Image(systemName: "face.smiling.inverse")
                        .font(.system(size: geo.size.width * 0.15))
                        .foregroundColor(themeColors.textSecondary)

                    Text(NSLocalizedString("Off Day", comment: ""))
                        .font(.system(size: geo.size.width * 0.12, weight: .semibold))
                        .foregroundColor(themeColors.textSecondary)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    // MARK: - Progress Bar Glass View
    @ViewBuilder
    private func progressBarGlassView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack {
                if !entry.isOff {
                    if entry.showCongratulations {
                        progressBarGlassCongratulationsView(themeColors: themeColors, geometry: geometry)
                    } else {
                        progressBarGlassInProgressView(themeColors: themeColors, geometry: geometry)
                    }
                } else {
                    progressBarGlassOffDayView(themeColors: themeColors, geometry: geometry)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func progressBarGlassInProgressView(themeColors: WidgetThemeColors, geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Time remaining at top
            HStack(spacing: 2) {
                Spacer()
                let timeRemaining = entry.endTime.timeIntervalSince(Date())
                let hours = Int(timeRemaining) / 3600
                let minutes = (Int(timeRemaining) % 3600) / 60
                
                Text(String(format: "%dH%02dM", hours, minutes))
                    .font(.system(size: geometry.size.width * 0.08, weight: .regular, design: .rounded))
                    .foregroundColor(themeColors.textPrimary)

                Image(systemName: "figure.walk")
                    .font(.system(size: geometry.size.width * 0.07))
                    .foregroundColor(themeColors.textPrimary)
            }
            .padding(.top, 24)
            .padding(.trailing, 12)


            // Currency and amount in center
            VStack(alignment: .leading, spacing: -geometry.size.width * 0.15) {
                Text(localCurrencySymbol ?? "$")
                    .font(.system(size: geometry.size.width * 0.22, weight: .semibold, design: .rounded))
                    .foregroundColor(themeColors.textSecondary)
                    .opacity(0.5)

                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    let dollarAmount = Int(entry.currentEarned)
                    let centsAmount = Int((entry.currentEarned - Double(dollarAmount)) * 100)

                    Text("\(dollarAmount)")
                        .font(.system(size: geometry.size.width * 0.3, weight: .semibold, design: .rounded))
                        .foregroundColor(themeColors.textPrimary)
                        .monospacedDigit()

                    Text(".\(String(format: "%02d", centsAmount))")
                        .font(.system(size: geometry.size.width * 0.2, weight: .semibold, design: .rounded))
                        .foregroundColor(themeColors.textSecondary)
                        .opacity(0.5)
                        .monospacedDigit()
                }
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            }
            .padding(.leading, 12)
            .padding(.trailing, 8)

            // Glass progress bar at bottom
            ZStack(alignment: .leading) {
                // Background bar with shadow (creating depth)
                RoundedRectangle(cornerRadius: 8)
                    .foregroundStyle(
                        Color.white.opacity(0.5)
                            .shadow(.inner(color: .white, radius: 0, x: 0, y: 1))
                            .shadow(.inner(color: .white, radius: 0, x: 0, y: -1))
                    )
                    .frame(width: geometry.size.width * 0.85, height: geometry.size.height * 0.25)
                    .shadow(color: Color(hex: 0x5493C3).opacity(0.5), radius: 5, x: 0, y: 4)

                // Progress fill with MANUAL glass effect (works in widgets!)
                RoundedRectangle(cornerRadius: 8)
                    .fill(.ultraThinMaterial)
                    .opacity(0.5)
               
                    .overlay(
                        ZStack{
                           
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        colors: themeColors.progressGradient ?? [Color.blue.opacity(0.6)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            // White border for glass effect
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.white.opacity(0.17), lineWidth: 1)
                        }
                       
                    )
                    .frame(width: max(4, ((geometry.size.width * 0.85) - 2) * CGFloat(entry.progress)), height: geometry.size.height * 0.24)
                    .padding(.leading, 1)

                // Fish icon at the end (hidden when progress bar is too narrow)
                let barWidth = geometry.size.width * 0.85 * entry.progress
                let fishSize = geometry.size.width * 0.06
                if barWidth > fishSize * 2 {
                    Image(systemName: "fish.fill")
                        .font(.system(size: fishSize, weight: .thin))
                        .foregroundColor(Color.white.opacity(0.8))
                        .offset(x: geometry.size.width * 0.85 * entry.progress - geometry.size.width * 0.1)
                }
            }
            //.padding(.bottom, geometry.size.height * 0.01)
            .offset(y: -geometry.size.width * 0.1)
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
    }

    @ViewBuilder
    private func progressBarGlassCongratulationsView(themeColors: WidgetThemeColors, geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            Spacer()

            // Currency and amount in center
            VStack(alignment: .leading, spacing: -geometry.size.height * 0.15) {
                HStack(spacing: 4) {
                    Text(localCurrencySymbol ?? "$")
                        .font(.system(size: geometry.size.width * 0.22, weight: .semibold, design: .rounded))
                        .foregroundColor(themeColors.textSecondary)
                        .opacity(0.5)

                    Image(systemName: "figure.walk")
                        .font(.system(size: geometry.size.width * 0.12))
                        .foregroundColor(themeColors.textPrimary)
                }

                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    let dollarAmount = Int(entry.currentEarned)
                    let centsAmount = Int((entry.currentEarned - Double(dollarAmount)) * 100)

                    Text("\(dollarAmount)")
                        .font(.system(size: geometry.size.width * 0.3, weight: .semibold, design: .rounded))
                        .foregroundColor(themeColors.textPrimary)
                        .monospacedDigit()

                    Text(".\(String(format: "%02d", centsAmount))")
                        .font(.system(size: geometry.size.width * 0.2, weight: .semibold, design: .rounded))
                        .foregroundColor(themeColors.textSecondary)
                        .opacity(0.5)
                        .monospacedDigit()
                }
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            }
            .padding(.leading, 12)
            .padding(.trailing, 8)

           

            // Checkmark in glass circle
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: themeColors.progressGradient ?? [Color.blue.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                    )
                    .frame(width: geometry.size.height * 0.25, height: geometry.size.height * 0.25)

                Image(systemName: "checkmark")
                    .font(.system(size: geometry.size.width * 0.12, weight: .medium))
                    .foregroundColor(Color.white)
            }
            .offset(x: geometry.size.width * 0.3, y: -geometry.size.width * 0.1)
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
    }

    @ViewBuilder
    private func progressBarGlassOffDayView(themeColors: WidgetThemeColors, geometry: GeometryProxy) -> some View {
        VStack(spacing: geometry.size.height * 0.1) {
            Spacer()

            // "Stay Hungry Stay Foolish" text
            VStack(alignment: .leading, spacing: 2) {
                Text(NSLocalizedString("Stay Hungry", comment: ""))
                    .font(.system(size: geometry.size.width * 0.11, weight: .semibold, design: .rounded))
                    .foregroundColor(themeColors.textSecondary)
                    
                Text(NSLocalizedString("Stay Foolish", comment: ""))
                    .font(.system(size: geometry.size.width * 0.11, weight: .semibold, design: .rounded))
                    .foregroundColor(themeColors.textSecondary)
                  
            }
            .padding(.horizontal)
            .frame(width: geometry.size.width, alignment: .leading)
            .padding(.top,24)
            

            Spacer()

            // Sun icon in glass circle
            ZStack {
//                Circle()
//                    .fill(
//                        LinearGradient(
//                            colors: themeColors.progressGradient ?? [Color.blue.opacity(0.6)],
//                            startPoint: .top,
//                            endPoint: .bottom
//                        )
//                    )
//                    .overlay(
//                        Circle()
//                            .stroke(Color.white.opacity(0.17), lineWidth: 1)
//                    )
//                    .frame(width: geometry.size.height * 0.25, height: geometry.size.height * 0.25)
//                    .opacity(0.3)

                Image(systemName: "sun.min.fill")
                    .font(.system(size: geometry.size.width * 0.4))
                    .foregroundColor(themeColors.textPrimary)
                    .opacity(0.3)
            }
            .offset(x: geometry.size.width * 0.2, y: -geometry.size.height * 0.2)
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
    }

    // MARK: - Progress Bar View
    @ViewBuilder
    private func progressBarView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack(alignment: .leading) {
                if !entry.isOff {
                    if entry.showCongratulations {
                        progressBarCongratulationsView(themeColors: themeColors)
                    } else {
                        progressBarInProgressView(themeColors: themeColors)
                    }
                } else {
                    progressBarOffDayView(themeColors: themeColors)
                }
            }
            .padding(10)
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func progressBarInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Earned")
                .font(.system(size: 13, weight: .regular, design: .default).width(.condensed))
                .foregroundColor(themeColors.textSecondary)

            Spacer().frame(height: 4)


            Text("\(localCurrencySymbol ?? "$")\(String(format: "%.2f", entry.currentEarned))")
                .font(.system(size: 36, weight: .semibold, design: .default).width(.condensed))
                .foregroundColor(themeColors.textPrimary)
                .contentTransition(.identity)
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            

            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .font(.system(size: 10, weight: .regular, design: .default))
                    .foregroundColor(themeColors.textSecondary)
                Spacer()
                Text(convertHourToString(time: entry.endTime))
                    .font(.system(size: 10, weight: .regular, design: .default))
                    .foregroundColor(themeColors.textSecondary)
            }

        

            ProgressBar(
                progress: entry.progress,
                progressColor: themeColors.progressColor ?? Color(hex: 0xC0F529),
                progressGradient: themeColors.progressGradient
            )
            .frame(height: 44)
        }
    }
//progressBar Congratulations View
    @ViewBuilder
    private func progressBarCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Today Earned")
                .font(.system(size: 14, weight: .medium, design: .default).width(.condensed))
                .foregroundColor(themeColors.textSecondary)


            Text("\(localCurrencySymbol ?? "$")\(String(format: "%.2f", entry.currentEarned))")
                .font(.system(size: 38, weight: .semibold, design: .default).width(.condensed))
                .foregroundColor(themeColors.textPrimary)
                .contentTransition(.identity)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text("\(convertHourToString(time: entry.startTime)) —— \(convertHourToString(time: entry.endTime))")
                .font(.system(size: 11, weight: .regular, design: .default).width(.condensed))
                .foregroundColor(themeColors.textSecondary)
          

            HStack {
               

                Spacer()

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(
                        themeColors.progressGradient != nil && themeColors.progressGradient!.count >= 2
                            ? AnyShapeStyle(LinearGradient(
                                colors: themeColors.progressGradient!,
                                startPoint: .bottomTrailing,
                                endPoint: .topLeading
                            ))
                            : AnyShapeStyle(themeColors.progressColor ?? Color(hex: 0xC0F529))
                    )
            }
        }
    }
    //progressBar OffDay View
    @ViewBuilder
    private func progressBarOffDayView(themeColors: WidgetThemeColors) -> some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Text("NO WORK TODAY")
                    .font(.system(size: 24, weight: .bold, design: .default).width(.condensed))
                    .foregroundColor(themeColors.textPrimary)

              

               Image(systemName: "figure.dance")
                    .font(.system(size: 24))
                    .offset(x:30, y:15)
                    .foregroundColor(themeColors.textPrimary)
            }
            .padding()

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Gold Coin View
    @ViewBuilder
    private func goldCoinView() -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                VStack {
                    Spacer()
                    goldCoinImageView(geometry: geometry)
                }

                if !entry.isOff {
                    if entry.showCongratulations {
                        goldCoinCongratulationsView()
                    } else {
                        goldCoinInProgressView()
                    }
                } else {
                    goldCoinOffDayView()
                }
            }
        }
    }

    @ViewBuilder
    private func goldCoinInProgressView() -> some View {
        VStack(alignment: .leading) {
            earnedTextView(font: .title, textColor: .white)
            ProgressBar2(width: progressBarWidth, progress: entry.progress)
            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption2)
                Spacer()
                Text(convertHourToString(time: entry.endTime))
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption2)
            }
            .frame(width: progressBarWidth)
        }
        .padding()
    }

    @ViewBuilder
    private func goldCoinCongratulationsView() -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Today you earned", comment: ""))
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .title2,
                fontWeight: .bold,
                foregroundColor: .white,
                currencySymbol: localCurrencySymbol ?? "$",
            )
        }
        .padding()
        .foregroundColor(.white)
    }

    @ViewBuilder
    private func goldCoinOffDayView() -> some View {
        Text(NSLocalizedString("Enjoy your day off :)", comment: ""))
            .foregroundColor(.white)
            .fontWeight(.medium)
            .padding()
            .padding(.top)
    }
    
    //MARK: -  Dollars View
    @ViewBuilder
    private func dollarsView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack {
                if !entry.isOff {
                    if entry.showCongratulations {
                        dollarsCongratulationsView(themeColors: themeColors)
                    } else {
                        dollarsInProgressView(themeColors: themeColors)
                    }
                } else {
                    dollarsOffDayView()
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func dollarsInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(spacing: 4) {
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .title,
                fontWeight: .bold,
                foregroundColor: themeColors.textPrimary,
                currencySymbol: localCurrencySymbol ?? "$",
            )
            .padding(.top)

            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .foregroundColor(themeColors.textSecondary)
                    .font(.caption2)
                ProgressBar2(width: progressBarWidthSmall, progress: entry.progress)
                Text(convertHourToString(time: entry.endTime))
                    .foregroundColor(themeColors.textSecondary)
                    .font(.caption2)
            }

            Spacer()

            if entry.progress < 0.5 {
                Image("widget-face-dollars-0")
            } else {
                Image("widget-face-dollars-1")
            }
        }
    }

    @ViewBuilder
    private func dollarsCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        Image("widget-face-dollars-congrats")
        Text("Total earned")
            .foregroundStyle(themeColors.textSecondary)
        AnimatedCentsView(
            dollarAmount: Int(entry.currentEarned),
            baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
            startTime: entry.startTime,
            endTime: entry.endTime,
            isOff: entry.isOff,
            font: .title,
            fontWeight: .medium,
            foregroundColor: themeColors.textPrimary,
            currencySymbol: localCurrencySymbol ?? "$"
        )
        Spacer()
    }

    @ViewBuilder
    private func dollarsOffDayView() -> some View {
        Image("widget-face-dollars-dayoff")
        Text("No work day")
            .foregroundStyle(.white)
    }
    
    // MARK: - Vintage View
    @ViewBuilder
    private func vintageView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                vintageScreenFrame(geometry: geometry, themeColors: themeColors) {
                    if !entry.isOff {
                        if entry.showCongratulations {
                            vintageCongratulationsView(themeColors: themeColors)
                        } else {
                            vintageInProgressView(themeColors: themeColors)
                        }
                    } else {
                        vintageOffDayView(themeColors: themeColors)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(
                ZStack {
                    themeColors.backgroundView()
                    LinearGradient(colors: [Color.white.opacity(0.2), Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image("texture-noise")
                        .resizable()
                        .cornerRadius(12)
                        .opacity(0.15)
                }
            )
        }
    }

    @ViewBuilder
    private func vintageInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("You have \nearned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(themeColors.textPrimary)
                .padding(.bottom, 4)
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .custom("Home Video", size: 26, relativeTo: .title),
                fontWeight: .regular,
                foregroundColor: themeColors.textPrimary,
                currencySymbol: localCurrencySymbol ?? "$",
            )

            Rectangle()
                .fill(themeColors.textPrimary)
                .frame(width: decorativeBarWidth, height: decorativeBarHeight)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top)
        .padding(.leading, 12)
        .padding(.trailing, 8)
    }

    @ViewBuilder
    private func vintageCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Total earned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(themeColors.textPrimary)
                .padding(.bottom, 4)
            (Text(localCurrencySymbol ?? "$")
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(themeColors.textPrimary)
            + Text(String(format: "%.2f", entry.currentEarned))
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(themeColors.textPrimary))
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(":)")
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(themeColors.textPrimary)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top)
        .padding(.leading, 12)
        .padding(.trailing, 8)
    }

    @ViewBuilder
    private func vintageOffDayView(themeColors: WidgetThemeColors) -> some View {
        Text(NSLocalizedString("Day off", comment: ""))
            .font(.custom("Home Video", size: 26))
            .foregroundStyle(themeColors.textPrimary)
    }

    @ViewBuilder
    private func vintageScreenFrame<Content: View>(geometry: GeometryProxy, themeColors: WidgetThemeColors, @ViewBuilder content: () -> Content) -> some View {
        let frameWidth = geometry.size.width * 0.85
        let frameHeight = geometry.size.height * 0.75

        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(colors: [Color(hex: 0x918D78), Color(hex: 0xCFC8AC)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                )
                .frame(width: frameWidth, height: frameHeight)
                .cornerRadius(6)

            Image("widget-face-vintage-screen")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: frameWidth, height: frameHeight)

            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.7))
                    .frame(width: frameWidth * 0.3, height: 4)
                    .cornerRadius(1)
                Rectangle()
                    .fill(Color.black.opacity(0.2))
                    .frame(width: frameWidth * 0.33, height: 6)
                    .cornerRadius(1)
            }
            .offset(x: frameWidth * 0.25, y: frameHeight * 0.6)

            content()
        }
        .frame(width: frameWidth, height: frameHeight)
        .offset(x: 0, y: -frameHeight * 0.065)
    }
    
    // MARK: - Game Life View
    @ViewBuilder
    private func gameLifeView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack(spacing: 0) {
                gameLifeScreenFrame(themeColors: themeColors) {
                    if !entry.isOff {
                        if entry.showCongratulations {
                            gameLifeCongratulationsView(themeColors: themeColors)
                        } else {
                            gameLifeInProgressView(themeColors: themeColors)
                        }
                    } else {
                        gameLifeOffDayView(themeColors: themeColors)
                    }
                }

                gameLifeButtons(themeColors: themeColors)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            //console bg
            .background(
                LinearGradient(colors: themeColors.backgroundGradient!, startPoint: .topLeading, endPoint: .bottomTrailing)
                 
                
            )
        }
    }

    @ViewBuilder
    private func gameLifeInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("You have \nearned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(Color.black.opacity(0.6))
                .padding(.bottom, 4)
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .custom("Home Video", size: 26, relativeTo: .title),
                fontWeight: .regular,
                foregroundColor: Color.black.opacity(0.6),
                currencySymbol: localCurrencySymbol ?? "$",
            )
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
        .padding(.trailing, 24)
    }

    @ViewBuilder
    private func gameLifeCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Total earned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(Color.black.opacity(0.6))
                .padding(.bottom, 4)
            (Text(localCurrencySymbol ?? "$")
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(.black.opacity(0.6))
            + Text(String(format: "%.2f", entry.currentEarned))
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(.black.opacity(0.6)))
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(#"\o/"#)
                .font(.custom("Home Video", size: 20, relativeTo: .body))
                .foregroundStyle(.black.opacity(0.6))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
        .padding(.trailing, 24)
    }

    @ViewBuilder
    private func gameLifeOffDayView(themeColors: WidgetThemeColors) -> some View {
        Text(NSLocalizedString("Day off", comment: ""))
            .font(.custom("Home Video", size: 26))
            .foregroundStyle(.black.opacity(0.6))
    }

    @ViewBuilder
    private func gameLifeScreenFrame<Content: View>(themeColors: WidgetThemeColors, @ViewBuilder content: () -> Content) -> some View {
      

        ZStack {
            // Screen border    
            Rectangle()
                .fill(
                    LinearGradient( colors:
                                        themeColors.accentGradient! ,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(LinearGradient(colors: [Color.black.opacity(0.01), Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .cornerRadius(20)
                .padding(7)

            // LCD screen (always the same regardless of theme)
            RoundedRectangle(cornerRadius: 14)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(
                    EllipticalGradient(
                        stops: [
                            Gradient.Stop(color: Color(red: 0.58, green: 0.59, blue: 0.34), location: 0.00),
                            Gradient.Stop(color: Color(red: 0.46, green: 0.47, blue: 0.19), location: 1.00)
                        ],
                        center: UnitPoint(x: 0.5, y: 0.51)
                    )
                    .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 2, y: 2))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.black.opacity(0.2))
                )
                .padding(14)

            // Content
            content()
        }
    }

    @ViewBuilder
    private func gameLifeButtons(themeColors: WidgetThemeColors) -> some View {
        ZStack(alignment: .center) {
            HStack(spacing: 10) {
                Image(themeColors.getImageName("widget-face-game-plus"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameIconSize, height: gameIconSize)
                Image(themeColors.getImageName("widget-face-game-button1"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton1Size, height: gameButton1Size * 0.88)
                    .offset(y: 10)
                Image(themeColors.getImageName("widget-face-game-button1"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton1Size, height: gameButton1Size * 0.88)
                    .offset(y: 10)
                Image(themeColors.getImageName("widget-face-game-button2"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton2Size, height: gameButton2Size)
                    .offset(y: 6)
                Image(themeColors.getImageName("widget-face-game-button2"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton2Size, height: gameButton2Size)
                    .offset(y: -8)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom)

            ZStack(alignment: .bottomTrailing) {
                Color.red.opacity(0)
                Image(themeColors.getImageName("widget-face-game-dec"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameIconSize, height: gameIconSize)
            }
            .frame(height: 50)
        }
    }
    //MARK: - CLI View
    @ViewBuilder
    private func cliView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack(alignment: .leading) {
                if !entry.isOff {
                    if entry.showCongratulations {
                        cliCongratulationsView(themeColors: themeColors)
                    } else {
                        cliInProgressView(themeColors: themeColors)
                    }
                } else {
                    cliOffDayView(themeColors: themeColors)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func cliInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text("Earned")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.bottom, 4)
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .custom("Home Video", size: 24, relativeTo: .title2),
                fontWeight: .bold,
                foregroundColor: themeColors.textPrimary,
                currencySymbol: localCurrencySymbol ?? "$",
            )
            Text(">_")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
        .padding(.trailing, 8)
    }

    @ViewBuilder
    private func cliCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Total\nearned", comment: ""))
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.bottom, 4)
            (Text(localCurrencySymbol ?? "$")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textPrimary)
            + Text(String(format: "%.2f", entry.currentEarned))
                .font(.custom("Home Video", size: 26,))
                .fontWeight(.bold)
                .foregroundStyle(themeColors.textPrimary))
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Text(">_")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
        .padding(.trailing, 8)
    }

    @ViewBuilder
    private func cliOffDayView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text("No Work")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.bottom)

            Text(":)")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .fontWeight(.bold)
                .foregroundStyle(themeColors.textPrimary)
        }
    }

//    // MARK: - Default View
//    @ViewBuilder
//    private func defaultView() -> some View {
//        ZStack(alignment: .center) {
//            Image(systemName: "square.and.pencil")
//                .font(.title)
//                .offset(y: -20)
//            Text("Tap and hold to edit")
//                .multilineTextAlignment(.center)
//                .offset(y: 20)
//                .padding()
//        }
//        .unredacted()// without this, the view will be redacted(wireframe like)
//    }

    // MARK: - Subviews (Shared Components)

    @ViewBuilder
    private func congratulationsView(message: String = NSLocalizedString("Today earned", comment: ""), textColor: Color) -> some View {
        VStack(){
            Text("🎊")
                .font(.system(size: 34))
                .fontWeight(.medium)
            Text(message)
                .font(.subheadline)
                .foregroundColor(textColor.opacity(0.6))
                .multilineTextAlignment(.center)
            earnedTextView(textColor: textColor)
        }
    }

    @ViewBuilder
    private func offdayView(textColor: Color, message: String = NSLocalizedString("Off Day", comment: ""), emoji: String = "😴") -> some View {
        VStack(spacing: 16) {
            Text(emoji)
                .font(.system(size:24))
                .opacity(0.6)
            Text(message)
                .font(.title2)
                .foregroundColor(textColor)
                .fontWeight(.semibold)

        }
    }

    @ViewBuilder
    private func timeRangeView(startTime: Date, endTime: Date, textColor: Color) -> some View {
        HStack {
            Text(convertHourToString(time: startTime))
                .foregroundColor(textColor)
                .font(.caption2)
            Spacer()
            Text(convertHourToString(time: endTime))
                .foregroundColor(textColor)
                .font(.caption2)
        }
    }

    @ViewBuilder
    private func earnedTextView(font: Font = .largeTitle, textColor: Color) -> some View {
        let dollarAmount = Int(entry.currentEarned)
        let baseCents = Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)

        AnimatedCentsView(
            dollarAmount: dollarAmount,
            baseCents: baseCents,
            startTime: entry.startTime,
            endTime: entry.endTime,
            isOff: entry.isOff,
            font: font,
            fontWeight: .medium,
            foregroundColor: textColor,
            currencySymbol: localCurrencySymbol ?? "$"
        )
    }

    @ViewBuilder
    private func progressRing(ringColor: Color? = nil, trackColor: Color? = nil) -> some View {
        let defaultRingColor = Color(hex: 0xFCF438)
        let actualRingColor = ringColor ?? defaultRingColor

        ZStack {
            CircularProgressView(progress: entry.progress / 2, startColor: actualRingColor, endColor: actualRingColor, trackColor: trackColor ?? Color.white.opacity(0.2))
                .frame(maxWidth: 140)
                //.offset(y: 16)
            Text(Image(systemName: "sun.max.fill"))
                .font(.footnote)
                .foregroundColor(trackColor)
                .offset(y: -16)
        }
    }

    @ViewBuilder
    private func goldCoinImageView(geometry: GeometryProxy) -> some View {
        if !entry.isOff {
            if entry.progress == 0 {
                
            } else if entry.progress < 0.3 {
                Image("widget-face-gold-coin-0")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width)
            } else if entry.progress < 0.6 {
                Image("widget-face-gold-coin-1")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width)
            } else {
                Image("widget-face-gold-coin-2")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width)
            }
        } else {
            Image("widget-face-gold-coin-dayoff")
                .resizable()
                .scaledToFit()
                .frame(width: geometry.size.width)
        }
        
    }

    // MARK: - Digi Pet View
    @ViewBuilder
    private func digiPetView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                // Background gradient
                themeColors.backgroundView()

                // Outer circle with gradient and outline
                Circle()
                    .fill(
                        LinearGradient(
                            colors: themeColors.accentGradient!,
                            startPoint: .topTrailing,
                            endPoint: .bottomLeading
                        )
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.black.opacity(0.12), Color.black.opacity(0.5)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.5
                            )
                    )
                    .frame(width: geometry.size.width * 0.95, height: geometry.size.width * 0.95)
                
               

             
                    // Center display area
                    ZStack {
                        // Dark circle background
                        Circle()
                            .fill(Color(hex: 0x201D1D))
                            .frame(width: geometry.size.width * 0.72, height: geometry.size.width * 0.72)
                        
                        // Pattern overlay (alien characters)
                        Image("widget-face-digipet-pattern")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: geometry.size.width * 0.95, height: geometry.size.height * 0.95)
                        //LCD screen
                        RoundedRectangle(cornerRadius: 4)
                            .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                            .foregroundStyle(Color(hex: 0xCFCFCF)
                                .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 4, y: 4)))
                            .overlay(
                                // Diagonal mask covering half the screen
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            stops: [
                                                .init(color: Color.black.opacity(0.1), location: 0.0),
                                                .init(color: Color.black.opacity(0.1), location: 0.5),
                                                .init(color: Color.clear, location: 0.51),
                                                .init(color: Color.clear, location: 1.0)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )


                        //Content
                        VStack(spacing: 4) {
                            if !entry.isOff {
                                if entry.showCongratulations {
                                    digiPetCongratulationsView(themeColors: themeColors)
                                        .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                                } else {
                                    digiPetInProgressView(themeColors: themeColors)
                                        .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                                }
                            } else {
                                digiPetOffDayView(themeColors: themeColors)
                                    .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                            }
                        }
                        

                    }

              

                   
                
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func digiPetInProgressView(themeColors: WidgetThemeColors) -> some View {
        GeometryReader { lcdGeometry in
            ZStack {
                // Currency symbol - top left
                Text(localCurrencySymbol ?? "$")
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 16, relativeTo: .body))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.08)

                // Pet hand - top right
                Image("widget-face-digipet-pet")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: lcdGeometry.size.width * 0.2, height: lcdGeometry.size.width * 0.2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.trailing, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.08)

                // Amount - center
                Text("\(Int(entry.currentEarned))")
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 34, relativeTo: .largeTitle))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                // Cents - bottom right
                Text(String(format: ".%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 20, relativeTo: .title3))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, lcdGeometry.size.width * 0.05)
                    .padding(.bottom, lcdGeometry.size.height * 0.05)
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private func digiPetCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        GeometryReader { lcdGeometry in
            ZStack {
                // Currency symbol - top left
                Text(localCurrencySymbol ?? "$")
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 16, relativeTo: .body))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.08)

                // Heart icon - bottom left
                Image("widgt-face-digipet-pet-heart")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: lcdGeometry.size.width * 0.5, height: lcdGeometry.size.width * 0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(.leading, lcdGeometry.size.width * 0.08)
                    .padding(.bottom, lcdGeometry.size.height * 0.08)

                // Total amount - top center
                Text(String(format: "%.0f", entry.currentEarned))
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 34, relativeTo: .largeTitle))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                // Cents - top right
                Text(String(format: ".%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 20, relativeTo: .title3))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.trailing, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.4)
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private func digiPetOffDayView(themeColors: WidgetThemeColors) -> some View {

        Text("OFF\nDAY")
            .font(.custom("Ark Pixel 10px M zh_cn", size: 24, relativeTo: .largeTitle))
            .foregroundColor(Color.black.opacity(0.6))
//            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    // MARK: - Scale View
    @ViewBuilder
    private func scaleView() -> some View {
        let themeColors = getThemeColors()


        GeometryReader { geometry in
            ZStack {
                // Background
                themeColors.backgroundView()

                VStack(spacing: 0) {
                    Spacer()

                    // Scale platform with fish
                    ZStack {
                        // Scale platform - main gray gradient rectangle
                        RoundedRectangle(cornerRadius: geometry.size.width * 0.14)
//                            .fill(
//                                LinearGradient(
//                                    colors: [Color(hex: 0xDAE2E6), Color(hex: 0xC3CBD0)],
//                                    startPoint: .top,
//                                    endPoint: .bottom
//                                )
//                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: 0xDAE2E6), Color(hex: 0xC3CBD0)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                    .shadow(.inner(color: .white, radius: 0,x:1, y:1))
                                    .shadow(.inner(color: Color(hex:0x546A8A).opacity(0.5
                                                                                     ), radius: 0,x:0, y:-3))
                                      )
                        
                            .frame(width: geometry.size.width * 0.9, height: geometry.size.width * 0.6)
                           
                            .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 4)
                          
                          

                        // Fish image - shows different state based on progress
                        if !entry.isOff {
                            Group {
                                if entry.showCongratulations {
                                    // Cooked fish when work is done
                                    Image("widget-face-scale-fish-cooked")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: geometry.size.width * 0.8)
                                } else {
                                    // Raw fish during work hours
                                    Image("widget-face-scale-fish")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: geometry.size.width * 0.8)
                                }
                            }
                            
                        } else {
                            // Off day - no fish or maybe a sleeping fish

                        }
                    }
                    .padding(.bottom, geometry.size.height * 0.08)

                   

                   
                    HStack(spacing: geometry.size.width * 0.04) {
                        //Screws
                        Circle()
                            .foregroundStyle(
                                Color(hex: 0xC4D0DA)
                                    .shadow(.inner(color: .black.opacity(0.25), radius: 0,x:0, y:-2))
                                    .shadow(.inner(color: .white, radius: 0,x:2, y:1))   )
                           
                            .frame(width: geometry.size.width * 0.082, height: geometry.size.width * 0.082)
                            .overlay(Circle().stroke(.black.opacity(0.25), lineWidth: 1))
                            
                        // LCD Display
                        ZStack {
                            // LCD screen background
                            RoundedRectangle(cornerRadius: 4)
                                .foregroundStyle(

                                    (entry.isOff ? Color(hex: 0x647DA1) : Color(hex: 0x3C8CFB))
                                        .shadow(.inner(color: .black.opacity(0.25), radius: 0,x:2, y:2))
                                          )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(
                                            LinearGradient(gradient: Gradient(colors: [
                                                .white,
                                                .gray.opacity(0.5)
                                            ]), startPoint: .bottom, endPoint: .top),
                                           lineWidth: 1)
                                )
                                .frame(width: geometry.size.width * 0.645, height: geometry.size.width * 0.183)


                            // Display text
                            if !entry.isOff {
                                Text(String(format: "%@%.2f", localCurrencySymbol ?? "$", entry.currentEarned))
                                    .font(.custom("Digital Numbers", size: geometry.size.width * 0.095, relativeTo: .body))
                                    .foregroundColor(Color.black.opacity(0.8))
                                    .frame(width: geometry.size.width * 0.62, alignment: .trailing)
                                    .contentTransition(.identity)
                                    .minimumScaleFactor(0.5)
                                    .lineLimit(1)
//                                    .animation(.smooth(duration: 0.4), value: entry.currentEarned)
                            } else {
                                Text("OFF DAY")
                                    .font(.custom("Digital Numbers", size: geometry.size.width * 0.095, relativeTo: .body))
                                    .foregroundColor(Color.black.opacity(0.8))
                                    .frame(width: geometry.size.width * 0.62, alignment: .center)
                            }
                        }
                        //.padding(.bottom, geometry.size.height * 0.06)
                        
                        //Screw
                        Circle()
                            .foregroundStyle(
                                Color(hex: 0xC4D0DA)
                                    .shadow(.inner(color: .black.opacity(0.25), radius: 0,x:0, y:-2))
                                    .shadow(.inner(color: .white, radius: 0,x:2, y:1))   )
                           
                            .frame(width: geometry.size.width * 0.082, height: geometry.size.width * 0.082)
                            .overlay(Circle().stroke(.black.opacity(0.25), lineWidth: 1))
                    }
                    .padding(.bottom, geometry.size.height * 0.04)

                    Spacer()
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    // MARK: - Calculator View
    @ViewBuilder
    private func calculatorView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                // Background gradient
                if let bgGradient = themeColors.backgroundGradient {
                    LinearGradient(
                        colors: bgGradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                } else {
                    themeColors.backgroundView()
                }

                VStack(spacing: 0) {
                 

                    // LCD Screen with content
                    VStack(spacing: 0) {
                      
                        ZStack {
                            // Trapezoid frame behind LCD
                            RoundedTrapezoid(
                                cornerRadius: 12,
                                edgeRatio: 0.9,
                                flexibleEdge: .bottom,
                                edgeOffset: 0
                            )
                            .fill(
                                
                                LinearGradient(
                                    colors: themeColors.accentGradient ?? [.white, .white],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.25), radius: 0,x:0,y:1)
                            .frame(width: geometry.size.width, height: geometry.size.width * 0.75)

                            // LCD Screen background
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    Color(hex: 0xDBE9ED)
                                        .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 4, y: 4)))
                               
                                .frame(width: geometry.size.width * 0.785, height: geometry.size.width * 0.411)
                                .offset(x:0,y:geometry.size.width * 0.08)

                            // Screen content
                            VStack(spacing: 4) {
                                // Progress bar with percentage
                                HStack(spacing: 2) {
                                    if !entry.isOff {
                                    ForEach(0..<5, id: \.self) { index in
                                        Rectangle()
                                            .fill(Color.black.opacity(index < Int(entry.progress * 5) ? 0.8 : 0.15))
                                            .frame(width: geometry.size.width * 0.052, height: geometry.size.width * 0.07)
                                    }
                                    Spacer()

                                    
                                        // Show percentage for both in progress and completed states
                                        Text(String(format: "%d%%", Int(entry.progress * 100)))
                                            .font(.custom("Digital Numbers", size: geometry.size.width * 0.076, relativeTo: .caption))
                                            .foregroundColor(Color.black.opacity(0.8))
                                    }
                                }
                                .padding(.top)
                                .padding(.horizontal,6)
                                

                             Spacer()

                                // Earnings display with currency symbol
                                if !entry.isOff {
                                    (Text(entry.showCongratulations ? "=" : "")
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.114, relativeTo: .title))
                                        .foregroundColor(Color.black.opacity(0.8))
                                    + Text(localCurrencySymbol ?? "$")
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.114, relativeTo: .title))
                                        .foregroundColor(Color.black.opacity(0.8))
                                    + Text(String(format: "%.2f", entry.currentEarned))
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.114, relativeTo: .title))
                                        .foregroundColor(Color.black.opacity(0.8)))
                                    .minimumScaleFactor(0.5)
                                    .lineLimit(1)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(width: geometry.size.width * 0.7, alignment: .trailing)
                                    .padding(.bottom, 10)
                                } else {
                                    Text("OFF DAY")
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.095, relativeTo: .body))
                                        .foregroundColor(Color.black.opacity(0.5))
                                        .frame(width: geometry.size.width * 0.7, alignment: .trailing)
                                        .padding(.bottom, 10)
                                }
                            }
                            .frame(width: geometry.size.width * 0.785, height: geometry.size.width * 0.41)
                            .offset(x:0,y:geometry.size.width * 0.08)
                        }
                        
                        //MotivCount label
                        Text("MotivCount")
                            .font(.system(size: 9, weight: .semibold, design: .default).width(.condensed))
                            .foregroundStyle(.white.opacity(0.5))
                            .frame(width: geometry.size.width,alignment: .trailing)
                            .padding(.trailing)
                            
                            

                        // Buttons
                        HStack(alignment: .bottom, spacing: geometry.size.width * 0.055) {
                            // Left button (blue-gray)
                            calculatorButton(
                                width: geometry.size.width * 0.184,
                                height: geometry.size.width * 0.26,
                                color: themeColors.button ?? Color(hex: 0xB0C3D6),
                                text: ":3"
                            )
                           

                            // Middle button (gray, taller)
                            calculatorButton(
                                width: geometry.size.width * 0.272,
                                height: geometry.size.width * 0.158,
                                color: themeColors.button ?? Color(hex: 0xB0C3D6),
                                text: "(=´ᴥ`)"
                            )

                            // Right button (pink)
                            calculatorButton(
                                width: geometry.size.width * 0.272,
                                height: geometry.size.width * 0.158,
                                color: themeColors.accentColor ?? Color(hex: 0xEE7E91),
                                text: "Φ౪Φ"
                            )
                        }
                        .padding(.top, geometry.size.width * 0.01)
                        .padding(.bottom, geometry.size.width * 0.2)
                        .offset(x:0,y:-6)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func calculatorButton(width: CGFloat, height: CGFloat, color: Color, text: String) -> some View {
        // Figma specs: top corners 6px, bottom corners 10px
        // Figma inner shadows:
        // - inset -1px 0px 0px 0px rgba(255,255,255,0.25) (left highlight)
        // - inset 1px 0px 0px 0px rgba(255,255,255,0.25) (right highlight)
        // - inset 0px -2px 2px 0px rgba(136,152,165,0.62) (bottom shadow)

        let buttonShape = UnevenRoundedRectangle(
            topLeadingRadius: 6,
            bottomLeadingRadius: 10,
            bottomTrailingRadius: 10,
            topTrailingRadius: 6,
            style: .continuous
        )
        ZStack{
            buttonShape
                .fill(
                    color
                        .shadow(.inner(color: .white.opacity(0.25), radius: 0, x: -1, y: 0))
                        .shadow(.inner(color: .white.opacity(0.25), radius: 0, x: 1, y: 0))
                        .shadow(.inner(color: .black.opacity(0.6), radius: 2, x: 0, y: -2))
                )
                
                .overlay(
                    // Border stroke
                    buttonShape
                        .strokeBorder(Color.black.opacity(0.5), lineWidth: 1)
                )
                .frame(width: width, height: height)
            
            Text(text)
                .foregroundStyle(.white)
                .font(.system(size: 9, weight: .bold, design: .default))
        }
        
    }

    // MARK: - Radio View
    @ViewBuilder
    private func radioView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                // Background gradient
                themeColors.backgroundView()

                VStack() {
              

                    // LCD Display with salary info
                    ZStack(alignment: .leading) {
                        // LCD background with inner shadow
                        RoundedRectangle(cornerRadius: 4)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: 0x414141), Color(hex: 0x252525)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
//                                .shadow(.inner(color: .black.opacity(0.6), radius: 2, x: 0, y: 2))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .strokeBorder(Color.black, lineWidth: 3)
                            )
                            .frame(width: geometry.size.width * 0.82, height: geometry.size.width * 0.5)

                        // LCD content
                        VStack(alignment: .center){
                            if entry.isOff {
                                // Off Day - only show "Off Day" text
                                Spacer()
                                Text("Off Day")
                                    .font(.custom("Digital Numbers", size: geometry.size.width * 0.07))
                                    .foregroundColor(themeColors.textPrimary.opacity(0.5))
                                    .frame(width: geometry.size.width * 0.8, alignment: .center)
                                Spacer()
                            } else if entry.showCongratulations {
                                // Work complete - show SF Symbol and "Get Off" text
                                HStack(spacing: geometry.size.width * 0.02) {
                                    Image(systemName: "music.note")
                                        .font(.system(size: geometry.size.width * 0.06))
                                        .foregroundColor(themeColors.textPrimary)
                                    Spacer()
                                    Text("Get Off")
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.07))
                                        .foregroundColor(themeColors.textPrimary)
                                }
                                .frame(width: geometry.size.width * 0.7, alignment: .center)
                                .padding(.leading, 8)
                                Spacer()

                                HStack(alignment: .center, spacing: 0) {
                                    // Dollar sign
                                    Text(localCurrencySymbol ?? "$")
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.11))
                                        .foregroundColor(themeColors.textPrimary)
                                        .minimumScaleFactor(0.5)
                                        .lineLimit(1)

                                    // Salary amount
                                    Text(String(format: "%.2f", entry.currentEarned))
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.11))
                                        .foregroundColor(themeColors.textPrimary)
                                        .contentTransition(.identity)
                                        .minimumScaleFactor(0.5)
                                        .lineLimit(1)
                                }
                                Spacer()
                                // Equalizer bars
                                HStack(alignment: .bottom, spacing: 1) {
                                    ForEach(0..<12) { index in
                                        Rectangle()
                                            .fill(themeColors.textPrimary)
                                            .frame(
                                                width: geometry.size.width * 0.015,
                                                height: geometry.size.width * 0.1 * randomBarHeight(index: index)
                                            )
                                    }
                                }
                            } else {
                                // Working hours - show time remaining
                                Text(formatTimeWorked() + " L")
                                    .font(.custom("Digital Numbers", size: geometry.size.width * 0.07))
                                    .foregroundColor(themeColors.textPrimary)
                                    .frame(width: geometry.size.width * 0.75, alignment: .trailing)
                                Spacer()

                                HStack(alignment: .center, spacing: 0) {
                                    // Dollar sign
                                    Text(localCurrencySymbol ?? "$")
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.11))
                                        .foregroundColor(themeColors.textPrimary)
                                        .minimumScaleFactor(0.5)
                                        .lineLimit(1)

                                    // Salary amount
                                    Text(String(format: "%.2f", entry.currentEarned))
                                        .font(.custom("Digital Numbers", size: geometry.size.width * 0.11))
                                        .foregroundColor(themeColors.textPrimary)
                                        .contentTransition(.identity)
                                        .minimumScaleFactor(0.5)
                                        .lineLimit(1)
                                }
                                Spacer()
                                // Equalizer bars
                                HStack(alignment: .bottom, spacing: 1) {
                                    ForEach(0..<12) { index in
                                        Rectangle()
                                            .fill(themeColors.textPrimary)
                                            .frame(
                                                width: geometry.size.width * 0.015,
                                                height: geometry.size.width * 0.1 * randomBarHeight(index: index)
                                            )
                                    }
                                }
                            }
                        }
                        .frame(width: geometry.size.width * 0.8, height: geometry.size.width * 0.45)
                      
                    }
                    Spacer()

                    // Controls row
                    HStack(spacing: geometry.size.width * 0.08) {
                        
                        // Vertical slider
                        ZStack {
                            // Slider background
                            RoundedRectangle(cornerRadius: 20)
                                .strokeBorder(Color.black.opacity(0.2), lineWidth: 0.5)
                                .frame(width: geometry.size.width * 0.057, height: geometry.size.width * 0.285)
                            Rectangle()
                                .foregroundStyle(.black.opacity(0.8))
                                .frame(width: geometry.size.width * 0.02, height: geometry.size.width * 0.2)

                            // Slider knob with drop shadow
                            Image("widget-face-radio-slider-knob")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: geometry.size.width * 0.082)
                                .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 4)
                                //.offset(y: -geometry.size.width * 0.12)
                        }
                        
                      
                        // Large knob with drop shadow
                        ZStack{
                           
                            Circle()
                                .stroke(Color.black.opacity(0.2), lineWidth: 0.5)
                                .frame(width: geometry.size.width * 0.3, height: geometry.size.width * 0.3)
                            
                            Image("widget-face-radio-knob")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: geometry.size.width * 0.2)
                                .shadow(color: .black.opacity(0.25), radius: 4, x: 4, y: 4)
                               
                        }
                        
                        


                        // Speaker grille
                        VStack(spacing: geometry.size.width * 0.02) {
                            ForEach(0..<6) { row in
                                HStack(spacing: geometry.size.width * 0.02) {
                                    ForEach(0..<6) { col in
                                        Circle()
                                            .fill(Color.black.opacity(0.9))
                                            .frame(width: geometry.size.width * 0.02)
                                    }
                                }
                            }
                        }
                    }
                    

                   
                }
                .padding(16)
            }
        }
    }

    // MARK: - FIFA26 USA View
    @ViewBuilder
    private func fifa26USAView() -> some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                if entry.isOff {
                    fifa26USAOffDayContent(w: w, h: h)
                } else {
                    // Jersey background
                    Color(hex: 0xF8E8E8)

                    let stripeH = w * (45.413 / 158.0)
                    ForEach(0..<3, id: \.self) { i in
                        Image("widget-face-fifa26-usa-strap")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w)
                            .offset(y: CGFloat(i) * (stripeH + stripeH * 0.05) - h * 0.28)
                    }

                    if entry.showCongratulations {
                        fifa26USACongratulationsContent(w: w, h: h)
                    } else {
                        fifa26USAInProgressContent(w: w, h: h)
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    @ViewBuilder
    private func fifa26USAInProgressContent(w: CGFloat, h: CGFloat) -> some View {
        // Shield image with 1pt navy border
        ZStack {
            Image("widget-face-fifa26-shield")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundColor(Color(hex: 0x3D4F79))
                .scaleEffect(1.02)

            Image("widget-face-fifa26-shield")
                .resizable()
                .scaledToFit()
        }
        .frame(width: w * 0.6, height: h * 0.78)
        .offset(x: -w * 0.02)

        // Currency code / amount / cents stack
        VStack(spacing: 0) {
            Text(localCurrencyCode)
                .font(.custom("Bungee-Regular", size: w * 0.16))
                .foregroundColor(Color(hex: 0x3D4F79))

            Text("\(Int(entry.currentEarned))")
                .font(.custom("Bungee-Regular", size: w * 0.28))
                .foregroundColor(Color(hex: 0xE63D3D))
                .minimumScaleFactor(0.4)
                .lineLimit(1)

            Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                .font(.custom("Bungee-Regular", size: w * 0.1))
                .foregroundColor(Color(hex: 0xE63D3D).opacity(0.5))
        }
        .offset(x: -w * 0.02)
    }

    @ViewBuilder
    private func fifa26USACongratulationsContent(w: CGFloat, h: CGFloat) -> some View {
        // Circle with all text inside
        ZStack {
            Circle()
                .fill(Color(hex: 0xF8E8E8))
                .overlay(Circle().strokeBorder(Color(hex: 0x3D4F79), lineWidth: 1))

            VStack(spacing: 0) {
                Text(NSLocalizedString("Earned", comment: ""))
                    .font(.custom("Bungee-Regular", size: w * 0.08))
                    .foregroundColor(Color(hex: 0x3D4F79).opacity(0.6))

                Text(localCurrencyCode)
                    .font(.custom("Bungee-Regular", size: w * 0.14))
                    .foregroundColor(Color(hex: 0x3D4F79))

                Text("\(Int(entry.currentEarned))")
                    .font(.custom("Bungee-Regular", size: w * 0.26))
                    .foregroundColor(Color(hex: 0xE63D3D))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.custom("Bungee-Regular", size: w * 0.09))
                    .foregroundColor(Color(hex: 0xE63D3D).opacity(0.5))
            }
            .padding(w * 0.06)
        }
        .frame(width: w * 0.9, height: w * 0.9)
       
    }

    @ViewBuilder
    private func fifa26USAOffDayContent(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // Base green
            Color(hex: 0x488E2E)

            // Alternating horizontal grass stripes (6 bands, every other slightly darker)
            let stripeH = h / 6
            ForEach(0..<6, id: \.self) { i in
                if i % 2 == 0 {
                    Rectangle()
                        .fill(Color(hex: 0x3D7A24).opacity(0.35))
                        .frame(width: w, height: stripeH)
                        .offset(y: CGFloat(i) * stripeH - h / 2 + stripeH / 2)
                }
            }

            // Pitch markings
            let lw: CGFloat = 4
            let inset: CGFloat = w * 0.07
            let pitchW = w
            let pitchH = h - inset * 2

//            // Outer boundary
//            Rectangle()
//                .stroke(Color.white, lineWidth: lw)
//                .frame(width: pitchW, height: pitchH)

            // Center (halfway) line
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(width: pitchW, height: lw)

            // Center circle
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: lw)
                .frame(width: w * 0.65, height: w * 0.65)

//            // Center spot
//            Circle()
//                .fill(Color.white)
//                .frame(width: lw * 2.5, height: lw * 2.5)

            // Top goal area box
            Rectangle()
                .stroke(Color.white.opacity(0.3), lineWidth: lw)
                .frame(width: pitchW * 0.44, height: pitchH * 0.13)
                .offset(y: -pitchH / 2 - pitchH * 0.05)

            // Bottom goal area box
            Rectangle()
                .stroke(Color.white.opacity(0.3), lineWidth: lw)
                .frame(width: pitchW * 0.44, height: pitchH * 0.13)
                .offset(y: pitchH / 2 + pitchH * 0.05)

            // "DAY OFF" text
            Text("DAY\nOFF")
                .font(.custom("Bungee-Regular", size: w * 0.16))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .frame(width: w, height: h)
    }

    // MARK: - FIFA26 CA View
    @ViewBuilder
    private func fifa26CAView() -> some View {
        GeometryReader { geometry in 
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                if entry.isOff {
                    fifa26USAOffDayContent(w: w, h: h)
                } else {
                    // Dark red base
                    Color(hex: 0xC13A3A)

                    // Bright red left strip (Figma: x=-40, w=119, h=212 on 158×158 canvas)
                    Rectangle()
                        .fill(Color(hex: 0xE63D3D))
                        .frame(width: w * 0.753, height: h * 1.342)
                        .offset(x: -w * 0.376, y: h * 0.12)

                    // Maple leaf (Figma: x=-49, w=257, h=150 — centred x, offset y +0.17h)
                    Image("widget-face-fifa26-ca-maple")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w, height: h)
                        .offset(y: h * 0.17)

                    if entry.showCongratulations {
                        // Circle with all text inside
                        ZStack {
                            Circle()
                                .fill(Color(hex: 0xF8E8E8))
                                .overlay(Circle().strokeBorder(Color(hex: 0x3D4F79), lineWidth: 1))

                            VStack(spacing: 0) {
                                fifa26CACongratulationsText(w: w)
                            }
                            .padding(w * 0.06)
                        }
                        .frame(width: w * 0.9, height: w * 0.9)
                    } else {
                        // Shield (round) with border — centered
                        ZStack {
                            Image("widget-face-fifa26-shield-round")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0x2C2C2C).opacity(0.25))
                                .scaleEffect(1.02)

                            Image("widget-face-fifa26-shield-round")
                                .resizable()
                                .scaledToFit()
                        }
                        .frame(width: w * 0.6, height: h * 0.78)

                        VStack(spacing: 0) {
                            fifa26CAInProgressText(w: w)
                        }
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    @ViewBuilder
    private func fifa26CAInProgressText(w: CGFloat) -> some View {
        // Currency code — dark
        Text(localCurrencyCode)
            .font(.custom("Bungee-Regular", size: w * 0.16))
            .foregroundColor(Color(hex: 0x2C2C2C))

        // Dollar amount — red
        Text("\(Int(entry.currentEarned))")
            .font(.custom("Bungee-Regular", size: w * 0.28))
            .foregroundColor(Color(hex: 0xE63D3D))
            .minimumScaleFactor(0.4)
            .lineLimit(1)

        // Cents — faded red
        Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
            .font(.custom("Bungee-Regular", size: w * 0.1))
            .foregroundColor(Color(hex: 0xE63D3D).opacity(0.5))
    }

    @ViewBuilder
    private func fifa26CACongratulationsText(w: CGFloat) -> some View {
        Text(NSLocalizedString("Earned", comment: ""))
            .font(.custom("Bungee-Regular", size: w * 0.08))
            .foregroundColor(Color(hex: 0x2C2C2C).opacity(0.6))

        Text(localCurrencyCode)
            .font(.custom("Bungee-Regular", size: w * 0.14))
            .foregroundColor(Color(hex: 0x2C2C2C))

        Text("\(Int(entry.currentEarned))")
            .font(.custom("Bungee-Regular", size: w * 0.26))
            .foregroundColor(Color(hex: 0xE63D3D))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

        Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
            .font(.custom("Bungee-Regular", size: w * 0.09))
            .foregroundColor(Color(hex: 0xE63D3D).opacity(0.5))
    }

    // MARK: - FIFA26 ARG View
    @ViewBuilder
    private func fifa26ARGView() -> some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                if entry.isOff {
                    fifa26USAOffDayContent(w: w, h: h)
                } else {
                    // Background: near-white light blue
                    Color(hex: 0xF4F7FF)

                    // Three vertical light-blue stripes (Figma: w=24, h=158 at x=8,67,126)
                    let stripeW = w * (24.0 / 158.0)
                    let stripeX: [CGFloat] = [8, 67, 126]
                    ForEach(0..<3, id: \.self) { i in
                        Rectangle()
                            .fill(Color(hex: 0x99C4EF))
                            .frame(width: stripeW, height: h)
                            .offset(x: w * (stripeX[i] / 158.0) - w / 2 + stripeW / 2)
                    }

                    if entry.showCongratulations {
                        // Circle with text inside
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .overlay(Circle().strokeBorder(Color(hex: 0x47577A), lineWidth: 1))

                            VStack(spacing: 0) {
                                Text(NSLocalizedString("Earned", comment: ""))
                                    .font(.custom("Bungee-Regular", size: w * 0.08))
                                    .foregroundColor(Color(hex: 0x47577A).opacity(0.6))

                                Text(localCurrencyCode)
                                    .font(.custom("Bungee-Regular", size: w * 0.14))
                                    .foregroundColor(Color(hex: 0x47577A))

                                Text("\(Int(entry.currentEarned))")
                                    .font(.custom("Bungee-Regular", size: w * 0.26))
                                    .foregroundColor(Color(hex: 0xB59D55))
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                                    .font(.custom("Bungee-Regular", size: w * 0.09))
                                    .foregroundColor(Color(hex: 0xB59D55).opacity(0.5))
                            }
                            .padding(w * 0.06)
                        }
                        .frame(width: w * 0.9, height: w * 0.9)
                    } else {
                        // Shield with border and #F4F7FF fill
                        ZStack {
                            Image("widget-face-fifa26-shield")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0x47577A).opacity(0.25))
                                .scaleEffect(1.02)

                            Image("widget-face-fifa26-shield")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0xF4F7FF))
                        }
                        .frame(width: w * 0.6, height: h * 0.78)

                        // Text stack
                        VStack(spacing: 0) {
                            Text(localCurrencyCode)
                                .font(.custom("Bungee-Regular", size: w * 0.16))
                                .foregroundColor(Color(hex: 0x47577A))

                            Text("\(Int(entry.currentEarned))")
                                .font(.custom("Bungee-Regular", size: w * 0.28))
                                .foregroundColor(Color(hex: 0xB59D55))
                                .minimumScaleFactor(0.4)
                                .lineLimit(1)

                            Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                                .font(.custom("Bungee-Regular", size: w * 0.1))
                                .foregroundColor(Color(hex: 0xB59D55).opacity(0.5))
                        }
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    // MARK: - FIFA26 GER View
    @ViewBuilder
    private func fifa26GERView() -> some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                if entry.isOff {
                    fifa26USAOffDayContent(w: w, h: h)
                } else {
                    // Light background
                    Color(hex: 0xF4F7FF)

                    // Germany diagonal stripe bg image
                    Image("widget-face-fifa26-germany-bg")
                        .resizable()
                        .scaledToFill()
                        .frame(width: w, height: h)
                        .clipped()

                    if entry.showCongratulations {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .overlay(Circle().strokeBorder(Color(hex: 0x343132), lineWidth: 1))

                            VStack(spacing: 0) {
                                Text(NSLocalizedString("Earned", comment: ""))
                                    .font(.custom("Bungee-Regular", size: w * 0.08))
                                    .foregroundColor(Color(hex: 0x343132).opacity(0.6))

                                Text(localCurrencyCode)
                                    .font(.custom("Bungee-Regular", size: w * 0.14))
                                    .foregroundColor(Color(hex: 0x343132))

                                Text("\(Int(entry.currentEarned))")
                                    .font(.custom("Bungee-Regular", size: w * 0.26))
                                    .foregroundColor(Color(hex: 0x9F2E29))
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                                    .font(.custom("Bungee-Regular", size: w * 0.09))
                                    .foregroundColor(Color(hex: 0xD7A850).opacity(0.5))
                            }
                            .padding(w * 0.06)
                        }
                        .frame(width: w * 0.9, height: w * 0.9)
                    } else {
                        // Shield with border
                        ZStack {
                            Image("widget-face-fifa26-shield")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0x343132).opacity(0.25))
                                .scaleEffect(1.02)

                            Image("widget-face-fifa26-shield")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0xF4F7FF))
                        }
                        .frame(width: w * 0.6, height: h * 0.78)

                        VStack(spacing: 0) {
                            Text(localCurrencyCode)
                                .font(.custom("Bungee-Regular", size: w * 0.16))
                                .foregroundColor(Color(hex: 0x343132))

                            Text("\(Int(entry.currentEarned))")
                                .font(.custom("Bungee-Regular", size: w * 0.28))
                                .foregroundColor(Color(hex: 0x9F2E29))
                                .minimumScaleFactor(0.4)
                                .lineLimit(1)

                            Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                                .font(.custom("Bungee-Regular", size: w * 0.1))
                                .foregroundColor(Color(hex: 0xD7A850).opacity(0.5))
                        }
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    // MARK: - FIFA26 ITA View
    @ViewBuilder
    private func fifa26ITAView() -> some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height

            ZStack {
                if entry.isOff {
                    fifa26USAOffDayContent(w: w, h: h)
                } else {
                    // Blue base
                    Color(hex: 0x4872D4)

                    // Italy texture bg (Figma: x=5.6, y=-14.57, w=148.46, h=182.5)
                    Image("widget-face-fifa26-italy-bg")
                        .resizable()
                        .scaledToFill()
                        .frame(width: w * (148.463 / 158.0), height: h * (182.5 / 158.0))
                        .offset(x: w * (5.6 / 158.0) - w * 0.5 + w * (148.463 / 158.0) * 0.5,
                                y: h * (-14.57 / 158.0))
                        .clipped()

                    if entry.showCongratulations {
                        // Circle with text inside
                        ZStack {
                            Circle()
                                .fill(Color(hex: 0x4872D4))
                                .overlay(Circle().strokeBorder(Color(hex: 0xEAC785), lineWidth: 1))

                            VStack(spacing: 0) {
                                Text(NSLocalizedString("Today Earned", comment: ""))
                                    .font(.custom("Bungee-Regular", size: w * 0.08))
                                    .foregroundColor(Color(hex: 0xEAC785).opacity(0.7))

                                Text(localCurrencyCode)
                                    .font(.custom("Bungee-Regular", size: w * 0.14))
                                    .foregroundColor(Color(hex: 0xEAC785))

                                Text("\(Int(entry.currentEarned))")
                                    .font(.custom("Bungee-Regular", size: w * 0.26))
                                    .foregroundColor(Color(hex: 0xEAC785))
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)

                                Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                                    .font(.custom("Bungee-Regular", size: w * 0.09))
                                    .foregroundColor(Color(hex: 0xEAC785).opacity(0.5))
                            }
                            .padding(w * 0.06)
                        }
                        .frame(width: w * 0.6, height: w * 0.6)
                    } else {
                        // Shield with gold border
                        ZStack {
                            Image("widget-face-fifa26-shield")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0xEAC785).opacity(0.6))
                                .scaleEffect(1.02)

                            Image("widget-face-fifa26-shield")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(Color(hex: 0x4872D4))

                            // Italian flag tricolor at shield bottom (green / white / red)
                            // Figma: strips at y=111 on 158pt canvas, h=36pt, each w=28pt
                            let shieldW = w * 0.6
                            let shieldH = h * 0.78
                            let flagH = shieldH * (36.0 / 131.5)
                            let flagY = shieldH * 0.5 - flagH * 0.5 - shieldH * ((158.0 - 111.0 - 36.0) / 131.5)
                            let stripW = shieldW / 3.0
                            HStack(spacing: 0) {
                                Rectangle().fill(Color(hex: 0x7CD1A3))
                                Rectangle().fill(Color(hex: 0xEFF0FA))
                                Rectangle().fill(Color(hex: 0xE85857))
                            }
                            .frame(width: shieldW, height: flagH)
                            .offset(y: flagY)
                            .mask(
                                Image("widget-face-fifa26-shield")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: shieldW, height: shieldH)
                            )
                            .frame(width: shieldW, height: shieldH)
                        }
                        .frame(width: w * 0.6, height: h * 0.78)

                        // Text stack: currency code, amount, decorative bars + cents
                        VStack(spacing: 0) {
                            Text(localCurrencyCode)
                                .font(.custom("Bungee-Regular", size: w * 0.16))
                                .foregroundColor(Color(hex: 0xEAC785))

                            Text("\(Int(entry.currentEarned))")
                                .font(.custom("Bungee-Regular", size: w * 0.28))
                                .foregroundColor(Color(hex: 0xEAC785))
                                .minimumScaleFactor(0.4)
                                .lineLimit(1)

                            // Decorative bars flanking cents (Figma: two gold bars at y=97)
                            HStack(spacing: 4) {
                                Rectangle()
                                    .fill(Color(hex: 0xE5CFA7))
                                    .frame(width: w * 0.17, height: 3)

                                Text(String(format: "%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                                    .font(.custom("Bungee-Regular", size: w * 0.1))
                                    .foregroundColor(Color(hex: 0xEAC785).opacity(0.5))

                                Rectangle()
                                    .fill(Color(hex: 0xE5CFA7))
                                    .frame(width: w * 0.17, height: 3)
                            }
                        }
                    }
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
    }

    // MARK: - Minimal View
    @ViewBuilder
    private func minimalView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                // Background with subtle gradient (matching Figma design)
                ZStack {
                    Color.white

                    // Teal gradient at bottom left
                    RadialGradient(
                        colors: [
                            Color(hex: 0x37FAE0).opacity(0.5),
                            Color(hex: 0x37FAB3).opacity(0)
                        ],
                        center: UnitPoint(x: 0.13, y: 0.93),
                        startRadius: 0,
                        endRadius: 80
                    )

                    // Green gradient at bottom left
                    RadialGradient(
                        colors: [
                            Color(hex: 0x46C527).opacity(0.3),
                            Color(hex: 0x46C527).opacity(0)
                        ],
                        center: UnitPoint(x: 0.24, y: 0.63),
                        startRadius: 0,
                        endRadius: 70
                    )
                }

                VStack(alignment: .leading, spacing: 8) {
                    if !entry.isOff {
                        if entry.showCongratulations {
                            minimalCongratulationsView(geometry: geometry)
                        } else {
                            minimalInProgressView(geometry: geometry)
                        }
                    } else {
                        minimalOffDayView(geometry: geometry)
                    }
                }
           
            }
        }
    }

    @ViewBuilder
    private func minimalInProgressView(geometry: GeometryProxy) -> some View {
        VStack(alignment: .leading) {
          

            // Progress bar
            ProgressBar2(
                width: geometry.size.width * 0.6,
                progress: entry.progress,
                backgroundHeight: 3,
                progressHeight: 3,
                backgroundColor: Color(hex: 0x2ECB65).opacity(0.5),
                progressColor: Color(hex: 0x2ECB65),
                indicator: .circle(strokeColor: Color(hex: 0x2ECB65), fillColor: .white, size: 4),
                enableAnimation: false
            )
            .padding(.top, geometry.size.width * 0.3)
            .padding(.leading)
           
            .shadow(color: Color(hex: 0x2ECB65).opacity(0.4), radius: 4, x: 0, y: 2)
           
            // Time labels
            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Color.black.opacity(0.5))

                Spacer()

                Text(convertHourToString(time: entry.endTime))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Color.black.opacity(0.5))
            }
            .frame(width: geometry.size.width * 0.6)
           // .padding(.top,4)
            .padding(.leading)
            
            .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 2)
            
            Spacer()

            // Earning text
            HStack(spacing: 0) {
                Text(localCurrencySymbol ?? "$")
                    .font(.system(size: geometry.size.width * 0.2, weight: .thin))
                    .foregroundColor(.black)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Text("\(Int(entry.currentEarned))")
                    .font(.system(size: geometry.size.width * 0.2, weight: .thin))
                    .foregroundColor(.black)
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Text(String(format: ".%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.system(size: geometry.size.width * 0.2, weight: .thin))
                    .foregroundColor(Color.black.opacity(0.5))
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 2)

            
        }
        .frame(width: geometry.size.width)
 
    
        
    }

    @ViewBuilder
    private func minimalCongratulationsView(geometry: GeometryProxy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
                Text("Today\nEarned")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(Color(hex: 0x2ECB65))
                    .shadow(color: Color(hex: 0x2ECB65).opacity(0.4), radius: 4, x: 0, y: 2)
                    

           

            Spacer()

            // Earning text
            HStack(spacing: 0) {
                Text(localCurrencySymbol ?? "$")
                    .font(.system(size: geometry.size.width * 0.2, weight: .thin))
                    .foregroundColor(.black)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Text("\(Int(entry.currentEarned))")
                    .font(.system(size: geometry.size.width * 0.2, weight: .thin))
                    .foregroundColor(.black)
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                Text(String(format: ".%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.system(size: geometry.size.width * 0.2, weight: .thin))
                    .foregroundColor(Color.black.opacity(0.5))
                    .contentTransition(.identity)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
            
            .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 2)

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 12)
    }

    @ViewBuilder
    private func minimalOffDayView(geometry: GeometryProxy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
           
            Spacer()

            Text("Do what is right, come what may.")
                .font(.system(size: 20, weight: .thin))
                .lineSpacing(8)
                .foregroundColor(Color.black)
                .padding(.bottom)
                .frame(maxWidth: geometry.size.width * 0.7)
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 2)
           
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    // Helper function for random bar heights (for equalizer effect)
    private func randomBarHeight(index: Int) -> CGFloat {
        let heights: [CGFloat] = [0.3, 0.6, 0.9, 1.0, 0.7, 0.5, 0.4]
        return heights[index % heights.count]
    }

    // Format time remaining until work ends
    private func formatTimeWorked() -> String {
        if entry.isOff {
            return "0h"
        }

        let now = Date()
        if now >= entry.endTime {
            // Work is done
            return "0h"
        }

        let timeRemaining = entry.endTime.timeIntervalSince(now)
        let hours = Int(timeRemaining) / 3600
        return "\(hours)h"
    }

    // MARK: - Functions
    private func convertHourToString(time: Date)-> String{
        let time = time
        let formatter = DateFormatter()
        formatter.dateFormat = "h a" // 'h' for hour in 12-hour format, 'a' for AM/PM
        let hourString = formatter.string(from: time)
        
        return hourString
    }
   
 
    
    private var currentEarnedInt: String {
        let currentEarned = entry.currentEarned
        let formattedString = String(format: "%.2f", currentEarned)
        
        // Separate the whole part and the decimal part
        let components = formattedString.split(separator: ".")
        let wholePartString = String(components[0]) // This is the part before the decimal
        return wholePartString
    }
    
    private var currentEarnedDecimal: String {
        let currentEarned = entry.currentEarned
        let formattedString = String(format: "%.2f", currentEarned)
        
        // Separate the whole part and the decimal part
        let components = formattedString.split(separator: ".")
        let decimalPartString = String(components[1]) // This is the part after the decimal (2 digits)
        return decimalPartString
    }
    
    private var localCurrencySymbol: String? {
        // Load selected currency from UserDefaults, fallback to locale currency
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        if let savedCurrency = sharedDefaults?.string(forKey: "currency") {
            return savedCurrency
        }
        return getLocalCurrencySymbol()
    }

    private var localCurrencyCode: String {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        // If user saved a custom symbol, derive its currency code from locale
        if sharedDefaults?.string(forKey: "currency") != nil {
            return Locale.current.currencyCode ?? "USD"
        }
        return Locale.current.currencyCode ?? "USD"
    }

    private var currencyCodeWithSymbol: String {
        // Returns currency code + symbol (e.g., "US$", "CA$", "GB£")
        let locale = Locale.current
        let currencyCode = locale.currencyCode ?? "USD"
        let symbol = localCurrencySymbol ?? "$"

        // Extract country code from currency code (first 2 characters)
        let countryCode = String(currencyCode.prefix(2))

        return "\(countryCode)\(symbol)"
    }
    
   
    
}

// MARK: - Shield Shape (FIFA26 USA widget)
struct ShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        // Top left corner
        path.move(to: CGPoint(x: 0, y: h * 0.08))
        path.addQuadCurve(to: CGPoint(x: w * 0.08, y: 0),
                          control: CGPoint(x: 0, y: 0))
        // Top right corner
        path.addLine(to: CGPoint(x: w * 0.92, y: 0))
        path.addQuadCurve(to: CGPoint(x: w, y: h * 0.08),
                          control: CGPoint(x: w, y: 0))
        // Right side curving inward
        path.addLine(to: CGPoint(x: w, y: h * 0.58))
        // Bottom curve down to point
        path.addCurve(to: CGPoint(x: w * 0.5, y: h),
                      control1: CGPoint(x: w, y: h * 0.78),
                      control2: CGPoint(x: w * 0.78, y: h))
        path.addCurve(to: CGPoint(x: 0, y: h * 0.58),
                      control1: CGPoint(x: w * 0.22, y: h),
                      control2: CGPoint(x: 0, y: h * 0.78))
        path.closeSubpath()
        return path
    }
}

// MARK: - Inner Shadow Modifier
struct InnerShadowModifier: ViewModifier {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat


    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: 0)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.3), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .blur(radius: radius)
                    .offset(x: x, y: y)
                    .mask(content)
            )
    }
}

// MARK: - Preview
// Lightweight focused previews - comment out the ones you're not working on


#Preview("FIFA26 GER - In Progress", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(
        date: .now,
        isPremium: true,
        isOff: false,
        startTime: Calendar.current.date(byAdding: .hour, value: -3, to: .now)!,
        endTime: Calendar.current.date(byAdding: .hour, value: 5, to: .now)!,
        currentEarned: 213.93,
        progress: 0.375,
        showCongratulations: false,
        widgetFace: WidgetFace(id: "FIFA26 GER"),
        forceDefaultTheme: false
    )
}

#Preview("FIFA26 GER - Congratulations", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(
        date: .now,
        isPremium: true,
        isOff: false,
        startTime: Calendar.current.date(byAdding: .hour, value: -8, to: .now)!,
        endTime: Calendar.current.date(byAdding: .hour, value: -1, to: .now)!,
        currentEarned: 213.93,
        progress: 1.0,
        showCongratulations: true,
        widgetFace: WidgetFace(id: "FIFA26 GER"),
        forceDefaultTheme: false
    )
}

#Preview("FIFA26 GER - Off Day", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(
        date: .now,
        isPremium: true,
        isOff: true,
        startTime: Calendar.current.date(byAdding: .hour, value: -3, to: .now)!,
        endTime: Calendar.current.date(byAdding: .hour, value: 5, to: .now)!,
        currentEarned: 0,
        progress: 0,
        showCongratulations: false,
        widgetFace: WidgetFace(id: "FIFA26 GER"),
        forceDefaultTheme: false
    )
}



#Preview("FIFA26 ITA - In Progress", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(
        date: .now,
        isPremium: true,
        isOff: false,
        startTime: Calendar.current.date(byAdding: .hour, value: -3, to: .now)!,
        endTime: Calendar.current.date(byAdding: .hour, value: 5, to: .now)!,
        currentEarned: 213.93,
        progress: 0.375,
        showCongratulations: false,
        widgetFace: WidgetFace(id: "FIFA26 ITA"),
        forceDefaultTheme: false
    )
}

#Preview("FIFA26 ITA - Congratulations", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(
        date: .now,
        isPremium: true,
        isOff: false,
        startTime: Calendar.current.date(byAdding: .hour, value: -8, to: .now)!,
        endTime: Calendar.current.date(byAdding: .hour, value: -1, to: .now)!,
        currentEarned: 213.93,
        progress: 1.0,
        showCongratulations: true,
        widgetFace: WidgetFace(id: "FIFA26 ITA"),
        forceDefaultTheme: false
    )
}

#Preview("FIFA26 ITA - Off Day", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(
        date: .now,
        isPremium: true,
        isOff: true,
        startTime: Calendar.current.date(byAdding: .hour, value: -3, to: .now)!,
        endTime: Calendar.current.date(byAdding: .hour, value: 5, to: .now)!,
        currentEarned: 0,
        progress: 0,
        showCongratulations: false,
        widgetFace: WidgetFace(id: "FIFA26 ITA"),
        forceDefaultTheme: false
    )
}
