# SauceDemo E-Commerce UI Automation

## SDET Portfolio Project — Technical Documentation

**Framework:** Robot Framework + SeleniumLibrary  
**Application Under Test:** https://www.saucedemo.com  
**CI:** Jenkins (Declarative Pipeline)  
**Reporting:** Robot Framework HTML (`report.html`, `log.html`) + xUnit  

---

## 1. Purpose

This project demonstrates how a mid-level / SDET engineer structures UI automation for an e-commerce storefront:

- Maintainable Page Object Model
- Separation of test data, keywords, and cases
- Tag-based suite selection for CI feedback loops
- Jenkins pipeline with archived HTML reports and failure screenshots
- Coverage across smoke, positive, negative, regression, and end-to-end flows

It is intentionally built against **Sauce Demo**, a stable public shopping site, so recruiters and reviewers can clone and run it without private credentials or VPN.

---

## 2. Scope of Testing

### 2.1 Functional areas

| Module | What we verify |
|--------|----------------|
| Authentication | Valid login, logout, locked user, bad password, empty fields |
| Inventory | Catalogue count, sort (name/price), add/remove badge updates |
| Cart | Item persistence, remove on cart page, continue shopping |
| Checkout | Required-field validation, overview totals visible, order complete |
| E2E purchase | Single/multi item journeys including mid-flow edits |

### 2.2 Test types mapped to tags

| Type | Tag(s) | Intent |
|------|--------|--------|
| Smoke | `smoke`, `critical` | Fast gate before merge / nightly deep run |
| Positive | `positive`, `regression` | Expected happy paths |
| Negative | `negative` | Validation & auth failures |
| Regression | `regression` | Broader UI behaviour |
| End-to-End | `e2e` | Cross-page business journeys |
| Edge | `edge` | Known product quirks (e.g. empty cart checkout) |

---

## 3. Architecture

```
tests/  ──►  keywords/  ──►  pages/  ──►  Browser (Selenium)
                 ▲
           variables/ + config/
```

### Layers

1. **Tests** (`tests/**/*.robot`) — readable scenarios, assertions at business level, tags only.
2. **Application keywords** — multi-step journeys (e.g. `Complete Purchase For Products`).
3. **Page objects** — locators + single-page actions (`LoginPage`, `InventoryPage`, …).
4. **Browser keywords** — driver lifecycle, headless flags, failure screenshots.
5. **Config / data** — YAML for URL, timeouts, users, SKUs.

Tests do **not** embed CSS/XPath. That keeps churn localised when the UI changes.

---

## 4. Directory Reference

| Path | Role |
|------|------|
| `config/settings.yaml` | Browser, headless, base URL, waits |
| `variables/users.yaml` | Demo users + expected error strings |
| `variables/products.yaml` | Product names, sort labels, checkout customer |
| `resources/common/BrowserKeywords.resource` | Open/close browser, screenshots |
| `resources/pages/*.resource` | Page objects |
| `resources/keywords/ApplicationKeywords.resource` | Shared business flows |
| `tests/smoke` | CI gate |
| `tests/login` | Auth positive + negative |
| `tests/inventory` | Catalogue & sorting |
| `tests/cart` | Cart behaviour |
| `tests/checkout` | Checkout validation + confirm |
| `tests/e2e` | Full purchase paths |
| `Jenkinsfile` | Declarative pipeline |
| `run_tests.sh` | Local runner matching CI flags |
| `reports/` | Generated HTML + screenshots |

---

## 5. Application Under Test Notes

Sauce Demo ships several users with the same password (`secret_sauce`):

- `standard_user` — primary happy path
- `locked_out_user` — must show lockout error
- `performance_glitch_user` — slow; covered with extended wait
- Others (`problem_user`, `error_user`, `visual_user`) exist for specialised suites; this project focuses on functional coverage with `standard_user` plus negative auth

Inventory always exposes **6** products. Sort dropdown labels are asserted exactly as rendered in the UI.

---

## 6. How to Run Locally

### 6.1 One-time setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
chmod +x run_tests.sh
```

### 6.2 Execute

```bash
./run_tests.sh smoke        # gate
./run_tests.sh negative     # validation only
./run_tests.sh e2e          # journeys
./run_tests.sh regression
./run_tests.sh all

HEADLESS=false ./run_tests.sh smoke   # watch the browser
```

### 6.3 Artefacts

After a run:

- `reports/report.html` — executive summary (pass/fail, tags, elapsed)
- `reports/log.html` — keyword-level trace (debug failures here)
- `reports/output.xml` — machine-readable; also fed to Jenkins Robot plugin
- `reports/xunit.xml` — JUnit-compatible for generic CI dashboards
- `reports/screenshots/` — captured on failure via test teardown

---

## 7. Jenkins Integration

### 7.1 Required plugins

- Robot Framework Plugin
- JUnit Plugin
- Pipeline / Multibranch Pipeline

### 7.2 Pipeline behaviour (`Jenkinsfile`)

Stages:

1. **Checkout** — SCM
2. **Setup Python** — venv + `pip install -r requirements.txt`
3. **Prepare reports folder**
4. **Run Robot tests** — tag filter from job parameter `SUITE`

Parameters:

- `SUITE`: smoke | regression | all | e2e | negative  
- `BROWSER`: chrome | firefox  
- `HEADLESS`: boolean (default true)

Post-actions:

- Publish Robot HTML report (`passThreshold` 90%, `unstableThreshold` 75%)
- Publish JUnit from `reports/xunit.xml`
- Archive entire `reports/` tree (screenshots included)

### 7.3 Suggested job strategy

| Job | Suite | When |
|-----|-------|------|
| PR gate | smoke | Every pull request |
| Nightly | all / regression | Schedule |
| On-demand | e2e / negative | Manual parameterised build |

---

## 8. Coding Standards Used

These mirror common company SDET conventions:

1. **One page object per screen** — no cross-page locators.
2. **Keywords named as user intent** — `Add Product To Cart By Name`, not `Click Button 3`.
3. **Externalised data** — no magic strings for users/SKUs inside test bodies beyond variable references.
4. **Tags over folders alone** — folders organise; tags select.
5. **Suite-level browser** — one session per suite (faster than per-test relaunch) with navigation resets in `Test Setup`.
6. **Failure evidence** — screenshot keyword in teardown when status is failed.
7. **Documentation rows** — suite/test documentation explains *why*, not just *what*.
8. **No secrets in Git** — demo passwords are public by design; real projects would inject via Jenkins Credentials.

---

## 9. Traceability Matrix (sample)

| Requirement (storefront) | Test case | Tags |
|--------------------------|-----------|------|
| User can sign in | Standard User Logs In Successfully | smoke, login |
| Locked account blocked | Locked Out User Cannot Sign In | negative, security |
| Catalogue visible | Inventory Lists All Six Catalogue Products | smoke, inventory |
| Sort by price | Sort By Price Low To High | regression |
| Add to cart updates badge | Adding Two Products Updates Cart Badge | cart |
| Checkout requires name | Missing First Name Shows Validation Error | negative, checkout |
| Order confirmation | Guest Completes Order With Single Product | e2e, critical |
| Multi-item order | Guest Completes Order With Multiple Products | e2e |

---

## 10. Extending the Suite

Useful next steps for a production-like roadmap:

- API preconditions (create cart via service) to shrink UI flakiness
- Visual checks for `visual_user` with a baseline tool
- Cross-browser matrix (Chrome + Firefox + Edge) in Jenkins parallel stages
- Allure or ReportPortal if the org standard prefers those over stock Robot HTML
- Contract tests for cart price calculation against a pricing service

---

## 11. Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Browser fails to start on CI | Missing Chrome / sandbox | Image with Chrome; flags `--no-sandbox` already set |
| Element not found | App latency / selector drift | Check `log.html`; bump wait; update page object |
| Performance user times out | Slow demo user | Already uses `Wait Until Keyword Succeeds`; raise timeout if agent is cold |
| Reports empty in Jenkins | Wrong `outputPath` | Confirm `reports/` and Robot plugin paths match `Jenkinsfile` |

---

## 12. Portfolio Talking Points

When discussing this project in interviews:

1. Explain **why POM + layered keywords** beat flat scripts for long-term ownership.
2. Show **tag strategy** — smoke as merge gate vs full regression nightly.
3. Walk through a **failed build**: Robot `log.html` → screenshot → locator fix.
4. Call out **negative coverage** — not only happy-path demos.
5. Mention **Jenkins thresholds** turning partial failure into `UNSTABLE` instead of silent green.

---

## 13. Revision History

| Version | Date | Notes |
|---------|------|-------|
| 1.0 | 2026-08 | Initial SDET portfolio release — Sauce Demo E2E + Jenkins + HTML reports |

---

*Generated for portfolio use. Application under test © Sauce Labs (public demo).*
