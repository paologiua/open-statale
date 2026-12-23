# Unmapped parts of the UniMI services

Pages and states the app doesn't support yet because nobody has seen their
markup, or because how to reach them still has to be checked. When one becomes
visible, map it and remove it from here.

Never put real data here (names, student numbers, grades, tickets): this
repository is public.

## Waiting for an example

### Accepting or rejecting an exam result

- **Where:** `https://studente.unimi.it/foVerbalizzazione/`, "Esiti finali",
  "Azioni" column.
- **Missing:** a row with a result waiting to be accepted. In every row seen so
  far the column was empty.
- **When:** the next time a result is published and waits for an answer (the
  Home card "Hai esiti da accettare" shows up).
- **To note:** the text of "Stato", the links or buttons in "Azioni", any
  confirmation step, and the deadline if shown. Look without pressing anything:
  the answer may be final.
- **Today:** the app only shows the results, and the card points to unimia.
  `_checkResultsReadOnly` in `scraping_unimi_data_source.dart` refuses every
  other link.
- **Idea:** until then, open "Esiti finali" in the web view (see "Opened in a
  web view"), rather than sending the answer from the app.

### Partial results

- **Where:** same service, "Archivio esiti parziali".
- **Missing:** a table with at least one row. Only the empty page ("Nessun esito
  parziale.") has been seen.
- **Today:** not shown in the app. If the columns are those of "Esiti finali",
  `UnimiHtmlParser.parseExamResults` may already read them.

### Events the student can register for

- **Where:** `https://studente.unimi.it/foIscrizioneEsami/eventi`, the
  "Iscrizione" button of each row.
- **Missing:** a row with the button enabled. On 2026-12-21 every row had
  `<span class="btn btn-primary" disabled="disabled">`, on the first day of
  its registration period.
- **To check:** whether a disabled button means "not for this student" (an
  event of another degree course) or only "registration not open yet". Look
  again at the same rows while their registration is open.
- **Today:** `UnimiHtmlParser.parseEvents` takes an event as available when
  its button is not disabled, and the app lists the others under "Non
  disponibili per te". If the button only follows the dates, drop that
  section and show a single list.
- **Also:** the markup of an enabled button (likely a link) has never been
  seen. Read it, never follow it: it registers.

## Opened in a web view

Some services can't be scraped safely (they pay, register or enroll), so the
app opens their official pages in a web view, already logged in. After the CAS
login they go through `cas.unimi.it/authorize` (checked on 2026-12-21): the
service gets an `authorization_ticket` only if the browser has the CAS session
itself, so a single-use CAS ticket or the in-app browser always ended on the
login.

| Service | Address | Where in the app |
| --- | --- | --- |
| Payments | `https://studente.unimi.it/fo_pagamenti/` | "Tasse", "Paga" at the bottom |
| Labs and events registration | `https://studente.unimi.it/foIscrizioneEsami/eventi` | "Laboratori e seminari" |
| Exam registration | `https://studente.unimi.it/foIscrizioneEsami/` | An exam's sessions |
| Self-certifications | `https://studente.unimi.it/autocertificati/` | "Servizi" |
| Certificates | `https://studente.unimi.it/certificati/wick/checkLogin.asp` | "Servizi" |
| Grants, housing, canteens | `https://studente.unimi.it/dirittoallostudio/checkLogin.asp` | "Servizi" |
| Part-time enrollment | `https://studente.unimi.it/dptime/client/checkLogin.asp` | "Servizi" |
| Health care | `https://studente.unimi.it/assSanitaria/checkLogin.jsp` | "Servizi" |
| Student jobs | `https://studente.unimi.it/sifa_collaborazioni/checkLogin.asp` | "Servizi" |
| Erasmus+ application | `https://studente.unimi.it/erasmus-domanda/checkLogin.asp` | "Servizi" |
| Card block | `https://studente.unimi.it/foBloccoCarta/` | Profile, after a confirmation |

The first pages of "Servizi" were checked in the web view on 2026-12-22 (iOS).
Certificates and student jobs send back to `http://studente.unimi.it` after the
login: the web view moves them to https (`secureAddress`). The card block was never opened: whether its page asks to
confirm is not known, so the app asks first.

How it works (`lib/features/web/unimi_web_screen.dart`,
`UnimiWebPage` in `lib/models/unimi_web_page.dart`):

- The web view gets the app's CAS cookies before it is created. CAS sets its
  session cookie, `CASTGC`, for the whole `unimi.it`: it is handed over bound
  to `cas.unimi.it`, because a domain without the leading dot would keep it
  for `unimi.it` alone.
- The CAS session lasts a few hours, the services' sessions longer: the app
  may still work while it has expired. Before opening, the app asks CAS for
  the service without following the redirect: logged in, CAS sends back at
  once; otherwise it shows its form. Then the session is renewed with the
  saved credentials ("Resta connesso"), or the student logs in on the page.
- Only `studente.unimi.it`, `cas.unimi.it` and pagoPA stay in the web view;
  other links open outside.
- The payments service also puts its session id in the address it gives to CAS
  (`fo_pagamenti/;jsessionid=...`).

To add another service, add it to `UnimiWebPage`, and its host to the web
view's allowed hosts if it is new.

## How to map a page

- Write the parser from the HTML the server sends, not from the browser's
  inspector: scripts change the page. The `data-title` of the cells in the exam
  results, for instance, is added by a script.
- Build the test fixtures from that same HTML, with invented data.
- Only read: don't press buttons that register, accept, reject, pay or cancel.
