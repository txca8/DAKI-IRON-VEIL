# Godot Supabase Client Integration

**Status:** CloudAccount service, main-menu account UI and CI credential injection source added; NOT VERIFIED in Godot runtime/export.  
**Events:** EVT-20270102-152044-01, EVT-20270102-153543-01  
**Issues:** E9K4V2U, E9K4V2V

## Configuration

1. Copy \`supabase_credentials.example.cfg\` to \`supabase_credentials.cfg\`.
2. Set the existing project URL and the project's \`sb_publishable_...\` key under the \`[supabase]\` section.
3. Do not use a Supabase secret key, legacy \`service_role\` key, password, or database connection string in this file.
4. \`supabase_credentials.cfg\` is ignored by Git. Client export presets include it only when the local file exists. The dedicated-server export deliberately excludes it.
5. GitHub Actions client export jobs generate this file from the repository Actions secret `SUPABASE_PUBLISHABLE_KEY`. Add that secret under GitHub → Repository Settings → Secrets and variables → Actions. The project URL is already fixed in `tools/ci_supabase_credentials.py`.
6. The CI export jobs fail closed if the publishable-key secret is missing or malformed. The generated config is ignored by Git and packaged only into client exports; the dedicated-server export does not include it.

The publishable key is designed for mobile/desktop/browser client distribution; RLS and the user's Auth JWT provide data authorization. It is not a secret key.

## Available autoload API

The \`CloudAccount\` autoload exposes:
- \`sign_up(email, password, display_name)\`
- \`sign_in(email, password)\`
- \`refresh_session()\`
- \`sign_out()\` (local session only; other devices remain signed in)
- \`get_player_snapshot()\` (profile, progression, wallet, inventory, recent matches and wallet ledger)
- \`update_display_name(display_name)\`
- \`has_session()\`, \`current_user_id()\`, \`is_configured()\`

Auth requests use HTTPS through Godot 4.7 \`HTTPRequest\`. The service never writes XP, ranked rating, wallet balances, inventory ownership or match results. Player reads and profile-name updates remain restricted by the deployed RLS policies and grants.

## Session storage limitation

Access and refresh tokens exist only in memory. They are not written to \`user://\`, settings, logs or the repository. Closing the process clears the session; the player must sign in again on the next launch.

This is deliberate until an approved cross-platform secure-storage adapter exists. Persisting a bearer refresh token in a plain config/save file would expose the account session. No new native plugin or third-party dependency was added.

## Not yet integrated

- Account login/register UI source is integrated into the main-menu utility bar (`ui/main_menu/account_panel.gd`); it is NOT VERIFIED in Godot runtime.
- No account-recovery UI.
- No email-confirmation deep-link callback. If Supabase requires email confirmation, the user must complete it and then sign in.
- No automatic cloud snapshot cache or conflict policy.
- No import/merge of local offline progression into online progression.
- No Edge Function or trusted Dedicated Server result submission.
- Godot parser/GUT, Android, Windows, Linux and Web runtime verification remain NOT RUN.

## Platform notes

- Both existing Android export presets already have \`permissions/internet=true\`; no permission change was needed.
- Windows/Linux/Web client presets include \`supabase_credentials.cfg\` when present. Web CORS and real browser requests still need runtime verification.
- The dedicated-server export does not package the client publishable key.

## Rollback

Remove the \`CloudAccount\` autoload entry and \`core/cloud_account.gd\`, remove \`supabase_credentials.cfg\` from local build inputs, and remove the corresponding client export include-filter entry. The local profile, EOS P2P and LAN paths are independent and remain untouched.
