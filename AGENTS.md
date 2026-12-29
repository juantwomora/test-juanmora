# Retro Riot — Agents context

## What this is

**Retro Riot** (`retro-riot/index.html`) is a single-file collaborative retro board
hosted at <https://imusiciandigital.github.io/retro-riot>. It lets a team run
retrospectives, brainstorms and icebreakers together in real time — sticky notes,
voting, timers, mini-games, doodles, music — with zero install and zero backend.

**Tech stack:** Pure HTML + CSS + vanilla JS, single file. Real-time sync via MQTT
over WebSockets (public free brokers). End-to-end encryption: AES-GCM, key in URL
hash (`#k=…`). No server storage — all state lives in the MQTT pub/sub channel.

Deployment: the file is published as-is to GitHub Pages. Any change to
`retro-riot/index.html` on `main` goes live immediately.

## How the sync works

1. Each device picks a random `uid`. The room ID comes from `?board=<id>` in the URL;
   the encryption key from `#k=<b64>` in the hash.
2. All devices subscribe to the MQTT topic `retroboard-app/v2/<room>`.
3. On connect, a device sends `ping` (presence) and `sync_req` (request full state).
4. The first device to hold state replies to `sync_req` with a full `state` message.
5. Conflict: if two devices initialise at the same instant, the one with the smallest
   `initTs` wins (others apply its state on receipt).
6. Delta messages (`card_add`, `vote`, `card_patch`, …) carry every change after that.

## Known architecture constraints (§10 "needs:arch")

Changes to any of the following require Richard's architecture pass (`needs:arch`):
- The sync / state-merge protocol (`sync_req`, `state`, `initTs` logic)
- The MQTT broker selection / fallback strategy
- The encryption scheme (key derivation, URL sharing)
- Adding a persistent backend or server component
- Splitting the single-file into multiple files or a build pipeline

## Files

| Path | Purpose |
|---|---|
| `retro-riot/index.html` | The whole app — CSS, HTML, and JS in one file |
| `tools/dev/verify.sh` | Gate check: HTML present, JS syntax valid |
| `docs/product/GOALS.md` | Product milestones |

## Coding conventions

- **One file rule:** everything stays in `retro-riot/index.html`. Do not split.
- JS is vanilla ES2020+, strict mode, no bundler, no npm.
- Minified variable names (`S`, `uid`, `$`, …) are intentional — do not expand.
- Never introduce `eval`, `innerHTML` with unsanitised input, or `document.write`.
- Keep CSS in the `<style>` block at the top; keep JS in the `<script>` block at the
  bottom. No inline `style=""` or `onclick=""` for logic (UI wiring via `addEventListener`
  is already the pattern).
- When adding a new MQTT message kind, add it to `QOS0` if it is high-frequency and
  loss-tolerant (cursors, paddles), otherwise it goes QoS 1.
- Do not change the URL hash format (`#k=…`) without updating `setupKey()` and all
  invite-link construction; the key must stay in the URL so sharing works.
