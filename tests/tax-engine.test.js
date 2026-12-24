const { describe, it, beforeEach } = require('node:test');
const assert = require('node:assert/strict');
const engine = require('../tax-engine.js');

function reset(overrides = {}) {
  engine.resetState();
  Object.assign(engine.S, overrides);
  if (!engine.S.w2s.length) engine.S.w2s.push({ employer: '', wages: 0, federalWithheld: 0, stateWithheld: 0 });
}

describe('2026 figures', () => {
  it('uses tax year 2026 and official standard deductions', () => {
    assert.equal(engine.TAX_YEAR, 2026);
    assert.deepEqual(engine.STD_DED, { single: 16100, mfj: 32200, mfs: 16100, hoh: 24150, qss: 32200 });
  });

  it('uses 2026 brackets, SS wage base, HSA, QBI, and CTC amounts', () => {
    assert.equal(engine.BRACKETS.single[0][0], 12400);
    assert.equal(engine.SS_WAGE_BASE, 184500);
    assert.deepEqual(engine.HSA_LIMIT, { self: 4400, family: 8750 });
    assert.deepEqual(engine.QBI_THRESH.other, [201750, 276750]);
    assert.equal(engine.CTC_AMOUNT, 2200);
    assert.equal(engine.SALT_CAP.default, 40400);
  });

  it('computes a simple 2026 single W-2 estimate with the 2026 standard deduction', () => {
    reset({ age: 35, w2s: [{ employer: 'Acme', wages: 50000, federalWithheld: 4000, stateWithheld: 0 }] });
    const R = engine.recalc();
    assert.equal(R.stdDed, 16100);
    assert.equal(R.taxableIncome, 33900);
    assert.ok(R.regularTax > 0);
  });
});

describe('fixed tax-math bugs', () => {
  it('applies nonrefundable CTC against tax before refundable ACTC', () => {
    reset({
      age: 35,
      w2s: [{ employer: 'Acme', wages: 40000, federalWithheld: 0, stateWithheld: 0 }],
      dependents: [{ name: 'Kid', age: 8, relationship: 'child' }],
    });
    const R = engine.recalc();
    assert.ok(R.totalTaxBeforeCredits > 2200);
    assert.equal(R.ctcNonRef, 2200);
    assert.equal(R.ctcRef, 0);
    assert.equal(Math.round((R.totalTaxBeforeCredits - R.ctcNonRef) * 100) / 100, Math.round(R.totalTax * 100) / 100);
  });

  it('lets Schedule C losses reduce AGI', () => {
    reset({
      age: 35,
      w2s: [{ employer: 'Acme', wages: 60000, federalWithheld: 8000, stateWithheld: 0 }],
      businessRevenue: 1000,
    });
    engine.S.expenses.other = 11000;
    const R = engine.recalc();
    assert.equal(R.scheduleCNet, -10000);
    assert.equal(R.grossIncome, 50000);
    assert.equal(R.agi, 50000);
  });

  it('coordinates W-2 wages against the Social Security wage base', () => {
    reset({
      age: 35,
      w2s: [{ employer: 'Acme', wages: 160000, federalWithheld: 30000, stateWithheld: 0 }],
      businessRevenue: 50000,
    });
    const R = engine.recalc();
    const seBase = 50000 * 0.9235;
    const expected = Math.min(seBase, Math.max(0, 184500 - 160000)) * 0.124 + seBase * 0.029;
    assert.equal(Math.round(R.seTax * 1000) / 1000, Math.round(expected * 1000) / 1000);
    const uncoordinated = Math.min(seBase, 184500) * 0.124 + seBase * 0.029;
    assert.ok(R.seTax < uncoordinated);
  });

  it('applies up to $3,000 capital loss carryforward against ordinary income with no gains', () => {
    reset({
      age: 35,
      w2s: [{ employer: 'Acme', wages: 50000, federalWithheld: 5000, stateWithheld: 0 }],
      capLossCarryforward: 3000,
    });
    const R = engine.recalc();
    assert.equal(R.ordinaryLossDeduction, 3000);
    assert.equal(R.grossIncome, 47000);
    assert.equal(R.agi, 47000);
  });
});

describe('session restore, import validation, and hydration', () => {
  beforeEach(() => reset());

  it('rejects non-object imports and invalid filing status', () => {
    assert.equal(engine.validateImportedState(null).ok, false);
    assert.equal(engine.validateImportedState({ filingStatus: 'pirate' }).ok, false);
  });

  it('strips unknown keys and sanitizes imported names', () => {
    const result = engine.validateImportedState({
      filingStatus: 'single',
      firstName: 'Jane',
      w2s: [{ employer: '<img src=x onerror=alert(1)>', wages: 42000, federalWithheld: 3000 }],
      unexpected: 'nope',
      __proto__: { polluted: true },
    });
    assert.equal(result.ok, true);
    assert.equal(result.state.unexpected, undefined);
    assert.equal(result.state.w2s[0].employer.includes('<img'), true);
    assert.equal(engine.escapeHtml(result.state.w2s[0].employer), '&lt;img src=x onerror=alert(1)&gt;');
  });

  it('restores imported state and hydrates every mapped form field', () => {
    const payload = {
      filingStatus: 'hoh',
      firstName: 'Sam',
      lastName: 'Lee',
      age: 41,
      ordinaryDividends: 1200,
      businessRevenue: 8000,
      propertyTax: 3500,
      estimatedPayments: [100, 200, 300, 400],
      w2s: [{ employer: 'Northwind', wages: 55000, federalWithheld: 6100 }],
      dependents: [{ name: 'Ava', age: 9, relationship: 'child' }],
      expenses: { meals: 250, software: 90 },
    };
    const applied = engine.applyState(payload);
    assert.equal(applied.ok, true);
    assert.equal(engine.S.firstName, 'Sam');
    assert.equal(engine.S.w2s[0].wages, 55000);
    assert.equal(engine.hasMeaningfulSession(engine.S), true);

    const fields = engine.formValuesFromState(engine.S);
    assert.equal(fields['first-name'], 'Sam');
    assert.equal(fields['last-name'], 'Lee');
    assert.equal(fields.age, 41);
    assert.equal(fields.filingStatus, 'hoh');
    assert.equal(fields['ord-div'], 1200);
    assert.equal(fields['biz-revenue'], 8000);
    assert.equal(fields['property-tax'], 3500);
    assert.equal(fields['est-q1'], 100);
    assert.equal(fields['est-q4'], 400);
    assert.equal(fields['exp-meals'], 250);
    assert.equal(fields['exp-software'], 90);
  });

  it('does not treat a blank default session as meaningful', () => {
    reset();
    assert.equal(engine.hasMeaningfulSession(engine.S), false);
  });
});
