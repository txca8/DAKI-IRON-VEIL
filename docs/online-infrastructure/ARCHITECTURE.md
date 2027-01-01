# IONFALL Online Infrastructure — Target Architecture

**Status:** Approved direction from the project owner's instruction on 2027-01-01; architecture specification only. No hosted service, external dependency, cloud account, or production network path has been deployed.
**Engine:** Godot 4.7.2-stable
**Working branch:** `fix/phase-2-test-failures`
**Scope:** Replace player-hosted-only internet architecture as the long-term competitive path with managed, authoritative dedicated matches while preserving LAN and EOS P2P compatibility during migration.

## 1. Evidence-based reference analysis

Publicly documented facts:
- PUBG MOBILE is publicly described by its publisher and developer as built with Unreal Engine 4. This confirms its engine, not its private backend implementation.
- Activision publicly stated Call of Duty: Mobile was developed by Tencent using Unity. This confirms it is not a C++-only or Unreal-based template.
- Tencent GCloud publicly describes managed backend, cloud-native deployment, global distribution and game-operation services used by PUBG MOBILE. It does not disclose PUBG's internal service topology or source code.
- Unreal's official networking documentation describes authoritative server state, client replication and headless dedicated servers as the appropriate model for competitive multiplayer.
- Godot 4.7 supports headless dedicated server execution and ENet DTLS APIs. Godot GDExtension is an optional native extension interface, not a requirement to rewrite all game logic in C++.

Therefore, IONFALL will adopt publicly documented production patterns, not claim to reproduce confidential Tencent/Activision source code or unknown internal systems.

## 2. Current IONFALL baseline — verified by source inspection

| Area | Existing implementation | Gap for managed competitive online |
|---|---|---|
| Match simulation | `ServerSession`, authoritative forward simulation, fixed 60 Hz | Dedicated fleet lifecycle, deployment and capacity management |
| Replication | 30 Hz snapshots, local prediction, remote interpolation | Regional fleet telemetry, packet-loss and load SLOs |
| Transport | ENet UDP, WebSocket, EOS P2P through `Transport` | Dedicated-server DTLS provisioning and certificate rotation |
| Admission | HELLO handshake, protocol/build compatibility, ingress limits | Short-lived signed match tickets, replay protection, server-side identity |
| Lobby | LAN lobby and EOS public invite lobby | Central party/queue/match allocation service |
| Identity | Anonymous EOS Connect device identity | Durable cross-device DAKI identity and recovery, if desired |
| Progression | Local profile and local stats | Server-trusted result ingestion and authoritative cloud profile |
| Operations | Local logs, diagnostics, CI smoke tests | Fleet health, remote admin, bans, audit, alerts, incident response |
| Content | Version/build compatibility and resource manager | Signed content manifests, staged rollout and CDN delivery |

Existing source boundaries to preserve:
- `net/server_session.gd`
- `net/transport.gd`
- `net/protocol.gd`
- `net/client_session.gd`
- `net/lobby_session.gd`
- `core/online.gd`
- `net/online/eos_backend.gd`
- `sim/sim_world.gd`

The current project already has a headless server smoke path in CI. That is not the same as a production server fleet.

## 3. Target topology

```text
Android / Windows / Linux clients
        |
        | HTTPS: identity, party, queue, profile, inventory, content manifest
        v
API Edge / Rate Limiter / WAF
        |
        +---- Identity & Account Service
        +---- Party & Social Service
        +---- Matchmaking Service
        +---- Match Allocation / Server Manager
        +---- Player Profile & Progression
        +---- Inventory / Entitlements
        +---- Telemetry / LiveOps / Admin
                    |
                    +---- PostgreSQL (durable records)
                    +---- Redis (ephemeral queues, leases, presence, replay nonces)
                    +---- Object Storage / CDN (signed content packs)
        |
        | short-lived signed match ticket + allocated endpoint
        v
Regional Dedicated Game Server Fleet
        |
        | DTLS-protected ENet UDP gameplay transport
        v
Existing Godot 4.7.2 headless match runtime
  ServerSession -> SimWorld -> snapshots/events
```

The topology is a logical target, not a claim that these services currently exist.

## 4. Technology decisions

| Layer | Target | Reason / constraint |
|---|---|---|
| Game client and authoritative match runtime | Godot 4.7.2 | Preserve existing game and simulation |
| Native CPU kernels | C++17 GDExtension only when profiling proves value | Existing native boundary; no engine rewrite |
| Backend services | Go | Small deployable services, concurrency, static binaries |
| Durable data | PostgreSQL | Accounts, profiles, match results, inventory, sanctions, audit |
| Ephemeral coordination | Redis | Queue state, presence, short leases, ticket nonce replay checks |
| Service APIs | HTTPS REST for control plane; versioned compact binary game protocol | Clear trust boundary; no HTTP in the 60 Hz gameplay loop |
| Match transport | ENet over UDP with Godot DTLS and certificate validation | Preserve ENet protocol while adding confidentiality and server authentication |
| Deployment | Linux headless server; Docker/systemd for first node; Agones/Kubernetes only when fleet scale justifies it | Start operably small; avoid premature orchestration |
| Observability | Structured JSON logs, Prometheus metrics, OpenTelemetry traces | Diagnose server health, tick budget, RTT, packet loss and allocation |
| Content distribution | Existing signed manifest/SHA-256 model + object storage/CDN | Atomic, verifiable content updates |
| Offline tooling | Python | CI, validation, asset and operations tooling |

No new dependency is approved for installation by this document. Go, PostgreSQL, Redis, Docker, Agones, OpenTelemetry and any hosting provider must be separately introduced with pinned versions, licenses, security review and cost approval before production use.

## 5. Core service responsibilities

### 5.1 Identity and account
- Keep EOS Connect as an optional identity provider during migration; do not break existing EOS friends/invites.
- Introduce a stable internal account ID independent of device ID.
- Provider identity is linked to the internal account only after server-side token validation.
- Issue short-lived access tokens and refresh credentials; store refresh-token hashes, rotate them, revoke sessions and audit account changes.
- Account deletion and data export must be designed before public account creation.

### 5.2 Party and social
- Party membership, leader, invitations, ready state, platform/build compatibility and party ownership live on the backend.
- The client never decides party membership or match assignment.
- Keep existing local/LAN lobby behavior available.

### 5.3 Matchmaking
- Queue key: region, game mode, input/platform compatibility, build/protocol compatibility and party size.
- Initial rating matching may be disabled until enough population exists; do not invent skill values.
- Queue entries expire and are idempotent.
- Allocation reserves a server atomically; clients receive a signed, single-use, match-scoped ticket.
- A failed allocation releases the reservation and returns players to a retryable queue state.

### 5.4 Dedicated game servers
- Use the existing Godot headless export and existing `ServerSession` authoritative simulation.
- Server loads gameplay map content only; no client presentation, UI or rendering work.
- Server capacity remains at the currently documented 16 combatants until representative load tests justify another value.
- Server registers identity, region, build hash, protocol version, map/mode, capacity, health and current match with the manager.
- Heartbeats are leased; a server that stops renewing its lease is removed from allocation.
- Match completion emits a signed, idempotent result to the backend.
- Do not allow a client to submit authoritative kills, XP, currency or match results.

### 5.5 Secure admission and transport
- Match ticket fields: account ID, match ID, server ID, build/protocol compatibility, issued-at, expiry (maximum 60 seconds), unique nonce and party/member binding.
- Ticket signature verified by the game server using a rotated public-key set; nonce is consumed atomically to stop replay.
- Never place signing secrets in the client APK or desktop package.
- Server admission also checks bans, capacity, match state and protocol limits.
- Use Godot 4.7 ENet DTLS server/client setup with trusted certificate validation; fail closed if DTLS or ticket verification fails for managed public servers.
- Keep EOS P2P as a separate compatibility route until managed-server migration is validated.
- Rate limits, packet-size caps, command range validation, malformed-packet handling and disconnect policy remain enforced before expensive decoding.

### 5.6 Progression, inventory and trusted results
- The backend owns ranked stats, XP, unlocks, entitlements and competitive history.
- Match server is the trusted source of match outcomes; result submission is authenticated and idempotent by `match_result_id`.
- Profile writes use transactions and version checks.
- LAN/offline profiles remain explicitly separate from online progression.
- Purchases and real-money entitlements are out of scope until a separate approved product/legal design exists.

### 5.7 Operations and LiveOps
- Admin actions require role-based access, MFA at the operator identity provider, immutable audit records and reason codes.
- Ban/mute/report actions are server-enforced, scoped and reviewable.
- Feature flags and configuration are versioned, signed, staged and reversible.
- Server drain: stop new allocations, finish or safely terminate active matches, then release the process.
- Alerts cover allocation failure, crash loops, tick p95/p99, server saturation, database health, queue wait, disconnects and suspicious admission rates.

## 6. Migration compatibility

1. Do not replace `Transport` or rewrite the game protocol in one step.
2. Add a managed-server connection path behind the existing transport/session interfaces.
3. Preserve LAN and EOS P2P until managed-server parity is verified on Android, Windows and Linux.
4. Keep `ServerSession` and `SimWorld` as the authoritative game simulation.
5. Add protocol negotiation and build compatibility before changing packet layouts.
6. C++ remains for measured hot paths; backend services are not embedded into the game process.
7. Web remains deferred; no new Web transport promise is made by this design.

## 7. Scale-out sequence

- Stage 0: architecture, threat model, service contracts, deployment/cost decision.
- Stage 1: secure server admission prototype (ticket verification, DTLS, expiry, replay tests).
- Stage 2: reproducible headless dedicated-server artifact and one-node deployment with health/heartbeat.
- Stage 3: match allocation and basic region/mode queue.
- Stage 4: stable account identity, cloud profile and trusted match-result pipeline.
- Stage 5: parties, inventory, sanctions, admin and LiveOps controls.
- Stage 6: multi-region fleets, autoscaling, load tests, DDoS posture and incident runbooks.
- Stage 7: gradual rollout, shadow telemetry, canary cohorts, rollback and legacy EOS/LAN deprecation only after approval.

Each stage has a separate implementation review and QA gate. Do not skip stages or declare the platform live before real server deployment and client-device tests.

## 8. Acceptance criteria

- A client cannot join a managed match without a valid, unexpired, unused ticket.
- Invalid signature, expired ticket, replayed nonce, incompatible build, banned account and full server are rejected before player creation.
- DTLS certificate validation is tested on Android, Windows and Linux.
- Dedicated server runs headless and does not load presentation-only scenes.
- Match result is accepted once only from a registered trusted server.
- Client tampering cannot grant XP, unlocks or ranked results.
- Queue/allocation handles duplicate requests, server crash, timeout and cancellation without orphaned reservations.
- Load tests establish server count, CPU/memory, tick p50/p95/p99, bandwidth and queue latency before capacity claims.
- Existing LAN and EOS regression suites remain green throughout migration.
- No online production release until security, privacy, data deletion, operations and cost gates pass.

## 9. Explicit non-goals

- Recreating PUBG/COD proprietary source code or asserting knowledge of their private backend internals.
- Replacing Godot with Unreal or Unity.
- Reimplementing Jolt physics, Godot rendering, animation, audio or networking engines in C++.
- Increasing player count or claiming global scale without measured load tests.
- Selecting or paying a cloud vendor in this phase.
- Removing existing EOS, LAN, GDScript fallback or offline play during initial rollout.

## 10. Implementation status — 2027-01-01

- Linux dedicated-server preset exists in `export_presets.cfg`, using the dedicated-server feature and root visual-resource stripping.
- Latest Native Platform Validation #30 (`53131714960`) exported the package, verified the executable/PCK/native library, and passed 16/16 headless smoke cases (four maps × four modes). Logs confirm `native rewind on`.
- Windows x86_64 native build and Android ARM64/x86_64 native builds passed; Android ELF 16 KB alignment checks passed in the same run.
- Latest Main CI #274 (`53131714977`) passed 414/414 GUT tests and 51,961 assertions, plus 11/11 Python tooling tests including the launcher/systemd harness. The run still reports 4 warnings, 1 deprecated test helper, 7 orphaned test nodes and a renderer allocator cleanup warning; these are recorded, not hidden.
- A Linux systemd template and Bash launcher are present. CI #274 validates the launcher/systemd harness (5/5): Bash syntax, systemd unit parsing, argument validation and fake-process graceful stop. No real Godot server process was launched by this harness and no host deployment occurred.
- Backend services, matchmaking, account service, signed tickets, DTLS provisioning, cloud progression, telemetry/LiveOps and multi-region fleet management remain NOT IMPLEMENTED.
