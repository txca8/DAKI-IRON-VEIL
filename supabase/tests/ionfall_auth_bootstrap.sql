-- Transactional regression test for IONFALL Auth bootstrap and player-data RLS.
-- Uses synthetic auth.users rows and ALWAYS rolls the transaction back.
-- Run only against a disposable/test project or with explicit database owner access.

BEGIN;

INSERT INTO auth.users (
    id, aud, role, email, encrypted_password,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at
) VALUES
(
    '10000000-0000-4000-8000-000000000001',
    'authenticated', 'authenticated', 'ionfall-bootstrap-qa-1@example.invalid', '',
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"display_name":"QA Operator One"}'::jsonb,
    pg_catalog.now(), pg_catalog.now()
),
(
    '10000000-0000-4000-8000-000000000002',
    'authenticated', 'authenticated', 'ionfall-bootstrap-qa-2@example.invalid', '',
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"display_name":"X"}'::jsonb,
    pg_catalog.now(), pg_catalog.now()
);

DO $bootstrap$
BEGIN
    IF (SELECT count(*) FROM public.player_profiles
        WHERE user_id IN (
            '10000000-0000-4000-8000-000000000001',
            '10000000-0000-4000-8000-000000000002'
        )) <> 2 THEN
        RAISE EXCEPTION 'Auth bootstrap did not create both player profiles';
    END IF;

    IF (SELECT count(*) FROM public.player_progression
        WHERE user_id IN (
            '10000000-0000-4000-8000-000000000001',
            '10000000-0000-4000-8000-000000000002'
        )) <> 2 THEN
        RAISE EXCEPTION 'Auth bootstrap did not create both progression rows';
    END IF;

    IF (SELECT count(*) FROM public.player_wallets
        WHERE user_id IN (
            '10000000-0000-4000-8000-000000000001',
            '10000000-0000-4000-8000-000000000002'
        )) <> 2 THEN
        RAISE EXCEPTION 'Auth bootstrap did not create both wallet rows';
    END IF;

    IF (SELECT display_name FROM public.player_profiles
        WHERE user_id = '10000000-0000-4000-8000-000000000002') <> 'Operator' THEN
        RAISE EXCEPTION 'Invalid display name did not fall back to Operator';
    END IF;

END;
$bootstrap$;

SET LOCAL ROLE authenticated;
SELECT pg_catalog.set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000001',
    true
);

DO $account_one$
DECLARE
    affected integer;
BEGIN
    IF (SELECT count(*) FROM public.player_profiles) <> 1
       OR (SELECT count(*) FROM public.player_progression) <> 1
       OR (SELECT count(*) FROM public.player_wallets) <> 1 THEN
        RAISE EXCEPTION 'Account one can see another account or cannot see its own rows';
    END IF;

    UPDATE public.player_profiles
    SET display_name = 'QA Operator Updated'
    WHERE user_id = '10000000-0000-4000-8000-000000000001';
    GET DIAGNOSTICS affected = ROW_COUNT;

    IF affected <> 1 THEN
        RAISE EXCEPTION 'Account one could not update its own display name';
    END IF;

    IF has_column_privilege('authenticated', 'public.player_profiles', 'avatar_key', 'UPDATE')
       OR has_column_privilege('authenticated', 'public.player_profiles', 'user_id', 'UPDATE')
       OR has_column_privilege('authenticated', 'public.player_profiles', 'user_id', 'INSERT')
       OR has_table_privilege('authenticated', 'public.player_progression', 'UPDATE')
       OR has_table_privilege('authenticated', 'public.player_wallets', 'UPDATE')
       OR has_function_privilege('authenticated', 'private.handle_new_ionfall_user()', 'EXECUTE')
       OR has_schema_privilege('authenticated', 'private', 'USAGE') THEN
        RAISE EXCEPTION 'Authenticated role has an unexpected privileged grant';
    END IF;
END;
$account_one$;

SELECT pg_catalog.set_config(
    'request.jwt.claim.sub',
    '10000000-0000-4000-8000-000000000002',
    true
);

DO $account_two$
BEGIN
    IF (SELECT count(*) FROM public.player_profiles) <> 1
       OR (SELECT count(*) FROM public.player_progression) <> 1
       OR (SELECT count(*) FROM public.player_wallets) <> 1 THEN
        RAISE EXCEPTION 'Account two can see another account or cannot see its own rows';
    END IF;

    IF (SELECT display_name FROM public.player_profiles LIMIT 1) <> 'Operator' THEN
        RAISE EXCEPTION 'Account two sees an unexpected profile';
    END IF;
END;
$account_two$;

ROLLBACK;
