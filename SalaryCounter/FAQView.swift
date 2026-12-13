//
//  FAQView.swift
//  SalaryCounter
//
//  Created by Claude on 2026-02-25.
//

import SwiftUI

struct FAQView: View {
    @Environment(\.presentationMode) var presentationMode

    let faqs: [(question: String, answer: String)] = [
        (NSLocalizedString("faq_widget_not_updating_q", comment: ""),
         NSLocalizedString("faq_widget_not_updating_a", comment: "")
        ),
        (NSLocalizedString("faq_add_widget_q", comment: ""),
         NSLocalizedString("faq_add_widget_a", comment: "")),

        (NSLocalizedString("faq_change_appearance_q", comment: ""),
         NSLocalizedString("faq_change_appearance_a", comment: "")),

        (NSLocalizedString("faq_edit_salary_q", comment: ""),
         NSLocalizedString("faq_edit_salary_a", comment: "")),

        (NSLocalizedString("faq_free_vs_premium_q", comment: ""),
         NSLocalizedString("faq_free_vs_premium_a", comment: "")),

        (NSLocalizedString("faq_calculate_earnings_q", comment: ""),
         NSLocalizedString("faq_calculate_earnings_a", comment: "")),

        (NSLocalizedString("faq_lock_screen_q", comment: ""),
         NSLocalizedString("faq_lock_screen_a", comment: "")),

        (NSLocalizedString("faq_restore_purchase_q", comment: ""),
         NSLocalizedString("faq_restore_purchase_a", comment: "")),

        (NSLocalizedString("faq_standby_mode_q", comment: ""),
         NSLocalizedString("faq_standby_mode_a", comment: "")),

        (NSLocalizedString("faq_widget_not_found_q", comment: ""),
         NSLocalizedString("faq_widget_not_found_a", comment: ""))
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(faqs.enumerated()), id: \.offset) { index, faq in
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(faq.question)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color("Primary"))

                            Text(faq.answer)
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(.secondary)
                                .lineSpacing(4)
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("FAQs")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    FAQView()
}
