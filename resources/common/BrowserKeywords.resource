*** Settings ***
Documentation       Browser lifecycle helpers used across the suite.
...                 Keeps driver setup in one place so page objects stay thin.
Library             SeleniumLibrary
Library             OperatingSystem
Library             Collections
Variables           ../../config/settings.yaml

*** Keywords ***
Open Application
    [Documentation]    Starts a browser session and lands on the login page.
    [Arguments]    ${url}=${BASE_URL}
    ${is_headless}=    Evaluate    str(r'''${HEADLESS}''').lower() in ['true', '1', 'yes']
    # Build options in Python so flags with '=' are not parsed as Robot named args
    ${chrome_options}=    Evaluate
    ...    __import__('selenium.webdriver', fromlist=['ChromeOptions']).ChromeOptions()
    IF    ${is_headless}
        Evaluate    $chrome_options.add_argument('--headless=new')
    END
    Evaluate    $chrome_options.add_argument('--window-size=1920,1080')
    Evaluate    $chrome_options.add_argument('--disable-gpu')
    Evaluate    $chrome_options.add_argument('--no-sandbox')
    Evaluate    $chrome_options.add_argument('--disable-dev-shm-usage')
    Create Directory    ${REPORT_DIR}/screenshots
    Open Browser    ${url}    ${BROWSER}    options=${chrome_options}
    Set Selenium Implicit Wait    ${IMPLICIT_WAIT}
    Set Selenium Timeout    ${PAGE_LOAD_TIMEOUT}
    Run Keyword And Ignore Error    Maximize Browser Window

Close Application
    [Documentation]    Tears down the browser. Safe to call even if open failed.
    Run Keyword And Ignore Error    Close All Browsers

Capture Failure Evidence
    [Documentation]    Saves a screenshot under reports/ for Jenkins archiving.
    ${stamp}=    Get Time    epoch
    Capture Page Screenshot    ${REPORT_DIR}/screenshots/failure_${stamp}.png

Go To Login Page
    Go To    ${BASE_URL}
    Wait Until Page Contains Element    id:user-name    timeout=15s
