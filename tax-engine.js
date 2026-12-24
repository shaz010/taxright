// TaxRight 2026 — pure calculation engine (browser + Node)
(function (root, factory) {
  const api = factory();
  if (typeof module === 'object' && module.exports) module.exports = api;
  root.TaxEngine = api;
})(typeof globalThis !== 'undefined' ? globalThis : this, function () {
  const TAX_YEAR = 2026;
  const FILING_YEAR = TAX_YEAR + 1;
  const SAVE_KEY = 'taxright_2026_session';
  const LEGACY_SAVE_KEYS = ['taxright_2025_session', 'taxright_2024_session'];

  const BRACKETS = {
    single: [[12400, .10], [50400, .12], [105700, .22], [201775, .24], [256225, .32], [640600, .35], [Infinity, .37]],
    mfj:    [[24800, .10], [100800, .12], [211400, .22], [403550, .24], [512450, .32], [768700, .35], [Infinity, .37]],
    mfs:    [[12400, .10], [50400, .12], [105700, .22], [201775, .24], [256225, .32], [384350, .35], [Infinity, .37]],
    hoh:    [[17700, .10], [67450, .12], [105700, .22], [201750, .24], [256200, .32], [640600, .35], [Infinity, .37]],
    qss:    [[24800, .10], [100800, .12], [211400, .22], [403550, .24], [512450, .32], [768700, .35], [Infinity, .37]],
  };
  const LTCG_THRESH = {
    single: [49450, 545500], mfj: [98900, 613700], mfs: [49450, 306850], hoh: [66200, 579600], qss: [98900, 613700],
  };
  const STD_DED = { single: 16100, mfj: 32200, mfs: 16100, hoh: 24150, qss: 32200 };
  const STD_DED_SENIOR = { single: 2050, mfj: 1650, mfs: 1650, hoh: 2050, qss: 1650 };
  const SS_WAGE_BASE = 184500;
  const HSA_LIMIT = { self: 4400, family: 8750 };
  const IRA_LIMIT = 7500;
  const IRA_CATCHUP = 1100;
  const CTC_AMOUNT = 2200;
  const ACTC_MAX = 1700;
  const MILEAGE_H1 = 0.725;
  const MILEAGE_H2 = 0.76;
  const SALT_CAP = { default: 40400, mfs: 20200 };
  const SALT_FLOOR = { default: 10000, mfs: 5000 };
  const SALT_PHASE_START = { default: 505000, mfs: 252500 };
  const QBI_THRESH = {
    mfj: [403500, 553500],
    mfs: [201775, 276775],
    other: [201750, 276750],
  };
  const STUDENT_LOAN_PHASE = { mfj: [175000, 205000], other: [85000, 100000] };
  const EITC = {
    maxCredits: [664, 4427, 7316, 8231],
    singleLimits: [19540, 51593, 58629, 62974],
    mfjLimits: [26820, 58863, 65899, 70244],
    investmentLimit: 12200,
  };
  const SAVER = {
    mfj: { lim50: 48500, lim20: 52500, lim10: 80500 },
    hoh: { lim50: 36375, lim20: 39375, lim10: 60375 },
    other: { lim50: 24250, lim20: 26250, lim10: 40250 },
  };
  const IRA_PHASE = {
    covered: { single: [81000, 91000], hoh: [81000, 91000], mfj: [129000, 149000], mfs: [0, 10000], qss: [129000, 149000] },
    spouseCovered: [242000, 252000],
  };
  const CAP_LOSS_LIMIT = { default: 3000, mfs: 1500 };
  const EST_DATES_NEXT = [
    { q: 'Q1 2027', period: 'Jan 1 – Mar 31', due: 'April 15, 2027' },
    { q: 'Q2 2027', period: 'Apr 1 – May 31', due: 'June 15, 2027' },
    { q: 'Q3 2027', period: 'Jun 1 – Aug 31', due: 'September 15, 2027' },
    { q: 'Q4 2027', period: 'Sep 1 – Dec 31', due: 'January 18, 2028' },
  ];
  const EST_DATES_CURRENT = [
    { label: 'Q1 Payment (paid April 15, 2026)', due: 'April 15, 2026' },
    { label: 'Q2 Payment (paid June 15, 2026)', due: 'June 15, 2026' },
    { label: 'Q3 Payment (paid Sept 15, 2026)', due: 'September 15, 2026' },
    { label: 'Q4 Payment (paid Jan 15, 2027)', due: 'January 15, 2027' },
  ];

  function defaultState() {
    return {
      profiles: [],
      filingStatus: 'single', firstName: '', lastName: '',
      age: 0, spouseAge: 0, blind: false, spouseBlind: false,
      dependents: [],
      w2s: [],
      freelanceItems: [],
      ordinaryDividends: 0, qualifiedDividends: 0,
      interestIncome: 0, shortTermGains: 0, longTermGains: 0,
      capLossCarryforward: 0,
      rentalIncome: 0, rentalExpenses: 0,
      socialSecurityBenefits: 0, otherIncome: 0,
      iraDistributions: 0, earlyDist: false,
      k1099Total: 0,
      businessRevenue: 0,
      expenses: {
        advertising: 0, legalProfessional: 0, officeExpense: 0, software: 0, phone: 0,
        travel: 0, meals: 0, contractLabor: 0, insurance: 0, rent: 0, depreciation: 0,
        education: 0, other: 0, cogs: 0,
      },
      hasHomeOffice: false, homeOfficeMethod: 'simplified', officeSqft: 150,
      officeSqftActual: 0, homeSqft: 0, homeExpenses: 0,
      hasVehicle: false, vehicleMethod: 'mileage',
      bizMiles: 0, bizMilesH1: 0, bizMilesH2: 0, totalMiles: 0, vehicleActualExp: 0, vehicleBizPct: 0,
      studentLoanInterest: 0, iraContribution: 0,
      coveredByPlan: false, spouseCoveredByPlan: false,
      hsaContribution: 0, hsaCoverage: 'self',
      seHealthInsurance: 0, sepIraContribution: 0,
      mortgageInterest: 0, propertyTax: 0, stateTax: 0,
      charitableCash: 0, charitableNonCash: 0, medicalExpenses: 0,
      childCareExpenses: 0, depCareFSA: 0,
      educationItems: [],
      saverContribution: 0,
      additionalWithheld: 0,
      estimatedPayments: [0, 0, 0, 0],
    };
  }

  const S = defaultState();

  function resetState() {
    const fresh = defaultState();
    Object.keys(S).forEach((k) => { delete S[k]; });
    Object.assign(S, fresh);
    return S;
  }

  function escapeHtml(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function isPlainObject(v) {
    return !!v && typeof v === 'object' && !Array.isArray(v);
  }

  function num(v, fallback) {
    const n = +v;
    return Number.isFinite(n) ? n : (fallback || 0);
  }

  function sanitizeW2(item) {
    const src = isPlainObject(item) ? item : {};
    return {
      employer: String(src.employer || '').slice(0, 120),
      wages: Math.max(0, num(src.wages)),
      federalWithheld: Math.max(0, num(src.federalWithheld)),
      stateWithheld: Math.max(0, num(src.stateWithheld)),
    };
  }

  function sanitizeFreelance(item) {
    const src = isPlainObject(item) ? item : {};
    return { source: String(src.source || '').slice(0, 120), amount: Math.max(0, num(src.amount)) };
  }

  function sanitizeDependent(item) {
    const src = isPlainObject(item) ? item : {};
    const rel = ['child', 'parent', 'sibling', 'other'].includes(src.relationship) ? src.relationship : 'child';
    return { name: String(src.name || '').slice(0, 120), age: Math.max(0, Math.min(120, num(src.age))), relationship: rel };
  }

  function sanitizeEducation(item) {
    const src = isPlainObject(item) ? item : {};
    return {
      name: String(src.name || '').slice(0, 120),
      expenses: Math.max(0, num(src.expenses)),
      type: src.type === 'llc' ? 'llc' : 'aotc',
      year: Math.max(1, Math.min(4, num(src.year, 1) || 1)),
    };
  }

  function validateImportedState(raw) {
    if (!isPlainObject(raw)) return { ok: false, error: 'Imported file is not a TaxRight session object.' };
    const allowedStatus = ['single', 'mfj', 'mfs', 'hoh', 'qss'];
    if (raw.filingStatus && !allowedStatus.includes(raw.filingStatus)) {
      return { ok: false, error: 'Imported filing status is invalid.' };
    }
    const next = defaultState();
    const blocked = new Set(['__proto__', 'prototype', 'constructor']);
    Object.keys(raw).forEach((key) => {
      if (blocked.has(key) || !(key in next)) return;
      next[key] = raw[key];
    });
    next.profiles = Array.isArray(raw.profiles) ? raw.profiles.filter((p) => ['employee', 'freelancer', 'investor'].includes(p)) : [];
    next.filingStatus = allowedStatus.includes(raw.filingStatus) ? raw.filingStatus : 'single';
    next.firstName = String(raw.firstName || '').slice(0, 80);
    next.lastName = String(raw.lastName || '').slice(0, 80);
    next.age = Math.max(0, Math.min(120, num(raw.age)));
    next.spouseAge = Math.max(0, Math.min(120, num(raw.spouseAge)));
    next.blind = !!raw.blind;
    next.spouseBlind = !!raw.spouseBlind;
    next.dependents = Array.isArray(raw.dependents) ? raw.dependents.slice(0, 20).map(sanitizeDependent) : [];
    next.w2s = Array.isArray(raw.w2s) ? raw.w2s.slice(0, 20).map(sanitizeW2) : [];
    next.freelanceItems = Array.isArray(raw.freelanceItems) ? raw.freelanceItems.slice(0, 40).map(sanitizeFreelance) : [];
    next.educationItems = Array.isArray(raw.educationItems) ? raw.educationItems.slice(0, 10).map(sanitizeEducation) : [];
    const numericKeys = [
      'ordinaryDividends', 'qualifiedDividends', 'interestIncome', 'shortTermGains', 'longTermGains',
      'capLossCarryforward', 'rentalIncome', 'rentalExpenses', 'socialSecurityBenefits', 'otherIncome',
      'iraDistributions', 'k1099Total', 'businessRevenue', 'officeSqft', 'officeSqftActual', 'homeSqft',
      'homeExpenses', 'bizMiles', 'bizMilesH1', 'bizMilesH2', 'totalMiles', 'vehicleActualExp', 'vehicleBizPct',
      'studentLoanInterest', 'iraContribution', 'hsaContribution', 'seHealthInsurance', 'sepIraContribution',
      'mortgageInterest', 'propertyTax', 'stateTax', 'charitableCash', 'charitableNonCash', 'medicalExpenses',
      'childCareExpenses', 'depCareFSA', 'saverContribution', 'additionalWithheld',
    ];
    numericKeys.forEach((k) => { next[k] = num(raw[k]); });
    next.shortTermGains = num(raw.shortTermGains);
    next.longTermGains = num(raw.longTermGains);
    next.capLossCarryforward = Math.max(0, num(raw.capLossCarryforward));
    next.earlyDist = !!raw.earlyDist;
    next.hasHomeOffice = !!raw.hasHomeOffice;
    next.homeOfficeMethod = raw.homeOfficeMethod === 'actual' ? 'actual' : 'simplified';
    next.hasVehicle = !!raw.hasVehicle;
    next.vehicleMethod = raw.vehicleMethod === 'actual' ? 'actual' : 'mileage';
    next.coveredByPlan = !!raw.coveredByPlan;
    next.spouseCoveredByPlan = !!raw.spouseCoveredByPlan;
    next.hsaCoverage = raw.hsaCoverage === 'family' ? 'family' : 'self';
    const exp = isPlainObject(raw.expenses) ? raw.expenses : {};
    Object.keys(next.expenses).forEach((k) => { next.expenses[k] = Math.max(0, num(exp[k])); });
    const pays = Array.isArray(raw.estimatedPayments) ? raw.estimatedPayments : [0, 0, 0, 0];
    next.estimatedPayments = [0, 1, 2, 3].map((i) => Math.max(0, num(pays[i])));
    if (!next.w2s.length) next.w2s.push(sanitizeW2({}));
    if (!next.bizMilesH1 && !next.bizMilesH2 && next.bizMiles) next.bizMilesH1 = next.bizMiles;
    return { ok: true, state: next };
  }

  function applyState(data) {
    const checked = validateImportedState(data);
    if (!checked.ok) return checked;
    resetState();
    Object.assign(S, checked.state);
    S.expenses = Object.assign({}, checked.state.expenses);
    S.dependents = checked.state.dependents.map((d) => Object.assign({}, d));
    S.w2s = checked.state.w2s.map((w) => Object.assign({}, w));
    S.freelanceItems = checked.state.freelanceItems.map((f) => Object.assign({}, f));
    S.educationItems = checked.state.educationItems.map((e) => Object.assign({}, e));
    S.estimatedPayments = checked.state.estimatedPayments.slice();
    S.profiles = checked.state.profiles.slice();
    return { ok: true };
  }

  function formValuesFromState(state) {
    const src = state || S;
    const values = {
      'first-name': src.firstName || '',
      'last-name': src.lastName || '',
      age: src.age || '',
      'spouse-age': src.spouseAge || '',
      'blind-check': !!src.blind,
      'spouse-blind-check': !!src.spouseBlind,
      'ord-div': src.ordinaryDividends || '',
      'qual-div': src.qualifiedDividends || '',
      'interest-income': src.interestIncome || '',
      stcg: src.shortTermGains || '',
      ltcg: src.longTermGains || '',
      'cap-loss-cf': src.capLossCarryforward || '',
      'rental-income': src.rentalIncome || '',
      'rental-expenses': src.rentalExpenses || '',
      'ss-benefits': src.socialSecurityBenefits || '',
      'other-income': src.otherIncome || '',
      'ira-distributions': src.iraDistributions || '',
      'k1099-total': src.k1099Total || '',
      'biz-revenue': src.businessRevenue || '',
      'office-sqft': src.officeSqft || '',
      'office-sqft-actual': src.officeSqftActual || '',
      'home-sqft': src.homeSqft || '',
      'home-expenses': src.homeExpenses || '',
      'biz-miles-h1': src.bizMilesH1 || '',
      'biz-miles-h2': src.bizMilesH2 || '',
      'total-miles': src.totalMiles || '',
      'vehicle-actual-exp': src.vehicleActualExp || '',
      'vehicle-biz-pct': src.vehicleBizPct || '',
      'student-loan-int': src.studentLoanInterest || '',
      'ira-contrib': src.iraContribution || '',
      'hsa-contrib': src.hsaContribution || '',
      'se-health': src.seHealthInsurance || '',
      'sep-ira': src.sepIraContribution || '',
      'mortgage-interest': src.mortgageInterest || '',
      'property-tax': src.propertyTax || '',
      'state-income-tax': src.stateTax || '',
      'charity-cash': src.charitableCash || '',
      'charity-noncash': src.charitableNonCash || '',
      'medical-expenses': src.medicalExpenses || '',
      'childcare-exp': src.childCareExpenses || '',
      'dep-care-fsa': src.depCareFSA || '',
      'saver-contrib': src.saverContribution || '',
      'extra-withholding': src.additionalWithheld || '',
      'est-q1': (src.estimatedPayments && src.estimatedPayments[0]) || '',
      'est-q2': (src.estimatedPayments && src.estimatedPayments[1]) || '',
      'est-q3': (src.estimatedPayments && src.estimatedPayments[2]) || '',
      'est-q4': (src.estimatedPayments && src.estimatedPayments[3]) || '',
      'early-dist': src.earlyDist ? 'yes' : 'no',
      'covered-by-plan': src.coveredByPlan ? 'yes' : 'no',
      'spouse-plan': src.spouseCoveredByPlan ? 'yes' : 'no',
      'hsa-coverage': src.hsaCoverage === 'family' ? 'family' : 'self',
      filingStatus: src.filingStatus || 'single',
    };
    const exp = src.expenses || {};
    values['exp-advertising'] = exp.advertising || '';
    values['exp-legal'] = exp.legalProfessional || '';
    values['exp-office'] = exp.officeExpense || '';
    values['exp-software'] = exp.software || '';
    values['exp-phone'] = exp.phone || '';
    values['exp-travel'] = exp.travel || '';
    values['exp-meals'] = exp.meals || '';
    values['exp-contract'] = exp.contractLabor || '';
    values['exp-insurance'] = exp.insurance || '';
    values['exp-rent'] = exp.rent || '';
    values['exp-depreciation'] = exp.depreciation || '';
    values['exp-education'] = exp.education || '';
    values['exp-other'] = exp.other || '';
    values['exp-cogs'] = exp.cogs || '';
    return values;
  }

  function hasMeaningfulSession(data) {
    if (!isPlainObject(data)) return false;
    return (Array.isArray(data.w2s) && data.w2s.some((w) => +w.wages > 0))
      || (Array.isArray(data.freelanceItems) && data.freelanceItems.length > 0)
      || +data.businessRevenue > 0
      || +data.ordinaryDividends > 0
      || +data.interestIncome > 0
      || !!(data.firstName || data.lastName)
      || (Array.isArray(data.dependents) && data.dependents.length > 0);
  }

  function calcRegularTax(income, fs) {
    if (income <= 0) return 0;
    const brackets = BRACKETS[fs] || BRACKETS.single;
    let tax = 0, prev = 0;
    for (const [top, rate] of brackets) {
      if (income <= prev) break;
      tax += (Math.min(income, top) - prev) * rate;
      prev = top;
    }
    return tax;
  }

  function getMarginalRate(income, fs) {
    if (income <= 0) return .10;
    const brackets = BRACKETS[fs] || BRACKETS.single;
    for (const [top, rate] of brackets) {
      if (income <= top) return rate;
    }
    return .37;
  }

  function getNextBracketRoom(income, fs) {
    const brackets = BRACKETS[fs] || BRACKETS.single;
    for (const [top] of brackets) {
      if (income <= top) return top - income;
    }
    return 0;
  }

  function calcCapGainsTax(gains, ordIncome, fs) {
    if (gains <= 0) return 0;
    const [thresh0, thresh15] = LTCG_THRESH[fs] || LTCG_THRESH.single;
    const room0 = Math.max(0, thresh0 - ordIncome);
    const inZero = Math.min(gains, room0);
    const inFifteen = Math.min(Math.max(0, gains - room0), thresh15 - Math.max(ordIncome, thresh0));
    const inTwenty = Math.max(0, gains - inZero - inFifteen);
    return inFifteen * .15 + inTwenty * .20;
  }

  function calcSeniorBonus(agi, fs) {
    if (fs === 'mfs') return 0;
    const age = S.age || 0, sa = S.spouseAge || 0;
    let bonus = 0;
    if (age >= 65) bonus += 6000;
    if ((fs === 'mfj' || fs === 'qss') && sa >= 65) bonus += 6000;
    if (!bonus) return 0;
    const start = (fs === 'mfj' || fs === 'qss') ? 150000 : 75000;
    const reduction = Math.max(0, agi - start) * 0.06;
    return Math.max(0, bonus - reduction);
  }

  function calcStdDed() {
    const fs = S.filingStatus;
    let ded = STD_DED[fs] || STD_DED.single;
    const addl = STD_DED_SENIOR[fs] || STD_DED_SENIOR.single;
    const age = S.age || 0, sa = S.spouseAge || 0;
    if (age >= 65) ded += addl;
    if (S.blind) ded += addl;
    if ((fs === 'mfj' || fs === 'mfs' || fs === 'qss') && sa >= 65) ded += addl;
    if (S.spouseBlind && (fs === 'mfj' || fs === 'mfs' || fs === 'qss')) ded += addl;
    return ded;
  }

  function calcHomeOfficeDeduction() {
    if (!S.hasHomeOffice) return 0;
    if (S.homeOfficeMethod === 'simplified') return Math.min(300, +S.officeSqft || 0) * 5;
    const sqft = +S.officeSqftActual || 0, homeSqft = +S.homeSqft || 0;
    if (!homeSqft) return 0;
    return (+S.homeExpenses || 0) * (sqft / homeSqft);
  }

  function calcVehicleDeduction() {
    if (!S.hasVehicle) return 0;
    if (S.vehicleMethod === 'mileage') {
      const h1 = +S.bizMilesH1 || 0;
      const h2 = +S.bizMilesH2 || 0;
      if (h1 || h2) return h1 * MILEAGE_H1 + h2 * MILEAGE_H2;
      return (+S.bizMiles || 0) * MILEAGE_H1;
    }
    const pct = Math.min(100, +S.vehicleBizPct || 0) / 100;
    return (+S.vehicleActualExp || 0) * pct;
  }

  function calcScheduleCNet() {
    const freelanceTotal = S.freelanceItems.reduce((s, f) => s + (+f.amount || 0), 0);
    const bizRev = (+S.businessRevenue || 0) + freelanceTotal;
    const exp = S.expenses;
    const rawExpenses =
      (+exp.advertising || 0) + (+exp.legalProfessional || 0) + (+exp.officeExpense || 0) +
      (+exp.software || 0) + (+exp.phone || 0) + (+exp.travel || 0) + (+exp.meals || 0) * .5 +
      (+exp.contractLabor || 0) + (+exp.insurance || 0) + (+exp.rent || 0) +
      (+exp.depreciation || 0) + (+exp.education || 0) + (+exp.other || 0) + (+exp.cogs || 0);
    return bizRev - rawExpenses - calcHomeOfficeDeduction() - calcVehicleDeduction();
  }

  function calcSETax(netSE, w2Wages) {
    if (netSE <= 0) return 0;
    const base = netSE * 0.9235;
    const remainingSS = Math.max(0, SS_WAGE_BASE - Math.max(0, +w2Wages || 0));
    const ssBase = Math.min(base, remainingSS);
    return ssBase * 0.124 + base * 0.029;
  }

  function calcSSRaxable(benefits, agi) {
    if (!benefits) return 0;
    const prov = agi + benefits * 0.5;
    const fs = S.filingStatus;
    const [low, high] = fs === 'mfj' ? [32000, 44000] : [25000, 34000];
    if (prov <= low) return 0;
    if (prov <= high) return Math.min(benefits * 0.5, (prov - low) * 0.5);
    const tier1 = (high - low) * 0.5;
    const tier2 = (prov - high) * 0.85;
    return Math.min(benefits * 0.85, tier1 + tier2);
  }

  function calcQBI(scheduleCNet, agi, netCapGains, fs) {
    if (scheduleCNet <= 0) return 0;
    const taxableInc = Math.max(0, agi - netCapGains);
    const baseQBI = Math.min(scheduleCNet * 0.2, taxableInc * 0.2);
    const [lower, upper] = fs === 'mfj' || fs === 'qss' ? QBI_THRESH.mfj : (fs === 'mfs' ? QBI_THRESH.mfs : QBI_THRESH.other);
    if (agi <= lower) return Math.max(0, baseQBI);
    if (agi >= upper) return 0;
    const ratio = (agi - lower) / (upper - lower);
    return Math.max(0, baseQBI * (1 - ratio));
  }

  function calcIRADeduction(contrib, agi, fs) {
    if (!contrib || S.iraType === 'roth') return 0;
    const age = S.age || 0;
    const limit = age >= 50 ? IRA_LIMIT + IRA_CATCHUP : IRA_LIMIT;
    const contribution = Math.min(+contrib || 0, limit);
    if (!S.coveredByPlan && !S.spouseCoveredByPlan) return contribution;
    let [phaseLow, phaseHigh] = [0, 0];
    if (S.coveredByPlan) {
      [phaseLow, phaseHigh] = IRA_PHASE.covered[fs] || IRA_PHASE.covered.single;
    } else if (S.spouseCoveredByPlan && (fs === 'mfj' || fs === 'qss')) {
      [phaseLow, phaseHigh] = IRA_PHASE.spouseCovered;
    }
    if (!phaseLow && fs !== 'mfs') return contribution;
    if (agi <= phaseLow) return contribution;
    if (agi >= phaseHigh) return 0;
    const ratio = (phaseHigh - agi) / (phaseHigh - phaseLow);
    return Math.round(contribution * ratio / 10) * 10;
  }

  function calcStudentLoanDeduction(interest, agi, fs) {
    if (!interest) return 0;
    if (fs === 'mfs') return 0;
    const [low, high] = fs === 'mfj' ? STUDENT_LOAN_PHASE.mfj : STUDENT_LOAN_PHASE.other;
    if (agi >= high) return 0;
    const deductible = Math.min(+interest || 0, 2500);
    if (agi <= low) return deductible;
    return deductible * (high - agi) / (high - low);
  }

  function calcHSADeduction(contrib, coverage) {
    const limit = coverage === 'family' ? HSA_LIMIT.family : HSA_LIMIT.self;
    const catchup = (S.age || 0) >= 55 ? 1000 : 0;
    return Math.min(+contrib || 0, limit + catchup);
  }

  function calcCTC(agi, fs, taxLiability) {
    const qualifying = S.dependents.filter((d) => (+d.age || 0) < 17);
    const count = qualifying.length;
    if (!count) return { nonRef: 0, ref: 0, credit: 0 };
    const maxCredit = count * CTC_AMOUNT;
    const threshold = (fs === 'mfj' || fs === 'qss') ? 400000 : 200000;
    const reduction = Math.max(0, Math.ceil((agi - threshold) / 1000)) * 50;
    const credit = Math.max(0, maxCredit - reduction);
    const earnedIncome = S.w2s.reduce((s, w) => s + (+w.wages || 0), 0) + Math.max(0, calcScheduleCNet());
    const actcMax = count * ACTC_MAX;
    const actcEarned = Math.min(actcMax, Math.max(0, earnedIncome - 2500) * 0.15);
    const liability = Math.max(0, +taxLiability || 0);
    const nonRef = Math.min(credit, liability);
    const unused = Math.max(0, credit - nonRef);
    const ref = Math.min(unused, actcEarned);
    return { nonRef, ref, credit };
  }

  function calcChildCareCredit(expenses, agi) {
    const qualifying = S.dependents.filter((d) => (+d.age || 0) < 13).length;
    if (!qualifying) return 0;
    const adjExp = Math.max(0, (+expenses || 0) - (+S.depCareFSA || 0));
    const maxQual = qualifying >= 2 ? 6000 : 3000;
    const qualExp = Math.min(adjExp, maxQual);
    let rate = 0.35;
    if (agi > 15000) rate = Math.max(0.20, 0.35 - Math.floor((agi - 15000) / 2000) * 0.01);
    return qualExp * rate;
  }

  function calcEducationCredits(agi, fs) {
    const [phaseLow, phaseHigh] = (fs === 'mfj' || fs === 'qss') ? [160000, 180000] : [80000, 90000];
    const phaseRatio = agi >= phaseHigh ? 0 : agi <= phaseLow ? 1 : (phaseHigh - agi) / (phaseHigh - phaseLow);
    let aotcNonRef = 0, aotcRef = 0, llc = 0;
    for (const ed of S.educationItems) {
      const exp = +ed.expenses || 0;
      if (ed.type === 'aotc' && +ed.year <= 4) {
        const raw = Math.min(2000, exp) * 1 + Math.min(Math.max(0, exp - 2000), 2000) * 0.25;
        const credit = raw * phaseRatio;
        aotcRef += credit * 0.4;
        aotcNonRef += credit * 0.6;
      } else if (ed.type === 'llc') {
        llc = Math.min(llc + Math.min(exp, 10000) * 0.2 * phaseRatio, 2000);
      }
    }
    return { aotcNonRef, aotcRef, llc };
  }

  function calcEITC(agi, earnedIncome, fs) {
    if (fs === 'mfs') return 0;
    const investmentIncome = (+S.ordinaryDividends || 0) + (+S.interestIncome || 0) +
      Math.max(0, +S.longTermGains || 0) + Math.max(0, +S.shortTermGains || 0);
    if (investmentIncome > EITC.investmentLimit) return 0;
    const children = S.dependents.filter((d) => (+d.age || 0) < 19 || +d.age < 24).length;
    const kids = Math.min(children, 3);
    if (kids === 0) {
      const age = S.age || 0;
      if (age < 25 || age >= 65) return 0;
    }
    const limits = (fs === 'mfj') ? EITC.mfjLimits : EITC.singleLimits;
    const ei = Math.min(earnedIncome, agi);
    if (ei <= 0 || agi > limits[kids]) return 0;
    const maxC = EITC.maxCredits[kids];
    const limit = limits[kids];
    const phaseRange = limit * 0.25;
    const phaseStart = limit - phaseRange;
    if (agi > phaseStart) return maxC * Math.max(0, (limit - agi) / phaseRange);
    const phaseInRates = [.0765, .34, .40, .45];
    const phaseInEnd = maxC / phaseInRates[kids];
    if (ei < phaseInEnd) return ei * phaseInRates[kids];
    return maxC;
  }

  function calcSaverCredit(contrib, agi, fs) {
    const band = fs === 'mfj' ? SAVER.mfj : (fs === 'hoh' ? SAVER.hoh : SAVER.other);
    if (agi > band.lim10) return 0;
    const maxContrib = fs === 'mfj' ? 4000 : 2000;
    const base = Math.min(+contrib || 0, maxContrib);
    const rate = agi <= band.lim50 ? 0.50 : agi <= band.lim20 ? 0.20 : 0.10;
    return base * rate;
  }

  function saltCapFor(fs, magi) {
    const cap = fs === 'mfs' ? SALT_CAP.mfs : SALT_CAP.default;
    const floor = fs === 'mfs' ? SALT_FLOOR.mfs : SALT_FLOOR.default;
    const start = fs === 'mfs' ? SALT_PHASE_START.mfs : SALT_PHASE_START.default;
    if (magi <= start) return cap;
    return Math.max(floor, cap - 0.30 * (magi - start));
  }

  function netCapitalItems() {
    let st = +S.shortTermGains || 0;
    let lt = +S.longTermGains || 0;
    let cf = Math.max(0, +S.capLossCarryforward || 0);
    const qd = Math.max(0, +S.qualifiedDividends || 0);

    if (cf > 0) {
      if (st < 0) { st -= cf; cf = 0; }
      else if (lt < 0) { lt -= cf; cf = 0; }
      else {
        const useLt = Math.min(cf, Math.max(0, lt));
        lt -= useLt; cf -= useLt;
        const useSt = Math.min(cf, Math.max(0, st));
        st -= useSt; cf -= useSt;
        if (cf > 0) st -= cf;
      }
    }
    if (st < 0 && lt > 0) {
      const off = Math.min(-st, lt);
      st += off; lt -= off;
    } else if (lt < 0 && st > 0) {
      const off = Math.min(-lt, st);
      lt += off; st -= off;
    }
    const leftoverLoss = Math.max(0, -(Math.min(0, st) + Math.min(0, lt)));
    const limit = S.filingStatus === 'mfs' ? CAP_LOSS_LIMIT.mfs : CAP_LOSS_LIMIT.default;
    const ordinaryLossDeduction = Math.min(limit, leftoverLoss);
    return {
      netSTCG: Math.max(0, st),
      netLTCG: Math.max(0, lt),
      qualifiedDividends: qd,
      netCapGains: Math.max(0, lt) + qd,
      ordinaryLossDeduction,
    };
  }

  function calcAuditRisk(grossIncome, scheduleCNet, usingItemized, itemized, agi) {
    let score = 10;
    const factors = [];
    if (scheduleCNet !== 0) {
      score += 5;
      const mealsPct = (+S.expenses.meals || 0) / Math.max(1, Math.abs(scheduleCNet) || 1);
      if (scheduleCNet > 0 && mealsPct > 0.05) { score += 12; factors.push({ icon: '🍽️', label: 'High meals-to-revenue ratio', detail: `${(mealsPct * 100).toFixed(1)}% of revenue — IRS norm is under 2-3% for most industries`, level: 'high' }); }
      const travelPct = (+S.expenses.travel || 0) / Math.max(1, Math.abs(scheduleCNet) || 1);
      if (scheduleCNet > 0 && travelPct > 0.15) { score += 8; factors.push({ icon: '✈️', label: 'High travel expenses', detail: `${(travelPct * 100).toFixed(1)}% of revenue — keep detailed receipts & itineraries`, level: 'med' }); }
      if (S.hasHomeOffice) { score += 6; factors.push({ icon: '🏠', label: 'Home office claimed', detail: 'Ensure space is used exclusively for business. Measure and document sq footage.', level: 'med' }); }
      if (S.hasVehicle && S.vehicleMethod === 'mileage' && S.vehicleBizPct >= 100) { score += 15; factors.push({ icon: '🚗', label: '100% vehicle business use claimed', detail: 'Nearly always scrutinized. The IRS assumes personal use exists.', level: 'high' }); }
      if (scheduleCNet < -5000) { score += 12; factors.push({ icon: '📉', label: 'Schedule C loss claimed', detail: 'Losses claimed 3+ years in a row trigger hobby-loss scrutiny (§183). Document profit motive.', level: 'high' }); }
    }
    if (usingItemized) {
      const charityPct = ((+S.charitableCash || 0) + (+S.charitableNonCash || 0)) / Math.max(1, grossIncome);
      if (charityPct > 0.10) { score += 10; factors.push({ icon: '🏛️', label: 'Large charitable deductions', detail: `${(charityPct * 100).toFixed(1)}% of income donated — get written acknowledgment for all gifts $250+`, level: 'high' }); }
    }
    if ((+S.ordinaryDividends || 0) > 50000) { score += 5; factors.push({ icon: '💹', label: 'Significant investment income', detail: 'Ensure all basis is reported correctly — IRS receives 1099-B data from brokers.', level: 'low' }); }
    if (grossIncome > 200000) { score += 5; factors.push({ icon: '📊', label: 'Higher income bracket', detail: 'Returns over $200K face higher audit rates. Ensure all forms are complete.', level: 'low' }); }
    if (score < 20) factors.push({ icon: '✅', label: 'Low overall risk profile', detail: 'Your return looks straightforward. Standard documentation should be sufficient.', level: 'low' });
    const level = score < 25 ? 'Low' : score < 50 ? 'Moderate' : 'Elevated';
    return { score: Math.min(100, score), level, factors };
  }

  function recalc() {
    const fs = S.filingStatus;
    const w2Wages = S.w2s.reduce((s, w) => s + (+w.wages || 0), 0);
    const scheduleCNet = calcScheduleCNet();
    const cap = netCapitalItems();
    const netCapGains = cap.netCapGains;
    const netSTCG = cap.netSTCG;
    const ordDiv = Math.max(0, (+S.ordinaryDividends || 0) - (+S.qualifiedDividends || 0));
    const interest = +S.interestIncome || 0;
    const rentalNet = (+S.rentalIncome || 0) - (+S.rentalExpenses || 0);
    const baseSS = +S.socialSecurityBenefits || 0;
    const other = +S.otherIncome || 0;
    const iraDist = +S.iraDistributions || 0;
    const provisionalAGI = w2Wages + scheduleCNet + ordDiv + interest + netSTCG + rentalNet + other + iraDist + netCapGains - cap.ordinaryLossDeduction;
    const ssTaxable = calcSSRaxable(baseSS, Math.max(0, provisionalAGI));
    const grossIncome = provisionalAGI + ssTaxable;

    const netSEPositive = Math.max(0, scheduleCNet);
    const seTax = calcSETax(netSEPositive, w2Wages);
    const halfSE = seTax / 2;

    const studentLoan = calcStudentLoanDeduction(S.studentLoanInterest, Math.max(0, grossIncome), fs);
    const agi1 = Math.max(0, grossIncome - halfSE - (+S.sepIraContribution || 0));
    const iraDeduction = calcIRADeduction(S.iraContribution, agi1, fs);
    const hsaDed = calcHSADeduction(S.hsaContribution, S.hsaCoverage);
    const seHI = Math.min(+S.seHealthInsurance || 0, netSEPositive);
    const totalAdj = halfSE + studentLoan + iraDeduction + hsaDed + seHI + (+S.sepIraContribution || 0);
    const agi = Math.max(0, grossIncome - totalAdj);

    const stdDed = calcStdDed();
    const saltCap = saltCapFor(fs, agi);
    const salt = Math.min((+S.propertyTax || 0) + (+S.stateTax || 0), saltCap);
    const charity = (+S.charitableCash || 0) + Math.min(+S.charitableNonCash || 0, agi * 0.30);
    const medFloor = agi * 0.075;
    const medDed = Math.max(0, (+S.medicalExpenses || 0) - medFloor);
    const mortgage = +S.mortgageInterest || 0;
    const itemized = salt + charity + medDed + mortgage;
    const deduction = Math.max(stdDed, itemized);
    const usingItemized = itemized > stdDed;
    const seniorBonus = calcSeniorBonus(agi, fs);

    const qbi = calcQBI(scheduleCNet, agi, netCapGains, fs);
    const taxableIncome = Math.max(0, agi - deduction - seniorBonus - qbi);
    const ordinaryTaxableIncome = Math.max(0, taxableIncome - netCapGains);

    const regularTax = calcRegularTax(ordinaryTaxableIncome, fs);
    const capGainsTax = calcCapGainsTax(netCapGains, ordinaryTaxableIncome, fs);
    const earlyDistPenalty = S.earlyDist ? iraDist * 0.10 : 0;
    const totalTaxBeforeCredits = regularTax + capGainsTax + seTax + earlyDistPenalty;

    const ctc = calcCTC(agi, fs, totalTaxBeforeCredits);
    const childCareCred = calcChildCareCredit(S.childCareExpenses, agi);
    const edCreds = calcEducationCredits(agi, fs);
    const eitc = calcEITC(agi, w2Wages + netSEPositive, fs);
    const saverCred = calcSaverCredit(S.saverContribution || S.iraContribution, agi, fs);
    const totalNonRef = Math.min(totalTaxBeforeCredits, ctc.nonRef + childCareCred + edCreds.aotcNonRef + edCreds.llc + saverCred);
    const totalRef = ctc.ref + edCreds.aotcRef + eitc;
    const totalTax = Math.max(0, totalTaxBeforeCredits - totalNonRef);

    const w2Withheld = S.w2s.reduce((s, w) => s + (+w.federalWithheld || 0), 0);
    const estPayments = S.estimatedPayments.reduce((s, p) => s + (+p || 0), 0);
    const totalPayments = w2Withheld + (+S.additionalWithheld || 0) + estPayments + totalRef;
    const balance = totalPayments - totalTax;
    const effectiveRate = grossIncome > 0 ? (totalTax / grossIncome) * 100 : 0;
    const marginalRate = getMarginalRate(ordinaryTaxableIncome, fs);
    const nextBracketRoom = getNextBracketRoom(ordinaryTaxableIncome, fs);

    const safeHarborMultiplier = agi > 150000 ? 1.10 : 1.00;
    const totalSafeHarborAmt = totalTax * safeHarborMultiplier;
    const annualEstNeeded = Math.max(0, totalSafeHarborAmt - (w2Withheld + (+S.additionalWithheld || 0)));
    const quarterlyEst = annualEstNeeded / 4;
    const risk = calcAuditRisk(Math.max(0, grossIncome), scheduleCNet, usingItemized, itemized, agi);

    return {
      grossIncome, w2Wages, scheduleCNet, netSEPositive, netCapGains, ordDiv, interest, ssTaxable,
      ordinaryDividends: +S.ordinaryDividends || 0, ordinaryLossDeduction: cap.ordinaryLossDeduction,
      seTax, halfSE, studentLoan, iraDeduction, hsaDed, seHI, totalAdj, agi,
      stdDed, salt, saltCap, charity, medDed, mortgage, itemized, deduction, usingItemized, seniorBonus,
      qbi, taxableIncome, ordinaryTaxableIncome,
      regularTax, capGainsTax, earlyDistPenalty, totalTaxBeforeCredits,
      ctcNonRef: ctc.nonRef, ctcRef: ctc.ref, childCareCred, edAotcNonRef: edCreds.aotcNonRef,
      edAotcRef: edCreds.aotcRef, edLLC: edCreds.llc, eitc, saverCred,
      totalNonRef, totalRef, totalTax,
      w2Withheld, estPayments, totalPayments, balance,
      effectiveRate, marginalRate, nextBracketRoom,
      quarterlyEst, annualEstNeeded, safeHarborMultiplier,
      risk,
    };
  }

  return {
    TAX_YEAR, FILING_YEAR, SAVE_KEY, LEGACY_SAVE_KEYS,
    BRACKETS, LTCG_THRESH, STD_DED, STD_DED_SENIOR, SS_WAGE_BASE, HSA_LIMIT,
    IRA_LIMIT, IRA_CATCHUP, CTC_AMOUNT, ACTC_MAX, MILEAGE_H1, MILEAGE_H2,
    SALT_CAP, QBI_THRESH, STUDENT_LOAN_PHASE, EITC, SAVER, EST_DATES_NEXT, EST_DATES_CURRENT,
    S, defaultState, resetState, applyState, validateImportedState, hasMeaningfulSession, formValuesFromState, escapeHtml,
    calcRegularTax, getMarginalRate, getNextBracketRoom, calcCapGainsTax, calcStdDed, calcSeniorBonus,
    calcScheduleCNet, calcHomeOfficeDeduction, calcVehicleDeduction, calcSETax, calcSSRaxable,
    calcQBI, calcIRADeduction, calcStudentLoanDeduction, calcHSADeduction, calcCTC,
    calcChildCareCredit, calcEducationCredits, calcEITC, calcSaverCredit, calcAuditRisk,
    netCapitalItems, saltCapFor, recalc,
  };
});
