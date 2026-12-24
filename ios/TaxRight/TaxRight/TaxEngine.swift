import Foundation

enum FilingStatus: String, Codable, CaseIterable, Identifiable {
    case single, mfj, mfs, hoh, qss
    var id: String { rawValue }
    var label: String {
        switch self {
        case .single: return "Single"
        case .mfj: return "Married Filing Jointly"
        case .mfs: return "Married Filing Separately"
        case .hoh: return "Head of Household"
        case .qss: return "Qualifying Surviving Spouse"
        }
    }
}

struct W2Entry: Codable, Equatable, Identifiable {
    var id = UUID()
    var employer = ""
    var wages = 0.0
    var federalWithheld = 0.0
    var stateWithheld = 0.0
}

struct FreelanceItem: Codable, Equatable, Identifiable {
    var id = UUID()
    var source = ""
    var amount = 0.0
}

struct Dependent: Codable, Equatable, Identifiable {
    var id = UUID()
    var name = ""
    var age = 0
    var relationship = "child"
}

struct EducationItem: Codable, Equatable, Identifiable {
    var id = UUID()
    var name = ""
    var expenses = 0.0
    var type = "aotc"
    var year = 1
}

struct ScheduleCExpenses: Codable, Equatable {
    var advertising = 0.0
    var legalProfessional = 0.0
    var officeExpense = 0.0
    var software = 0.0
    var phone = 0.0
    var travel = 0.0
    var meals = 0.0
    var contractLabor = 0.0
    var insurance = 0.0
    var rent = 0.0
    var depreciation = 0.0
    var education = 0.0
    var other = 0.0
    var cogs = 0.0
}

struct TaxInput: Codable, Equatable {
    var filingStatus: FilingStatus = .single
    var firstName = ""
    var lastName = ""
    var age = 0
    var spouseAge = 0
    var blind = false
    var spouseBlind = false
    var dependents: [Dependent] = []
    var w2s: [W2Entry] = [W2Entry()]
    var freelanceItems: [FreelanceItem] = []
    var ordinaryDividends = 0.0
    var qualifiedDividends = 0.0
    var interestIncome = 0.0
    var shortTermGains = 0.0
    var longTermGains = 0.0
    var capLossCarryforward = 0.0
    var rentalIncome = 0.0
    var rentalExpenses = 0.0
    var socialSecurityBenefits = 0.0
    var otherIncome = 0.0
    var iraDistributions = 0.0
    var earlyDist = false
    var businessRevenue = 0.0
    var expenses = ScheduleCExpenses()
    var hasHomeOffice = false
    var homeOfficeMethod = "simplified"
    var officeSqft = 150.0
    var officeSqftActual = 0.0
    var homeSqft = 0.0
    var homeExpenses = 0.0
    var hasVehicle = false
    var vehicleMethod = "mileage"
    var bizMiles = 0.0
    var bizMilesH1 = 0.0
    var bizMilesH2 = 0.0
    var totalMiles = 0.0
    var vehicleActualExp = 0.0
    var vehicleBizPct = 0.0
    var studentLoanInterest = 0.0
    var iraContribution = 0.0
    var coveredByPlan = false
    var spouseCoveredByPlan = false
    var hsaContribution = 0.0
    var hsaCoverage = "self"
    var seHealthInsurance = 0.0
    var sepIraContribution = 0.0
    var mortgageInterest = 0.0
    var propertyTax = 0.0
    var stateTax = 0.0
    var charitableCash = 0.0
    var charitableNonCash = 0.0
    var medicalExpenses = 0.0
    var childCareExpenses = 0.0
    var depCareFSA = 0.0
    var educationItems: [EducationItem] = []
    var saverContribution = 0.0
    var additionalWithheld = 0.0
    var estimatedPayments = [0.0, 0.0, 0.0, 0.0]
}

struct TaxResult: Equatable {
    var grossIncome = 0.0
    var w2Wages = 0.0
    var scheduleCNet = 0.0
    var agi = 0.0
    var stdDed = 0.0
    var itemized = 0.0
    var deduction = 0.0
    var usingItemized = false
    var salt = 0.0
    var saltCap = 0.0
    var qbi = 0.0
    var seniorBonus = 0.0
    var taxableIncome = 0.0
    var ordinaryTaxableIncome = 0.0
    var regularTax = 0.0
    var capGainsTax = 0.0
    var seTax = 0.0
    var totalTaxBeforeCredits = 0.0
    var ctcNonRef = 0.0
    var ctcRef = 0.0
    var eitc = 0.0
    var saverCred = 0.0
    var totalTax = 0.0
    var totalPayments = 0.0
    var balance = 0.0
    var ordinaryLossDeduction = 0.0
    var quarterlyEst = 0.0
    var annualEstNeeded = 0.0
    var safeHarborMultiplier = 1.0
    var netCapGains = 0.0
}

enum TaxEngine {
    static let taxYear = 2026
    static let ssWageBase = 184_500.0
    static let ctcAmount = 2_200.0
    static let actcMax = 1_700.0
    static let hsaSelf = 4_400.0
    static let hsaFamily = 8_750.0
    static let saltCapDefault = 40_400.0
    static let iraLimit = 7_500.0
    static let iraCatchup = 1_100.0
    static let mileageH1 = 0.725
    static let mileageH2 = 0.76

    static let stdDed: [FilingStatus: Double] = [
        .single: 16_100, .mfj: 32_200, .mfs: 16_100, .hoh: 24_150, .qss: 32_200
    ]
    static let stdDedSenior: [FilingStatus: Double] = [
        .single: 2_050, .mfj: 1_650, .mfs: 1_650, .hoh: 2_050, .qss: 1_650
    ]
    static let brackets: [FilingStatus: [(Double, Double)]] = [
        .single: [(12_400, 0.10), (50_400, 0.12), (105_700, 0.22), (201_775, 0.24), (256_225, 0.32), (640_600, 0.35), (Double.infinity, 0.37)],
        .mfj: [(24_800, 0.10), (100_800, 0.12), (211_400, 0.22), (403_550, 0.24), (512_450, 0.32), (768_700, 0.35), (Double.infinity, 0.37)],
        .mfs: [(12_400, 0.10), (50_400, 0.12), (105_700, 0.22), (201_775, 0.24), (256_225, 0.32), (384_350, 0.35), (Double.infinity, 0.37)],
        .hoh: [(17_700, 0.10), (67_450, 0.12), (105_700, 0.22), (201_750, 0.24), (256_200, 0.32), (640_600, 0.35), (Double.infinity, 0.37)],
        .qss: [(24_800, 0.10), (100_800, 0.12), (211_400, 0.22), (403_550, 0.24), (512_450, 0.32), (768_700, 0.35), (Double.infinity, 0.37)]
    ]
    static let ltcg: [FilingStatus: (Double, Double)] = [
        .single: (49_450, 545_500), .mfj: (98_900, 613_700), .mfs: (49_450, 306_850),
        .hoh: (66_200, 579_600), .qss: (98_900, 613_700)
    ]

    static func calculate(_ input: TaxInput) -> TaxResult {
        let fs = input.filingStatus
        let w2Wages = input.w2s.reduce(0) { $0 + $1.wages }
        let scheduleCNet = scheduleCNet(input)
        let cap = netCapitalItems(input)
        let netCapGains = cap.netCapGains
        let ordDiv = max(0, input.ordinaryDividends - input.qualifiedDividends)
        let rentalNet = input.rentalIncome - input.rentalExpenses
        let provisionalAGI = w2Wages + scheduleCNet + ordDiv + input.interestIncome + cap.netSTCG
            + rentalNet + input.otherIncome + input.iraDistributions + netCapGains - cap.ordinaryLossDeduction
        let ssTaxable = ssTaxable(input.socialSecurityBenefits, agi: max(0, provisionalAGI), fs: fs)
        let grossIncome = provisionalAGI + ssTaxable

        let netSEPositive = max(0, scheduleCNet)
        let seTax = seTax(netSEPositive, w2Wages: w2Wages)
        let halfSE = seTax / 2
        let studentLoan = studentLoanDeduction(input.studentLoanInterest, agi: max(0, grossIncome), fs: fs)
        let agi1 = max(0, grossIncome - halfSE - input.sepIraContribution)
        let iraDeduction = iraDeduction(input, agi: agi1)
        let hsaDed = hsaDeduction(input)
        let seHI = min(input.seHealthInsurance, netSEPositive)
        let totalAdj = halfSE + studentLoan + iraDeduction + hsaDed + seHI + input.sepIraContribution
        let agi = max(0, grossIncome - totalAdj)

        let std = standardDeduction(input)
        let saltCap = saltCap(fs: fs, magi: agi)
        let salt = min(input.propertyTax + input.stateTax, saltCap)
        let charity = input.charitableCash + min(input.charitableNonCash, agi * 0.30)
        let medDed = max(0, input.medicalExpenses - agi * 0.075)
        let itemized = salt + charity + medDed + input.mortgageInterest
        let deduction = max(std, itemized)
        let usingItemized = itemized > std
        let seniorBonus = seniorBonus(input, agi: agi)
        let qbi = qbiDeduction(scheduleCNet, agi: agi, netCapGains: netCapGains, fs: fs)
        let taxableIncome = max(0, agi - deduction - seniorBonus - qbi)
        let ordinaryTaxableIncome = max(0, taxableIncome - netCapGains)

        let regularTax = regularTax(ordinaryTaxableIncome, fs: fs)
        let capGainsTax = capGainsTax(netCapGains, ordIncome: ordinaryTaxableIncome, fs: fs)
        let earlyDistPenalty = input.earlyDist ? input.iraDistributions * 0.10 : 0
        let totalTaxBeforeCredits = regularTax + capGainsTax + seTax + earlyDistPenalty

        let ctc = childTaxCredit(input, agi: agi, taxLiability: totalTaxBeforeCredits)
        let childCare = childCareCredit(input, agi: agi)
        let ed = educationCredits(input, agi: agi)
        let eitc = earnedIncomeCredit(input, agi: agi, earnedIncome: w2Wages + netSEPositive)
        let saver = saverCredit(input.saverContribution != 0 ? input.saverContribution : input.iraContribution, agi: agi, fs: fs)
        let totalNonRef = min(totalTaxBeforeCredits, ctc.nonRef + childCare + ed.aotcNonRef + ed.llc + saver)
        let totalRef = ctc.ref + ed.aotcRef + eitc
        let totalTax = max(0, totalTaxBeforeCredits - totalNonRef)

        let w2Withheld = input.w2s.reduce(0) { $0 + $1.federalWithheld }
        let est = input.estimatedPayments.reduce(0, +)
        let totalPayments = w2Withheld + input.additionalWithheld + est + totalRef
        let balance = totalPayments - totalTax
        let safeHarbor = agi > 150_000 ? 1.10 : 1.00
        let annualEst = max(0, totalTax * safeHarbor - (w2Withheld + input.additionalWithheld))

        return TaxResult(
            grossIncome: grossIncome, w2Wages: w2Wages, scheduleCNet: scheduleCNet, agi: agi,
            stdDed: std, itemized: itemized, deduction: deduction, usingItemized: usingItemized,
            salt: salt, saltCap: saltCap, qbi: qbi, seniorBonus: seniorBonus,
            taxableIncome: taxableIncome, ordinaryTaxableIncome: ordinaryTaxableIncome,
            regularTax: regularTax, capGainsTax: capGainsTax, seTax: seTax,
            totalTaxBeforeCredits: totalTaxBeforeCredits, ctcNonRef: ctc.nonRef, ctcRef: ctc.ref,
            eitc: eitc, saverCred: saver, totalTax: totalTax, totalPayments: totalPayments,
            balance: balance, ordinaryLossDeduction: cap.ordinaryLossDeduction,
            quarterlyEst: annualEst / 4, annualEstNeeded: annualEst, safeHarborMultiplier: safeHarbor,
            netCapGains: netCapGains
        )
    }

    static func regularTax(_ income: Double, fs: FilingStatus) -> Double {
        if income <= 0 { return 0 }
        var tax = 0.0, prev = 0.0
        for (top, rate) in brackets[fs] ?? brackets[.single]! {
            if income <= prev { break }
            tax += (min(income, top) - prev) * rate
            prev = top
        }
        return tax
    }

    static func seTax(_ netSE: Double, w2Wages: Double) -> Double {
        if netSE <= 0 { return 0 }
        let base = netSE * 0.9235
        let remaining = max(0, ssWageBase - max(0, w2Wages))
        return min(base, remaining) * 0.124 + base * 0.029
    }

    static func hasMeaningfulSession(_ input: TaxInput) -> Bool {
        input.w2s.contains { $0.wages > 0 }
            || !input.freelanceItems.isEmpty
            || input.businessRevenue > 0
            || input.ordinaryDividends > 0
            || input.interestIncome > 0
            || !input.firstName.isEmpty || !input.lastName.isEmpty
            || !input.dependents.isEmpty
    }

    private static func standardDeduction(_ input: TaxInput) -> Double {
        let fs = input.filingStatus
        var ded = stdDed[fs] ?? 16_100
        let addl = stdDedSenior[fs] ?? 2_050
        if input.age >= 65 { ded += addl }
        if input.blind { ded += addl }
        if [.mfj, .mfs, .qss].contains(fs) && input.spouseAge >= 65 { ded += addl }
        if input.spouseBlind && [.mfj, .mfs, .qss].contains(fs) { ded += addl }
        return ded
    }

    private static func seniorBonus(_ input: TaxInput, agi: Double) -> Double {
        if input.filingStatus == .mfs { return 0 }
        var bonus = 0.0
        if input.age >= 65 { bonus += 6_000 }
        if [.mfj, .qss].contains(input.filingStatus) && input.spouseAge >= 65 { bonus += 6_000 }
        if bonus == 0 { return 0 }
        let start = [.mfj, .qss].contains(input.filingStatus) ? 150_000.0 : 75_000.0
        return max(0, bonus - max(0, agi - start) * 0.06)
    }

    private static func scheduleCNet(_ input: TaxInput) -> Double {
        let freelance = input.freelanceItems.reduce(0) { $0 + $1.amount }
        let exp = input.expenses
        let raw = exp.advertising + exp.legalProfessional + exp.officeExpense + exp.software + exp.phone
            + exp.travel + exp.meals * 0.5 + exp.contractLabor + exp.insurance + exp.rent
            + exp.depreciation + exp.education + exp.other + exp.cogs
        return input.businessRevenue + freelance - raw - homeOffice(input) - vehicle(input)
    }

    private static func homeOffice(_ input: TaxInput) -> Double {
        guard input.hasHomeOffice else { return 0 }
        if input.homeOfficeMethod == "simplified" { return min(300, input.officeSqft) * 5 }
        guard input.homeSqft > 0 else { return 0 }
        return input.homeExpenses * (input.officeSqftActual / input.homeSqft)
    }

    private static func vehicle(_ input: TaxInput) -> Double {
        guard input.hasVehicle else { return 0 }
        if input.vehicleMethod == "mileage" {
            if input.bizMilesH1 != 0 || input.bizMilesH2 != 0 {
                return input.bizMilesH1 * mileageH1 + input.bizMilesH2 * mileageH2
            }
            return input.bizMiles * mileageH1
        }
        return input.vehicleActualExp * min(100, input.vehicleBizPct) / 100
    }

    private static func ssTaxable(_ benefits: Double, agi: Double, fs: FilingStatus) -> Double {
        if benefits == 0 { return 0 }
        let prov = agi + benefits * 0.5
        let (low, high) = fs == .mfj ? (32_000.0, 44_000.0) : (25_000.0, 34_000.0)
        if prov <= low { return 0 }
        if prov <= high { return min(benefits * 0.5, (prov - low) * 0.5) }
        return min(benefits * 0.85, (high - low) * 0.5 + (prov - high) * 0.85)
    }

    private static func qbiDeduction(_ scheduleCNet: Double, agi: Double, netCapGains: Double, fs: FilingStatus) -> Double {
        if scheduleCNet <= 0 { return 0 }
        let taxableInc = max(0, agi - netCapGains)
        let base = min(scheduleCNet * 0.2, taxableInc * 0.2)
        let (lower, upper): (Double, Double)
        if fs == .mfj || fs == .qss { (lower, upper) = (403_500, 553_500) }
        else if fs == .mfs { (lower, upper) = (201_775, 276_775) }
        else { (lower, upper) = (201_750, 276_750) }
        if agi <= lower { return max(0, base) }
        if agi >= upper { return 0 }
        return max(0, base * (1 - (agi - lower) / (upper - lower)))
    }

    private static func iraDeduction(_ input: TaxInput, agi: Double) -> Double {
        if input.iraContribution == 0 { return 0 }
        let limit = input.age >= 50 ? iraLimit + iraCatchup : iraLimit
        let contribution = min(input.iraContribution, limit)
        if !input.coveredByPlan && !input.spouseCoveredByPlan { return contribution }
        var phaseLow = 0.0, phaseHigh = 0.0
        if input.coveredByPlan {
            switch input.filingStatus {
            case .mfj, .qss: (phaseLow, phaseHigh) = (129_000, 149_000)
            case .mfs: (phaseLow, phaseHigh) = (0, 10_000)
            default: (phaseLow, phaseHigh) = (81_000, 91_000)
            }
        } else if input.spouseCoveredByPlan && [.mfj, .qss].contains(input.filingStatus) {
            (phaseLow, phaseHigh) = (242_000, 252_000)
        }
        if phaseLow == 0 && input.filingStatus != .mfs { return contribution }
        if agi <= phaseLow { return contribution }
        if agi >= phaseHigh { return 0 }
        return (contribution * (phaseHigh - agi) / (phaseHigh - phaseLow) / 10).rounded() * 10
    }

    private static func studentLoanDeduction(_ interest: Double, agi: Double, fs: FilingStatus) -> Double {
        if interest == 0 || fs == .mfs { return 0 }
        let (low, high) = fs == .mfj ? (175_000.0, 205_000.0) : (85_000.0, 100_000.0)
        if agi >= high { return 0 }
        let deductible = min(interest, 2_500)
        if agi <= low { return deductible }
        return deductible * (high - agi) / (high - low)
    }

    private static func hsaDeduction(_ input: TaxInput) -> Double {
        let limit = input.hsaCoverage == "family" ? hsaFamily : hsaSelf
        let catchup = input.age >= 55 ? 1_000.0 : 0
        return min(input.hsaContribution, limit + catchup)
    }

    private static func childTaxCredit(_ input: TaxInput, agi: Double, taxLiability: Double) -> (nonRef: Double, ref: Double) {
        let count = input.dependents.filter { $0.age < 17 }.count
        if count == 0 { return (0, 0) }
        let threshold = [.mfj, .qss].contains(input.filingStatus) ? 400_000.0 : 200_000.0
        let reduction = max(0, ceil((agi - threshold) / 1_000)) * 50
        let credit = max(0, Double(count) * ctcAmount - reduction)
        let earned = input.w2s.reduce(0) { $0 + $1.wages } + max(0, scheduleCNet(input))
        let actcEarned = min(Double(count) * actcMax, max(0, earned - 2_500) * 0.15)
        let nonRef = min(credit, max(0, taxLiability))
        let ref = min(max(0, credit - nonRef), actcEarned)
        return (nonRef, ref)
    }

    private static func childCareCredit(_ input: TaxInput, agi: Double) -> Double {
        let qualifying = input.dependents.filter { $0.age < 13 }.count
        if qualifying == 0 { return 0 }
        let adj = max(0, input.childCareExpenses - input.depCareFSA)
        let qual = min(adj, qualifying >= 2 ? 6_000 : 3_000)
        var rate = 0.35
        if agi > 15_000 { rate = max(0.20, 0.35 - floor((agi - 15_000) / 2_000) * 0.01) }
        return qual * rate
    }

    private static func educationCredits(_ input: TaxInput, agi: Double) -> (aotcNonRef: Double, aotcRef: Double, llc: Double) {
        let (low, high) = [.mfj, .qss].contains(input.filingStatus) ? (160_000.0, 180_000.0) : (80_000.0, 90_000.0)
        let ratio = agi >= high ? 0 : agi <= low ? 1 : (high - agi) / (high - low)
        var aotcNonRef = 0.0, aotcRef = 0.0, llc = 0.0
        for ed in input.educationItems {
            if ed.type == "aotc" && ed.year <= 4 {
                let raw = min(2_000, ed.expenses) + min(max(0, ed.expenses - 2_000), 2_000) * 0.25
                let credit = raw * ratio
                aotcRef += credit * 0.4
                aotcNonRef += credit * 0.6
            } else if ed.type == "llc" {
                llc = min(llc + min(ed.expenses, 10_000) * 0.2 * ratio, 2_000)
            }
        }
        return (aotcNonRef, aotcRef, llc)
    }

    private static func earnedIncomeCredit(_ input: TaxInput, agi: Double, earnedIncome: Double) -> Double {
        if input.filingStatus == .mfs { return 0 }
        let investment = input.ordinaryDividends + input.interestIncome + max(0, input.longTermGains) + max(0, input.shortTermGains)
        if investment > 12_200 { return 0 }
        let kids = min(input.dependents.filter { $0.age < 19 || $0.age < 24 }.count, 3)
        if kids == 0 && (input.age < 25 || input.age >= 65) { return 0 }
        let maxCredits = [664.0, 4_427, 7_316, 8_231]
        let limits = input.filingStatus == .mfj
            ? [26_820.0, 58_863, 65_899, 70_244]
            : [19_540.0, 51_593, 58_629, 62_974]
        let ei = min(earnedIncome, agi)
        if ei <= 0 || agi > limits[kids] { return 0 }
        let maxC = maxCredits[kids]
        let limit = limits[kids]
        let phaseRange = limit * 0.25
        let phaseStart = limit - phaseRange
        if agi > phaseStart { return maxC * max(0, (limit - agi) / phaseRange) }
        let rates = [0.0765, 0.34, 0.40, 0.45]
        let phaseInEnd = maxC / rates[kids]
        if ei < phaseInEnd { return ei * rates[kids] }
        return maxC
    }

    private static func saverCredit(_ contrib: Double, agi: Double, fs: FilingStatus) -> Double {
        let (lim50, lim20, lim10): (Double, Double, Double)
        if fs == .mfj { (lim50, lim20, lim10) = (48_500, 52_500, 80_500) }
        else if fs == .hoh { (lim50, lim20, lim10) = (36_375, 39_375, 60_375) }
        else { (lim50, lim20, lim10) = (24_250, 26_250, 40_250) }
        if agi > lim10 { return 0 }
        let base = min(contrib, fs == .mfj ? 4_000 : 2_000)
        let rate = agi <= lim50 ? 0.50 : agi <= lim20 ? 0.20 : 0.10
        return base * rate
    }

    private static func saltCap(fs: FilingStatus, magi: Double) -> Double {
        let cap = fs == .mfs ? 20_200.0 : 40_400.0
        let floor = fs == .mfs ? 5_000.0 : 10_000.0
        let start = fs == .mfs ? 252_500.0 : 505_000.0
        if magi <= start { return cap }
        return max(floor, cap - 0.30 * (magi - start))
    }

    private static func capGainsTax(_ gains: Double, ordIncome: Double, fs: FilingStatus) -> Double {
        if gains <= 0 { return 0 }
        let (thresh0, thresh15) = ltcg[fs] ?? (49_450, 545_500)
        let room0 = max(0, thresh0 - ordIncome)
        let inZero = min(gains, room0)
        let inFifteen = min(max(0, gains - room0), thresh15 - max(ordIncome, thresh0))
        let inTwenty = max(0, gains - inZero - inFifteen)
        return inFifteen * 0.15 + inTwenty * 0.20
    }

    private static func netCapitalItems(_ input: TaxInput) -> (netSTCG: Double, netCapGains: Double, ordinaryLossDeduction: Double) {
        var st = input.shortTermGains
        var lt = input.longTermGains
        var cf = max(0, input.capLossCarryforward)
        let qd = max(0, input.qualifiedDividends)
        if cf > 0 {
            if st < 0 { st -= cf; cf = 0 }
            else if lt < 0 { lt -= cf; cf = 0 }
            else {
                let useLt = min(cf, max(0, lt)); lt -= useLt; cf -= useLt
                let useSt = min(cf, max(0, st)); st -= useSt; cf -= useSt
                if cf > 0 { st -= cf }
            }
        }
        if st < 0 && lt > 0 { let off = min(-st, lt); st += off; lt -= off }
        else if lt < 0 && st > 0 { let off = min(-lt, st); lt += off; st -= off }
        let leftover = max(0, -(min(0, st) + min(0, lt)))
        let limit = input.filingStatus == .mfs ? 1_500.0 : 3_000.0
        return (max(0, st), max(0, lt) + qd, min(limit, leftover))
    }
}
