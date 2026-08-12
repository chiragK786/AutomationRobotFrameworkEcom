*** Settings ***
Documentation       Smoke pack — short path that must stay green before deeper suites run.
...                 Tagged ``smoke`` so Jenkins can gate PRs on this file alone.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           smoke

*** Test Cases ***
Application Login Page Loads
    [Documentation]    Confirms the storefront is reachable and login form renders.
    [Tags]    critical    ui
    Go To Login Page
    Login Page Should Be Visible

Standard User Can Reach Inventory
    [Documentation]    Happy-path auth — baseline for every shopping flow.
    [Tags]    critical    login
    Go To Login Page
    Login With Standard User
    Product Count Should Be    ${EXPECTED_PRODUCT_COUNT}

Single Item Checkout Completes
    [Documentation]    Thin E2E slice: one product through order confirmation.
    [Tags]    critical    checkout    e2e
    Go To Login Page
    Complete Purchase For Products    ${BACKPACK_NAME}
