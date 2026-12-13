# sitNL app

CAP application behind SAP Inside Track Netherlands (sitNL): the sponsor
repository and the visitor registrations. Runs in subaccount `btp-ca-nl`
(eu10), single production space.

- Launchpad: https://btp-ca-nl.launchpad.cfapps.eu10.hana.ondemand.com/lcapsitnl.sitnlLaunchpad-1.0.0/launchpadPage.html
  with three tiles: **Events**, **Registrations** and **Sponsors**. Opening an app directly
  from the HTML5 repository redirects to this launchpad.
- Service: https://btp-ca-nl-dev-sitnl-srv.cfapps.eu10-004.hana.ondemand.com

## Services

| Service | Path | Who | What |
|---|---|---|---|
| `sitnlSrv` | `/odata` | role **Organizer** | Sponsors (master data, each connected to the events it is listed on) and Events with Questions (draft, edit), Registrations with Answers (read, delete), actions `copyQuestions`, `exportRegistrations` (returns the table as JSON; the Registrations app builds the Excel file), `purgeRegistrations(event, confirmation)` |
| `sitnlApi` | `/api` | anyone | `GET /api/sponsors` (sponsors connected to an open event; `?event=<code>` for one event; read by the sitnl.nl build `agenda/main.go`); `GET /api/events` and `/api/questions` (open events only, no personal data). Used by the Netlify function `/api/events` |
| `RegistrationService` | `/registration` | technical authority **RegistrationWriter** | `POST /registration/register` with `event` (code) and `answers` (`[{question: code, value}]`), write-only |

### Events, questions and registrations

Registrations are per **event**: a sitNL edition or a codejam. Organisers
manage them in the **Events** tile: title, date and whether registration is
`open`. The event **code** (`sitnl-2027`) is proposed from the title while you
type it and can be changed; it is the part after `?event=` in the link
`https://sitnl.nl/register.html?event=<code>`. Once the event is saved the code
is no longer changed automatically (links use it). An event only appears on
sitnl.nl while `open` is set.

- **Codejams** are events of their own: several codejams on the same day are
  several events, each with its own questions and its own list of participants.
- **Questions**: the form is built from the questions of the event, nothing is
  fixed. Pick the type from a drop-down: short text, long text, yes/no,
  single choice (pick one), multiple choice (pick several). The options field
  is only open for the two choice types (at least two options); type them
  in one field, **separated by a semicolon** (`Lunch (12:00); Dinner (17:30)`).
  Change the order with the up/down buttons in the table; new questions go to
  the end. Per question: required (yes/no: must be ticked) and an optional condition
  "only ask if question X has the answer Y" (answer empty: any answer except
  no). A question can only depend on an earlier one that is already saved.
  The question code (used in the export) is generated from the text when the
  question is saved first and stays the same when the text changes. The Events list has the action
  **Add questions to an event**: copy the questions of another event, or leave
  the source empty for the standard set (lunch, dinner, dietary requirements,
  story, questions: the fields of the first registration mail). Codes that already exist are skipped.
- **Answers** are stored as one row per answer with a copy of the question
  text, so they stay readable when a question changes or is removed. The
  server validates every answer against the questions of the event; answers
  to unknown or hidden questions are dropped.
- One registration per email address per event. The same address can register
  for several events and for later editions.
- **Download participants (Excel)** in the Registrations app: all registrations
  of one event as an Excel file, one row per visitor, one column per question.
  The server returns the table as JSON and the app builds the file (`sap.ui.export`).

### Registrations and GDPR

Registrations contain personal data, and dietary requirements can reveal
health or religion (GDPR art. 9). Design rules:

- Registrations come in only through `register`, called by the Netlify Function
  `site/netlify/functions/register.mjs` with a client-credentials token. The
  service has no entities: nothing can be read back, listed or changed, also
  not by the caller. A repeated email address gets the same answer as a new
  one and is ignored, so the endpoint does not reveal who has registered.
- Only users with the role collection **sitNL Organizer** can see
  registrations, in the Registrations app (read-only, export to Excel, delete
  single entries).
- After the event: delete the registrations of that event with the toolbar
  action "Delete registrations of an event" (event code, then type `DELETE`).
  Other events are left alone. The privacy text on
  sitnl.nl/register.html deliberately makes no promise about a deletion term.
- Handlers log that a registration came in, never its content.

## Roles

`xs-security.json` defines:

- scope/role template `Organizer`, bundled in the role collection
  **sitNL Organizer** (created by the MTA). Assign it in the BTP cockpit
  (Security > Users) to every organiser. Without it the Sponsors app answers 403.
- scope `RegistrationWriter`, granted via `grant-as-authority-to-apps` to the
  separate instance `sitnl-registration-uaa` only. That instance has the
  service key `sitnl-netlify-key` for Netlify. Do not put `authorities` on
  `sitnl-uaa`: it limits the client used for the launchpad's user token
  exchange, and Organizer then disappears from user tokens (403).

## Deploy

Deploy with the MTA tools rather than the Build Code deploy button, because the
low-code tooling may regenerate `mta.yaml`:

```sh
mbt build
cf login -a https://api.cf.eu10-004.hana.ondemand.com   # org/space of btp-ca-nl
cf deploy mta_archives/sitnl_1.0.0.mtar
```

After the first deploy with registrations:

1. Assign role collection **sitNL Organizer** to the organisers.
2. Read the Netlify credentials: `cf service-key sitnl-uaa sitnl-netlify-key`
   and set them in Netlify (see `site/netlify/functions/register.mjs`):
   `SITNL_UAA_URL` (url), `SITNL_UAA_CLIENT_ID` (clientid),
   `SITNL_UAA_CLIENT_SECRET` (clientsecret, mark as secret),
   `SITNL_REGISTRATION_URL` = `https://btp-ca-nl-dev-sitnl-srv.cfapps.eu10-004.hana.ondemand.com/registration/register`.

### Schema note

Production has `Sponsors.blueskyHandle` (was `twitterHandle` in an older
commit). The schema in this repo matches production since 12 Dec 2026; never
deploy an older schema, HANA would drop the column with its data. A backup of
the sponsor data from 12 Dec 2026 is in `backup/`.

## Local development

```sh
npm install
cds watch
```

Local auth is mocked: `organizer`/`organizer` (Organizer),
`netlify`/`netlify` (RegistrationWriter), `visitor`/`visitor` (no roles).
Test data in `test/data/`.

```sh
MOCK_USER=netlify   # mocked dev user, password equals the user name
curl --user "$MOCK_USER:$MOCK_USER" -X POST localhost:4004/registration/register \
  -H 'Content-Type: application/json' \
  -d '{"name":"Test","email":"test@example.com","lunch":true,"consent":true}'
```

## Sponsors and events

Sponsors are master data. A sponsor is listed on the events it is connected to (table *Events* on the sponsor page; `EventSponsors`). There is no `active` flag. When the schema with `EventSponsors` was first deployed, existing sponsors were connected to `sitnl2027` with the one-off task `srv/lib/link-sponsors.js`.
