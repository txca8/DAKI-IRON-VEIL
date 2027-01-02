COMMENT ON TABLE public.player_profiles IS
    'IONFALL account-facing player profile. Created by the Auth signup trigger; clients may read their own row and update display_name only.';
COMMENT ON FUNCTION private.handle_new_ionfall_user() IS
    'Creates the IONFALL profile, progression and wallet rows atomically after an Auth user is created.';
COMMENT ON FUNCTION private.set_player_profile_updated_at() IS
    'Maintains player_profiles.updated_at when display_name changes.';
