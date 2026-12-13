import WidgetKit
import SwiftUI

 // MARK: - Main Widget
    struct SalaryCounterWidget: Widget {

        let kind: String = "SalaryCounterWidget"

        var body: some WidgetConfiguration {

            StaticConfiguration(
                kind: kind,
                provider: HomeScreenWidgetProvider()

            ) { entry in
                WidgetViewFamily(entry: entry)
                    .containerBackground(for: .widget) {
                        BackgroundView(widgetName: entry.widgetFace.id)
                    }
            }
            
            .contentMarginsDisabled()
            .configurationDisplayName("MotivCount")
            .description("Displays the current earnings.")
            .supportedFamilies([
                .systemSmall
            ])
            
        }
        
    }

// MARK: - Lock Screen Widget
    struct LockScreenWidget: Widget {
        
        let kind: String = "LockScreenWidget"
        
        var body: some WidgetConfiguration {
            
          StaticConfiguration(
                kind: kind,
                provider: StaticProvider()
                
            ) { entry in
                WidgetViewFamily(entry: entry)
            }
    
            .configurationDisplayName("Lock Screen Widget")
            .description("Displays the current earnings.")
            .supportedFamilies([
                .accessoryCircular,
                .accessoryRectangular,
                .accessoryInline               
            ])
            
        }

    }

// MARK: - Background View Helper
struct BackgroundView: View {
    let widgetName: String


    var body: some View {
        Group {
            if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetName)"),
               let theme = WidgetTheme(rawValue: themeRawValue) {
                theme.colors(for: widgetName).backgroundView()
            } else {
                WidgetTheme.defaultTheme(for: widgetName).colors(for: widgetName).backgroundView()
            }
        }
    }
}


    
    
    
    
    
  
    
    
    

