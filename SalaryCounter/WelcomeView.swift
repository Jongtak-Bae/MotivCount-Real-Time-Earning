//
//  WelcomeView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-19.
//

import SwiftUI

struct WelcomeView: View {
    
    @Binding var showWelcome: Bool
    
    
    
    var body: some View {
        ZStack {
//            Color.white
//                .ignoresSafeArea()
            
            VStack(alignment: .leading) {
                Spacer()
                
                
              
                 
                    ZStack{
                        // Glow effect
                        Circle()
                            .fill(
                                RadialGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 250/255, green: 158/255, blue: 62/255, opacity: 0.4),
                                        Color(red: 250/255, green: 158/255, blue: 62/255, opacity: 0.0)
                                    ]),
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 100
                                )
                            )
                            .frame(width: 200, height: 200)
                            .blur(radius: 40)
                            .offset(x: 20, y:20)
                           
                        // Coin illustration
                        Image("welcome-coin")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 140, height: 140)
                    }
                   
              
                    // Title)
                    Text(NSLocalizedString("Where Time Becomes Value", comment: ""))
                        .font(.system(size: 34, weight: .bold))
                        .tracking(0.4)
                        .padding(.horizontal,24)

           
        
          
            
                // Features card
                
                VStack(alignment: .leading, spacing: 16) {
                    Text(NSLocalizedString("Features in a glance", comment: ""))
                        .font(.system(size: 15, weight: .semibold))
                        .tracking(-0.23)
                        .foregroundColor(.secondary)
                    
                    WelcomeFeatureRow(
                        icon: "dollarsign.circle.fill",
                        title: "Real-time Earnings Count"
                    )
                    
                    WelcomeFeatureRow(
                        icon: "widget.small",
                        title: "Various Widget Faces"
                    )
                    
                    WelcomeFeatureRow(
                        icon: "lock.shield.fill",
                        title: "All Data Is Stored Locally"
                    )
                }
                .padding(24)
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                
                .background(
                                   RoundedRectangle(cornerRadius: 16)
                                       .fill(.ultraThinMaterial)
                               )
                .padding(.horizontal, 24)
                .padding(.vertical,24)
                
               
                
             
                
                // Start button
                Button {
                    showWelcome = false
                } label: {
                    Text(NSLocalizedString("Start Counting", comment: ""))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color("White"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(Color("Primary"))
                        .cornerRadius(16)
                }
                .padding(.horizontal, 26)
                
                Spacer()
                    .frame(height: 34)
            }
        }
        
        
        
        
    }
    
}

// MARK: - Welcome Feature Row
struct WelcomeFeatureRow: View {
    var icon: String
    var title: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.primary)
                .frame(width: 15, alignment: .center)
            
            Text(NSLocalizedString(title, comment: ""))
                .font(.body)
                .tracking(-0.23)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        
    }
}

//// MARK: - Glass Card Modifier
//struct GlassCardModifier: ViewModifier {
//    func body(content: Content) -> some View {
//        if #available(iOS 26, *) {
//            content
//            //                .background(
//            //                    RoundedRectangle(cornerRadius: 16)
//            //                        .fill(.ultraThinMaterial)
//            //                )
//            
//            
//                .glassEffect(in: RoundedRectangle(cornerRadius: 16))
//        } else {
//            content
//                .background(
//                    RoundedRectangle(cornerRadius: 16)
//                        .fill(.ultraThinMaterial)
//                )
//            
//        }
//    }
//}

// MARK: - Preview
#Preview {
    Group {
        WelcomeView(showWelcome: .constant(true))
            .preferredColorScheme(.light)
    }
}

