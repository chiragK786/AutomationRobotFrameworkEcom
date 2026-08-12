*** Settings ***
Documentation       Inventory listing, cart badge, and sort controls.
Resource            ../../resources/keywords/ApplicationKeywords.resource
Suite Setup         Suite Setup Open Browser
Suite Teardown      Suite Teardown Close Browser
Test Setup          Start Fresh As Standard User
Test Teardown       Run Keyword If Test Failed    Capture Failure Evidence
Test Tags           regression    inventory

*** Test Cases ***
Inventory Lists All Six Catalogue Products
    [Tags]    smoke
    Product Count Should Be    ${EXPECTED_PRODUCT_COUNT}

Sort By Name A To Z
    Select Sort Option    ${SORT_NAME_AZ}
    Product Names Should Be Sorted A To Z

Sort By Name Z To A
    Select Sort Option    ${SORT_NAME_ZA}
    Product Names Should Be Sorted Z To A

Sort By Price Low To High
    Select Sort Option    ${SORT_PRICE_LOHI}
    Product Prices Should Be Sorted Low To High

Sort By Price High To Low
    Select Sort Option    ${SORT_PRICE_HILO}
    Product Prices Should Be Sorted High To Low

Adding Two Products Updates Cart Badge
    [Tags]    cart
    Add Product To Cart By Name    ${BACKPACK_NAME}
    Cart Badge Count Should Be    1
    Add Product To Cart By Name    ${BIKE_LIGHT_NAME}
    Cart Badge Count Should Be    2

Remove From Inventory Clears Badge
    [Tags]    cart
    Add Product To Cart By Name    ${ONESIE_NAME}
    Cart Badge Count Should Be    1
    Remove Product From Cart By Name    ${ONESIE_NAME}
    Cart Badge Count Should Be    0
