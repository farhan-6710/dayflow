# Freelancer ↔ Client Communication — Audit and Plan

Date: 2026-12-08 · Scope: client chat, client activities (tasks / meetings / calls), notifications, client portal. Goal: add **live chat** and **live video meetings**.

## 1. Where we stand

| Piece | Freelancer (workspace) | Client (portal) |
|-------|------------------------|-----------------|
| Chat (`client_conversation_messages`) | Write, edit, delete on the client page | **Cannot see it.** RLS allows only the owner. Table already supports `author_client_id`. |
| Activities (tasks, meetings, calls) | Full CRUD on own projects | Read all; create / edit / delete only `raised_by = 'client'` |
| Meetings | Date, time, venue (`client_location`, `in_office`, `online`) | Same |
| Notifications | Only reminders write them (browser timer) | **Never receive any.** Types allowed: `reminder`, `task` |
| Live updates | None. No Supabase Realtime; data loads once per page | None |
| Email / push | None | None |

**In short:** the "chat" is a private notes log, not a conversation. Activities are the only two-way channel, and nobody is told when the other side changes something.

## 2. Gaps

1. Client cannot read or send chat messages.
2. No realtime: the other side must reload the page.
3. No notifications across sides (new message, new activity, status change, meeting soon).
4. No unread counts or read receipts.
5. "Online" meetings have no link and no way to join.
6. No attachments in chat.
7. Chat is per client, not per project; fine for now, keep it.

## 3. Backend: Express or Supabase from the frontend?

**Recommendation: hybrid. Keep Supabase direct for data. Add a small server only for what needs a secret or runs without a browser.**

| Option | Verdict |
|--------|---------|
| Everything through Express | Rewrite of every service, a second place to enforce access, extra hosting and latency, Realtime still has to come from Supabase. Not worth it. |
| Supabase direct only | Cannot mint video tokens, send email, or run scheduled jobs. Not enough. |
| **Hybrid** | Browser keeps reading / writing via RLS. Server does: video room tokens, notifications fan-out, email, scheduled jobs, webhooks. |

Server choice for the hybrid part:

- **Supabase Edge Functions** (already used for the assistant): no new hosting, same auth. Best default.
- **Express** if you want one Node service (e.g. on Railway / Fly / Render). Rules if you pick it:
  - Verify the Supabase JWT on every request (`supabase.auth.getUser(token)`).
  - Query as the user (create the Supabase client with the user's `Authorization` header) so **RLS still applies**.
  - Use the service-role key only for jobs that truly need it (cron, webhooks), never in the browser.
  - Add rate limiting, CORS allow-list, request validation (zod).
  - Add the server host to the Tauri CSP `connect-src`.

## 4. Plan

Every DB step is owner-applied SQL (`scripts/migrations/007+`). The PRD lists portal chat as "needs the owner", so update `docs/PRD.md` first.

### Phase A — Two-way chat (no new server)

- SQL: RLS so a client can `select` messages where `client_id` is their own row, and `insert` only with `author_client_id` = own id and `author_user_id is null`; edit / delete own messages only.
- SQL: add `client_conversation_messages` to the `supabase_realtime` publication.
- Web: portal **Messages** page reusing `ClientChat` through props (same pattern as `ClientActivitiesBlock`).
- Web: subscribe with `supabase.channel(...).on('postgres_changes', …)` filtered by `client_id`; unsubscribe on unmount.
- Typing indicator / online dot: Realtime **Presence** (no DB).

### Phase B — Unread and notifications

- SQL: `conversation_reads (client_id, reader_id, last_read_at)` for unread counts.
- SQL: widen `notification_type` to `message`, `activity`, `meeting`; let notifications point at a client user.
- Server (Edge Function or Express) or DB trigger: on new message / client-raised activity / status change, insert a notification for the other side.
- Realtime on `notifications` so the bell updates live.
- Later: email digest for unread messages (needs server + email provider).

### Phase C — Live video meetings

Use a hosted WebRTC provider; do not build signalling yourself.

| Provider | Note |
|----------|------|
| **LiveKit Cloud** (recommended) | Open source, can self-host later, good React SDK, token minted server-side |
| Daily.co | Simple prebuilt UI, generous free tier |
| Jitsi (meet.jit.si) | Free, iframe only, less control and branding |

Flow:

1. SQL: `client_activity_meetings.room_name text` (set when venue is `online`).
2. Server endpoint `POST /meetings/:id/token`: verifies the user, checks they can access the meeting's project (owner or `client_portal_can_access_project`), returns a short-lived room token. API secret stays on the server.
3. Web: **Join** button on online meetings (both portals) opens a call page using the provider SDK; active 10 min before start until end.
4. Optional: mark the meeting `completed` and store duration when the room closes (provider webhook → server).
5. Desktop: add provider hosts (`https`, `wss`) to Tauri CSP; add camera / mic usage strings for macOS.

Out of scope until asked: recording, screen-share limits, calls outside a meeting record.

### Phase D — Polish

- Chat attachments in a **private** bucket with signed URLs.
- Scheduled "meeting in 15 min" notifications (server cron).
- Rate limits on the server; message length cap in SQL (`check (length(body) <= 4000)`).

## 5. Order and effort

| Phase | Needs | Size |
|-------|-------|------|
| A Two-way chat | SQL (RLS + publication), web | Small |
| B Unread + notifications | SQL, trigger or server | Medium |
| C Video | SQL column, server endpoint, provider account, web, Tauri CSP | Medium |
| D Polish | Storage, cron | Small–medium |

Start with A: it turns the existing table into a real conversation with no new infrastructure.
