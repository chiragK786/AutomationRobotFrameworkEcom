#!/usr/bin/env python3
"""Generate a clean PDF from the project documentation content.

Keeps formatting simple and readable — suitable for attaching to a resume packet.
"""

from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY, TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.platypus import (
    PageBreak,
    Paragraph,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
    KeepTogether,
    ListFlowable,
    ListItem,
)

OUT = Path(__file__).resolve().parent / "SauceDemo_Ecom_Automation_SDET_Guide.pdf"


def styles():
    base = getSampleStyleSheet()
    return {
        "cover_title": ParagraphStyle(
            "cover_title",
            parent=base["Title"],
            fontSize=22,
            leading=28,
            alignment=TA_CENTER,
            spaceAfter=12,
            textColor=colors.HexColor("#1a2332"),
        ),
        "cover_sub": ParagraphStyle(
            "cover_sub",
            parent=base["Normal"],
            fontSize=12,
            leading=16,
            alignment=TA_CENTER,
            textColor=colors.HexColor("#445066"),
            spaceAfter=6,
        ),
        "h1": ParagraphStyle(
            "h1",
            parent=base["Heading1"],
            fontSize=14,
            leading=18,
            spaceBefore=16,
            spaceAfter=8,
            textColor=colors.HexColor("#1a2332"),
        ),
        "h2": ParagraphStyle(
            "h2",
            parent=base["Heading2"],
            fontSize=12,
            leading=15,
            spaceBefore=12,
            spaceAfter=6,
            textColor=colors.HexColor("#2c3e50"),
        ),
        "body": ParagraphStyle(
            "body",
            parent=base["Normal"],
            fontSize=9.5,
            leading=13,
            alignment=TA_JUSTIFY,
            spaceAfter=6,
        ),
        "bullet": ParagraphStyle(
            "bullet",
            parent=base["Normal"],
            fontSize=9.5,
            leading=13,
            leftIndent=8,
            spaceAfter=3,
        ),
        "code": ParagraphStyle(
            "code",
            parent=base["Code"],
            fontSize=8,
            leading=11,
            backColor=colors.HexColor("#f4f6f8"),
            spaceBefore=4,
            spaceAfter=8,
        ),
        "footer": ParagraphStyle(
            "footer",
            parent=base["Normal"],
            fontSize=8,
            textColor=colors.HexColor("#667788"),
            alignment=TA_CENTER,
        ),
        "th": ParagraphStyle(
            "th",
            parent=base["Normal"],
            fontSize=8.5,
            leading=11,
            textColor=colors.white,
            alignment=TA_LEFT,
        ),
        "td": ParagraphStyle(
            "td",
            parent=base["Normal"],
            fontSize=8.5,
            leading=11,
        ),
    }


def table(data, col_widths):
    s = styles()
    rendered = []
    for i, row in enumerate(data):
        style = s["th"] if i == 0 else s["td"]
        rendered.append([Paragraph(str(c), style) for c in row])
    t = Table(rendered, colWidths=col_widths, hAlign="LEFT")
    t.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1a2332")),
                ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
                ("BACKGROUND", (0, 1), (-1, -1), colors.HexColor("#fafbfc")),
                ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.HexColor("#fafbfc"), colors.HexColor("#eef2f6")]),
                ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#c5ced8")),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("LEFTPADDING", (0, 0), (-1, -1), 5),
                ("RIGHTPADDING", (0, 0), (-1, -1), 5),
                ("TOPPADDING", (0, 0), (-1, -1), 4),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
            ]
        )
    )
    return t


def add_page_number(canvas, doc):
    canvas.saveState()
    canvas.setFont("Helvetica", 8)
    canvas.setFillColor(colors.HexColor("#667788"))
    canvas.drawCentredString(
        A4[0] / 2,
        0.55 * inch,
        f"SauceDemo Ecom Automation — SDET Guide  |  Page {doc.page}",
    )
    canvas.restoreState()


def build():
    s = styles()
    story = []

    # Cover
    story.append(Spacer(1, 1.6 * inch))
    story.append(Paragraph("SauceDemo E-Commerce UI Automation", s["cover_title"]))
    story.append(Paragraph("SDET Portfolio Project — Technical Documentation", s["cover_sub"]))
    story.append(Spacer(1, 0.3 * inch))
    story.append(Paragraph("Robot Framework · SeleniumLibrary · Jenkins · HTML Reporting", s["cover_sub"]))
    story.append(Paragraph("Application Under Test: https://www.saucedemo.com", s["cover_sub"]))
    story.append(Spacer(1, 0.5 * inch))
    story.append(
        table(
            [
                ["Item", "Detail"],
                ["Framework", "Robot Framework 7.x + SeleniumLibrary"],
                ["Pattern", "Page Object Model + layered keywords"],
                ["CI", "Jenkins Declarative Pipeline"],
                ["Reports", "report.html, log.html, xunit.xml, screenshots"],
                ["Suites", "Smoke · Positive · Negative · Regression · E2E"],
            ],
            [1.6 * inch, 4.6 * inch],
        )
    )
    story.append(PageBreak())

    # 1 Purpose
    story.append(Paragraph("1. Purpose", s["h1"]))
    story.append(
        Paragraph(
            "This project shows how an SDET structures UI automation for an e-commerce storefront: "
            "maintainable Page Object Model, separated test data, tag-based suite selection, "
            "Jenkins publishing of Robot HTML reports, and coverage across smoke, positive, "
            "negative, regression, and end-to-end flows. Sauce Demo is used so the suite runs "
            "without private credentials or VPN — ideal for resume and portfolio review.",
            s["body"],
        )
    )

    # 2 Scope
    story.append(Paragraph("2. Scope of Testing", s["h1"]))
    story.append(Paragraph("2.1 Functional areas", s["h2"]))
    story.append(
        table(
            [
                ["Module", "What we verify"],
                ["Authentication", "Valid login, logout, locked user, bad password, empty fields"],
                ["Inventory", "Catalogue count, name/price sort, cart badge updates"],
                ["Cart", "Item persistence, remove on cart page, continue shopping"],
                ["Checkout", "Required-field validation, overview, order confirmation"],
                ["E2E purchase", "Single/multi-item journeys including mid-flow edits"],
            ],
            [1.5 * inch, 4.7 * inch],
        )
    )
    story.append(Paragraph("2.2 Test types mapped to tags", s["h2"]))
    story.append(
        table(
            [
                ["Type", "Tag(s)", "Intent"],
                ["Smoke", "smoke, critical", "Fast gate before merge / deep nightly"],
                ["Positive", "positive, regression", "Expected happy paths"],
                ["Negative", "negative", "Validation and auth failures"],
                ["Regression", "regression", "Broader UI behaviour"],
                ["End-to-End", "e2e", "Cross-page business journeys"],
                ["Edge", "edge", "Known product quirks (e.g. empty cart checkout)"],
            ],
            [1.2 * inch, 1.8 * inch, 3.2 * inch],
        )
    )

    # 3 Architecture
    story.append(Paragraph("3. Architecture", s["h1"]))
    story.append(
        Paragraph(
            "Flow: <b>tests → application keywords → page objects → Selenium browser</b>, "
            "with YAML config/data injected at the keyword layer. Locators never live in test cases, "
            "so UI churn stays isolated to page resource files.",
            s["body"],
        )
    )
    story.append(
        Paragraph(
            "<b>tests/</b> readable scenarios &amp; tags<br/>"
            "<b>resources/keywords/</b> multi-step journeys<br/>"
            "<b>resources/pages/</b> locators + single-page actions<br/>"
            "<b>resources/common/</b> browser lifecycle &amp; screenshots<br/>"
            "<b>config/ + variables/</b> URL, waits, users, SKUs",
            s["bullet"],
        )
    )

    # 4 Directory
    story.append(Paragraph("4. Directory Reference", s["h1"]))
    story.append(
        table(
            [
                ["Path", "Role"],
                ["config/settings.yaml", "Browser, headless, base URL, waits"],
                ["variables/*.yaml", "Users, products, checkout customer data"],
                ["resources/pages/", "Page objects (Login, Inventory, Cart, Checkout)"],
                ["resources/keywords/", "Business flows e.g. Complete Purchase"],
                ["tests/smoke|login|…", "Suites by domain"],
                ["Jenkinsfile", "Declarative CI pipeline"],
                ["run_tests.sh", "Local runner matching CI flags"],
                ["reports/", "Generated HTML + screenshots"],
            ],
            [2.2 * inch, 4.0 * inch],
        )
    )

    story.append(PageBreak())

    # 5 AUT
    story.append(Paragraph("5. Application Under Test Notes", s["h1"]))
    story.append(
        Paragraph(
            "Sauce Demo exposes several users sharing password <b>secret_sauce</b>. "
            "This suite primarily uses <b>standard_user</b> for shopping flows, "
            "<b>locked_out_user</b> for lockout messaging, and "
            "<b>performance_glitch_user</b> with an extended wait. "
            "Inventory always lists six products; sort option labels are asserted exactly as shown in the UI.",
            s["body"],
        )
    )

    # 6 Run
    story.append(Paragraph("6. How to Run Locally", s["h1"]))
    story.append(Paragraph("Setup:", s["h2"]))
    story.append(
        Paragraph(
            "python3 -m venv .venv &amp;&amp; source .venv/bin/activate<br/>"
            "pip install -r requirements.txt &amp;&amp; chmod +x run_tests.sh",
            s["code"],
        )
    )
    story.append(Paragraph("Execute:", s["h2"]))
    story.append(
        Paragraph(
            "./run_tests.sh smoke | negative | e2e | regression | all<br/>"
            "HEADLESS=false ./run_tests.sh smoke",
            s["code"],
        )
    )
    story.append(
        Paragraph(
            "Artefacts: <b>reports/report.html</b> (summary), <b>log.html</b> (keyword trace), "
            "<b>output.xml</b> / <b>xunit.xml</b> for CI, and failure screenshots under "
            "<b>reports/screenshots/</b>.",
            s["body"],
        )
    )

    # 7 Jenkins
    story.append(Paragraph("7. Jenkins Integration", s["h1"]))
    story.append(
        Paragraph(
            "Install Robot Framework, JUnit, and Pipeline plugins. Point a Multibranch/Pipeline job "
            "at this repository. The <b>Jenkinsfile</b> creates a venv, installs requirements, runs "
            "Robot with the selected SUITE tag filter, then publishes HTML reports and archives "
            "<b>reports/**</b>. Pass threshold 90% (stable) / 75% (unstable).",
            s["body"],
        )
    )
    story.append(
        table(
            [
                ["Parameter", "Values", "Purpose"],
                ["SUITE", "smoke / regression / all / e2e / negative", "Tag filter"],
                ["BROWSER", "chrome / firefox", "WebDriver target"],
                ["HEADLESS", "true / false", "CI-friendly default true"],
            ],
            [1.3 * inch, 2.8 * inch, 2.1 * inch],
        )
    )
    story.append(Paragraph("Suggested jobs: PR → smoke; Nightly → all; Manual → e2e/negative.", s["body"]))

    # 8 Standards
    story.append(Paragraph("8. Coding Standards", s["h1"]))
    bullets = [
        "One page object per screen — no cross-page locators in tests.",
        "Keywords named as user intent (Add Product To Cart By Name).",
        "Users/SKUs externalised in YAML.",
        "Tags drive CI selection; folders organise by domain.",
        "Suite-level browser session with Test Setup navigation resets.",
        "Screenshot on failure via teardown helper.",
        "Suite/test Documentation explains why the case exists.",
        "No private secrets in Git (demo passwords are public by design).",
    ]
    for b in bullets:
        story.append(Paragraph(f"• {b}", s["bullet"]))

    story.append(PageBreak())

    # 9 Traceability
    story.append(Paragraph("9. Sample Traceability Matrix", s["h1"]))
    story.append(
        table(
            [
                ["Requirement", "Test case", "Tags"],
                ["User can sign in", "Standard User Logs In Successfully", "smoke, login"],
                ["Locked account blocked", "Locked Out User Cannot Sign In", "negative"],
                ["Catalogue visible", "Inventory Lists All Six…", "smoke"],
                ["Sort by price", "Sort By Price Low To High", "regression"],
                ["Cart badge updates", "Adding Two Products Updates Cart Badge", "cart"],
                ["Checkout requires name", "Missing First Name Shows Validation…", "negative"],
                ["Order confirmation", "Guest Completes Order With Single Product", "e2e"],
                ["Multi-item order", "Guest Completes Order With Multiple Products", "e2e"],
            ],
            [1.9 * inch, 2.6 * inch, 1.7 * inch],
        )
    )

    # 10 Extend
    story.append(Paragraph("10. Extending the Suite", s["h1"]))
    story.append(
        Paragraph(
            "Natural upgrades: API preconditions to reduce UI setup flakiness; visual baselines for "
            "visual_user; cross-browser matrix in parallel Jenkins stages; Allure/ReportPortal if that "
            "is the org standard; contract checks for pricing totals against a backend service.",
            s["body"],
        )
    )

    # 11 Troubleshooting
    story.append(Paragraph("11. Troubleshooting", s["h1"]))
    story.append(
        table(
            [
                ["Symptom", "Likely cause", "Fix"],
                ["Browser won't start on CI", "Missing Chrome / sandbox", "Chrome image; --no-sandbox already set"],
                ["Element not found", "Latency / selector drift", "Check log.html; update page object"],
                ["Perf user times out", "Slow demo account", "Raise Wait Until Keyword Succeeds budget"],
                ["Empty Jenkins reports", "Path mismatch", "Align Robot plugin paths with Jenkinsfile"],
            ],
            [1.8 * inch, 2.0 * inch, 2.4 * inch],
        )
    )

    # 12 Interview
    story.append(Paragraph("12. Portfolio / Interview Talking Points", s["h1"]))
    tips = [
        "Explain why POM + layered keywords beat flat scripts for ownership.",
        "Show tag strategy: smoke as merge gate vs full regression nightly.",
        "Walk a failed build: log.html → screenshot → locator fix.",
        "Highlight negative coverage — not only happy-path demos.",
        "Mention Jenkins thresholds turning partial failure into UNSTABLE.",
    ]
    for t in tips:
        story.append(Paragraph(f"• {t}", s["bullet"]))

    story.append(Paragraph("13. Revision History", s["h1"]))
    story.append(
        table(
            [
                ["Version", "Date", "Notes"],
                ["1.0", "2026-08", "Initial SDET portfolio release — Sauce Demo E2E + Jenkins + HTML reports"],
            ],
            [1.0 * inch, 1.2 * inch, 4.0 * inch],
        )
    )

    story.append(Spacer(1, 0.4 * inch))
    story.append(
        Paragraph(
            "Generated for portfolio use. Application under test is the public Sauce Demo storefront.",
            s["footer"],
        )
    )

    doc = SimpleDocTemplate(
        str(OUT),
        pagesize=A4,
        leftMargin=0.75 * inch,
        rightMargin=0.75 * inch,
        topMargin=0.7 * inch,
        bottomMargin=0.8 * inch,
        title="SauceDemo Ecom Automation — SDET Guide",
        author="SDET Portfolio Project",
    )
    doc.build(story, onFirstPage=add_page_number, onLaterPages=add_page_number)
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    build()
