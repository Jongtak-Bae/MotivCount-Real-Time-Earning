import SwiftUI
import WidgetKit

// MARK: - Currency Enum
enum Currency: String, CaseIterable, Identifiable {
    case dollar = "$"
    case yen = "¥"
    case euro = "€"
    case pound = "£"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dollar: return NSLocalizedString("Dollar ($)", comment: "")
        case .yen: return NSLocalizedString("Yen (¥)", comment: "")
        case .euro: return NSLocalizedString("Euro (€)", comment: "")
        case .pound: return NSLocalizedString("Pound (£)", comment: "")
        }
    }

    // Get default currency based on locale
    static func defaultCurrency() -> Currency {
        let currencySymbol = Locale.current.currencySymbol ?? "$"
        switch currencySymbol {
        case "¥", "CN¥", "JP¥":
            return .yen
        case "€":
            return .euro
        case "£":
            return .pound
        default:
            return .dollar
        }
    }
}

struct EditView: View {
    // MARK: - Properties
    @Binding var wage: Double
    @Binding var selectedSalaryType: SalaryType
    @Binding var selectedWorkdays: Set<DayOfWeek>
    @Binding var startTime: Date
    @Binding var endTime: Date

    @ObservedObject var earningModel: EarningModel

//    @Binding var workHoursPerDay: Double
//    @Binding var workDaysPerWeek: Double
//    @Binding var hourlyWage: Double
//    @Binding var isTodayOff: Bool


    // Local variables
    @Environment(\.presentationMode) var presentationMode
    @State private var wageText: String = ""
    @State private var annualBonusText: String = ""
    @State private var workHoursPerDayText: String = ""
    @State private var originalWageText: String = ""
    @State private var originalAnnualBonusText: String = ""
    @State private var originalWorkHoursPerDayText: String = ""
    @State private var selectedCurrency: Currency = .dollar
    @State private var selectedLunchHours: Double = 0.0
    @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case wage, annualBonus, workHoursPerDay
    }

    // Lunch hour options
    private let lunchHourOptions: [Double] = [0, 0.5, 1, 1.5, 2]

    private let adaptiveColumn = [
        GridItem(.fixed(63), spacing: 22),
        GridItem(.fixed(63), spacing: 22),
        GridItem(.fixed(63), spacing: 22),
        GridItem(.fixed(63), spacing: 22)
    ]

    // Use selected currency instead of locale currency
    private var currencySymbol: String {
        selectedCurrency.rawValue
    }

    // MARK: - Body
  

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 36) {
                    // Salary card
                    salaryCard

                    // Workdays card
                    workdaysCard

                    // Time card
                    timeCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
                
            }
            .background(.background.secondary)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: dismissButton,
                trailing: saveButton
            )
            .onTapGesture {
                hideKeyboard()
            }

        }
        
        .onAppear {
            loadSavedSettings()
            initializeTextFields()
        }
        
    }
    
    // MARK: - Views

    // Salary Card
    private var salaryCard: some View {
        VStack(spacing: 24) {
            // Salary row
            HStack {
                Text(NSLocalizedString("Salary", comment: ""))
                    .font(.body)
                Spacer()
                CustomTextField(
                    text: $wageText,
                    placeholder: "5,600",
                    keyboardType: .decimalPad
                )
                .multilineTextAlignment(.trailing)
                .frame(width: 150)
                //.padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(Color.clear)
                .focused($focusedField, equals: .wage)
                .onChange(of: wageText) { oldWageText, newWageText in
                    updateWage(newWageText)
                }
                .onChange(of: focusedField) { oldField, newField in
                    updateWageTextOnFocusChange(oldField: oldField, newField: newField)
                }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button {
                            hideKeyboard()
                        } label: {
                            Text(NSLocalizedString("Done", comment: ""))
                                .foregroundStyle(Color("Primary"))
                        }
                    }
                }
            }

            // Frequency row
            HStack {
                Text(NSLocalizedString("Frequency", comment: ""))
                    .font(.body)
                Spacer()
                Menu {
                    ForEach(SalaryType.allCases) { type in
                        Button(action: {
                            selectedSalaryType = type
                        }) {
                            Text(type.localizedName)
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text(selectedSalaryType.localizedName)
                            .font(.body)
                            .foregroundColor(.primary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14))
                            .foregroundColor(.primary.opacity(0.5))
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.primary.opacity(0.2), lineWidth: 1)
                    )
                }
            }

            // Annual Bonus row
            HStack {
                Text(NSLocalizedString("Annual Bonus", comment: ""))
                    .font(.body)
                Spacer()
                CustomTextField(
                    text: $annualBonusText,
                    placeholder: "0",
                    keyboardType: .decimalPad
                )
                .multilineTextAlignment(.trailing)
                .frame(width: 150)
                //.padding(.horizontal, 15)
                .padding(.vertical, 8)
                .background(Color.clear)
                .focused($focusedField, equals: .annualBonus)
                .onChange(of: annualBonusText) { oldValue, newValue in
                    updateAnnualBonus(newValue)
                }
                .onChange(of: focusedField) { oldField, newField in
                    updateAnnualBonusTextOnFocusChange(oldField: oldField, newField: newField)
                }
            }

            // Currency row
            HStack {
                Text(NSLocalizedString("Currency", comment: ""))
                    .font(.body)
                Spacer()
                Menu {
                    ForEach(Currency.allCases) { currency in
                        Button(action: {
                            selectedCurrency = currency
                        }) {
                            Text(currency.displayName)
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text(selectedCurrency.displayName)
                            .font(.body)
                            .foregroundColor(.primary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14))
                            .foregroundColor(.primary.opacity(0.5))
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.primary.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding(24)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
    }
    
    // Workdays Card
    private var workdaysCard: some View {
        VStack(alignment: .leading, spacing: 27) {
            Text(NSLocalizedString("Workdays", comment: ""))
                .font(.body)

            LazyVGrid(columns: adaptiveColumn, spacing: 21) {
                ForEach(DayOfWeek.allCases) { day in
                    ChipView(day: day, selectedWorkdays: $selectedWorkdays)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
    }
    

    // Time Card
    private var timeCard: some View {
        VStack(spacing: 24) {
            // Start Time row
            HStack {
                Text(NSLocalizedString("Start Time", comment: ""))
                    .font(.body)
                Spacer()
                DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }

            // End Time row
            HStack {
                Text(NSLocalizedString("End Time", comment: ""))
                    .font(.body)
                Spacer()
                DatePicker("", selection: $endTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }

            // Lunch Hour row
            HStack {
                Text(NSLocalizedString("Lunch Hour", comment: ""))
                    .font(.body)
                Spacer()
                Menu {
                    ForEach(lunchHourOptions, id: \.self) { hours in
                        Button(action: {
                            selectedLunchHours = hours
                        }) {
                            Text("\(String(format: hours == floor(hours) ? "%.0f" : "%.1f", hours)) h")
                        }
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text("\(String(format: selectedLunchHours == floor(selectedLunchHours) ? "%.0f" : "%.1f", selectedLunchHours)) h")
                            .font(.body)
                            .foregroundColor(.primary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14))
                            .foregroundColor(.primary.opacity(0.5))
                    }
                    .padding(.horizontal, 15)
                    .padding(.vertical, 8)
                    .background(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.primary.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding(24)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Buttons
    private var dismissButton: some View {
        Button(action: {
            presentationMode.wrappedValue.dismiss()
        }) {
            Image(systemName: "xmark")
                .foregroundColor(Color("Primary"))
        }
    }
    
    private var saveButton: some View {
        Button(action: saveSettings) {
            Text(NSLocalizedString("Save", comment: ""))
                .font(.headline)
                .foregroundColor(Color("Primary"))
        }
    }
    
    // MARK: - Functions
    private func initializeTextFields() {
        wageText = String(format: "%.2f", wage)
        annualBonusText = String(format: "%.0f", earningModel.annualBonus)
        //workHoursPerDayText = String(format: "%.0f", workHoursPerDay)
        originalWageText = wageText
        originalAnnualBonusText = annualBonusText
        //originalWorkHoursPerDayText = workHoursPerDayText
    }

    private func updateWage(_ value: String) {
        if let value = Double(wageText) {
            wage = value
        }
    }

    private func updateAnnualBonus(_ value: String) {
        if let value = Double(value) {
            earningModel.annualBonus = value
        }
    }
    

    
    private func updateWageTextOnFocusChange(oldField: Field?, newField: Field?) {
        if newField == .wage {
            if wageText == originalWageText {
                wageText = ""
            }
        } else if oldField == .wage {
            if wageText.isEmpty {
                wageText = originalWageText
            } else if let value = Double(wageText) {
                wage = value
            } else {
                wageText = originalWageText
            }
        }
    }

    private func updateAnnualBonusTextOnFocusChange(oldField: Field?, newField: Field?) {
        if newField == .annualBonus {
            if annualBonusText == originalAnnualBonusText || annualBonusText == "0" {
                annualBonusText = ""
            }
        } else if oldField == .annualBonus {
            if annualBonusText.isEmpty {
                annualBonusText = "0"
                earningModel.annualBonus = 0
            } else if let value = Double(annualBonusText) {
                earningModel.annualBonus = value
            } else {
                annualBonusText = originalAnnualBonusText
            }
        }
    }



    private func saveSettings() {
        earningModel.setInputs(
                       wage: wage,
                       selectedSalaryType: selectedSalaryType,
                       selectedWorkdays: selectedWorkdays,
                       startTime: startTime,
                       endTime: endTime,
                       annualBonus: earningModel.annualBonus,
                       lunchHours: selectedLunchHours
                   )

        hideKeyboard()

        updateUserDefaults()
        WidgetCenter.shared.reloadAllTimelines()
        presentationMode.wrappedValue.dismiss()
    }
    
    
    private func loadSavedSettings() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")

        // Load saved wage
        if let savedWage = sharedDefaults?.double(forKey: "wage"), savedWage > 0 {
            wage = savedWage
        }

        // Load saved start time
        if let savedStartTime = sharedDefaults?.object(forKey: "startTime") as? Date {
            startTime = savedStartTime
        }

        // Load saved end time
        if let savedEndTime = sharedDefaults?.object(forKey: "endTime") as? Date {
            endTime = savedEndTime
        }

        // Load saved salary type
        if let savedSalaryType = sharedDefaults?.string(forKey: "salaryType"),
           let salaryType = SalaryType(rawValue: savedSalaryType) {
            selectedSalaryType = salaryType
        }

        // Load saved workdays
        if let savedWorkdays = sharedDefaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
           // workDaysPerWeek = Double(selectedWorkdays.count)
        }

        // Load saved currency or default to locale-based currency
        if let savedCurrency = sharedDefaults?.string(forKey: "currency"),
           let currency = Currency(rawValue: savedCurrency) {
            selectedCurrency = currency
        } else {
            selectedCurrency = Currency.defaultCurrency()
        }

        // Load saved annual bonus
        let savedAnnualBonus = sharedDefaults?.double(forKey: "annualBonus") ?? 0
        earningModel.annualBonus = savedAnnualBonus

        // Load saved lunch hours
        let savedLunchHours = sharedDefaults?.double(forKey: "lunchHours") ?? 0
        selectedLunchHours = savedLunchHours
    }
    
    private func updateUserDefaults() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        sharedDefaults?.set(wage, forKey: "wage")
        sharedDefaults?.set(startTime, forKey: "startTime")
        sharedDefaults?.set(endTime, forKey: "endTime")
        sharedDefaults?.set(selectedSalaryType.rawValue, forKey: "salaryType")
        // Convert Set<DayOfWeek> to Array<String>
        let selectedDaysArray = Array(selectedWorkdays.map { $0.rawValue })
        sharedDefaults?.set(selectedDaysArray, forKey: "selectedWorkdays")
        // Save selected currency
        sharedDefaults?.set(selectedCurrency.rawValue, forKey: "currency")
        // Save annual bonus
        sharedDefaults?.set(earningModel.annualBonus, forKey: "annualBonus")
        // Save lunch hours
        sharedDefaults?.set(selectedLunchHours, forKey: "lunchHours")

    }
    
    private func hideKeyboard() {
        focusedField = nil
    }
    
    private func getLocalCurrencySymbol() -> String? {
        let locale = Locale.current
        return locale.currencySymbol
    }
    

 
}

// MARK: - ChipView
struct ChipView: View {
    let day: DayOfWeek
    @Binding var selectedWorkdays: Set<DayOfWeek>
    //@Binding var workDaysPerWeek: Double

 

    var body: some View {
        // Determine if the day is selected
        let isSelected = selectedWorkdays.contains(day)

        Text(day.localizedName)
            .font(.system(size: 17, weight: .medium))
            .foregroundColor(isSelected ? Color(UIColor.systemBackground) : .primary)
            .frame(width: 63, height: 41)
            .background(isSelected ? Color.primary : Color(UIColor.systemBackground))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.primary, lineWidth: isSelected ? 0 : 1)
            )
            .onTapGesture {
                toggleWorkdaySelection(day)
            }
      
    }

    // Function to toggle day selection
    private func toggleWorkdaySelection(_ day: DayOfWeek) {
        if selectedWorkdays.contains(day) {
            selectedWorkdays.remove(day)
        } else {
            selectedWorkdays.insert(day)
        }
        //workDaysPerWeek = Double(selectedWorkdays.count)

    }
}

// MARK: - Preview
#Preview {
    EditViewPreview()
}

struct EditViewPreview: View {
    @State private var wage: Double = 5600
    @State private var selectedSalaryType: SalaryType = .biWeekly
    @State private var selectedWorkdays: Set<DayOfWeek> = [.monday, .tuesday, .wednesday, .thursday, .friday]
    @State private var startTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var endTime: Date = Calendar.current.date(bySettingHour: 17, minute: 0, second: 0, of: Date()) ?? Date()
    @StateObject private var earningModel = EarningModel()

  

    var body: some View {
        EditView(
            wage: $wage,
            selectedSalaryType: $selectedSalaryType,
            selectedWorkdays: $selectedWorkdays,
            startTime: $startTime,
            endTime: $endTime,
            earningModel: earningModel
        )
        .preferredColorScheme(.light)
       
    }
}





