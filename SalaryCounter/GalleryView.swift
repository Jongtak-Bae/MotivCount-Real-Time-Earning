//
//  GalleryView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-08.
//

import SwiftUI
import WidgetKit

struct GalleryView: View {
    @ObservedObject var storeManager: StoreManager
    @ObservedObject var earningModel: EarningModel
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    @Binding var selectedWidgetViewList: [String]
    @Binding var startTime: Date
    @Binding var endTime: Date
    @Binding var newlyAddedWidgetIndex: Int?

    @State private var showStorePayWall: Bool = false
    @State private var showPreview: Bool = false
    @State private var selectedWidgetName: String = ""
    @State private var selectedWidgetIndex: Int = 0

    // Grid spacing - used for both horizontal (between columns) and vertical (between rows) spacing
    private var gridSpacing: CGFloat {
        36
    }

    // Dynamic widget size calculation based on screen width
    private var dynamicWidgetSize: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let horizontalPadding: CGFloat = 24 * 2 // Left and right padding
        let availableGridWidth = screenWidth - horizontalPadding

        // Calculate size for 2 columns with spacing
        let widgetSize = (availableGridWidth - gridSpacing) / 2

        // Ensure widget size is reasonable (min 140, max 180)
        return min(max(widgetSize, 140), 300)
    }

    private var dynamicCornerRadius: CGFloat {
        // Scale corner radius proportionally to widget size
        // Base: 158pt widget = 20pt corner radius
        return (dynamicWidgetSize / 158) * 20
    }

    // Widget categories
    let widgetCategories: [(name: String, widgets: [String])] = [
        ("Basic", ["Progress Ring", "Money Money", "Progress Dot", "Progress Circle" ]),
        ("Minimal", ["Minimal","Progress Bar Glass"],),
        ("Playful", ["Gold Coin", "Dollars", "FIFA26 USA", "FIFA26 CA", "FIFA26 ARG", "FIFA26 GER", "FIFA26 ITA", "Christmas", "newYear"]),
        ("Objects", ["Vintage", "Calculator", "Radio", "Digi Pet", "Game Life","Scale"]),
        ("Dark Mode", [ "Progress Bar", "CLI"])
    ]

    // Featured widget
    let featuredWidget = "Christmas"

    // All widgets list for index lookup
    let allWidgetsList = [
        "Progress Ring",        // 0 - Free
        "Money Money",          // 1 - Free
        "Progress Dot",         // 2 - Free
        "Progress Circle",      // 3 - Free
        "Progress Bar Glass",   // 4 - Premium
        "Progress Bar",         // 5 - Premium
        "Gold Coin",            // 6 - Premium
        "Dollars",              // 7 - Premium
        "Vintage",              // 8 - Premium
        "Game Life",            // 9 - Premium
        "CLI",                  // 10 - Premium
        "Digi Pet",             // 11 - Premium
        "Scale",                // 12 - Premium
        "Calculator",           // 13 - Premium
        "Radio",                // 14 - Premium
        "Minimal",              // 15 - Premium
        "FIFA26 USA",           // 16 - Premium
        "FIFA26 CA",            // 17 - Premium
        "FIFA26 ARG",           // 18 - Premium
        "FIFA26 GER",           // 19 - Premium
        "FIFA26 ITA",           // 20 - Premium
        "Christmas",           // 21 - Premium
        "newYear"              // 22 - Premium
    ]

    // MARK: - Body view
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 32) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Choose your widget style")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 24)

                    // Featured Card
                    featuredSection

                    // Category Sections
                    ForEach(widgetCategories, id: \.name) { category in
                        categorySection(category: category)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 32)
                
                Text("Actively adding new widgets. Stay tuned!")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 32)
            }
         
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("Face Gallery")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showStorePayWall) {
            PaywallView(storeManager: storeManager, showStorePayWall: $showStorePayWall)
        }
        .sheet(isPresented: $showPreview) {
            WidgetGalleryPreviewView(
                earningModel: earningModel,
                storeManager: storeManager,
                widgetName: selectedWidgetName,
                widgetIndex: selectedWidgetIndex,
                hasPremiumAccess: hasPremiumAccess,
                selectedWidgetViewList: $selectedWidgetViewList,
                startTime: $startTime,
                endTime: $endTime,
                onAddWidget: {
                    addToSelectedWidgetList(itemIndex: selectedWidgetIndex, widgetViewName: selectedWidgetName)
                },
                onShowPaywall: {
                    // Paywall is now shown from within WidgetGalleryPreviewView
                }
            )
        }
    }

    // MARK: - Views

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Featured card
            ZStack(alignment: .topLeading) {
                let featuredTheme = WidgetTheme.defaultTheme(for: featuredWidget).colors(for: featuredWidget)
                
                RoundedRectangle(cornerRadius: 24)
                
                    .fill(featuredTheme.background.opacity(0.3))
                    .frame(width: 200, height: 277)
                    .blur(radius: 50)
                    //.opacity(0.6)
                    .offset(x:80,y:30)

                ZStack {
                    let widgetShape = RoundedRectangle(cornerRadius: 20)
                    let widgetScale = 1.5

                    featuredTheme.backgroundView()
                        .frame(height: 277)
                        .clipShape(RoundedRectangle(cornerRadius: 24))

                    // Widget view - larger size masked to card shape
                    SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                        date: Date(),
                        isPremium: hasPremiumAccess,
                        isOff: false,
                        startTime: startTime,
                        endTime: endTime,
                        currentEarned: earningModel.currentEarned,
                        progress: earningModel.progress,
                        showCongratulations: false,
                        widgetFace: WidgetFace(id: featuredWidget),
                        forceDefaultTheme: true)
                    )
                    .frame(width: 158, height: 158)
                    .background {
                        featuredTheme.backgroundView()
                            .overlay {
                                LinearGradient(
                                    colors: [.black.opacity(0.07), .clear],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            }
                    }
                    .clipShape(widgetShape)
                    .overlay {
                        widgetShape.strokeBorder(.gray.opacity(0.45), lineWidth: 1 / widgetScale)
                    }
                    .scaleEffect(widgetScale)
                    .offset(y: 55)
                    .shadow(
                        color: .black.opacity(0.1),
                        radius: 40,
                        x: 0,
                        y: 0
                    )
                   
                    
                    
                }
                .mask(
                    RoundedRectangle(cornerRadius: 28)
                        .frame(height: 277)

                        //.offset(y:22)
                )
                .overlay(
                    ZStack{
                         
                        RoundedRectangle(cornerRadius: 28)
                            .inset(by: -4)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.5),
                                        Color.white.opacity(0.2)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 10
                            )
                        RoundedRectangle(cornerRadius: 28)
                            .inset(by: -10)
                            .strokeBorder(.black.opacity(0.1), lineWidth: 1)
                    }


                )

                VStack(alignment: .leading, spacing: 16) {
                    // Featured badge
                    Text("Featured")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black)
                        .cornerRadius(16)

                    Spacer()

              
                }
                .padding(19)
            }
            .padding(.horizontal, 24)
            .onTapGesture {
                let globalIndex = allWidgetsList.firstIndex(of: featuredWidget) ?? 0
                selectedWidgetName = featuredWidget
                selectedWidgetIndex = globalIndex
                showPreview = true
            }
        }
    }

    private func categorySection(category: (name: String, widgets: [String])) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Category title
            Text(category.name)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
                .padding(.horizontal, 24)

            // 2x2 Grid layout
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: gridSpacing),
                GridItem(.flexible(), spacing: gridSpacing)
            ], spacing: gridSpacing) {
                ForEach(category.widgets, id: \.self) { widgetName in
                    let globalIndex = allWidgetsList.firstIndex(of: widgetName) ?? 0
                    let isPremium = !hasPremiumAccess && globalIndex > 3

                    widgetCard(
                        widgetName: widgetName,
                        globalIndex: globalIndex,
                        isPremium: isPremium
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
    }

    private func widgetCard(widgetName: String, globalIndex: Int, isPremium: Bool) -> some View {
        ZStack {
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                date: Date(),
                isPremium: hasPremiumAccess,
                isOff: false,
                startTime: startTime,
                endTime: endTime,
                currentEarned: earningModel.currentEarned,
                progress: earningModel.progress,
                showCongratulations: false,
                widgetFace: WidgetFace(id: widgetName),
                forceDefaultTheme: true)
            )
            .frame(width: 158, height: 158)
            .background(
                WidgetTheme.theme1.colors(for: widgetName).backgroundView()
            )
            .cornerRadius(dynamicCornerRadius)
            //.scaleEffect(dynamicWidgetSize/158)
            .overlay(
                ZStack{
                    if isPremium {
                        RoundedRectangle(cornerRadius: dynamicCornerRadius)
                            .fill(.white.opacity(0.2))
                    }
                       
                    RoundedRectangle(cornerRadius: dynamicCornerRadius)
                        .inset(by: -4)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.5),
                                    Color.white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 10
                        )
                    RoundedRectangle(cornerRadius: dynamicCornerRadius)
                        .inset(by: -10)
                        .strokeBorder(.black.opacity(0.1), lineWidth: 1)
                }


            )
            .shadow(
                color: WidgetTheme.theme1.colors(for: widgetName).previewColor.opacity(0.2),
                radius: 10,
                x: 0,
                y: 4
            )
//            .opacity(isPremium ? 0.8 : 1.0)

            // Lock icon for premium widgets
            if isPremium {
                Image(systemName: "lock.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Circle().fill(Color.black.opacity(0.5)))
            }
        }
        .sensoryFeedback(.increase, trigger: selectedWidgetViewList)
        .onTapGesture {
            selectedWidgetName = widgetName
            selectedWidgetIndex = globalIndex
            showPreview = true
        }
    }

    // MARK: - Functions
    private func updateSelectedWidgetListInUserDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
    }

    private func addToSelectedWidgetList(itemIndex: Int, widgetViewName: String) {
        if !selectedWidgetViewList.contains(where: { $0 == widgetViewName }) {
            selectedWidgetViewList.append(widgetViewName)
            updateSelectedWidgetListInUserDefaults()

            // Track widget engagement for review eligibility
            ReviewRequestManager.shared.recordWidgetAdded()

            // Set the newly added widget index for animation
            newlyAddedWidgetIndex = selectedWidgetViewList.count - 1
        }
    }
}

#Preview {
    GalleryView(
        storeManager: StoreManager(),
        earningModel: EarningModel(),
        selectedWidgetViewList: .constant(["Progress Ring", "Money Money"]),
        startTime: .constant(Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()),
        endTime: .constant(Calendar.current.date(from: DateComponents(hour: 17, minute: 0)) ?? Date()),
        newlyAddedWidgetIndex: .constant(nil)
    )
}
