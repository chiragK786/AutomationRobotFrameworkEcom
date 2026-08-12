*** Settings ***
Documentation       Positive login scenarios for Sauce Demo storefront.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Setup          Go To Login Page
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           regression    login    positive

*** Test Cases ***
Standard User Logs In Successfully
    [Tags]    smoke
    Login As User    ${STANDARD_USER}    ${STANDARD_PASSWORD}
    Inventory Page Should Be Loaded

User Can Logout And See Login Form Again
    Login As User    ${STANDARD_USER}    ${STANDARD_PASSWORD}
    Inventory Page Should Be Loaded
    Logout From Application
    Login Page Should Be Visible

Performance Glitch User Eventually Lands On Inventory
    [Documentation]    User is intentionally slow; wait budget is higher than default.
    [Tags]    slow
    [Timeout]    2 minutes
    Login As User    ${PERF_USER}    ${STANDARD_PASSWORD}
    Wait Until Keyword Succeeds    45s    2s    Inventory Page Should Be Loaded
