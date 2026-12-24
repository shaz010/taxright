import Foundation
#if canImport(UIKit)
import UIKit
import SwiftUI

enum SummaryExporter {
    static func json(_ input: TaxInput) -> URL? {
        guard let data = try? JSONEncoder().encode(input) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("taxright-2026-estimate.json")
        try? data.write(to: url)
        return url
    }

    static func pdf(input: TaxInput, result: TaxResult) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("taxright-2026-summary.pdf")
        let page = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                let text = """
                TaxRight 2026 Estimate
                Tax estimator only — not tax advice; does not e-file with the IRS

                Name: \(input.firstName) \(input.lastName)
                Filing status: \(input.filingStatus.label)
                AGI: \(Money.format(result.agi))
                Taxable income: \(Money.format(result.taxableIncome))
                Total tax: \(Money.format(result.totalTax))
                Estimated balance: \(Money.format(result.balance))
                """
                text.draw(in: page.insetBy(dx: 36, dy: 36), withAttributes: [
                    .font: UIFont.systemFont(ofSize: 14)
                ])
            }
            return url
        } catch {
            return nil
        }
    }
}

struct IdentifiedURL: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif
