import WidgetKit
import SwiftUI

// This is for lock screen widget which disables "edit widget" feature
struct StaticProvider: TimelineProvider {

    func placeholder(in context: Context) -> SalaryCounterWidgetEntry {
        // Return a placeholder entry
        SalaryCounterWidgetEntry(
            date: Date(), isPremium: false,
            isOff: false,
            startTime: Date(),
            endTime: Date(),
            currentEarned: 0.0,
            progress: 0.0,
            showCongratulations: false,
            widgetFace: WidgetFace(id: ""),
            forceDefaultTheme: false
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (SalaryCounterWidgetEntry) -> Void) {
        // Return a snapshot entry
        let entry = SalaryCounterWidgetEntry(
            date: Date(), isPremium: false,
            isOff: false,
            startTime: Date(),
            endTime: Date(),
            currentEarned: 0.0,
            progress: 0.0,
            showCongratulations: false,
            widgetFace: WidgetFace(id: ""),
            forceDefaultTheme: false
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SalaryCounterWidgetEntry>) -> Void) {
        // Generate timeline and pass it to completion handler
        let timeline = generateTimeline(context: context)
        completion(timeline)
    }
    
    // MARK: - Functions
    // Helper to generate a widget entry
    private func generateEntry(context: Context) -> SalaryCounterWidgetEntry {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") as? Bool ?? false
        // Get selectedWorkdays from UserDefaults
        var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            // Convert [String] back to Set<DayOfWeek>
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        } else {
            print("selectedWorkdays are not found")
        }
        
        // Calculate earnings and other values
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
        
        let isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
        
        return SalaryCounterWidgetEntry(
            date: Date(), isPremium: isPremium,
            isOff: isOff,
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: progress,
            showCongratulations: earnings.showCongratulations,
            widgetFace: WidgetFace(id: ""),
            forceDefaultTheme: false
        )
    }
    
    // Helper to generate the timeline
    private func generateTimeline(context: Context) -> Timeline<SalaryCounterWidgetEntry> {
        let currentDate = Date()
        var entries: [SalaryCounterWidgetEntry] = []

        // Get shared data from UserDefaults
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") ?? false
        var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        }

        // Create 60 entries, one for each SECOND (for real-time updates)
        for secondOffset in 0..<60 {
            let entryDate = Calendar.current.date(byAdding: .second, value: secondOffset, to: currentDate)!

            // Calculate values for THIS specific entry time
            let earnings = EarningsCalculator.calculateCurrentEarned(
                startTime: startTime,
                endTime: endTime,
                hourlyWage: hourlyWage,
                currentTime: entryDate
            )
            let progress = ProgressCalculator.calculateProgress(
                startTime: startTime,
                endTime: endTime,
                currentTime: entryDate
            )
            let isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)

            entries.append(SalaryCounterWidgetEntry(
                date: entryDate,
                isPremium: isPremium,
                isOff: isOff,
                startTime: startTime,
                endTime: endTime,
                currentEarned: earnings.earned,
                progress: progress,
                showCongratulations: earnings.showCongratulations,
                widgetFace: WidgetFace(id: ""),
                forceDefaultTheme: false
            ))
        }

        // Reload timeline after 60 seconds
        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .second, value: 60, to: currentDate)!))
    }
    
    // Function to check if today is a workday
    func isTodayAWorkday(selectedWorkdays: Set<DayOfWeek>) -> Bool {
        let today = getTodayDayOfWeek()
        return selectedWorkdays.contains(today)
    }
    
    // Function to get today's day of the week as DayOfWeek enum
    private func getTodayDayOfWeek() -> DayOfWeek {
        let calendar = Calendar.current
        let weekdayIndex = calendar.component(.weekday, from: Date())
        
        // Convert weekday index to DayOfWeek enum (Sunday is 1 in Calendar)
        switch weekdayIndex {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return .monday // Default case
        }
    }
}
