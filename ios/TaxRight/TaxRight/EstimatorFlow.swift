import Charts
import SwiftUI
import UniformTypeIdentifiers

struct EstimatorFlow: View {
    @EnvironmentObject private var store: EstimatorStore

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch store.step {
                case 0: WelcomeStep()
                case 1: FilingInfoStep()
                case 2: IncomeStep()
                case 3: DependentsStep()
                case 4: DeductionsCreditsStep()
                default: ResultsStep()
                }
            }
            .frame(maxWidth: 900)
            Divider()
            HStack {
                Button("Back") { store.step = max(0, store.step - 1) }
                    .disabled(store.step == 0)
                Spacer()
                Text("Step \(min(store.step + 1, 6)) of 6")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(store.step >= 5 ? "Done" : "Next") {
                    store.persist()
                    store.step = min(5, store.step + 1)
                }
            }
            .padding()
        }
        .navigationTitle(title)
        .toolbar { ToolbarItem(placement: .primaryAction) { PrivacySupportButton() } }
        .onChange(of: store.input) { _, _ in store.persist() }
    }

    private var title: String {
        ["Welcome", "Filing Info", "Income", "Dependents", "Deductions & Credits", "Results"][min(store.step, 5)]
    }
}

struct WelcomeStep: View {
    @EnvironmentObject private var store: EstimatorStore
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("2026 Federal Tax Estimator").font(.largeTitle.bold())
                Text("Answer a few questions to estimate your 2026 federal tax. Calculations stay on this device.")
                    .foregroundStyle(.secondary)
                DisclaimerBanner()
                Button("Start estimate") { store.step = 1 }
                    .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }
}

struct FilingInfoStep: View {
    @EnvironmentObject private var store: EstimatorStore
    var body: some View {
        Form {
            Picker("Filing status", selection: $store.input.filingStatus) {
                ForEach(FilingStatus.allCases) { Text($0.label).tag($0) }
            }
            TextField("First name", text: $store.input.firstName)
            TextField("Last name", text: $store.input.lastName)
            Stepper("Age: \(store.input.age)", value: $store.input.age, in: 0...120)
            if store.input.filingStatus == .mfj || store.input.filingStatus == .qss {
                Stepper("Spouse age: \(store.input.spouseAge)", value: $store.input.spouseAge, in: 0...120)
            }
            Toggle("Legally blind", isOn: $store.input.blind)
        }
    }
}

struct IncomeStep: View {
    @EnvironmentObject private var store: EstimatorStore
    var body: some View {
        Form {
            Section("W-2 wages") {
                ForEach($store.input.w2s) { $w2 in
                    TextField("Employer", text: $w2.employer)
                    CurrencyField("Wages", value: $w2.wages)
                    CurrencyField("Federal withheld", value: $w2.federalWithheld)
                }
                Button("Add W-2") { store.input.w2s.append(W2Entry()) }
            }
            Section("1099 / Schedule C") {
                CurrencyField("Business revenue", value: $store.input.businessRevenue)
                CurrencyField("Other expenses", value: $store.input.expenses.other)
                CurrencyField("Meals (full amount)", value: $store.input.expenses.meals)
                Toggle("Home office", isOn: $store.input.hasHomeOffice)
                Toggle("Business vehicle", isOn: $store.input.hasVehicle)
                if store.input.hasVehicle {
                    CurrencyField("Miles Jan–Jun", value: $store.input.bizMilesH1)
                    CurrencyField("Miles Jul–Dec", value: $store.input.bizMilesH2)
                }
            }
            Section("Other income") {
                CurrencyField("Interest", value: $store.input.interestIncome)
                CurrencyField("Ordinary dividends", value: $store.input.ordinaryDividends)
                CurrencyField("Qualified dividends", value: $store.input.qualifiedDividends)
                CurrencyField("Short-term gains", value: $store.input.shortTermGains)
                CurrencyField("Long-term gains", value: $store.input.longTermGains)
                CurrencyField("Capital loss carryforward", value: $store.input.capLossCarryforward)
            }
        }
    }
}

struct DependentsStep: View {
    @EnvironmentObject private var store: EstimatorStore
    var body: some View {
        Form {
            ForEach($store.input.dependents) { $dep in
                TextField("Name", text: $dep.name)
                Stepper("Age: \(dep.age)", value: $dep.age, in: 0...120)
            }
            Button("Add dependent") { store.input.dependents.append(Dependent()) }
        }
    }
}

struct DeductionsCreditsStep: View {
    @EnvironmentObject private var store: EstimatorStore
    var body: some View {
        Form {
            CurrencyField("Student loan interest", value: $store.input.studentLoanInterest)
            CurrencyField("Traditional IRA", value: $store.input.iraContribution)
            Toggle("Covered by workplace plan", isOn: $store.input.coveredByPlan)
            CurrencyField("HSA contribution", value: $store.input.hsaContribution)
            CurrencyField("Mortgage interest", value: $store.input.mortgageInterest)
            CurrencyField("Property tax", value: $store.input.propertyTax)
            CurrencyField("State income tax", value: $store.input.stateTax)
            CurrencyField("Charitable cash", value: $store.input.charitableCash)
            CurrencyField("Child care expenses", value: $store.input.childCareExpenses)
            CurrencyField("Saver's credit contributions", value: $store.input.saverContribution)
            CurrencyField("Q1 estimated payment", value: $store.input.estimatedPayments[0])
            CurrencyField("Q2 estimated payment", value: $store.input.estimatedPayments[1])
            CurrencyField("Q3 estimated payment", value: $store.input.estimatedPayments[2])
            CurrencyField("Q4 estimated payment", value: $store.input.estimatedPayments[3])
        }
    }
}

struct ResultsStep: View {
    @EnvironmentObject private var store: EstimatorStore
    @State private var shareURL: URL?

    var body: some View {
        let result = store.result
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                DisclaimerBanner()
                Text(result.balance >= 0 ? "Estimated refund \(Money.format(result.balance))" : "Estimated balance due \(Money.format(-result.balance))")
                    .font(.title.bold())
                Chart {
                    BarMark(x: .value("Item", "AGI"), y: .value("Amount", result.agi))
                    BarMark(x: .value("Item", "Taxable"), y: .value("Amount", result.taxableIncome))
                    BarMark(x: .value("Item", "Tax"), y: .value("Amount", result.totalTax))
                    BarMark(x: .value("Item", "Payments"), y: .value("Amount", result.totalPayments))
                }
                .frame(height: 240)
                LabeledContent("Standard deduction", value: Money.format(result.stdDed))
                LabeledContent("SALT used", value: Money.format(result.salt))
                LabeledContent("QBI deduction", value: Money.format(result.qbi))
                LabeledContent("Child Tax Credit", value: Money.format(result.ctcNonRef + result.ctcRef))
                LabeledContent("Self-employment tax", value: Money.format(result.seTax))
                VStack(alignment: .leading, spacing: 8) {
                    Text("2027 quarterly planner").font(.headline)
                    Text("Safe harbor multiplier: \(result.safeHarborMultiplier, specifier: "%.2f")")
                    Text("Estimated quarterly amount: \(Money.format(result.quarterlyEst))")
                    Text("Q1 April 15, 2027 · Q2 June 15, 2027 · Q3 September 15, 2027 · Q4 January 18, 2028")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Button("Share PDF summary") { shareURL = SummaryExporter.pdf(input: store.input, result: result) }
                    Button("Export JSON") { shareURL = SummaryExporter.json(store.input) }
                }
            }
            .padding()
        }
        .sheet(item: Binding(
            get: { shareURL.map { IdentifiedURL(url: $0) } },
            set: { shareURL = $0?.url }
        )) { item in
            ShareSheet(url: item.url)
        }
    }
}

struct CurrencyField: View {
    let title: String
    @Binding var value: Double
    init(_ title: String, value: Binding<Double>) {
        self.title = title
        self._value = value
    }
    var body: some View {
        TextField(title, value: $value, format: .number)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
    }
}

struct PrivacySupportButton: View {
    @State private var show = false
    var body: some View {
        Button("Privacy") { show = true }
            .sheet(isPresented: $show) { PrivacySupportSheet() }
    }
}

struct PrivacySupportSheet: View {
    @EnvironmentObject private var store: EstimatorStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Toggle("Require Face ID / Passcode", isOn: Binding(
                    get: { store.privacyLockEnabled },
                    set: { store.setPrivacyLock($0) }
                ))
                Link("Privacy Policy", destination: URL(string: "https://shaz010.github.io/taxright/privacy.html")!)
                Link("Support", destination: URL(string: "https://shaz010.github.io/taxright/support.html")!)
                Text("TaxRight stores estimates only on this device. It does not create an account or send tax data to a server.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Privacy & Support")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } }
        }
    }
}
