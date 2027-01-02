-- Automatically provision the minimum player aggregate when Supabase Auth creates an account.
-- Keep privileged trigger code outside exposed schemas and deny direct client execution.

CREATE SCHEMA IF NOT EXISTS private AUTHORIZATION postgres;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION private.handle_new_ionfall_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
    requested_display_name text;
BEGIN
    requested_display_name := NULLIF(
        pg_catalog.btrim(NEW.raw_user_meta_data ->> 'display_name'),
        ''
    );

    IF requested_display_name IS NULL
       OR pg_catalog.char_length(requested_display_name) < 2
       OR pg_catalog.char_length(requested_display_name) > 24 THEN
        requested_display_name := 'Operator';
    END IF;

    INSERT INTO public.player_profiles (user_id, display_name)
    VALUES (NEW.id, requested_display_name)
    ON CONFLICT (user_id) DO NOTHING;

    INSERT INTO public.player_progression (user_id)
    VALUES (NEW.id)
    ON CONFLICT (user_id) DO NOTHING;

    INSERT INTO public.player_wallets (user_id)
    VALUES (NEW.id)
    ON CONFLICT (user_id) DO NOTHING;

    RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION private.handle_new_ionfall_user()
FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER on_auth_user_created_ionfall
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION private.handle_new_ionfall_user();

CREATE OR REPLACE FUNCTION private.set_player_profile_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $function$
BEGIN
    NEW.updated_at := pg_catalog.now();
    RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION private.set_player_profile_updated_at()
FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER on_player_profile_updated_ionfall
BEFORE UPDATE OF display_name ON public.player_profiles
FOR EACH ROW
EXECUTE FUNCTION private.set_player_profile_updated_at();

-- The Auth trigger owns profile creation; clients must not create profile rows directly.
DROP POLICY IF EXISTS player_profiles_insert_own ON public.player_profiles;
REVOKE INSERT (user_id, display_name) ON TABLE public.player_profiles FROM authenticated;

-- Backfill is safe and idempotent if the project already has Auth users.
INSERT INTO public.player_profiles (user_id, display_name)
SELECT
    u.id,
    CASE
        WHEN pg_catalog.char_length(pg_catalog.btrim(COALESCE(u.raw_user_meta_data ->> 'display_name', ''))) BETWEEN 2 AND 24
        THEN pg_catalog.btrim(u.raw_user_meta_data ->> 'display_name')
        ELSE 'Operator'
    END
FROM auth.users AS u
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO public.player_progression (user_id)
SELECT id FROM auth.users
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO public.player_wallets (user_id)
SELECT id FROM auth.users
ON CONFLICT (user_id) DO NOTHING;
