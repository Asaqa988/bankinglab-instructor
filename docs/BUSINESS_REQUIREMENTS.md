# Business Requirements — BankingLab

These requirements are the **source of truth for tests**. When the app and
this document disagree, the app is wrong. Each rule has an ID you can
reference in test names and bug reports.

All banking operations are simulated. Monetary values are stored as integer
minor units: **JOD has 3 decimal places** (1 JOD = 1,000 fils), **USD has 2**
(1 USD = 100 cents).

---

## Module 1 — Authentication

| ID | Requirement |
|---|---|
| BR-AU-01 | The customer signs in with username and password. Both fields are required. |
| BR-AU-02 | Invalid credentials show "Incorrect username or password." and do not proceed to OTP. |
| BR-AU-03 | After valid credentials, a 6-digit one-time password (OTP) is required. |
| BR-AU-04 | The OTP is valid for **60 seconds** from issue. An OTP entered at or after 60 seconds is **expired** and must be rejected. |
| BR-AU-05 | An incorrect OTP is rejected with "The verification code is incorrect." The customer may try again while the OTP is still valid. |
| BR-AU-06 | The session expires after **5 minutes without activity**. Every successful request extends it. |
| BR-AU-07 | When the session expires, the customer is returned to the sign-in screen with "Your session has expired. Please sign in again." |

## Module 2 — Accounts Dashboard

| ID | Requirement |
|---|---|
| BR-AC-01 | The dashboard lists all the customer's accounts with type, masked number, currency and **available balance**. |
| BR-AC-02 | If an account has funds on hold, the current (ledger) balance is also shown. Available = current − holds. |
| BR-AC-03 | While accounts load, a loading indicator is shown. |
| BR-AC-04 | If the customer has no accounts, an empty-state message is shown. |
| BR-AC-05 | If loading fails, an error message and a **Try again** button are shown. The loading indicator must not remain visible. |
| BR-AC-06 | Amounts are displayed with the currency code and the currency's decimal places, e.g. `JOD 2,450.000`, `USD 1,200.00`. |

## Module 3 — Open Sub-Account

| ID | Requirement |
|---|---|
| BR-SA-01 | The customer selects an account type (Current, Savings) and a currency (JOD, USD). |
| BR-SA-02 | The customer must confirm in a dialog before the account is created. Cancelling creates nothing. |
| BR-SA-03 | A customer may hold at most one account per type and currency. A duplicate request is rejected. |
| BR-SA-04 | Eligibility: the customer must have at least one account with a positive **available** balance. |
| BR-SA-05 | A new account starts with a zero balance and appears on the dashboard. |

## Module 4 — Money Transfers

### Transfer types

* **Own-account transfer**: between two of the customer's accounts.
* **CliQ transfer**: to another person, identified by Jordanian mobile number or CliQ alias (simulated).

### Rules

| ID | Requirement |
|---|---|
| BR-TR-01 | The amount must be **greater than zero**. The smallest amount is 0.001 JOD or 0.01 USD. Amounts with more decimals than the currency allows are invalid. |
| BR-TR-02 | Own-account transfers require a destination account different from the source. |
| BR-TR-03 | Own-account transfers are allowed only between accounts of the **same currency**. |
| BR-TR-04 | The amount must not exceed the source account's **available balance** (not the current/ledger balance). An amount equal to the available balance is allowed. |
| BR-TR-05 | CliQ recipient formats: mobile `07[7,8,9]` + 7 digits (also `+962…` / `00962…`), or an alias of 3–10 letters/digits starting with a letter (case-insensitive). The recipient must exist in the CliQ directory. |
| BR-TR-06 | CliQ transfers are available from **JOD accounts only**. |
| BR-TR-07 | CliQ **daily limit: JOD 5,000.000** per customer per calendar day. The limit applies to the total of today's successful **and pending** CliQ transfers **plus the new transfer**. A total exactly equal to the limit is allowed. |
| BR-TR-08 | Before submission, the customer reviews type, source, destination/recipient name and amount, and must confirm. |
| BR-TR-09 | After confirmation, a receipt shows status, amount, source, destination, reference number and date/time. |
| BR-TR-10 | A transfer must never be executed twice for one confirmation (double tap, retry after error). Each confirmation carries a unique request ID; the backend ignores repeats. |
| BR-TR-11 | If the request **times out**, the result is unknown (the bank may have executed it). The app shows "Transfer status unknown" with **Check status**, which re-sends the **same** request; it must not show the transfer as failed. |
| BR-TR-12 | The backend validates every rule again, independently of the UI. |

## Module 5 — Transaction History

| ID | Requirement |
|---|---|
| BR-TH-01 | Transactions are listed newest first with amount, counterparty, date and status. |
| BR-TH-02 | Statuses: Successful, Pending, Failed. |
| BR-TH-03 | The list can be filtered by status. |
| BR-TH-04 | Tapping a transaction shows its details (type, amount, status, from, to, reference, date). |
| BR-TH-05 | If loading fails, an error message and **Try again** are shown; the loading indicator must not remain visible. |

## Non-functional

| ID | Requirement |
|---|---|
| NF-01 | English and Arabic, with right-to-left layout in Arabic. |
| NF-02 | Light and dark themes. |
| NF-03 | Interactive controls have accessible labels and stable test keys. |
| NF-04 | No real customer data, real accounts or real bank branding. |
