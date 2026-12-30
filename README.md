# Disclot

A Blood Discord webhook REST client and a private engineering dashboard. One outbound poll per invocation. Dry by default. No listener, bot account, model calls, scheduling or transcript ingestion.

**Project page:** [wanony.github.io/disclot](https://wanony.github.io/disclot/)

## Build and preview on macOS

Run from the checkout root with the installed Blood 0.0.24 (tested vintage e480e909). The workspace and verification script pin that version. No compiler upgrade, Python, package installation, native adapter or server is needed.

```sh
./verify.sh
.local/disclot --preview
.local/disclot
.local/disclot
```

The script creates a private .local directory, checks and lints the workspace, runs uncached Blood tests, builds dashboard.main and shows its linked libraries. The executable invokes the already connected ~/.local/bin/t3 and system /usr/bin/env -i /usr/bin/curl. The included dashboard is an example for three fixed public project names (Bleets, BleedBar and Rollout), not a general source configurator. For the example, the sibling ../bleets must be the intended local T3 checkout. The Discord client package is reusable independently of the example dashboard. The application trusts this checkout, the local executable paths, the compiler, macOS and its certificate store.

Preview prints one latest observation per source without advancing state. The ordinary command silently baselines on first use, then simulates new messages. Neither reads webhook input. The checked-in routes all use one simulated channel named preview.

### Observed on this Mac, 30 December 2026

The native CLI read three Bleets threads, the latest stable BleedBar release, ten Rollout runs and ten PRs. The actual redacted preview included

```json
{"content":"2026-12-30T13:15:57.050Z · Bleets · Agent session · finished · gpt-6.3-astra <T3 thread redacted>","allowed_mentions":{"parse":[]},"flags":4}
```

It also reported [BleedBar v0.1.2](https://github.com/wanony/bleedbar/releases/tag/v0.1.2), [passed Rollout run 52599251592](https://github.com/wanony/rollout-tcg/actions/runs/52599251592/attempts/1) and [open PR 25](https://github.com/wanony/rollout-tcg/pull/25). Timestamps are source updates. Separate invocations printed `Baseline saved` and `0 planned deliveries`.

Blood check, zero lint findings, 14 uncached tests and build passed. otool listed only libSystem.B.dylib. The fake HTTP callback exercises the real webhook code including preflight, create, edit, retries and rejection. Agent transitions, recovery and dashboard edits use synthetic evidence. No Discord contact, credentials, real delivery, channel permissions or live transition were tested.

## Reusable client

The discord package is named disclot and has no dashboard dependency. Add it as a workspace member with `Dep { name: "disclot", caps: [.Process, .Clock] }`. With a trusted disclot.Webhook containing id, token, guild and channel, use the following inside a Blood function with Process and Clock access and failures disclot.Rejected, std.sys.IoError and std.json.Bad.

```blood
let posted = disclot.send(hook, .Create, "Build started")?
let edited = disclot.send(hook, .Edit(posted.id.clone()), "Build passed")?
```

The token is the incoming webhook capability. Treat the entire webhook URL as secret. The client builds fixed Discord API v10 paths, validates IDs and token syntax, preflights the webhook type, guild, channel and ID, requests wait=true for creates, and checks returned channel and edited message ID. It suppresses mentions and embeds. It does not inspect guild members or read conversations. No bot token or Gateway.

Blood handles process input, JSON, response status, filtering, retries, routing and persistence. Inspection of `blood guide std` and `blood map --sig std` confirmed spawn_stdin, PipeChild, JSON cursors and derives, Clock.sleep, Fs.with_lock, bounded no-follow reads and AtomicFile. No user-written C, Swift or Python bridge. As an alpha toolchain, Blood is not relied on for TLS or crypto.

Credit to the MIT [anomalyco client](https://github.com/anomalyco/blood-discord-bot/blob/main/client.blood) for the host curl stdin design. Its configurable API base, temporary request bodies and admin-only upload policy were unnecessary here. [discord-blood](https://github.com/ayoubboto/discord-blood) is a broader existing SDK. Neither project is vendored. Disclot passes the URL and escaped JSON through curl configuration on stdin. No shell, token in argv, response logging or credential environment. Curl starts with -q and a cleared environment, HTTPS only, no redirect following, default certificate and hostname checks, 5s connect and 15s total limits. Only api.github.com and discord.com are constructed. Discord retries 429 and 5xx up to three attempts per operation, using bounded exponential backoff and numeric Retry-After or JSON retry_after. Delays over 30 seconds and transport failures stop the poll.

## Dashboard and state

- The [documented T3 CLI](https://github.com/pingdotgg/t3code/blob/main/docs/user/outside-agents.md) runs only `thread list --project ../bleets --json`. No SQLite, thread show or message reads. Titles can appear in the local CLI result and are discarded. A closed status list, waiting flag, known models, validated MCP run IDs and thread links determine the output. Live delivery includes the T3 link and its opaque identifiers. Dry output redacts it.
- Anonymous GitHub REST verifies public visibility and exact names for wanony/bleets, wanony/bleedbar and wanony/rollout-tcg. Fixed endpoints read the latest stable numeric v-prefixed release, Actions runs and PRs. Links use vetted numeric IDs or tags. No prompts, branch names, PR titles, logs or author fields are forwarded. Six anonymous requests per full poll. GitHub anonymous requests share a 60-request-per-hour IP limit; exhaustion returns HTTP 403 and stops the poll without advancing cursors. Wait for the reset before retrying. Avoid tight polling.
- routes.json maps project and topic to lowercase destination aliases. Use categories per project in Discord. Supported pairs are Bleets/agent-sessions, Rollout/pipelines, Rollout/pull-requests, dashboard for any of the three projects, and optional global/live-feed for important outcomes. Assign a different alias per physical channel. Dashboards create once on change and edit that message thereafter. The feed includes completions, failures, input requests, timeouts, merges and releases. Duplicate topic/feed destinations coalesce.
- Private .local holds the lock, separate dry/live state, source keys, watermarks derived from retained cursors, per-destination receipts and dashboard IDs. State writes use atomic replacement with mode 0600. Route or binding changes fail closed. Archive the corresponding state privately before deliberately rebaselining. Old dashboard messages then need manual retirement.
- Polls see snapshots. They can miss intermediate states and releases. Only the latest run per listed thread is visible. Newer observations supersede older ones. Up to five changed events fan out per poll plus dashboard refreshes. Excess changes are skipped. The last 500 cursors and 500 receipts bound storage. A crash after remote acceptance or a 5xx can still duplicate a create. Unknown schemas can stop the whole poll. Screenshots are deferred. There is no attachment path.

## Later, after approval, one owner-only test

Independently verify that only the owner can read the guild channel, including inherited permissions, administrators, integrations and other bots. Create a dedicated incoming webhook for that channel. No administrator permission for Disclot. The owner-only flag is a manual attestation. Recheck permissions before each live use.

Use a secure editor outside the repository to create a regular 0600 file in a private directory. Never enter a token in a command, chat, environment variable or tracked file. Supply an array with one entry for each distinct alias. The single-channel example uses placeholders and is intentionally disabled.

```json
[{"destination":"preview","guild":"GUILD_ID","channel":"CHANNEL_ID","id":"WEBHOOK_ID","token":"WEBHOOK_TOKEN","owner_only_verified":false}]
```

After verification set the flag true. With the default single destination, the following **sends a real message** using only the latest public BleedBar release. It records successful completion and refuses another test in the same state.

```sh
.local/disclot --test-one < ~/.config/disclot/hooks.json
```

For later full polling, independently confirm the Bleets T3 project UUID and store just that value in .local/bleets-project with mode 0600. Run `.local/disclot --live < ~/.config/disclot/hooks.json` explicitly. The first full poll baselines, subsequent polls deliver changes. No background process is installed.

Keep .local, webhook credentials and your private installation configuration out of Git. This public repository is a clean source snapshot; the original experimental history and local state were excluded.
