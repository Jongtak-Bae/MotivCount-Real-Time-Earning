import SwiftUI
import WidgetKit

class EarningModel: ObservableObject {
    // MARK: - Published Properties
    @AppStorage("lastResetDate") private var lastResetDate: Date?// Track when the last reset happened
    @Published var currentEarned: Double = 0.0
    @Published var progress: Double = 0.0
    @Published var isOff: Bool = false
    @Published var showCongratulations: Bool = false
    // Original data from user
    @Published var wage: Double = 4000
    @Published var selectedSalaryType: SalaryType = .monthly
    @Published var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
    @Published var startTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
    @Published var endTime: Date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(17 * 3600)
    @Published var annualBonus: Double = 0.0
    @Published var lunchHours: Double = 0.0

    // Temporal Data for calculation
    private var workDaysPerWeek: Double = 0.0
    private var workHoursPerDay: Double = 0.0
    private var hourlyWage: Double = 0.0  {
        didSet {
            UserDefaults(suiteName: "group.salarycounter")?.set(hourlyWage, forKey: "hourlyWage")
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    // MARK: - Init
    init() {
        if lastResetDate == nil {
            lastResetDate = Date()
        }
        loadSettingsFromUserDefaults()
        checkForMidnightReset()

        // Calculate earnings immediately on launch so widgets show correct state
        updateEarnings()
    }
   // MARK: - functions
    
    
    
    private  func calculateWorkDaysPerWeek(selectedWorkdays: Set<DayOfWeek>) -> Double {
         workDaysPerWeek = Double(selectedWorkdays.count)
        return workDaysPerWeek
    }
    
   
    
    private func calculateWorkHours(startTime: Date, endTime: Date) {
            let calendar = Calendar.current

            let startHour = calendar.component(.hour, from: startTime)
            let startMinute = calendar.component(.minute, from: startTime)
            let endHour = calendar.component(.hour, from: endTime)
            let endMinute = calendar.component(.minute, from: endTime)

            let startTotalMinutes = startHour * 60 + startMinute
            let endTotalMinutes = endHour * 60 + endMinute

            // If end is before or equal to start, the shift crosses midnight (e.g. 23:00-01:00)
            let totalMinutes: Int
            if endTotalMinutes > startTotalMinutes {
                totalMinutes = endTotalMinutes - startTotalMinutes
            } else if endTotalMinutes == startTotalMinutes {
                totalMinutes = 0
            } else {
                totalMinutes = (24 * 60 - startTotalMinutes) + endTotalMinutes
            }

            let totalHours = Double(totalMinutes) / 60.0
            workHoursPerDay = max(0, totalHours - lunchHours)
            }

  private  func calculateHourlyWage() {
        let monthlyHours = workHoursPerDay * workDaysPerWeek * 4
        guard monthlyHours > 0 else {
            hourlyWage = 0.0
            return
        }

        // Calculate base hourly wage from salary
        var baseHourlyWage: Double = 0.0

        switch selectedSalaryType {
        case .weekly:
            baseHourlyWage = (wage * 4) / monthlyHours
        case .biWeekly:
            baseHourlyWage = (wage * 2) / monthlyHours
        case .monthly:
            baseHourlyWage = wage / monthlyHours
        case .yearly:
            baseHourlyWage = (wage / 12) / monthlyHours
        }

        // Calculate annual bonus contribution per hour
        // Annual bonus distributed across all working hours in a year
        let annualWorkingHours = workHoursPerDay * workDaysPerWeek * 52 // 52 weeks in a year
        let bonusPerHour = annualWorkingHours > 0 ? annualBonus / annualWorkingHours : 0.0

        // Total hourly wage = base wage + bonus per hour
        hourlyWage = baseHourlyWage + bonusPerHour
    }
    
   private func calculateIsTodayOff() {
        isOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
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
    
    private func calculateProgress () {
        progress = ProgressCalculator.calculateProgress(startTime: startTime, endTime: endTime)
       
    }
    
    private func resetEarnings() {
        
        updateStartAndEndTimesForToday()
        // Reset the earnings and related state
        currentEarned = 0.0
        showCongratulations = false
        progress = 0.0
        lastResetDate = Date()
        
        WidgetCenter.shared.reloadAllTimelines()//this ask widget provider to refresh the timeline to ensure data is updated
    }
    
    // Update startTime and endTime to today
    private func updateStartAndEndTimesForToday() {
        // Extract the hour and minute components from the current start and end times
        let startHour = Calendar.current.component(.hour, from: startTime)
        let startMinute = Calendar.current.component(.minute, from: startTime)
        let endHour = Calendar.current.component(.hour, from: endTime)
        let endMinute = Calendar.current.component(.minute, from: endTime)
        
        // Create new Date objects for today's date with the extracted hour and minute values
        let now = Date()
        let calendar = Calendar.current
        let todayComponents = calendar.dateComponents([.year, .month, .day], from: now)
        //change the startTime and endtime to be today's time after passing midnight
        if let todayDate = calendar.date(from: todayComponents) {
            startTime = calendar.date(bySettingHour: startHour, minute: startMinute, second: 0, of: todayDate) ?? startTime
            endTime = calendar.date(bySettingHour: endHour, minute: endMinute, second: 0, of: todayDate) ?? endTime
        }
        
        // Save to UserDefaults
        saveStartAndEndTimeToUsersDefaults()
    }
    
    private func saveStartAndEndTimeToUsersDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(startTime, forKey: "startTime")
        defaults?.set(endTime, forKey: "endTime")
    }
    
    private func checkForMidnightReset() {

        let now = Date()
        let calendar = Calendar.current
        if !calendar.isDate(now, inSameDayAs: lastResetDate ?? Date()) {
            resetEarnings()
        }
    }

    private func loadSettingsFromUserDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")

        // Load wage
        if let savedWage = defaults?.double(forKey: "wage"), savedWage > 0 {
            wage = savedWage
        }

        // Load salary type
        if let savedSalaryType = defaults?.string(forKey: "salaryType"),
           let salaryType = SalaryType(rawValue: savedSalaryType) {
            selectedSalaryType = salaryType
        }

        // Load workdays (crucial for determining if today is a work day!)
        if let savedWorkdays = defaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
        }

        // Load start and end times if they exist
        if let savedStartTime = defaults?.object(forKey: "startTime") as? Date {
            startTime = savedStartTime
        }
        if let savedEndTime = defaults?.object(forKey: "endTime") as? Date {
            endTime = savedEndTime
        }

        // Load annual bonus
        if let savedAnnualBonus = defaults?.double(forKey: "annualBonus"), savedAnnualBonus >= 0 {
            annualBonus = savedAnnualBonus
        }

        // Load lunch hours
        if let savedLunchHours = defaults?.double(forKey: "lunchHours"), savedLunchHours >= 0 {
            lunchHours = savedLunchHours
        }

        // Ensure times are for today
        updateStartAndEndTimesForToday()
    }

    // MARK: - Public functions
    
    func updateEarnings() {
    
        
        calculateWorkHours(startTime: startTime, endTime: endTime)
        workDaysPerWeek = calculateWorkDaysPerWeek(selectedWorkdays: selectedWorkdays)
        calculateHourlyWage()

            let earnings = EarningsCalculator.calculateCurrentEarned(
                startTime: startTime,
                endTime: endTime,
                hourlyWage: hourlyWage
            )
        
            currentEarned = earnings.earned
            showCongratulations = earnings.showCongratulations
        calculateProgress()
        calculateIsTodayOff()
        checkForMidnightReset()
    }
    
    func setInputs(
        wage: Double,
        selectedSalaryType: SalaryType,
        selectedWorkdays: Set<DayOfWeek>,
        startTime: Date,
        endTime: Date,
        annualBonus: Double,
        lunchHours: Double
    ) {
        self.wage = wage
        self.selectedSalaryType = selectedSalaryType
        self.selectedWorkdays = selectedWorkdays
        self.startTime = startTime
        self.endTime = endTime
        self.annualBonus = annualBonus
        self.lunchHours = lunchHours
        updateEarnings()

        // Live Activity - Commented out
        // Task {
        //     await LiveActivityManager.shared.endLiveActivity()
        //     if await LiveActivityManager.shared.shouldStartLiveActivityNow() {
        //         try? await LiveActivityManager.shared.startLiveActivity()
        //     }
        // }
    }
    
    
}
