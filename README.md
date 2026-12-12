# sitNL app

CAP application behind SAP Inside Track Netherlands (sitNL): the sponsor
repository and the visitor registrations. Runs in subaccount `btp-ca-nl`
(eu10), single production space.

- Launchpad: https://btp-ca-nl.launchpad.cfapps.eu10.hana.ondemand.com/lcapsitnl.sitnlLaunchpad-1.0.0/launchpadPage.html
  with two tiles, **Sponsors** and **Registrations**. Opening an app directly
  from the HTML5 repository redirects to this launchpad.
- Service: https://btp-ca-nl-dev-sitnl-srv.cfapps.eu10-004.hana.ondemand.com

## Services

| Service | Path | Who | What |
|---|---|---|---|
| `sitnlSrv` | `/odata` | role **Organizer** | Sponsors (draft, edit), Registrations (read, delete), action `purgeRegistrations` |
| `sitnlApi` | `/api` | anyone | `GET /api/sponsors`, active sponsors only. Read by the sitnl.nl build (`agenda/main.go`) |
| `RegistrationService` | `/registration` | technical authority **RegistrationWriter** | `POST /registration/register`, write-only |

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
- After the event: delete all registrations with the toolbar action
  "Delete all registrations" (type `DELETE`). The privacy text on
  sitnl.nl/register.html promises this within a month after the event.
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
