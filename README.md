# Robot Framework RPA demo: Harbour Portal

Demo project for the presentation "RPA with Robot Framework".
One web form, one bot, and one test suite, all using the **same keywords**.

```
app/index.html                      fictional "Harbour Portal" web form (opens as a local file)
data/arrivals.csv                   input data for the bot (5 planned vessel arrivals)
resources/harbour_portal.resource   shared keywords (Open Harbour Portal, Register Arrival, ...)
resources/ArrivalData.py            tiny Python keyword library that reads the CSV
tasks/register_arrivals.robot       the RPA bot      -> *** Tasks ***
tests/harbour_portal_tests.robot    the test suite   -> *** Test Cases ***
```

## Setup (once)

Requires Python 3.10+ and Google Chrome.

```bash
pip install -r requirements.txt
```

Selenium downloads the matching ChromeDriver automatically the first time.

## Run the bot (RPA)

```bash
robot --outputdir results/bot tasks/
```

Chrome opens, and the bot types the five arrivals from `data/arrivals.csv` into the form,
checks each confirmation, and saves a screenshot. Open `results/bot/log.html` to see every step.

## Run the tests (QA)

```bash
robot --outputdir results/tests tests/
```

5 test cases: a happy path, a boundary value (0 passengers), 6 data-driven negative cases,
a duplicate check, and a check of the bot's own input file.

Useful options:

```bash
robot --variable BROWSER:headlesschrome --outputdir results/tests tests/   # no visible window
robot --include negative --outputdir results/tests tests/                 # only tests tagged "negative"
```

Note: `robot tasks/ tests/` in one command fails with *"Conflicting execution modes"*. 
Robot Framework treats tasks (RPA mode) and tests as different kinds of runs, so run them separately.

## Live demo idea: "break the app"

1. In `app/index.html`, change the IMO rule `/^\d{7}$/` to `/^\d{5,7}$/` and save.
2. Run the tests again. `Invalid Input Is Rejected` fails: the 5-digit IMO was accepted.
3. Make the point: the bot would still run "successfully" and push bad data into the system.
   Only the tests notice. Change the rule back.

## Troubleshooting

- *SessionNotCreated / driver version*: an old `chromedriver` is on your PATH. Remove it, and Selenium Manager will fetch the right one.
- Running as root/in Docker: add
  `--variable "BROWSER_OPTIONS:add_argument('--no-sandbox')"`.
