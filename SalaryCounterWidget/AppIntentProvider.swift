import WidgetKit
import SwiftUI

struct HomeScreenWidgetProvider: TimelineProvider {

    func placeholder(in context: Context) -> SalaryCounterWidgetEntry {
        SalaryCounterWidgetEntry(
            date: Date(), isPremium: false,
            isOff: false,
            startTime: Date(),
            endTime: Date(),
            currentEarned: 0.0,
            progress: 0.0,
            showCongratulations: false,
            widgetFace: WidgetFace(id: getActiveWidgetFace()),
            forceDefaultTheme: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (SalaryCounterWidgetEntry) -> Void) {
        let startTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
        let endTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
        let hourlyWage: Double = 25.0
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage)
        let entry = SalaryCounterWidgetEntry(
            date: Date(), isPremium: false,
            isOff: false,
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: 0.5,
            showCongratulations: earnings.showCongratulations,
            widgetFace: WidgetFace(id: getActiveWidgetFace()),
            forceDefaultTheme: false)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SalaryCounterWidgetEntry>) -> Void) {
        let timeline = generateTimeline(context: context)
        completion(timeline)
    }

 // MARK: - Functions
    // Helper to generate a widget entry
    private func generateEntry(context: Context, entryDate: Date) -> SalaryCounterWidgetEntry {

        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let startTime = defaults?.object(forKey: "startTime") as? Date ?? Date()
        let endTime = defaults?.object(forKey: "endTime") as? Date ?? Date()
        let hourlyWage: Double = defaults?.object(forKey: "hourlyWage") as? Double ?? 0.0
        let isPremium = defaults?.bool(forKey: "hasPremiumAccess") as? Bool ?? false
        //get slectedWorkdays from userdefaults
        var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            // Convert [String] back to Set<DayOfWeek>
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        }

        // Calculate earnings and other values for the specific entry date
        let earnings = EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage, currentTime: entryDate)
        let progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime, currentTime: entryDate)

        let isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)

        // Get active face from global setting
        let activeFaceId = getActiveWidgetFace()
        let widgetFace = WidgetFace(id: activeFaceId)

        return SalaryCounterWidgetEntry(
            date: entryDate, isPremium: isPremium,
            isOff: isOff,
            startTime: startTime,
            endTime: endTime,
            currentEarned: earnings.earned,
            progress: progress,
            showCongratulations: earnings.showCongratulations,
            widgetFace: widgetFace,
            forceDefaultTheme: false
        )
    }

    // Helper to generate the timeline
    private func generateTimeline(context: Context) -> Timeline<SalaryCounterWidgetEntry> {
        let currentDate = Date()
        var entries: [SalaryCounterWidgetEntry] = []

        // Create 60 entries, one for each SECOND (for real-time updates)
        for secondOffset in 0..<60 {
            let entryDate = Calendar.current.date(byAdding: .second, value: secondOffset, to: currentDate)!
            entries.append(generateEntry(context: context, entryDate: entryDate))
        }

        // Reload timeline after 60 seconds
        return Timeline(entries: entries, policy: .after(Calendar.current.date(byAdding: .second, value: 60, to: currentDate)!))
    }

    // Function to check if today is a workday
    private func isTodayAWorkday(selectedWorkdays: Set<DayOfWeek>) -> Bool {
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
