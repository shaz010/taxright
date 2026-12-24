import XCTest
@testable import TaxRightEngine

final class TaxEngineTests: XCTestCase {
    func testTaxYearAndStandardDeductions() {
        XCTAssertEqual(TaxEngine.taxYear, 2026)
        XCTAssertEqual(TaxEngine.stdDed[.single], 16_100)
        XCTAssertEqual(TaxEngine.stdDed[.mfj], 32_200)
        XCTAssertEqual(TaxEngine.stdDed[.hoh], 24_150)
    }

    func test2026Constants() {
        XCTAssertEqual(TaxEngine.brackets[.single]?.first?.0, 12_400)
        XCTAssertEqual(TaxEngine.ssWageBase, 184_500)
        XCTAssertEqual(TaxEngine.hsaSelf, 4_400)
        XCTAssertEqual(TaxEngine.hsaFamily, 8_750)
        XCTAssertEqual(TaxEngine.ctcAmount, 2_200)
        XCTAssertEqual(TaxEngine.saltCapDefault, 40_400)
    }

    func testSimpleSingleW2Uses2026StandardDeduction() {
        var input = TaxInput()
        input.age = 35
        input.w2s = [W2Entry(employer: "Acme", wages: 50_000, federalWithheld: 4_000)]
        let result = TaxEngine.calculate(input)
        XCTAssertEqual(result.stdDed, 16_100)
        XCTAssertEqual(result.taxableIncome, 33_900)
        XCTAssertGreaterThan(result.regularTax, 0)
    }

    func testCTCAppliesNonrefundablePortionFirst() {
        var input = TaxInput()
        input.age = 35
        input.w2s = [W2Entry(employer: "Acme", wages: 40_000, federalWithheld: 0)]
        input.dependents = [Dependent(name: "Kid", age: 8, relationship: "child")]
        let result = TaxEngine.calculate(input)
        XCTAssertGreaterThan(result.totalTaxBeforeCredits, 2_200)
        XCTAssertEqual(result.ctcNonRef, 2_200)
        XCTAssertEqual(result.ctcRef, 0)
        XCTAssertEqual((result.totalTaxBeforeCredits - result.ctcNonRef) * 100, result.totalTax * 100, accuracy: 0.5)
    }

    func testScheduleCLossReducesAGI() {
        var input = TaxInput()
        input.age = 35
        input.w2s = [W2Entry(employer: "Acme", wages: 60_000, federalWithheld: 8_000)]
        input.businessRevenue = 1_000
        input.expenses.other = 11_000
        let result = TaxEngine.calculate(input)
        XCTAssertEqual(result.scheduleCNet, -10_000)
        XCTAssertEqual(result.grossIncome, 50_000)
        XCTAssertEqual(result.agi, 50_000)
    }

    func testSETaxCoordinatesW2Wages() {
        var input = TaxInput()
        input.age = 35
        input.w2s = [W2Entry(employer: "Acme", wages: 160_000, federalWithheld: 30_000)]
        input.businessRevenue = 50_000
        let result = TaxEngine.calculate(input)
        let seBase = 50_000 * 0.9235
        let expected = min(seBase, max(0, 184_500 - 160_000)) * 0.124 + seBase * 0.029
        XCTAssertEqual(result.seTax, expected, accuracy: 0.001)
        let uncoordinated = min(seBase, 184_500) * 0.124 + seBase * 0.029
        XCTAssertLessThan(result.seTax, uncoordinated)
    }

    func testCapitalLossCarryforwardOffsetsOrdinaryIncome() {
        var input = TaxInput()
        input.age = 35
        input.w2s = [W2Entry(employer: "Acme", wages: 50_000, federalWithheld: 5_000)]
        input.capLossCarryforward = 3_000
        let result = TaxEngine.calculate(input)
        XCTAssertEqual(result.ordinaryLossDeduction, 3_000)
        XCTAssertEqual(result.grossIncome, 47_000)
        XCTAssertEqual(result.agi, 47_000)
    }

    func testHSALimitAndStudentLoanPhaseoutAndQBIAndSaver() {
        var hsa = TaxInput()
        hsa.age = 40
        hsa.hsaContribution = 4_400
        XCTAssertEqual(TaxEngine.calculate(hsa).agi, 0) // no income; deduction cannot create negative AGI from zero
        var loan = TaxInput()
        loan.age = 35
        loan.w2s = [W2Entry(wages: 80_000, federalWithheld: 8_000)]
        loan.studentLoanInterest = 2_500
        let loanResult = TaxEngine.calculate(loan)
        XCTAssertEqual(loanResult.agi, 77_500, accuracy: 0.01)

        var qbi = TaxInput()
        qbi.age = 35
        qbi.businessRevenue = 50_000
        let qbiResult = TaxEngine.calculate(qbi)
        XCTAssertGreaterThan(qbiResult.qbi, 0)

        var saver = TaxInput()
        saver.age = 35
        saver.w2s = [W2Entry(wages: 22_000, federalWithheld: 0)]
        saver.saverContribution = 2_000
        XCTAssertEqual(TaxEngine.calculate(saver).saverCred, 1_000, accuracy: 0.01)
    }

    func testMeaningfulSessionAndBlankSession() {
        XCTAssertFalse(TaxEngine.hasMeaningfulSession(TaxInput()))
        var input = TaxInput()
        input.firstName = "Sam"
        XCTAssertTrue(TaxEngine.hasMeaningfulSession(input))
    }

    func testJSONRoundTripPreservesEstimateInputs() throws {
        var input = TaxInput()
        input.filingStatus = .hoh
        input.firstName = "Sam"
        input.lastName = "Lee"
        input.age = 41
        input.ordinaryDividends = 1_200
        input.businessRevenue = 8_000
        input.propertyTax = 3_500
        input.estimatedPayments = [100, 200, 300, 400]
        input.w2s = [W2Entry(employer: "Northwind", wages: 55_000, federalWithheld: 6_100)]
        input.dependents = [Dependent(name: "Ava", age: 9)]
        input.expenses.meals = 250
        input.expenses.software = 90
        let data = try JSONEncoder().encode(input)
        let decoded = try JSONDecoder().decode(TaxInput.self, from: data)
        XCTAssertEqual(decoded.firstName, "Sam")
        XCTAssertEqual(decoded.filingStatus, .hoh)
        XCTAssertEqual(decoded.w2s.first?.wages, 55_000)
        XCTAssertEqual(decoded.estimatedPayments[3], 400)
        XCTAssertEqual(decoded.expenses.meals, 250)
    }

    func testQuarterlyPlannerUsesSafeHarbor() {
        var input = TaxInput()
        input.age = 35
        input.w2s = [W2Entry(wages: 90_000, federalWithheld: 4_000)]
        let result = TaxEngine.calculate(input)
        XCTAssertEqual(result.safeHarborMultiplier, 1.0)
        XCTAssertGreaterThan(result.quarterlyEst, 0)
        XCTAssertEqual(result.annualEstNeeded, result.quarterlyEst * 4, accuracy: 0.01)
    }
}
