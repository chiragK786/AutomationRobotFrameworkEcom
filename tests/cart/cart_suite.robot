*** Settings ***
Documentation       Shopping cart behaviour — add, remove, navigate.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Setup          Start Fresh As Standard User
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           regression    cart

*** Test Cases ***
Cart Shows Added Products
    [Tags]    smoke
    Add Product To Cart By Name    ${BACKPACK_NAME}
    Add Product To Cart By Name    ${FLEECE_NAME}
    Open Shopping Cart
    Cart Page Should Be Visible
    Cart Item Count Should Be    2
    Cart Should Contain Product    ${BACKPACK_NAME}
    Cart Should Contain Product    ${FLEECE_NAME}

Remove Item From Cart Page
    Add Product To Cart By Name    ${BOLT_TSHIRT_NAME}
    Add Product To Cart By Name    ${BIKE_LIGHT_NAME}
    Open Shopping Cart
    Remove Product From Cart Page    ${BOLT_TSHIRT_NAME}
    Cart Should Not Contain Product    ${BOLT_TSHIRT_NAME}
    Cart Should Contain Product    ${BIKE_LIGHT_NAME}
    Cart Item Count Should Be    1

Continue Shopping Returns To Inventory
    Add Product To Cart By Name    ${ONESIE_NAME}
    Open Shopping Cart
    Continue Shopping From Cart
    Inventory Page Should Be Loaded
    Cart Badge Count Should Be    1

Empty Cart Still Allows Checkout Navigation
    [Documentation]    UI lets you open checkout with zero items; covered as current product behaviour.
    [Tags]    edge
    Open Shopping Cart
    Cart Item Count Should Be    0
    Proceed To Checkout
    Checkout Info Page Should Be Visible
