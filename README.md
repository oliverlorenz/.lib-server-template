# <REPO_NAME>

REST API and MCP server for `@oliverlorenz/<LIB_NAME>`.

## Endpoints

| Path            | Purpose                                           |
| --------------- | ------------------------------------------------- |
| `/mcp`          | MCP (Streamable HTTP)                             |
| `/api/v1/...`   | REST API, one route per MCP tool                  |
| `/docs`         | Swagger UI                                        |
| `/api/v1/token` | Issues long-lived tokens for scripts              |
| `/authorize`    | OAuth 2.1 server, discovery under `/.well-known/` |
| `/health`       | Health check                                      |

## Run

```bash
cp .env.example .env   # fill in both secrets
npm ci
npm run dev
```

With Docker:

```bash
docker run -p 3000:3000 --env-file .env ghcr.io/oliverlorenz/<REPO_NAME>
```

| Variable              | Purpose                                                     |
| --------------------- | ----------------------------------------------------------- |
| `PUBLIC_URL`          | Public origin, OAuth issuer (https, except localhost)       |
| `JWT_SECRET`          | Source of the token encryption key                          |
| `TOKEN_MASTER_SECRET` | Access password on the consent page and for `/api/v1/token` |
| `TRUST_PROXY`         | Number of reverse proxies in front of the server            |
| `PORT`                | Default `3000`                                              |

## Connect an MCP client

Add `https://<your-host>/mcp` as a remote MCP server, for example
`claude mcp add --transport http <REPO_NAME> https://<your-host>/mcp`.
The client opens the consent page. Enter the access password and the service
credentials, choose the permissions, done. The credentials are stored only inside
the encrypted tokens held by the client; the server has no database.

## REST

```bash
curl -X POST https://<your-host>/api/v1/token -H 'Content-Type: application/json' -d '{
  "masterSecret": "...",
  "scopes": ["<name>:read"],
  "credentials": { "...": "..." }
}'
```

Send the result as `Authorization: Bearer <token>`. Credentials can also be sent
per request as `x-<name>-<field>` headers, which override the token.

## Limits

- Access tokens of the OAuth flow live 1 hour, a grant 90 days. After that the
  client has to authorize again.
- Single use of codes and refresh tokens is tracked in memory: run one instance.
- Individual tokens cannot be revoked. Changing `JWT_SECRET` revokes all of them.

<!-- template-bootstrap:remove-start -->
## Using this template

```bash
scripts/create-server.sh lib-nextcloud            # creates nextcloud-server, private
scripts/create-server.sh lib-gowa whatsapp-server --public
```

This creates the repository from the template, replaces the placeholders, installs
the library, pushes, and applies merge settings and the `main` ruleset (needs `gh`
logged in; private libraries need a token with `read:packages` in `~/.npmrc`).

After "Use this template" on GitHub instead: clone, run
`scripts/init-from-template.sh <lib-name>`, push, run `scripts/setup-ruleset.sh`.
<!-- template-bootstrap:remove-end -->
