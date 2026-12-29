# Retro Riot — Product Goals

## G1 · Multi-device reliability

**Goal:** Any team member who opens the invite link on any device (phone, tablet, laptop,
corporate browser) sees the same board as everyone else within a few seconds, with no
data loss on reconnect.

**Done when:**
- Two devices joining simultaneously always converge to the same board state.
- A device that loses network for up to 30 seconds re-syncs without losing cards.
- Two devices that end up on different MQTT brokers still see each other.
- Sharing the invite link via WhatsApp/Slack/email (which may strip the `#fragment`)
  does not silently put users in an encrypted-but-incompatible room.

## G2 · Mobile experience polish

**Goal:** The board is fully usable on a phone without pinch-zooming or horizontal scroll.

**Done when:**
- All buttons are reachable with one thumb on a 390px viewport.
- Adding a sticky note on mobile opens a comfortable input (no keyboard-overlap issues).
- The timer and header controls do not overflow on small screens.

## G3 · Facilitation tools

**Goal:** A facilitator can run a full retro session end-to-end without leaving the tool.

**Done when:**
- Voting phases (hide cards until revealed) work reliably across all devices.
- The "ready check" shows everyone's status in real time.
- Action items can be exported (Markdown and copy-to-clipboard).

## G4 · Persistence (optional session save)

**Goal:** A team can leave and return to find their board still there.

**Done when:**
- An optional "save session" stores board state (encrypted) in a lightweight backend
  or browser storage.
- Rejoining within 24 hours restores the full board.
- No PII is stored without explicit opt-in.
