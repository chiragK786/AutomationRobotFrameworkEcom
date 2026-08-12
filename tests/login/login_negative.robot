*** Settings ***
Documentation       Negative / validation login cases.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Setup          Go To Login Page
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           regression    login    negative

*** Test Cases ***
Locked Out User Cannot Sign In
    [Tags]    security
    Login As User    ${LOCKED_USER}    ${STANDARD_PASSWORD}
    Login Error Should Be    ${LOCKED_ERROR}

Wrong Password Shows Credential Error
    Login As User    ${STANDARD_USER}    ${INVALID_PASSWORD}
    Login Error Should Be    ${BAD_CREDS_ERROR}

Unknown Username Is Rejected
    Login As User    ${UNKNOWN_USER}    ${STANDARD_PASSWORD}
    Login Error Should Be    ${BAD_CREDS_ERROR}

Empty Username Blocks Submit
    Login As User    ${EMPTY}    ${STANDARD_PASSWORD}
    Login Error Should Be    ${USERNAME_REQUIRED}

Empty Password Blocks Submit
    Login As User    ${STANDARD_USER}    ${EMPTY}
    Login Error Should Be    ${PASSWORD_REQUIRED}

Both Fields Empty Shows Username Required
    [Documentation]    Sauce Demo validates username first when both are blank.
    Login As User    ${EMPTY}    ${EMPTY}
    Login Error Should Be    ${USERNAME_REQUIRED}
