*** Settings ***
Documentation     Shared keywords for the Harbour Portal.
...               The RPA bot and the test suite use exactly the same keywords:
...               only the purpose differs (do the work vs. check the work).
Library           SeleniumLibrary
Library           ArrivalData.py


*** Variables ***
${BROWSER}        chrome
${BROWSER_OPTIONS}    ${None}
${PORTAL_URL}     file://${CURDIR}/../app/index.html
${ARRIVALS_CSV}   ${CURDIR}/../data/arrivals.csv


*** Keywords ***
Open Harbour Portal
    Open Browser    ${PORTAL_URL}    ${BROWSER}    options=${BROWSER_OPTIONS}
    Set Selenium Speed    0.1 seconds
    Title Should Be    Harbour Portal – Vessel Arrivals

Register Arrival
    [Documentation]    Fills in the form for one vessel and submits it.
    [Arguments]    ${vessel}    ${imo}    ${arrival}    ${berth}    ${passengers}
    Input Text    id:vessel    ${vessel}
    Input Text    id:imo    ${imo}
    Execute Javascript    document.getElementById('arrival').value = '${arrival}'
    IF    $berth
        Select From List By Label    id:berth    ${berth}
    END
    Input Text    id:passengers    ${passengers}
    Click Button    id:submit

Registration Should Succeed
    [Arguments]    ${vessel}
    Element Text Should Be    id:message    Arrival registered: ${vessel}

Registration Should Fail With
    [Arguments]    ${error}
    Element Text Should Be    id:message    Error: ${error}

Arrival Should Be Listed
    [Arguments]    ${imo}
    Page Should Contain Element    css:#arrivals tr[data-imo="${imo}"]

Number Of Listed Arrivals Should Be
    [Arguments]    ${expected}
    ${count}=    Get Element Count    css:#arrivals tbody tr
    Should Be Equal As Integers    ${count}    ${expected}
