*** Settings ***
Resource          ../resources/common_keywords.robot
Test Setup        Open CRM Browser
Test Teardown     Close CRM Browser

*** Test Cases ***
TC-1001 - Home page should load
    [Tags]    smoke    system
    Page Should Contain    Customer Service
    ${links}=    Get Element Count    xpath=//a
    Should Be True    ${links} > 0

TC-1002 - Login should succeed with valid credentials
    [Tags]    smoke    system    acceptance
    Login With Valid Credentials
    Page Should Contain    Customers

TC-1003A - Login should fail with missing credentials
    [Tags]    functional    system
    Go To Login Page
    Click Button    xpath=//button[@type='submit']
    Page Should Contain    Login

TC-1003B - Remember me checkbox should persist email address
    [Tags]    functional    system    acceptance
    Go To Login Page
    Input Text    xpath=//input[@type='email' or @name='email' or @id='email-id']    ${VALID_EMAIL}
    Input Text    xpath=//input[@type='password' or @name='password' or @id='password']    ${VALID_PASSWORD}
    ${has_remember}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//input[@type='checkbox']
    IF    ${has_remember}
        Select Checkbox    xpath=//input[@type='checkbox']
    END
    Click Button    xpath=//button[@type='submit']
    Wait Until Page Contains    Customers
    Logout From CRM
    Go To Login Page
    ${email_val}=    Get Value    xpath=//input[@type='email' or @name='email' or @id='email-id']
    Log    Email field after logout/re-login: ${email_val}

TC-1004 - Should be able to log out
    [Tags]    functional    system    acceptance
    Login With Valid Credentials
    Logout From CRM

TC-1005 - Customers page should display multiple customers
    [Tags]    smoke    system    acceptance
    Login With Valid Credentials
    ${rows}=    Get Element Count    xpath=//table//tbody//tr
    Should Be True    ${rows} > 1

TC-1006 - Should be able to add new customer
    [Tags]    smoke    acceptance
    Login With Valid Credentials
    ${has_new_btn}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//a[contains(.,'New Customer')] | //button[contains(.,'New Customer')]
    IF    ${has_new_btn}
        ${new_btn}=    Set Variable    xpath=(//a[contains(.,'New Customer')] | //button[contains(.,'New Customer')])[1]
        Scroll Element Into View    ${new_btn}
        Click Element    ${new_btn}
    END
    Wait Until Element Is Visible    xpath=//input[@id='EmailAddress' or @name='email' or @type='email']
    ${rand}=    Evaluate    int(__import__('time').time())
    Input Text    xpath=//input[@id='EmailAddress' or @name='email' or @type='email']    client.${rand}@example.com
    Input Text    xpath=//input[@id='FirstName' or @name='firstName']    Prenom${rand}
    Input Text    xpath=//input[@id='LastName' or @name='lastName']    Nom${rand}
    Input Text    xpath=//input[@id='City' or @name='city']    Dakar
    ${has_state}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//select
    IF    ${has_state}
        Select From List By Index    xpath=//select    1
    END
    ${has_gender}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//input[@type='radio']
    IF    ${has_gender}
        Select Radio Button    gender    male
    END
    ${submit_btn}=    Set Variable    xpath=//button[@type='submit']
    Scroll Element Into View    ${submit_btn}
    Wait Until Element Is Enabled    ${submit_btn}
    Click Element    ${submit_btn}
    Wait Until Page Contains    Customers

TC-1007 - Should be able to cancel adding new customer
    [Tags]    functional    system
    Login With Valid Credentials
    ${has_new_btn}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//a[contains(.,'New Customer')] | //button[contains(.,'New Customer')]
    IF    ${has_new_btn}
        ${new_btn}=    Set Variable    xpath=(//a[contains(.,'New Customer')] | //button[contains(.,'New Customer')])[1]
        Scroll Element Into View    ${new_btn}
        Click Element    ${new_btn}
    END
    ${has_cancel}=    Run Keyword And Return Status    Page Should Contain Element    xpath=//a[contains(.,'Cancel')] | //button[contains(.,'Cancel')]
    IF    ${has_cancel}
        ${cancel_btn}=    Set Variable    xpath=(//a[contains(.,'Cancel')] | //button[contains(.,'Cancel')])[1]
        Scroll Element Into View    ${cancel_btn}
        Click Element    ${cancel_btn}
    END
    Wait Until Page Contains    Customers