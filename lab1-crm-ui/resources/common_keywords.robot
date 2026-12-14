*** Settings ***
Library           SeleniumLibrary
Resource          variables.robot

*** Keywords ***
Open CRM Browser
    Open Browser    ${BASE_URL}    ${BROWSER}
    Maximize Browser Window
    Set Selenium Timeout    ${TIMEOUT}
    Wait Until Page Contains    Customer Service

Close CRM Browser
    Close All Browsers

Go To Login Page
    ${has_login_link}=    Run Keyword And Return Status    Page Should Contain Link    Login
    IF    ${has_login_link}
        Click Link    Login
    ELSE
        Go To    https://automationplayground.com/crm/login.html
    END
    Wait Until Element Is Visible    xpath=//input[@type='email' or @name='email' or @id='email-id']

Login With Valid Credentials
    Go To Login Page
    Input Text    xpath=//input[@type='email' or @name='email' or @id='email-id']    ${VALID_EMAIL}
    Input Text    xpath=//input[@type='password' or @name='password' or @id='password']    ${VALID_PASSWORD}
    Click Button    xpath=//button[@type='submit']
    Wait Until Page Contains    Customers

Logout From CRM
    ${has_signout}=    Run Keyword And Return Status    Page Should Contain Link    Sign Out
    IF    ${has_signout}
        Click Link    Sign Out
    ELSE
        Go To    ${BASE_URL}
    END
    Wait Until Page Contains    Customer Service