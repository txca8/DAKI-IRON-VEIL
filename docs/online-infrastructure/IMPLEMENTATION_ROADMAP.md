# Managed Online Infrastructure — Implementation Roadmap

**Authority:** Project owner's instruction dated 2027-01-01 supersedes the previous PLAN.md revision 5 decision to drop O1–O4 hosted infrastructure.
**Working branch:** `fix/phase-2-test-failures`
**Rule:** one existing branch only; no production deployment or paid service without explicit cost/provider approval.

## Stage 0 — Source and architecture audit
- [x] Inspect existing simulation, server session, transport, handshake, online/EOS, diagnostics, CI server smoke path and online design records.
- [x] Confirm the current model is authoritative forward simulation at 60 Hz with 30 Hz snapshots and local client prediction.
- [x] Confirm existing public internet path is EOS device-ID + EOS lobby + player-hosted EOS P2P.
- [x] Confirm the previous product plan explicitly cancelled dedicated hosted servers and O1–O4; the new owner instruction reopens this scope.
- [x] Define the target service boundaries, security model, migration compatibility and acceptance gates.
- [ ] Review architecture against actual repository head and record owner-approved implementation choices.
- [ ] Decide the first deployment environment and cost ceiling before provisioning anything.

**Exit:** architecture and threat model reviewed; no external service or new dependency introduced.

## Stage 1 — Secure managed-server admission
- [ ] Define versioned match-ticket schema and signature algorithm.
- [ ] Implement server-side public-key verification; private signing keys remain backend-only.
- [ ] Implement expiry, server/match/build binding, audience binding and one-time nonce replay prevention.
- [ ] Add admission rejection tests for invalid signature, expired ticket, replay, wrong server, wrong build, ban and capacity.
- [ ] Add ENet DTLS certificate provisioning, validation, rotation and fail-closed tests using Godot 4.7 APIs.
- [ ] Keep current EOS P2P and LAN admission behavior unchanged.
- [ ] Verify Android ARM64, Windows x86_64 and Linux x86_64 runtime connections.

**Exit:** no managed public join can reach player creation without successful DTLS and ticket validation on every supported runtime platform.

## Stage 2 — Dedicated server artifact and one-node operations
- [x] Add a separate Linux dedicated-server export preset (`Linux Dedicated Server`) in `export_presets.cfg`.
- [x] Add a dedicated-server CI job; run #22 exported the Linux server and passed all 16 map/mode smoke cases.
- [x] Configure the dedicated export with `customized_files={"res://": "strip"}` to strip visual resource types while preserving gameplay scenes, collision shapes and navigation data; all four gameplay maps loaded in smoke tests.
- [ ] Add explicit server CLI configuration: region, server ID, match ID, UDP port, capacity, build/protocol hash and health endpoint/heartbeat target.
- [ ] Add process readiness, liveness, graceful drain and shutdown handling.
- [ ] Add structured server lifecycle logs and metrics for tick p50/p95/p99, simulation time, packet bytes, peers, memory and disconnect reasons.
- [x] Add a Linux systemd instance template, validated Bash launcher, per-instance state/runtime directories and UDP firewall instructions. Host installation remains pending.
- [ ] Run 30-minute and 2-hour soak tests plus real-process crash/restart, port-conflict and multi-instance tests.

**Exit:** one Linux host can repeatedly start, advertise, accept a ticketed match, finish, report results and drain without manual scene/editor interaction.

## Stage 3 — Match allocation and matchmaking
- [ ] Define backend API contracts and idempotency keys.
- [ ] Implement server registration and leased heartbeat.
- [ ] Implement capacity reservation with expiry and crash recovery.
- [ ] Implement queues by region, mode, build compatibility and party size.
- [ ] Return a short-lived signed ticket and endpoint only after allocation succeeds.
- [ ] Handle cancellation, duplicate requests, queue timeout and unavailable region.
- [ ] Add deterministic integration tests with fake server agents and database transactions.

**Exit:** a client can request a match, be allocated to a healthy server and connect securely; every failure returns a recoverable state.

## Stage 4 — Accounts, cloud profile and trusted results
- [x] Select and inspect the existing IONFALL Supabase Free project; preserve the zero-mandatory-monthly-spend constraint.
- [x] Create the initial player schema for profile, progression, wallet, ledger, inventory and match summaries with RLS.
- [x] Provision profile/progression/wallet rows automatically from an Auth user insert through a private-schema trigger; verify rollback-only SQL behavior and own-row RLS isolation.
- [ ] Introduce stable DAKI account IDs and provider-link records while retaining EOS as an identity provider option.
- [ ] Define account linking, session revocation, recovery and deletion.
- [x] Add the Godot CloudAccount Auth/snapshot service source using the Supabase publishable key and RLS-scoped Data API.
- [x] Add main-menu account UI source for sign-up/sign-in, cloud snapshot, display-name update and local sign-out (runtime NOT VERIFIED).
- [ ] Implement secure refresh-token persistence using an approved cross-platform secure-storage adapter.
- [ ] Implement email-confirmation callback/deep-link handling.
- [x] Add a CI helper that writes the ignored client credentials file from `SUPABASE_PUBLISHABLE_KEY` without printing the key.
- [x] Wire the helper into desktop/Web and Android client export jobs; fail closed when the key is absent or malformed.
- [ ] Add the `SUPABASE_PUBLISHABLE_KEY` repository Actions secret and verify exported artifacts contain the client config without leaking it in logs.
- [ ] Create migration from local profile only after explicit user consent and data policy review.
- [ ] Implement server-authenticated result submission, signature/identity validation and idempotent result processing using a trusted match-server identity.
- [ ] Separate online ranked progression from offline/LAN stats.
- [ ] Add reconciliation and audit tests.

**Exit:** clients cannot grant themselves ranked XP, stats or unlocks; duplicate result submissions never double-award.

## Stage 5 — Parties, inventory, moderation and LiveOps
- [ ] Backend party lifecycle and invitations.
- [ ] Server-owned inventory/entitlements and unlock checks.
- [ ] Reports, sanctions, appeals and chat moderation policy.
- [ ] Role-based operator console/API with immutable audit.
- [ ] Versioned feature flags, staged config and rollback.
- [ ] Signed content manifest and staged asset-pack rollout.

**Exit:** operational controls have authorization tests, audit coverage and rollback drills.

## Stage 6 — Multi-region and production hardening
- [ ] Establish measured player/server capacity using representative hardware and traffic.
- [ ] Multi-region deployment, health-aware matchmaking and failover.
- [ ] Fleet scaling (Agones/Kubernetes only if measured scale justifies operational complexity).
- [ ] DDoS mitigation and network abuse response.
- [ ] Load, soak, chaos, database restore, key rotation and incident exercises.
- [ ] Privacy, data retention, account deletion and platform store review.

**Exit:** documented SLOs, capacity model, incident runbooks, recovery objectives and cost per match.

## Stage 7 — Gradual migration and legacy retirement
- [ ] Internal staff/closed cohort first.
- [ ] Shadow matchmaking and telemetry without changing the current player path.
- [ ] Canary managed-server matches with server-side rollback.
- [ ] Compare disconnects, RTT, corrections, tick health, crash rate and match completion to EOS P2P.
- [ ] Keep LAN and EOS P2P until managed service proves stable and owner approves deprecation.
- [ ] Remove old paths only in a separately approved change.

## Cost and dependency gate

This plan intentionally does not select a hosting provider or deploy infrastructure. Before Stage 1/2 production work, owner approval is required for:
- maximum monthly hosting and bandwidth budget;
- provider/region and data residency;
- whether the first host is an existing owner-controlled Linux machine or a rented VPS;
- permission to add Go, PostgreSQL, Redis, Docker and observability dependencies;
- account identity provider and privacy/legal responsibilities.

Development can use local mocks and CI integration tests without purchasing hosting. A free CI runner is not a production game-server fleet.


## Supabase account-data foundation — 2027-01-02
- Existing IONFALL Free project reused; no paid service or new project provisioned.
- Initial six-table player schema and RLS deployed.
- Auth user bootstrap trigger deployed and individually verified with rollback-only SQL checks.
- No real account signup or Godot client integration yet. Do not treat this stage as a completed login system.
- The managed server ticket/DTLS and trusted result stages remain separate gates; clients cannot write competitive data.


### Godot client source milestone — 2027-01-02
- `CloudAccount` autoload source added for signup/sign-in/refresh/local sign-out, cloud snapshot reads and display-name update.
- Publishable key is loaded from ignored `supabase_credentials.cfg`; no service-role key is shipped.
- Tokens remain memory-only; no login UI, durable cache or account migration yet.
- Godot parser/GUT and all platform runtime checks remain NOT RUN.


### Main-menu account UI source milestone — 2027-01-02
- Added `ui/main_menu/account_panel.gd` and connected the Account action in the main menu.
- Supports email/password sign-in, signup confirmation notice, cloud profile/progression/wallet/inventory summary, display-name update and local-scope sign-out.
- UI source and localization are committed. Godot parser/runtime and all platform tests remain NOT RUN.
- Account recovery, email deep-link callback, secure token persistence and Actions credentials injection remain open.


### CI client-credential injection source milestone — 2027-01-02T15:35:43.873+03:00
- Added `tools/ci_supabase_credentials.py` and unit coverage in `tests/tooling/test_ci_supabase_credentials.py`.
- Desktop/Web and Android export jobs now generate ignored `supabase_credentials.cfg` from the `SUPABASE_PUBLISHABLE_KEY` Actions secret. The script writes mode `0600`, never prints the key, and rejects missing/malformed input.
- The secret itself has NOT been configured through this session. Manual/workflow-dispatch client exports will fail until the owner adds it in repository Actions secrets. No workflow was run.
