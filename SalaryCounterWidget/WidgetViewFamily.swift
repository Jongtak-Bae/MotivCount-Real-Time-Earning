//
//  WidgetViewFamily.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//
import SwiftUI
import WidgetKit

struct WidgetViewFamily: View {
    var entry: SalaryCounterWidgetEntry
    // Access to the current widget family
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {


        VStack{
            switch widgetFamily{
            case .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge:
                SalaryCounterWidgetView(entry: entry)
            case .accessoryCircular:
                AccessoryCircularView(entry: entry)
            case .accessoryRectangular:
                AccessoryRectangularWidget(entry: entry)
            case .accessoryInline:
                AccessoryInlineWidget(entry: entry)
            @unknown default:
                SalaryCounterWidgetView(entry: entry)
            }
        }
        .transaction { transaction in
            transaction.animation = nil
        }
    }
}
