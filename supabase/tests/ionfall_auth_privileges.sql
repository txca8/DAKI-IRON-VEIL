-- Catalog checks for the IONFALL player-data API grants.
-- Expected values: every anon_* and authoritative client write privilege is false;
-- authenticated profile SELECT and display_name UPDATE are true.

SELECT
    has_table_privilege('anon', 'public.player_profiles', 'SELECT') AS anon_profile_select,
    has_table_privilege('anon', 'public.player_progression', 'SELECT') AS anon_progression_select,
    has_table_privilege('anon', 'public.player_wallets', 'SELECT') AS anon_wallet_select,
    has_table_privilege('authenticated', 'public.player_profiles', 'SELECT') AS authenticated_profile_select,
    has_column_privilege('authenticated', 'public.player_profiles', 'display_name', 'UPDATE') AS authenticated_update_display_name,
    has_column_privilege('authenticated', 'public.player_profiles', 'avatar_key', 'UPDATE') AS authenticated_update_avatar_key,
    has_column_privilege('authenticated', 'public.player_profiles', 'user_id', 'INSERT') AS authenticated_insert_profile,
    has_table_privilege('authenticated', 'public.player_progression', 'UPDATE') AS authenticated_update_progression,
    has_table_privilege('authenticated', 'public.player_wallets', 'UPDATE') AS authenticated_update_wallet,
    has_table_privilege('authenticated', 'public.wallet_ledger', 'INSERT') AS authenticated_insert_ledger,
    has_table_privilege('authenticated', 'public.player_inventory', 'INSERT') AS authenticated_insert_inventory,
    has_table_privilege('authenticated', 'public.match_results', 'INSERT') AS authenticated_insert_match_results,
    has_function_privilege('authenticated', 'private.handle_new_ionfall_user()', 'EXECUTE') AS authenticated_execute_bootstrap,
    has_schema_privilege('authenticated', 'private', 'USAGE') AS authenticated_private_schema_usage;
