*** Settings ***
Documentation       Checkout form validation and happy-path overview checks.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           regression    checkout

*** Keywords ***
Open Checkout With One Item
    Start Fresh As Standard User
    Add Product To Cart By Name    ${BACKPACK_NAME}
    Open Shopping Cart
    Proceed To Checkout
    Checkout Info Page Should Be Visible

*** Test Cases ***
Valid Customer Info Reaches Overview
    [Tags]    smoke    positive
    Open Checkout With One Item
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${CUSTOMER_LAST}    ${CUSTOMER_ZIP}
    Overview Page Should Be Visible
    Overview Should List Product    ${BACKPACK_NAME}
    Overview Should Show Payment Summary

Missing First Name Shows Validation Error
    [Tags]    negative
    Open Checkout With One Item
    Submit Checkout Information    ${EMPTY}    ${CUSTOMER_LAST}    ${CUSTOMER_ZIP}
    Checkout Error Should Be    ${ERR_FIRST_REQUIRED}

Missing Last Name Shows Validation Error
    [Tags]    negative
    Open Checkout With One Item
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${EMPTY}    ${CUSTOMER_ZIP}
    Checkout Error Should Be    ${ERR_LAST_REQUIRED}

Missing Postal Code Shows Validation Error
    [Tags]    negative
    Open Checkout With One Item
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${CUSTOMER_LAST}    ${EMPTY}
    Checkout Error Should Be    ${ERR_ZIP_REQUIRED}

Cancel From Info Returns To Cart
    [Tags]    positive
    Open Checkout With One Item
    Cancel Checkout
    Cart Page Should Be Visible
    Cart Should Contain Product    ${BACKPACK_NAME}

Finish Purchase Shows Confirmation
    [Tags]    positive    e2e
    Open Checkout With One Item
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${CUSTOMER_LAST}    ${CUSTOMER_ZIP}
    Overview Page Should Be Visible
    Finish Checkout
    Order Confirmation Should Be Visible
    Return To Inventory From Complete
    Inventory Page Should Be Loaded
