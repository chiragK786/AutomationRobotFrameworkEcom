*** Settings ***
Documentation       Inventory / products page object.
Library             SeleniumLibrary
Library             Collections
Library             String

*** Variables ***
${INVENTORY_LIST}           css:.inventory_list
${INVENTORY_ITEM}           css:[data-test="inventory-item"]
${INVENTORY_ITEM_NAME}      css:[data-test="inventory-item-name"]
${INVENTORY_ITEM_PRICE}     css:[data-test="inventory-item-price"]
${SORT_DROPDOWN}            css:[data-test="product-sort-container"]
${CART_BADGE}               css:[data-test="shopping-cart-badge"]
${CART_LINK}                css:[data-test="shopping-cart-link"]
${BURGER_MENU}              id:react-burger-menu-btn
${LOGOUT_LINK}              id:logout_sidebar_link
${RESET_APP_STATE}          id:reset_sidebar_link
${MENU_CLOSE}               id:react-burger-cross-btn
${PAGE_TITLE}               css:[data-test="title"]

*** Keywords ***
Reset Application State
    [Documentation]    Clears cart via Sauce Demo sidebar — keeps suite browser reuse clean.
    Click Element    ${BURGER_MENU}
    Wait Until Element Is Visible    ${RESET_APP_STATE}    timeout=5s
    Click Element    ${RESET_APP_STATE}
    Run Keyword And Ignore Error    Click Element    ${MENU_CLOSE}
    # Badge should disappear once cart is empty
    Run Keyword And Ignore Error    Wait Until Page Does Not Contain Element    ${CART_BADGE}    timeout=3s

Inventory Page Should Be Loaded
    Wait Until Element Is Visible    ${INVENTORY_LIST}    timeout=15s
    Element Text Should Be          ${PAGE_TITLE}    Products

Get Product Count
    ${count}=    Get Element Count    ${INVENTORY_ITEM}
    RETURN    ${count}

Product Count Should Be
    [Arguments]    ${expected}
    ${actual}=    Get Product Count
    Should Be Equal As Integers    ${actual}    ${expected}

Product Card Button
    [Documentation]    Add/Remove button inside the inventory card for ${name}.
    ...                Scoped via data-test so we don't accidentally pick an
    ...                inventory_item_* wrapper (contains(@class) trap).
    [Arguments]    ${name}
    ${locator}=    Set Variable
    ...    xpath://div[@data-test='inventory-item' and .//div[@data-test='inventory-item-name' and normalize-space()='${name}']]//button[contains(@class,'btn_inventory')]
    RETURN    ${locator}

Add Product To Cart By Name
    [Arguments]    ${name}
    ${btn}=    Product Card Button    ${name}
    Wait Until Element Is Visible    ${btn}    timeout=15s
    Click Element    ${btn}

Remove Product From Cart By Name
    [Arguments]    ${name}
    ${btn}=    Product Card Button    ${name}
    Wait Until Element Is Visible    ${btn}    timeout=15s
    Click Element    ${btn}

Cart Badge Count Should Be
    [Arguments]    ${expected}
    IF    '${expected}' == '0'
        Page Should Not Contain Element    ${CART_BADGE}
    ELSE
        Wait Until Element Is Visible    ${CART_BADGE}
        Element Text Should Be    ${CART_BADGE}    ${expected}
    END

Open Shopping Cart
    Click Element    ${CART_LINK}
    Wait Until Element Is Visible    css:[data-test="cart-list"]    timeout=10s

Select Sort Option
    [Arguments]    ${visible_text}
    Select From List By Label    ${SORT_DROPDOWN}    ${visible_text}

Get Visible Product Names
    ${names}=    Create List
    ${elements}=    Get WebElements    ${INVENTORY_ITEM_NAME}
    FOR    ${el}    IN    @{elements}
        ${text}=    Get Text    ${el}
        Append To List    ${names}    ${text}
    END
    RETURN    ${names}

Get Visible Product Prices As Numbers
    ${prices}=    Create List
    ${elements}=    Get WebElements    ${INVENTORY_ITEM_PRICE}
    FOR    ${el}    IN    @{elements}
        ${text}=    Get Text    ${el}
        ${clean}=    Replace String    ${text}    $    ${EMPTY}
        ${num}=    Convert To Number    ${clean}
        Append To List    ${prices}    ${num}
    END
    RETURN    ${prices}

Product Names Should Be Sorted A To Z
    ${names}=    Get Visible Product Names
    ${sorted}=    Copy List    ${names}
    Sort List    ${sorted}
    Lists Should Be Equal    ${names}    ${sorted}

Product Names Should Be Sorted Z To A
    ${names}=    Get Visible Product Names
    ${sorted}=    Copy List    ${names}
    Sort List    ${sorted}
    Reverse List    ${sorted}
    Lists Should Be Equal    ${names}    ${sorted}

Product Prices Should Be Sorted Low To High
    ${prices}=    Get Visible Product Prices As Numbers
    ${sorted}=    Copy List    ${prices}
    Sort List    ${sorted}
    Lists Should Be Equal    ${prices}    ${sorted}

Product Prices Should Be Sorted High To Low
    ${prices}=    Get Visible Product Prices As Numbers
    ${sorted}=    Copy List    ${prices}
    Sort List    ${sorted}
    Reverse List    ${sorted}
    Lists Should Be Equal    ${prices}    ${sorted}

Logout From Application
    Click Element    ${BURGER_MENU}
    Wait Until Element Is Visible    ${LOGOUT_LINK}    timeout=5s
    Click Element    ${LOGOUT_LINK}
    Wait Until Page Contains Element    id:user-name    timeout=10s
