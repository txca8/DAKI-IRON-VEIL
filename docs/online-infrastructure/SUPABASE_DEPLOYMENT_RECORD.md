# Supabase Player Database Deployment Record

**Date:** 2027-01-02  
**Issues:** E9K4V2S, E9K4V2T  
**Project:** \`vfihcububjccjuqlkoci\` — organization \`IONFALL\`, Free plan, PostgreSQL 17.12, eu-west-1.

## Deployed migrations

1. \`20270102120704_ionfall_player_data_v1\`
2. \`20270102120714_secure_rls_event_trigger_function\`
3. \`20270102121438_ionfall_auth_user_bootstrap\`
4. \`20270102121539_ionfall_profile_bootstrap_comments\`

The first migration created six tables:
- \`player_profiles\`
- \`player_progression\`
- \`player_wallets\`
- \`wallet_ledger\`
- \`player_inventory\`
- \`match_results\`

All six tables have RLS enabled. Authenticated users can read only their own rows. They cannot directly write authoritative progression, wallet, ledger, inventory or match-result data.

## Automatic account bootstrap

The Auth bootstrap migration:
- Creates a non-exposed \`private\` schema.
- Installs \`private.handle_new_ionfall_user()\` as a SECURITY DEFINER trigger function with \`search_path = ''\`.
- Adds an AFTER INSERT trigger on \`auth.users\`.
- Creates one profile, progression row and wallet row atomically for every new Auth user.
- Uses display_name metadata only as cosmetic input; invalid lengths fall back to \`Operator\`. No user metadata is used for authorization.
- Revokes access to the private schema and direct execution of the trigger function from PUBLIC, anon, authenticated and service_role.
- Removes the authenticated profile INSERT policy and column grant; the trigger now owns profile creation.
- Adds a trigger to update \`player_profiles.updated_at\` when display_name changes.
- Includes idempotent backfill statements for any pre-existing Auth users.

The project had zero Auth users before deployment, so no pre-existing player accounts were altered. The updated table comment reflects that the Auth trigger owns profile creation.

## Verification evidence

- Supabase migration history lists all four migrations.
- Six public player tables remain RLS-enabled; policy count is now seven after removing the profile INSERT policy.
- Two synthetic Auth identities were inserted in rollback-only SQL transactions. Each received profile, progression and wallet rows.
- Valid display name was preserved; a one-character name fell back to \`Operator\`.
- Under the authenticated database role, each synthetic identity saw exactly one own profile, one own progression row and one own wallet row.
- Updating the caller's own display name succeeded and the timestamp trigger returned a timestamp.
- A separate privilege query confirmed: update of display_name allowed; update of avatar_key/user_id denied; profile INSERT denied; progression/wallet UPDATE denied; private trigger function EXECUTE denied; private schema USAGE denied.
- All synthetic rows were rolled back. Final counts: zero Auth users, zero profiles, zero progression rows, zero wallets.
- Database size remains 11 MB.
- Security Advisor reports no security warnings; three unused-index notices remain pending production query traffic.

## Test harness status

\`supabase/tests/ionfall_auth_bootstrap.sql\` is committed. Its first combined execution failed in the test harness because a private-schema privilege signature was resolved inside a PL/pgSQL DO block. The script was adjusted to keep those catalog checks outside the RLS execution context, but the adjusted file has NOT been rerun. The individual bootstrap, two-identity RLS, profile-update and privilege checks were run separately and returned successful results.

## Not yet implemented or verified

- Real Auth REST signup, email confirmation, login, refresh and logout flows.
- Godot client integration and safe refresh-token persistence.
- Trusted Dedicated Server result submission and idempotent reward/economy transactions.
- Backend API/Edge Functions and outbox.
- Account export/deletion and independent backup/restore automation.
- Android ARM64, Windows and Linux runtime tests.
- No CI, Godot build, export or game runtime test was run for this database batch.

No player accounts or persistent sample player data were created. No service-role key was retrieved or exposed. No paid plan/add-on or payment method was enabled.
