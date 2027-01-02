# Supabase Player Database Deployment Record

**Date:** 2027-01-02T15:20:00+03:00  
**Issue:** E9K4V2S  
**Project:** \`vfihcububjccjuqlkoci\` — organization \`IONFALL\`, Free plan, PostgreSQL 17.12, eu-west-1.

## Verified deployment

The existing IONFALL Supabase project was reused. Before changes it had an 11 MB database, no public application tables, no migrations and no Edge Functions.

Applied migrations:
- \`20270102120704_ionfall_player_data_v1\`
- \`20270102120714_secure_rls_event_trigger_function\`

The first migration creates:
- \`player_profiles\`
- \`player_progression\`
- \`player_wallets\`
- \`wallet_ledger\`
- \`player_inventory\`
- \`match_results\`

RLS is enabled on all six tables. Authenticated users can read only their own rows. They may create their own profile and update only \`display_name\`. There are no authenticated INSERT/UPDATE/DELETE table grants for progression, wallets, ledger, inventory or match results. Trusted server-side service role is reserved for authoritative writes and must never be embedded in a client.

The second migration revokes EXECUTE on the pre-existing \`public.rls_auto_enable()\` SECURITY DEFINER function from PUBLIC, anon and authenticated. The \`ensure_rls\` event trigger remains enabled.

## Verification evidence

- Supabase migration history lists both migrations with versions above.
- Supabase schema inspection reports six public player tables, all six with RLS enabled.
- Policy count: 8.
- Authenticated direct INSERT/UPDATE/DELETE grants: 0.
- Database size remained 11 MB.
- Security Advisor's two SECURITY DEFINER execution warnings cleared after the second migration.
- Three unused-index notices remain; these indexes have not yet seen production traffic.
- No player accounts or sample player records were inserted.
- No tests/builds/exports/CI or game runtime tests were run.

## Important limitations

This is a database foundation, not a complete Backend. Account bootstrap, authenticated API/Edge Functions, trusted Dedicated Server result ingestion, atomic reward/economy functions, client integration, backup/export automation and platform runtime tests remain unimplemented.

The Supabase Free plan is quota-bound and can pause projects after seven days of low activity. Current official plan limits and pause behavior must be monitored; no unlimited service is claimed. No paid plan, add-on or payment method was enabled.

## QA follow-up

- Test anonymous and authenticated access with real test accounts.
- Test own-row isolation across two accounts.
- Test profile field-level permissions.
- Implement and test safe Auth user bootstrap.
- Implement idempotent server-authoritative reward transactions.
- Test quota exhaustion, pause/restore, backup/export and migration rollback.
- Integrate Android ARM64, Windows and Linux clients only after the API contract and secret handling are complete.
