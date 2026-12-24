import SwiftUI

struct DisclaimerBanner: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Tax estimator only — not tax advice; does not e-file with the IRS")
                .font(.subheadline.weight(.semibold))
            Text("TaxRight estimates federal tax from the numbers you enter. Confirm every amount on official IRS forms before you file.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
    }
}

enum Money {
    static func format(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "$0"
    }
}
