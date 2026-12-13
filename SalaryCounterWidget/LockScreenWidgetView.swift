//
//  LockScreenWidget.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import SwiftUI
import WidgetKit

// MARK: - Circular
struct AccessoryCircularView: View {
    var entry: SalaryCounterWidgetEntry
    

    var body: some View {
     
        
        if entry.isPremium {
            if !entry.isOff {
                VStack{
                    Gauge(value: entry.progress) {
                        Image(systemName: "dollarsign")
                    }
                    .gaugeStyle(.accessoryCircularCapacity)
                }
                .unredacted()
                .containerBackground(for: .widget) {
                    Color.clear // Use clear color or customize as needed
                }
            } else {
                Text("No work day :)")
                    .containerBackground(for: .widget) {
                        Color.clear // Use clear color or customize as needed
                    }
            }
           
        } else {
            Text("Get MotivCount+ to use this feature")
                .containerBackground(for: .widget) {
                    Color.clear // Use clear color or customize as needed
                }
        }
       
       
    }
    
}

// MARK: - Rectangular
struct AccessoryRectangularWidget: View {
    var entry: SalaryCounterWidgetEntry

    var body: some View{
       
        
        if entry.isPremium {
            if !entry.isOff {
                VStack(alignment: .leading, spacing: 4){
                    Text("Earned")
                    Text((String(format: "$%.2f", entry.currentEarned)))
                        .font(.title3)
                    
                    Gauge(value: entry.progress){
                        
                    }
                    .gaugeStyle(.accessoryLinearCapacity)
                    .padding(0)
                    
                    
                }
                .unredacted()
                .containerBackground(for: .widget) {
                    Color.clear // Use clear color or customize as needed
                }
            } else {
                Text("No work day :)")
                    .font(.headline)
                    .containerBackground(for: .widget) {
                        Color.clear // Use clear color or customize as needed
                    }
            }
           
        }else {
            Text("Get MotivCount+ to use this feature")
                .containerBackground(for: .widget) {
                    Color.clear // Use clear color or customize as needed
                }
        }
        
    }
}

// MARK: - Inline
struct AccessoryInlineWidget: View {
    var entry: SalaryCounterWidgetEntry

    var body: some View {
       
        
        if entry.isPremium {
            if !entry.isOff {
                Text("Earned") + Text(getLocalCurrencySymbol() ?? "$") +
                Text((String(format: "%.2f", entry.currentEarned)))
                   
            } else {
                Text("No work day :)")
            }
            
        } else {
            Text("Get MotivCount+ to use this feature")
        }
        
        
    }
}

#Preview("Inline", as: .accessoryInline) {
    LockScreenWidget()
} timeline: {
    SalaryCounterWidgetEntry(date: Date(), isPremium: true, isOff: true, startTime: Date(), endTime: Date(), currentEarned: 85.00, progress: 0.5, showCongratulations: true, widgetFace: WidgetFace(id: ""), forceDefaultTheme: false)

}

#Preview("Circular", as: .accessoryCircular) {
    LockScreenWidget()
} timeline: {
    SalaryCounterWidgetEntry(date: Date(), isPremium: true, isOff: true, startTime: Date(), endTime: Date(), currentEarned: 85.00, progress: 0.5, showCongratulations: true, widgetFace: WidgetFace(id: ""), forceDefaultTheme: false)

}

#Preview("Rectangular", as: .accessoryRectangular) {
    LockScreenWidget()
} timeline: {
    SalaryCounterWidgetEntry(date: Date(), isPremium: true, isOff: true, startTime: Date(), endTime: Date(), currentEarned: 85.00, progress: 0.5, showCongratulations: true, widgetFace: WidgetFace(id: ""), forceDefaultTheme: false)

}

