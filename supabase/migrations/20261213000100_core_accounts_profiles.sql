
-- COSYN Platform
-- Migration 001 : noyau du Compte COSYN

-- 1. Comptes
CREATE TABLE public.accounts (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'active', 'suspended', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    closed_at TIMESTAMPTZ
);

-- 2. Profils
CREATE TABLE public.profiles (
    account_id UUID PRIMARY KEY
        REFERENCES public.accounts(id) ON DELETE CASCADE,
    first_name TEXT NOT NULL CHECK (length(trim(first_name)) > 0),
    last_name TEXT NOT NULL CHECK (length(trim(last_name)) > 0),
    display_name TEXT NOT NULL CHECK (length(trim(display_name)) > 0),
    avatar_url TEXT,
    bio TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Préférences du compte
CREATE TABLE public.account_preferences (
    account_id UUID PRIMARY KEY
        REFERENCES public.accounts(id) ON DELETE CASCADE,
    language TEXT NOT NULL DEFAULT 'ht',
    timezone TEXT NOT NULL DEFAULT 'America/Port-au-Prince',
    theme TEXT NOT NULL DEFAULT 'light'
        CHECK (theme IN ('light', 'dark', 'system')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 4. Mise à jour automatique des dates
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

CREATE TRIGGER accounts_set_updated_at
BEFORE UPDATE ON public.accounts
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER profiles_set_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER account_preferences_set_updated_at
BEFORE UPDATE ON public.account_preferences
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- 5. Création automatique du compte et des préférences
CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    INSERT INTO public.accounts (id)
    VALUES (NEW.id);

    INSERT INTO public.account_preferences (account_id)
    VALUES (NEW.id);

    RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();

-- 6. Activation de RLS
ALTER TABLE public.accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.account_preferences ENABLE ROW LEVEL SECURITY;

-- 7. Comptes : consultation de son propre compte
CREATE POLICY "accounts_select_own"
ON public.accounts
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = id);

-- 8. Profils : accès limité à leur propriétaire
CREATE POLICY "profiles_select_own"
ON public.profiles
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = account_id);

CREATE POLICY "profiles_insert_own"
ON public.profiles
FOR INSERT
TO authenticated
WITH CHECK ((SELECT auth.uid()) = account_id);

CREATE POLICY "profiles_update_own"
ON public.profiles
FOR UPDATE
TO authenticated
USING ((SELECT auth.uid()) = account_id)
WITH CHECK ((SELECT auth.uid()) = account_id);

-- 9. Préférences : accès limité à leur propriétaire
CREATE POLICY "account_preferences_select_own"
ON public.account_preferences
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = account_id);

CREATE POLICY "account_preferences_insert_own"
ON public.account_preferences
FOR INSERT
TO authenticated
WITH CHECK ((SELECT auth.uid()) = account_id);

CREATE POLICY "account_preferences_update_own"
ON public.account_preferences
FOR UPDATE
TO authenticated
USING ((SELECT auth.uid()) = account_id)
WITH CHECK ((SELECT auth.uid()) = account_id);

-- Fin de la migration 001.
