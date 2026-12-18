*** Settings ***
Documentation     RPA bot: reads planned vessel arrivals from a CSV file
...               and registers each one in the Harbour Portal, like a clerk would.
Resource          ../resources/harbour_portal.resource
Suite Setup       Open Harbour Portal
Suite Teardown    Close All Browsers


*** Tasks ***
Register All Planned Arrivals From CSV
    ${arrivals}=    Read Arrivals    ${ARRIVALS_CSV}
    FOR    ${row}    IN    @{arrivals}
        Register Arrival    ${row}[vessel]    ${row}[imo]    ${row}[arrival]    ${row}[berth]    ${row}[passengers]
        Registration Should Succeed    ${row}[vessel]
        Log    Registered ${row}[vessel] (IMO ${row}[imo])    console=True
    END
    ${total}=    Get Length    ${arrivals}
    Number Of Listed Arrivals Should Be    ${total}
    Capture Page Screenshot    registered-arrivals.png
