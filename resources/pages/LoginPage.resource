*** Settings ***
Documentation       Login page object — locators + actions only.
Library             SeleniumLibrary
Resource            ../common/BrowserKeywords.resource

*** Variables ***
${LOGIN_USERNAME}       id:user-name
${LOGIN_PASSWORD}       id:password
${LOGIN_BUTTON}         id:login-button
${LOGIN_ERROR_BANNER}   css:[data-test="error"]
${LOGIN_LOGO}           css:.login_logo

*** Keywords ***
Login Page Should Be Visible
    Wait Until Element Is Visible    ${LOGIN_USERNAME}    timeout=10s
    Page Should Contain Element      ${LOGIN_LOGO}

Enter Username
    [Arguments]    ${username}
    Wait Until Element Is Enabled    ${LOGIN_USERNAME}
    Clear Element Text             ${LOGIN_USERNAME}
    Input Text                     ${LOGIN_USERNAME}    ${username}

Enter Password
    [Arguments]    ${password}
    Wait Until Element Is Enabled    ${LOGIN_PASSWORD}
    Clear Element Text             ${LOGIN_PASSWORD}
    Input Text                     ${LOGIN_PASSWORD}    ${password}

Click Login Button
    Click Button    ${LOGIN_BUTTON}

Submit Login
    [Documentation]    Fills credentials and submits. Empty strings are valid for negative cases.
    [Arguments]    ${username}    ${password}
    Enter Username    ${username}
    Enter Password    ${password}
    Click Login Button

Login As User
    [Arguments]    ${username}    ${password}
    Login Page Should Be Visible
    Submit Login    ${username}    ${password}

Login Error Should Be
    [Arguments]    ${expected_message}
    Wait Until Element Is Visible    ${LOGIN_ERROR_BANNER}    timeout=10s
    Element Text Should Be          ${LOGIN_ERROR_BANNER}    ${expected_message}

Login Error Banner Should Be Visible
    Wait Until Element Is Visible    ${LOGIN_ERROR_BANNER}    timeout=10s
