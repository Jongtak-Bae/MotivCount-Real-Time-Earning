import SwiftUI

struct PromoCodeView: View {
    @State private var promoCode: String = ""
    @State private var redemptionResult: String?
    @State private var isRedeeming = false
    @FocusState private var isFocused: Bool  // To track the focus state of the TextField

  

    var body: some View {
        VStack {
            // App Icon
            Image("appiconimage")
                .resizable()
                .frame(width: 100, height: 100)
                .cornerRadius(21)
                .padding(.top)
            // App Name and Description
            VStack(spacing: 8){
                
                Text("MotivCount")
                    .font(.system(size: 30, weight: .bold))
                +
                Text("+")
                    .foregroundColor(Color(hex: 0xFFA740))
                    .font(.system(size: 30, weight: .bold))
                
                Text("Access to all features")
                    .font(.subheadline)
                    .padding(.bottom, 24)
                    .foregroundColor(.secondary)
            }
            HStack{
                CustomTextField(text:$promoCode, placeholder:"Enter promo code")
                    .padding()
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .focused($isFocused)
                    .toolbar {
                                       ToolbarItemGroup(placement: .keyboard) {
                                           Spacer()  // Push the "Done" button to the right
                                           Button{
                                               isFocused = false  // Dismiss the keyboard
                                           } label: {
                                               Text("Done")
                                                   .foregroundStyle(Color("Primary"))
                                           }
                                       }
                                   }

                Button(action: {
                    dismissKeyboard()
                    redeemPromoCode()
                }) {
                    Text("Redeem")
                        .padding()
                        .background(Color("Primary"))
                        .foregroundColor(Color("White"))
                        .cornerRadius(12)
                }
            }
           

            if isRedeeming {
                ProgressView()
            }

            if let result = redemptionResult {
                Text(result)
                    .foregroundColor(result == "Code redeemed!" ? .green : .red)
            }
            Spacer()
        }
        .padding()
        .toolbar(.hidden, for: .tabBar)
        .onTapGesture {
                   dismissKeyboard()  // Dismiss keyboard when tapping outside the TextField
               }
        
    }

    func redeemPromoCode() {
        guard !promoCode.isEmpty else {
            redemptionResult = "Please enter a promo code."
            return
        }

        isRedeeming = true
        redemptionResult = nil

        PromoCodeService().redeemPromoCode(promoCode) { result in
            DispatchQueue.main.async {
                isRedeeming = false
                switch result {
                case .success(let isValid):
                    if isValid {
                        UserDefaults.standard.set(true, forKey: "hasPremiumAccess")
                        redemptionResult = "Code redeemed!"
                    } else {
                        redemptionResult = "Invalid or already redeemed code."
                    }
                case .failure(let error):
                    redemptionResult = "Failed to redeem: \(error.localizedDescription)"
                }
            }
        }
    }
    // Helper function to dismiss the keyboard
       func dismissKeyboard() {
           isFocused = false  // Remove focus from the TextField
       }
  
    
}



#Preview {
    PromoCodeView()
}
