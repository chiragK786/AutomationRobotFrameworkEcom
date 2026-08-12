*** Settings ***
Documentation       Business-level flows composed from page objects.
...                 Prefer these in E2E / regression suites so cases stay readable.
Library             SeleniumLibrary
Variables           ../../variables/users.yaml
Variables           ../../variables/products.yaml
Resource            ../common/BrowserKeywords.resource
Resource            ../pages/LoginPage.resource
Resource            ../pages/InventoryPage.resource
Resource            ../pages/CartPage.resource
Resource            ../pages/CheckoutPage.resource

*** Keywords ***
Suite Setup Open Browser
    Open Application

Suite Teardown Close Browser
    Close Application

Login With Standard User
    Login As User    ${STANDARD_USER}    ${STANDARD_PASSWORD}
    Inventory Page Should Be Loaded

Start Fresh As Standard User
    [Documentation]    Guarantees a clean cart. Works whether the prior case left us
    ...                on inventory, cart, or login.
    ${already_in_app}=    Run Keyword And Return Status
    ...    Page Should Contain Element    id:react-burger-menu-btn
    IF    ${already_in_app}
        Reset Application State
        Logout From Application
    ELSE
        Go To Login Page
    END
    Login With Standard User

Complete Purchase For Products
    [Documentation]    End-to-end: login → add items → checkout → confirm.
    [Arguments]    @{product_names}
    Login With Standard User
    FOR    ${name}    IN    @{product_names}
        Add Product To Cart By Name    ${name}
    END
    ${expected_count}=    Get Length    ${product_names}
    Cart Badge Count Should Be    ${expected_count}
    Open Shopping Cart
    Cart Page Should Be Visible
    FOR    ${name}    IN    @{product_names}
        Cart Should Contain Product    ${name}
    END
    Proceed To Checkout
    Checkout Info Page Should Be Visible
    Submit Checkout Information    ${CUSTOMER_FIRST}    ${CUSTOMER_LAST}    ${CUSTOMER_ZIP}
    Overview Page Should Be Visible
    FOR    ${name}    IN    @{product_names}
        Overview Should List Product    ${name}
    END
    Overview Should Show Payment Summary
    Finish Checkout
    Order Confirmation Should Be Visible
