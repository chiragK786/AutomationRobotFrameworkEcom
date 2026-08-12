# SauceDemo E-Commerce Automation (Robot Framework)

SDET-style end-to-end automation for [Sauce Demo](https://www.saucedemo.com) — a public e-commerce sandbox used widely for UI test demos.

Built for portfolio / resume showcase: Page Object Model, tagged suites (smoke / regression / negative / e2e), Jenkins pipeline, and Robot HTML reporting.

## What is covered

| Area | Cases |
|------|--------|
| Smoke | App up, login, single-item checkout |
| Login | Positive + locked / bad creds / empty field validation |
| Inventory | Product count, A–Z / Z–A / price sorts, cart badge |
| Cart | Add / remove / continue shopping / empty cart edge |
| Checkout | Form validation + finish order |
| E2E | Multi-item purchase, mid-flow remove, price-sort path |

## Project layout

```
config/                 Shared settings (browser, URL, timeouts)
variables/              Users + product test data (YAML)
resources/
  common/               Browser open/close, screenshots
  pages/                Page objects (locators + actions)
  keywords/             Business flows (checkout journey, etc.)
tests/
  smoke/                Gate suite for CI
  login/                Positive + negative auth
  inventory/            Catalogue + sorting
  cart/                 Cart behaviour
  checkout/             Checkout validation + confirm
  e2e/                  Full purchase journeys
reports/                HTML report, log, screenshots (generated)
Jenkinsfile             Declarative CI pipeline
run_tests.sh            Local runner (same flags as Jenkins)
docs/                   Project documentation (MD + PDF)
```

## Prerequisites

- Python 3.10+
- Google Chrome (or Chromium) installed
- ChromeDriver managed automatically via Selenium 4 / Selenium Manager

## Quick start

```bash
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
chmod +x run_tests.sh

# Smoke only (fast feedback)
./run_tests.sh smoke

# Full regression
./run_tests.sh all

# Headed browser locally
HEADLESS=false ./run_tests.sh smoke
```

Open `reports/report.html` when the run finishes.

### Useful Robot commands

```bash
# By tag
robot --outputdir reports --include smoke tests/
robot --outputdir reports --include negative tests/
robot --outputdir reports --include e2e tests/

# Parallel (optional)
pabot --processes 2 --outputdir reports tests/
```

## Jenkins

1. Install plugins: **Robot Framework**, **JUnit**, **Pipeline**.
2. Create a Multibranch / Pipeline job pointing at this repo.
3. Pipeline uses `Jenkinsfile` — parameters:
   - `SUITE`: smoke | regression | e2e | negative | all
   - `BROWSER`: chrome | firefox
   - `HEADLESS`: true/false
4. After each run, the Robot plugin publishes `report.html` / `log.html`, and artifacts under `reports/` are archived (including failure screenshots).

Pass threshold defaults: **90%** stable, **75%** unstable (tweak in `Jenkinsfile` if needed).

## Design notes

- **Page Object Model** — locators live in `resources/pages/`; tests never hard-code CSS/XPath.
- **Layered keywords** — `ApplicationKeywords` compose page actions into journeys.
- **Tags** — `smoke`, `regression`, `negative`, `e2e`, `critical` for selective CI.
- **Data externalised** — credentials and SKUs in YAML under `variables/`.
- **Evidence on fail** — screenshot dumped to `reports/screenshots/`.

## Documentation

- Markdown: [`docs/PROJECT_DOCUMENTATION.md`](docs/PROJECT_DOCUMENTATION.md)
- PDF: [`docs/SauceDemo_Ecom_Automation_SDET_Guide.pdf`](docs/SauceDemo_Ecom_Automation_SDET_Guide.pdf)

Regenerate PDF:

```bash
source .venv/bin/activate
python docs/generate_pdf.py
```

## Resume one-liner (optional)

> Designed and implemented Robot Framework E2E automation for an e-commerce storefront (Page Object Model, smoke/regression/negative suites, Jenkins CI with HTML Robot reports).

## License

Demo / portfolio project. Sauce Demo is owned by Sauce Labs; used here only as a public test target.
