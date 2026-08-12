*** Settings ***
Documentation       Cart page object.
Library             SeleniumLibrary

*** Variables ***
${CART_LIST}            css:[data-test="cart-list"]
${CART_ITEM}            css:[data-test="inventory-item"]
${CHECKOUT_BUTTON}      id:checkout
${CONTINUE_SHOPPING}    id:continue-shopping
${CART_TITLE}           css:[data-test="title"]

*** Keywords ***
Cart Page Should Be Visible
    Wait Until Element Is Visible    ${CART_LIST}    timeout=10s
    Element Text Should Be          ${CART_TITLE}    Your Cart

Cart Should Contain Product
    [Arguments]    ${product_name}
    Page Should Contain Element
    ...    xpath://div[@data-test='inventory-item-name' and normalize-space()='${product_name}']

Cart Should Not Contain Product
    [Arguments]    ${product_name}
    Page Should Not Contain Element
    ...    xpath://div[@data-test='inventory-item-name' and normalize-space()='${product_name}']

Get Cart Item Count
    ${count}=    Get Element Count    ${CART_ITEM}
    RETURN    ${count}

Cart Item Count Should Be
    [Arguments]    ${expected}
    ${actual}=    Get Cart Item Count
    Should Be Equal As Integers    ${actual}    ${expected}

Remove Product From Cart Page
    [Arguments]    ${product_name}
    ${btn}=    Set Variable
    ...    xpath://div[@data-test='inventory-item' and .//div[@data-test='inventory-item-name' and normalize-space()='${product_name}']]//button
    Click Element    ${btn}

Proceed To Checkout
    Click Button    ${CHECKOUT_BUTTON}

Continue Shopping From Cart
    Click Button    ${CONTINUE_SHOPPING}
    Wait Until Element Is Visible    css:.inventory_list    timeout=10s
