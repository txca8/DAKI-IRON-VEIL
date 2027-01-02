# IONFALL Managed Multiplayer — Security and Trust Model

**Status:** Design specification; not yet implemented or penetration-tested.
**Applies to:** Managed public dedicated matches. LAN and existing EOS P2P retain their current compatibility rules until migration is approved.

## Assets to protect
- Internal account identity and linked provider identities.
- Match admission tickets and server signing/verification keys.
- Authoritative match state, kills, deaths, score, XP, unlocks and inventory.
- Server registration credentials and match allocation leases.
- Player reports, bans, moderation actions and audit history.
- Content manifests, update metadata and signed build identity.

## Trust boundaries
1. Client device: untrusted. It may be modified, instrumented, rooted or running a tampered build.
2. Public API edge: authenticated but hostile traffic is expected; rate-limit before expensive work.
3. Backend services: trusted only through workload identity, scoped credentials and network policy.
4. Dedicated match server: trusted for match simulation only after server registration and workload authentication.
5. Database/cache: private network only; no direct client access.
6. Content origin/CDN: serves signed manifests and immutable content objects; clients verify hashes before activation.

## Admission protocol

1. Client authenticates to the account service over HTTPS.
2. Client asks matchmaking for a match; backend verifies account state, bans, party membership and build compatibility.
3. Allocator reserves one healthy server using an expiring lease.
4. Ticket issuer signs a canonical payload containing:
   - schema version;
   - issuer and audience;
   - account ID and party/member binding;
   - match ID and dedicated server ID;
   - build ID, protocol version and compatibility hash;
   - issued-at and expiry (maximum 60 seconds);
   - cryptographically random one-time nonce.
5. Client connects to the allocated hostname/port using ENet DTLS and validates the server certificate/hostname.
6. Client presents the ticket during the pre-admission handshake.
7. Server validates signature, issuer, audience, expiry, server/match/build binding, account sanction state (or a short-lived signed sanction snapshot), and nonce.
8. Server consumes the nonce in a shared replay store before creating a player entity.
9. Only then does the existing `ServerSession` admit the player.

Failure at any step rejects admission. A failed validation must not create a player, consume a combatant slot permanently or leak whether an account exists.

## Cryptography and key management
- Use a standard, reviewed signature implementation; do not design a custom cipher or MAC protocol.
- Keep signing private keys only in a secret manager or protected backend runtime.
- Game servers receive a rotating public-key set, never signing private keys.
- Key IDs are included in tickets; support overlap during rotation and explicit revocation.
- Never embed API secrets, signing keys, database passwords or admin credentials in the APK, desktop build, repository, CI logs or command-line arguments.
- DTLS certificates are provisioned per server or per short-lived server identity; private keys are not committed.
- Enforce TLS certificate and hostname validation. No insecure client mode in public production.

## Server-authoritative gameplay
- Server remains the sole authority for movement acceptance, collision outcomes, damage, deaths, score, match end and result payload.
- Client sends bounded commands, never authoritative state or result totals.
- Validate command tick windows, action rate, finite numeric values, weapon ownership, ammo, reload/fire state, view tick bounds and packet sizes.
- Keep the existing ingress limits and extend them with per-message-type limits and anomaly counters only after inspecting the protocol.
- Rate-limit expensive traces and reject malformed/oversized packets before decode/allocation.
- A client-side anti-cheat signal is telemetry, not proof. Never ban solely from one heuristic.

## Trusted result pipeline
- Dedicated server authenticates to backend using its workload identity and server registration lease.
- Result includes match ID, server ID, build/protocol, start/end, participants, outcome and event/stat summary.
- Backend verifies server lease, match assignment, expected participants, allowed mode/map, time bounds and idempotency key.
- Result is committed once transactionally; duplicate submissions return the prior outcome without double rewards.
- Client submissions are never accepted as source of truth for ranked progression.

## Abuse and operations
- Rate-limit login, ticket issue, queue joins, party invites, reports and reconnects.
- Enforce per-account and per-device abuse controls with privacy-aware retention.
- Operator actions require roles, MFA at the operator identity provider, reason, timestamp and immutable audit.
- Ban and mute state is checked at admission and enforced during active sessions according to policy.
- Log correlation IDs, not bearer tokens or full tickets. Redact personal data.
- Alert on signature failures, replay attempts, ticket issuance spikes, server heartbeat expiry, crash loops, abnormal command rates and result anomalies.
- Define incident response, key compromise, account recovery and data deletion procedures before public rollout.

## Required tests
- Invalid signature, unknown key ID and revoked key.
- Expired ticket, future-issued ticket and clock skew boundary.
- Wrong audience, server ID, match ID, build hash or protocol version.
- Duplicate/replayed nonce under concurrent requests.
- Ticket from a banned/revoked account.
- Full/draining/unregistered server.
- DTLS certificate mismatch, expired certificate, unknown CA and handshake downgrade attempt.
- Oversized/malformed packets, command spam, invalid float values and out-of-window ticks.
- Server crash before result, after result commit and during retry.
- Duplicate result, altered result and result from an unregistered server.
- Secret scanning for source, exported packages and CI artifacts.

## Non-goals
- No custom encryption.
- No client-side authority for ranked state.
- No claim of kernel-level anti-cheat or commercial anti-cheat parity.
- No public production launch before independent security review and runtime tests on all target platforms.
