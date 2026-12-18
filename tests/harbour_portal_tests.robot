*** Settings ***
Documentation     Test suite for the Harbour Portal arrival form.
...               These are the checks a QA engineer runs before trusting a bot with it.
Resource          ../resources/harbour_portal.resource
Suite Setup       Open Harbour Portal
Suite Teardown    Close All Browsers
Test Setup        Reload Page


*** Test Cases ***
Valid Arrival Is Registered
    [Tags]    smoke    positive
    Register Arrival    Test Vessel    9999991    2026-12-20    Muuga Harbour    10
    Registration Should Succeed    Test Vessel
    Arrival Should Be Listed    9999991

Cargo Ship With Zero Passengers Is Accepted
    [Tags]    boundary    positive
    Register Arrival    Empty Cargo    9999992    2026-12-20    Muuga Harbour    0
    Registration Should Succeed    Empty Cargo

Invalid Input Is Rejected
    [Documentation]    Data-driven negative tests: one row per invalid input.
    [Tags]    negative
    [Template]    Invalid Arrival Should Be Rejected
    # vessel        imo         arrival       berth               passengers    expected error
    ${EMPTY}        9999993     2026-12-20    Muuga Harbour       5             vessel name is required
    Short IMO       12345       2026-12-20    Muuga Harbour       5             IMO number must be exactly 7 digits
    Letters IMO     ABC1234     2026-12-20    Muuga Harbour       5             IMO number must be exactly 7 digits
    No Date         9999994     ${EMPTY}      Muuga Harbour       5             arrival date is required
    No Berth        9999995     2026-12-20    ${EMPTY}            5             berth is required
    Negative Pax    9999996     2026-12-20    Muuga Harbour       -1            passengers must be 0 or more

Duplicate Arrival Is Rejected
    [Tags]    negative
    Register Arrival    Twin One    9999997    2026-12-21    Old City Harbour    100
    Registration Should Succeed    Twin One
    Register Arrival    Twin One    9999997    2026-12-21    Old City Harbour    100
    Registration Should Fail With    arrival already registered
    Number Of Listed Arrivals Should Be    1

Bot Input Data Is Valid
    [Documentation]    Tests the bot's input file before the bot runs.
    [Tags]    data
    ${arrivals}=    Read Arrivals    ${ARRIVALS_CSV}
    Should Not Be Empty    ${arrivals}
    FOR    ${row}    IN    @{arrivals}
        Should Match Regexp    ${row}[imo]    ^\\d{7}$
        Should Not Be Empty    ${row}[vessel]
    END


*** Keywords ***
Invalid Arrival Should Be Rejected
    [Arguments]    ${vessel}    ${imo}    ${arrival}    ${berth}    ${passengers}    ${error}
    Reload Page
    Register Arrival    ${vessel}    ${imo}    ${arrival}    ${berth}    ${passengers}
    Registration Should Fail With    ${error}
    Number Of Listed Arrivals Should Be    0
