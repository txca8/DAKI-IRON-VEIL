-- IONFALL player data schema v1.
-- Client access is read-only except own profile display name.
-- Authoritative competitive writes are reserved for trusted backend/service_role.

CREATE TABLE public.player_profiles (
    user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name text NOT NULL CHECK (char_length(display_name) BETWEEN 2 AND 24),
    avatar_key text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.player_progression (
    user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    total_xp bigint NOT NULL DEFAULT 0 CHECK (total_xp >= 0),
    player_level integer NOT NULL DEFAULT 1 CHECK (player_level >= 1),
    ranked_rating integer NOT NULL DEFAULT 0 CHECK (ranked_rating >= 0),
    matches_played bigint NOT NULL DEFAULT 0 CHECK (matches_played >= 0),
    wins bigint NOT NULL DEFAULT 0 CHECK (wins >= 0),
    kills bigint NOT NULL DEFAULT 0 CHECK (kills >= 0),
    deaths bigint NOT NULL DEFAULT 0 CHECK (deaths >= 0),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT player_progression_wins_lte_matches CHECK (wins <= matches_played)
);

CREATE TABLE public.player_wallets (
    user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    soft_currency bigint NOT NULL DEFAULT 0 CHECK (soft_currency >= 0),
    premium_currency bigint NOT NULL DEFAULT 0 CHECK (premium_currency >= 0),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.wallet_ledger (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    currency text NOT NULL CHECK (currency IN ('soft', 'premium')),
    amount bigint NOT NULL CHECK (amount <> 0),
    reason_code text NOT NULL CHECK (char_length(reason_code) BETWEEN 2 AND 48),
    idempotency_key text NOT NULL CHECK (char_length(idempotency_key) BETWEEN 8 AND 128),
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT wallet_ledger_user_idempotency_unique UNIQUE (user_id, idempotency_key)
);

CREATE TABLE public.player_inventory (
    user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    item_id text NOT NULL CHECK (char_length(item_id) BETWEEN 1 AND 96),
    quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
    acquired_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, item_id)
);

CREATE TABLE public.match_results (
    match_id uuid NOT NULL,
    user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    game_mode text NOT NULL CHECK (char_length(game_mode) BETWEEN 2 AND 32),
    map_id text NOT NULL CHECK (char_length(map_id) BETWEEN 1 AND 64),
    placement smallint CHECK (placement IS NULL OR placement > 0),
    kills integer NOT NULL DEFAULT 0 CHECK (kills >= 0),
    deaths integer NOT NULL DEFAULT 0 CHECK (deaths >= 0),
    xp_awarded bigint NOT NULL DEFAULT 0 CHECK (xp_awarded >= 0),
    rating_delta integer NOT NULL DEFAULT 0,
    played_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (match_id, user_id)
);

CREATE INDEX match_results_user_played_idx
    ON public.match_results (user_id, played_at DESC);
CREATE INDEX wallet_ledger_user_created_idx
    ON public.wallet_ledger (user_id, created_at DESC);
CREATE INDEX player_inventory_item_idx
    ON public.player_inventory (item_id);

ALTER TABLE public.player_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.player_progression ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.player_wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallet_ledger ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.player_inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.match_results ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE
    public.player_profiles,
    public.player_progression,
    public.player_wallets,
    public.wallet_ledger,
    public.player_inventory,
    public.match_results
FROM anon, authenticated;

GRANT SELECT ON TABLE
    public.player_profiles,
    public.player_progression,
    public.player_wallets,
    public.wallet_ledger,
    public.player_inventory,
    public.match_results
TO authenticated;

GRANT INSERT (user_id, display_name)
ON public.player_profiles TO authenticated;
GRANT UPDATE (display_name)
ON public.player_profiles TO authenticated;

CREATE POLICY player_profiles_select_own
    ON public.player_profiles FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);
CREATE POLICY player_profiles_insert_own
    ON public.player_profiles FOR INSERT TO authenticated
    WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY player_profiles_update_own
    ON public.player_profiles FOR UPDATE TO authenticated
    USING ((SELECT auth.uid()) = user_id)
    WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY player_progression_select_own
    ON public.player_progression FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);
CREATE POLICY player_wallets_select_own
    ON public.player_wallets FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);
CREATE POLICY wallet_ledger_select_own
    ON public.wallet_ledger FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);
CREATE POLICY player_inventory_select_own
    ON public.player_inventory FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);
CREATE POLICY match_results_select_own
    ON public.match_results FOR SELECT TO authenticated
    USING ((SELECT auth.uid()) = user_id);

COMMENT ON TABLE public.player_profiles IS
    'IONFALL account-facing player profile. Client may create its own row and edit display_name only.';
COMMENT ON TABLE public.player_progression IS
    'IONFALL authoritative progression. Writes are reserved for trusted backend/service_role.';
COMMENT ON TABLE public.player_wallets IS
    'IONFALL authoritative currency balances. Writes are reserved for trusted backend/service_role.';
COMMENT ON TABLE public.wallet_ledger IS
    'Append-only authoritative currency ledger with per-player idempotency keys.';
COMMENT ON TABLE public.player_inventory IS
    'IONFALL authoritative item ownership. Writes are reserved for trusted backend/service_role.';
COMMENT ON TABLE public.match_results IS
    'Validated match summaries. Clients can read only their own rows; trusted match backend writes.';
