*** Settings ***
Documentation       Checkout step-one / step-two / complete page objects.
Library             SeleniumLibrary

*** Variables ***
# Step One — customer info (LOC_ prefix avoids clashing with ${first_name} args;
# Robot variable names are case-insensitive.)
${LOC_FIRST_NAME}       id:first-name
${LOC_LAST_NAME}        id:last-name
${LOC_POSTAL_CODE}      id:postal-code
${LOC_CONTINUE}         id:continue
${LOC_CANCEL}           id:cancel
${LOC_CHECKOUT_ERROR}   css:[data-test="error"]
${LOC_CHECKOUT_TITLE}   css:[data-test="title"]

# Step Two — overview
${LOC_FINISH}           id:finish
${LOC_SUBTOTAL}         css:[data-test="subtotal-label"]
${LOC_TAX}              css:[data-test="tax-label"]
${LOC_TOTAL}            css:[data-test="total-label"]

# Complete
${LOC_COMPLETE_HEADER}  css:[data-test="complete-header"]
${LOC_COMPLETE_TEXT}    css:[data-test="complete-text"]
${LOC_BACK_HOME}        id:back-to-products

*** Keywords ***
Checkout Info Page Should Be Visible
    Wait Until Element Is Visible    ${LOC_FIRST_NAME}    timeout=10s
    Element Text Should Be          ${LOC_CHECKOUT_TITLE}    Checkout: Your Information

Fill Checkout Information
    [Arguments]    ${first_name}    ${last_name}    ${postal_code}
    Clear Element Text    ${LOC_FIRST_NAME}
    Input Text            ${LOC_FIRST_NAME}    ${first_name}
    Clear Element Text    ${LOC_LAST_NAME}
    Input Text            ${LOC_LAST_NAME}    ${last_name}
    Clear Element Text    ${LOC_POSTAL_CODE}
    Input Text            ${LOC_POSTAL_CODE}    ${postal_code}

Continue To Overview
    Click Button    ${LOC_CONTINUE}

Submit Checkout Information
    [Arguments]    ${first_name}    ${last_name}    ${postal_code}
    Fill Checkout Information    ${first_name}    ${last_name}    ${postal_code}
    Continue To Overview

Checkout Error Should Be
    [Arguments]    ${expected}
    Wait Until Element Is Visible    ${LOC_CHECKOUT_ERROR}    timeout=8s
    Element Text Should Be          ${LOC_CHECKOUT_ERROR}    ${expected}

Overview Page Should Be Visible
    Wait Until Element Is Visible    ${LOC_FINISH}    timeout=10s
    Element Text Should Be          ${LOC_CHECKOUT_TITLE}    Checkout: Overview

Overview Should List Product
    [Arguments]    ${product_name}
    Page Should Contain Element
    ...    xpath://div[@data-test='inventory-item-name' and normalize-space()='${product_name}']

Overview Should Show Payment Summary
    Element Should Be Visible    ${LOC_SUBTOTAL}
    Element Should Be Visible    ${LOC_TAX}
    Element Should Be Visible    ${LOC_TOTAL}

Finish Checkout
    Click Button    ${LOC_FINISH}

Order Confirmation Should Be Visible
    Wait Until Element Is Visible    ${LOC_COMPLETE_HEADER}    timeout=10s
    Element Text Should Be          ${LOC_COMPLETE_HEADER}    Thank you for your order!
    Element Should Contain           ${LOC_COMPLETE_TEXT}    Your order has been dispatched

Return To Inventory From Complete
    Click Button    ${LOC_BACK_HOME}
    Wait Until Element Is Visible    css:.inventory_list    timeout=10s

Cancel Checkout
    Click Button    ${LOC_CANCEL}
