*** Settings ***
Documentation       Full purchase journeys — multi-item and end-to-end regression anchors.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Setup          Go To Login Page
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           e2e    regression

*** Test Cases ***
Guest Completes Order With Single Product
    [Tags]    smoke    critical
    Complete Purchase For Products    ${BACKPACK_NAME}

Guest Completes Order With Multiple Products
    [Tags]    critical
    Complete Purchase For Products
    ...    ${BACKPACK_NAME}
    ...    ${BIKE_LIGHT_NAME}
    ...    ${ONESIE_NAME}

Cheapest And Most Expensive Items Checkout
    [Documentation]    Mix low/high price SKUs after sorting — mirrors a common shopper path.
    Login With Standard User
    Select Sort Option    ${SORT_PRICE_LOHI}
    Add Product To Cart By Name    ${ONESIE_NAME}
    Select Sort Option    ${SORT_PRICE_HILO}
    Add Product To Cart By Name    ${FLEECE_NAME}
    Cart Badge Count Should Be    2
    Open Shopping Cart
    Cart Should Contain Product    ${ONESIE_NAME}
    Cart Should Contain Product    ${FLEECE_NAME}
    Proceed To Checkout
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${CUSTOMER_LAST}    ${CUSTOMER_ZIP}
    Overview Page Should Be Visible
    Overview Should List Product    ${ONESIE_NAME}
    Overview Should List Product    ${FLEECE_NAME}
    Finish Checkout
    Order Confirmation Should Be Visible

User Removes Item Mid Flow Then Completes Order
    Login With Standard User
    Add Product To Cart By Name    ${BOLT_TSHIRT_NAME}
    Add Product To Cart By Name    ${RED_TSHIRT_NAME}
    Open Shopping Cart
    Remove Product From Cart Page    ${RED_TSHIRT_NAME}
    Cart Item Count Should Be    1
    Proceed To Checkout
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${CUSTOMER_LAST}    ${CUSTOMER_ZIP}
    Overview Should List Product    ${BOLT_TSHIRT_NAME}
    Finish Checkout
    Order Confirmation Should Be Visible
