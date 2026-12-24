# Changelog

All notable changes to TaxRight will be documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [1.2.0] — 2026-12-24

### Added
- Native SwiftUI iOS and iPadOS estimator in `ios/TaxRight/`
- Shared 2026 Swift tax engine and `swift test` suite
- `privacy.html` and `support.html` for App Store Connect URLs
- Mac archive checklist in `ios/APP_STORE_CHECKLIST.md`

### Fixed
- Web progress strip no longer forces a 700px minimum width on phones

---

## [1.1.0] — 2026-12-24

### Fixed
- Session restore no longer overwritten by autosave on page load
- Resume and JSON import refill form fields from saved state
- Start fresh clears stored session data
- Imported JSON is validated; dynamic names are HTML-escaped
- Child Tax Credit applies the nonrefundable portion against tax first
- Schedule C losses reduce AGI
- Self-employment tax coordinates W-2 wages with the Social Security wage base
- Capital loss carryforward can offset up to $3,000 of ordinary income
- Results charts no longer crash when Chart.js is unavailable

### Changed
- Tax year 2026 figures, including OBBBA standard deduction, SALT cap, CTC, SS wage base, HSA, QBI, student loan, and Saver's Credit
- Year labels unified to 2026 across the app, landing page, manifest, and README
- Estimator-only disclaimers and copy; removed e-file / IRS refund wording
- Service worker cache bumped to `taxright-v36`

### Removed
- `Master_Vault_1.html` from the public repository

---

## [1.0.0] — 2024-07-28

### Added
- Full US federal tax preparation for tax year 2024
- Support for W-2 employees, freelancers/self-employed, and small business owners
- 2024 IRS tax brackets for all 5 filing statuses (Single, MFJ, MFS, HOH, QSS)
- Schedule C net profit calculation (revenue, COGS, expenses)
- Self-employment tax (15.3%) with half-SE deduction
- QBI deduction §199A with income phase-outs
- Home office deduction — simplified and actual method
- Vehicle deduction — standard mileage and actual expenses
- Standard vs. itemized deduction optimizer
- Child Tax Credit & Additional CTC
- Child & Dependent Care Credit
- Education credits (American Opportunity & Lifetime Learning)
- Earned Income Tax Credit (EITC)
- Retirement Saver's Credit
- Long-term capital gains thresholds
- 1099-K classification wizard
- Audit risk scoring with specific IRS trigger flags
- Live animated refund/owed counter
- Chart.js waterfall chart and tax bracket position chart
- Quarterly estimated tax planner
- JSON export/import for session persistence
- Dark mode support
- Print-ready styles
- Zero backend — all calculations run in-browser
