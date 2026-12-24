# TaxRight 2026

> Free US federal tax estimator for tax year 2026 — right in your browser.

**Live app → [shaz010.github.io/taxright](https://shaz010.github.io/taxright)**

No account. No paywall. Calculations stay on your device.

TaxRight is an estimator only. It is not tax advice and does not e-file with the IRS.

---

## What it covers

TaxRight handles all three major taxpayer situations in a single, guided flow:

| User type | Key features |
|---|---|
| **W-2 employee** | Multiple jobs, withholding, investment income, rental income |
| **Freelancer / 1099** | Schedule C, SE tax, QBI deduction, 1099-K wizard |
| **Small business owner** | Full Schedule C, home office (simplified or actual), vehicle deduction |

### 2026 IRS figures

- Tax brackets for all 5 filing statuses
- Standard deductions: $16,100 / $32,200 / $24,150
- LTCG thresholds, EITC amounts, CTC ($2,200), QBI income limits
- SE tax base (92.35%), SS wage cap ($184,500), 2026 mileage rates (72.5¢ / 76¢)

### Features

- **Audit risk score** — flags specific IRS triggers: high meal ratios, 100% vehicle use, Schedule C losses, large charitable deductions
- **Live estimate counter** — updates as you type
- **Standard vs. itemized gap** — shows how much you'd gain by itemizing
- **1099-K wizard** — classifies payment app income
- **Quarterly estimate planner** — 2027 due dates with safe-harbor amounts
- **Session save / restore** — export your estimate as JSON, import it later

---

## Tech

Browser app with a shared calculation engine. No backend.

```
index.html      ← UI
tax-engine.js   ← 2026 tax math, import validation, XSS escaping
sw.js           ← offline cache
```

External CDN resources:
- [Chart.js](https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.min.js) — waterfall and bracket charts
- [Google Fonts — Inter](https://fonts.googleapis.com) — typography

## iOS / iPadOS

Native SwiftUI app: `ios/TaxRight/TaxRight.xcodeproj`. See `ios/APP_STORE_CHECKLIST.md`.

Privacy: [privacy.html](privacy.html) · Support: [support.html](support.html)

## Tests

```
node --check tax-engine.js
node --check sw.js
node --test tests/*.test.js
```

---

## Roadmap

- [ ] State income tax module
- [ ] PDF export of completed estimate summary
- [ ] Accessibility audit (WCAG 2.1 AA)
- [ ] Mobile layout refinements
- [ ] Multi-year comparison
- [ ] Form 8829 (home office) print-ready output
- [ ] CPA review request flow

---

## Contributing

PRs welcome. Before submitting:

1. Verify any changed IRS figures against official IRS publications for tax year 2026
2. Test the full 7-step flow for all three user types
3. Check dark mode and print styles
4. Run the Node test suite

---

## Disclaimer

TaxRight is an educational estimator, not licensed tax advice, and it does not e-file with the IRS. Verify critical figures with a qualified tax professional or the IRS directly before filing.

---

## License

MIT © 2024 Shaz
