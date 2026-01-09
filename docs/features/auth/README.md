# Feature: TMDB Authorization & User Session

- Status: Draft
- Owner: User
- Last updated: 12/01/2026

## Overview
Update TMDB authorization to use the v4 Read Access Token (Bearer auth) for
app-level requests, and document the mandatory user-session flow for account
features (favorites, watchlist, ratings). This follows the TMDB "Getting
Started" guidance.
Login is mandatory before users can access the app.

## Goals
- Use v4 Read Access Token in the `Authorization` header for API requests.
- Keep auth configuration in `.env` and out of the repository.
- Document the user authentication flow for account-specific features.
- When a user is connected, merge TMDB watchlist into Saved (union by movie ID).
- Require user login before accessing the app.

## Non-goals
- Server-side key management or proxying (no backend yet).
- Supporting TMDB account creation via API (not supported by TMDB).

## User flow
1) App loads `TMDB_READ_ACCESS_TOKEN` from `.env`.
2) All TMDB requests send `Authorization: Bearer <token>`.
3) User is prompted to connect TMDB account (mandatory gate).
4) App requests a request token and opens a browser to `https://www.themoviedb.org/auth/access?request_token={token}&redirect_to=plottwist://auth`.
5) User approves on TMDB and is redirected back to the app via Deep Link.
6) App intercepts the deep link, extracts request token (if needed), and creates a session ID.
5) After login, fetch TMDB watchlist and merge it into Saved (union by movie ID).
6) Saved list changes update TMDB watchlist (add/remove) in the same flow.
7) Logout deletes the session ID and clears local session state.

## Auth transaction detail
### App-level auth (required for all requests)
- Use TMDB v4 Read Access Token from `.env`.
- Send `Authorization: Bearer <token>` on every API call.
- This is app-scoped only and does not represent a user.

### User session auth (mandatory for app access)
This is the v3 session flow TMDB uses for account endpoints (favorites,
watchlist, ratings). It does **not** let us register new accounts.

1) **Create request token**
   - Endpoint: `GET /authentication/token/new`
   - Auth: Bearer token (v4) in header (or API key in query if using v3 key).
   - Response: `{ "success": true, "expires_at": "...", "request_token": "..." }`

2) **Redirect user to TMDB for approval**
   - URL: `https://www.themoviedb.org/authenticate/{request_token}`
   - Param: `?redirect_to=plottwist://auth/callback`
   - User logs in on TMDB site and approves the request token.

3) **Create a session**
   - Endpoint: `POST /authentication/session/new`
   - Body: `{ "request_token": "<approved_token>" }`
   - Response: `{ "success": true, "session_id": "..." }`
   - Store `session_id` securely for account endpoints.

4) **Get user account details**
   - Endpoint: `GET /account`
   - Params: `session_id`
   - Response: `{ "id": 12345, "username": "..." }`
   - Store `id` (Account ID) for account-specific paths.

5) **Use session for account endpoints**
   - Include `session_id` as query parameter for v3 account endpoints.
   - Bearer token remains required for app-level access.
   - Example endpoints: `/account/{account_id}/favorite`,
     `/account/{account_id}/watchlist`.

6) **Logout**
   - Endpoint: `DELETE /authentication/session`
   - Body: `{ "session_id": "..." }`
   - Clear local session state.

### Registration
TMDB does not provide an API for account creation. If we add a "Register"
action, it should open the TMDB signup page in the browser.

### v4 user access token flow (alternative)
TMDB also supports v4 user access tokens:
1) `POST /4/auth/request_token`
2) Redirect to `https://www.themoviedb.org/auth/authorize/{request_token}`
3) `POST /4/auth/access_token`
If we choose this flow, the user token is used with v4 endpoints instead of the
v3 session ID. We should pick one flow and keep it consistent.

## Screens
- Auth Gate (new): blocking screen prompting login.
- Settings/Account (future): "Disconnect".

## Data sources
- Remote (app auth): Use Bearer token (TMDB v4 auth) per Getting Started.
- Remote (user auth, v3 flow):
  - Request token → user approval → session ID → delete session.
  - Use TMDB docs for exact endpoints and parameters.
- Remote (watchlist):
  - Read user watchlist after login and merge into Saved.
  - Add/remove watchlist items when local Saved changes.
  - Local delete removes the TMDB watchlist item.
- Local:
  - Securely store `session_id` using `flutter_secure_storage`.
  - Persist pending sync actions.

## Architecture
- Presentation:
  - Auth Gate screen (mandatory login).
  - Settings screen for disconnect.
- Domain:
  - Use cases for start auth, complete auth, delete session.
  - Use case for app-start watchlist sync.
  - Use case for saved mutation that also syncs watchlist.
- Data:
  - Auth remote data source + repository for session persistence.
  - Watchlist remote data source + repository with sync queue.

## Dependencies
- `url_launcher`: Open TMDB authentication and signup pages.
- `flutter_secure_storage`: Securely store the sensitive Session ID.
- `app_links`: Handle deep link redirects (`plottwist://`).

## State management
- Maintain app-level auth state (Bearer token configured at startup).
- Maintain required session state (session ID present).
- Saved list displays local saved ∪ TMDB watchlist when session is active.
- App routing is blocked until a valid session ID is present.
- Pending watchlist mutations are replayed on next app start.

## Error handling
- Missing token: show blocking error and disable API calls.
- Session creation failure: show a retry snackbar and clear pending state.
- Unauthorized (401): prompt reconnect.
- Watchlist fetch failure: fall back to local Saved data only.
- Watchlist mutation failure: keep local change and mark pending sync.

## Performance considerations
- Auth config is static; no additional runtime cost.
- Session creation happens once on login.
- Watchlist sync runs only on app start.

## Security/Privacy
- Bearer token stored in `.env` (still shipped in app builds; not secret).
- For stronger protection, consider a backend to mint short-lived tokens.

## Analytics/telemetry
- `tmdb_auth_connected`, `tmdb_auth_disconnected`, `tmdb_auth_failed`.

## Testing plan
- Unit: Auth repository builds headers and persists session ID.
- Unit: Watchlist sync queue applies add/remove changes.
- Widget: Auth Gate blocking and disconnect flows.
- Integration: Session creation and watchlist sync via mock server.

## Open questions
- Do we want favorites/ratings beyond watchlist in v1?
