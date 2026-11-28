# Supabase Auth

[Supabase Auth](https://github.com/supabase/auth) template for Runway. A
user management and JWT API (formerly GoTrue): sign up, log in, magic
links, OAuth providers and MFA.

Single stateless instance, no volume. Users are stored in your own
PostgreSQL database. Supabase Auth v2.199.0.

> [!TIP]
> Found a problem, or have an idea for this template?
> [Open an issue](https://github.com/runway-templates/schema/issues/new/choose) in the schema repository.
> Issues for all templates are tracked there. Pull requests are welcome right here.

## Before you deploy

You need a PostgreSQL database (13 or newer) and its DSN:

```sh
runway service dsn <your-db-service>
```

The template prepares the database on every start:

- it creates the `auth` schema, if missing. All tables go there.
- it creates a role named `postgres` (no login), if missing. One of the
  upstream migrations grants rights to it.

So the user in the DSN must be allowed to create a schema. If there is no
`postgres` role, it must also be allowed to create roles; or create the
role yourself first:

```sql
CREATE ROLE postgres NOLOGIN;
```

## Deploy

Deploy Supabase Auth with one click [from your browser](https://ui.runway.horse/deploy/templates),
or with the Runway CLI:

```sh
runway app create --app=my-auth --plan=free-launch
runway app deploy template --app=my-auth --template=supabase-auth \
  database_url=postgres://user:pass@host/db \
  site_url=https://my-app.example.com
```

To change another [input](#inputs), add it as `key=value` at the end of the second command.

## Inputs

| Input | Default | Notes |
| --- | --- | --- |
| `database_url` | none, required | PostgreSQL DSN. Paste it as it is |
| `site_url` | none, required | URL of your own app. Email links and redirects go there |
| `disable_signup` | `true` | Only invited or admin-created users, see [Sign-up](#sign-up) |
| `smtp_host` | empty | SMTP server. Empty: no mails are sent, see [Email](#email) |
| `smtp_port` | `587` | SMTP port |
| `smtp_user` | empty | SMTP user name |
| `smtp_pass` | empty | SMTP password |
| `smtp_admin_email` | empty | Sender address of all mails |
| `mailer_autoconfirm` | `false` | Confirm new users without a mail, see [Email](#email) |
| `image_tag` | `v2.199.0` | Supabase Auth version |

## Outputs

| Output | Value |
| --- | --- |
| `URL` | Public URL of the API |
| `JWT_SECRET` | Secret that signs the tokens (HS256) |

## Connecting

This one **is** routed. It gets a public HTTPS URL:

```
https://<app>.pqapp.dev
```

Check it with `curl https://<app>.pqapp.dev/health`.

With [auth-js](https://github.com/supabase/auth-js):

```js
import { AuthClient } from '@supabase/auth-js'

const auth = new AuthClient({ url: 'https://<app>.pqapp.dev' })
await auth.signUp({ email, password })
```

Your backend verifies the tokens with `JWT_SECRET` (HS256, audience
`authenticated`).

## Sign-up

Sign-up is **closed by default**: the API is public, so anyone could
create a user otherwise. There is no first user either. Create or invite
users with the admin API (see [Notes](#notes)), or deploy with
`disable_signup=false` to let anyone sign up.

## Email

Without `smtp_host`, **no mails are sent**. Pick one:

- Deploy with `mailer_autoconfirm=true`. New users can log in right away,
  but invites, magic links and password resets still do not work.
- Deploy with the SMTP inputs:

  ```sh
  smtp_host=smtp.example.com \
  smtp_user=... \
  smtp_pass=... \
  smtp_admin_email=noreply@example.com
  ```

## Notes

- **Do not change `GOTRUE_JWT_SECRET`.** A new secret logs out every user
  and breaks every app that verifies tokens with the old one.
- **Admin API** (`/admin/users`, invites): needs a token with the claim
  `"role": "service_role"`, signed with `JWT_SECRET`. Sign it yourself;
  keep it on the server.
- **Redirects** only go to `site_url`. Allow more with
  `GOTRUE_URI_ALLOW_LIST` (comma separated, globs allowed).
- **OAuth providers** (GitHub, Google, ...) are set with
  `GOTRUE_EXTERNAL_<PROVIDER>_*`; see the
  [upstream README](https://github.com/supabase/auth#readme).
- **`search_path`**: Auth needs `search_path=auth`. The template adds it
  to the DSN on start. The database user is not altered, so other apps can
  share the database.
- **Upgrades** run database migrations on start. Do not downgrade.
- **Runs with lockdown.** Auth writes nothing to disk.
- This is only the auth service, not the whole Supabase stack.

## Development

```sh
make lint    # check template.yaml
make run-dev # Auth on http://localhost:9999, with a throwaway Postgres
```

## License

Supabase Auth is MIT. This template is maintained by Runway.
