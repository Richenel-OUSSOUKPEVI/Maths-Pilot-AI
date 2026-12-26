-- Sprint 3 (Étape 5) : accès minimal du client aux profils et niveaux actifs.
-- À exécuter manuellement comme propriétaire de la base, après la migration 0003.
-- Aucun privilège global, accès anon, INSERT ou DELETE n'est accordé.

BEGIN;

-- Arrête le script si une autre politique élargit les accès ou si 0003 manque.
DO $$
DECLARE
  unexpected_policies text;
BEGIN
  SELECT string_agg(format('%s.%s', tablename, policyname), ', ')
  INTO unexpected_policies
  FROM pg_policies
  WHERE schemaname = 'public'
    AND tablename IN ('profiles', 'school_levels')
    AND policyname NOT IN (
      'step5_profiles_select_own',
      'step5_profiles_update_own',
      'step5_school_levels_select_active'
    );

  IF unexpected_policies IS NOT NULL THEN
    RAISE EXCEPTION
      'Vérifier les politiques RLS existantes avant les changements de l''étape 5 : %',
      unexpected_policies;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_trigger
    WHERE tgrelid = 'auth.users'::regclass
      AND tgname = 'on_auth_user_created_profile'
      AND NOT tgisinternal
  ) THEN
    RAISE EXCEPTION 'Appliquer la migration 0003 avant d''activer l''accès aux profils.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_trigger
    WHERE tgrelid = 'public.profiles'::regclass
      AND tgname = 'prevent_client_profile_role_change'
      AND NOT tgisinternal
  ) THEN
    RAISE EXCEPTION 'Le trigger de protection du rôle de la migration 0003 est absent.';
  END IF;
END;
$$;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.school_levels ENABLE ROW LEVEL SECURITY;

-- Réinitialise uniquement ces deux tables ; les droits de colonne sont distincts.
REVOKE ALL PRIVILEGES ON TABLE public.profiles FROM PUBLIC, anon, authenticated;
REVOKE SELECT (
  id, school_level_id, school_year, first_name, last_name, display_name, country,
  school_name, preferred_language, preferred_tutor_mode, daily_goal_minutes,
  role, current_streak_days, last_activity_date, created_at, updated_at
)
ON TABLE public.profiles
FROM PUBLIC, anon, authenticated;
REVOKE INSERT (
  id, school_level_id, school_year, first_name, last_name, display_name, country,
  school_name, preferred_language, preferred_tutor_mode, daily_goal_minutes,
  role, current_streak_days, last_activity_date, created_at, updated_at
)
ON TABLE public.profiles
FROM PUBLIC, anon, authenticated;
REVOKE UPDATE (
  id, school_level_id, school_year, first_name, last_name, display_name, country,
  school_name, preferred_language, preferred_tutor_mode, daily_goal_minutes,
  role, current_streak_days, last_activity_date, created_at, updated_at
)
ON TABLE public.profiles
FROM PUBLIC, anon, authenticated;

REVOKE ALL PRIVILEGES ON TABLE public.school_levels FROM PUBLIC, anon, authenticated;
REVOKE SELECT (id, code, name, cycle, display_order, is_active, created_at, updated_at)
ON TABLE public.school_levels
FROM PUBLIC, anon, authenticated;
REVOKE INSERT (id, code, name, cycle, display_order, is_active, created_at, updated_at)
ON TABLE public.school_levels
FROM PUBLIC, anon, authenticated;
REVOKE UPDATE (id, code, name, cycle, display_order, is_active, created_at, updated_at)
ON TABLE public.school_levels
FROM PUBLIC, anon, authenticated;

-- Le client lit les colonnes explicites ; RLS limite le résultat à sa propre ligne.
GRANT SELECT (
  id,
  school_level_id,
  school_year,
  first_name,
  last_name,
  display_name,
  role,
  country,
  school_name,
  preferred_language,
  preferred_tutor_mode,
  daily_goal_minutes
)
ON TABLE public.profiles
TO authenticated;

GRANT UPDATE (
  first_name,
  last_name,
  display_name,
  school_level_id,
  school_year,
  country,
  school_name,
  preferred_language,
  preferred_tutor_mode,
  daily_goal_minutes,
  updated_at
)
ON TABLE public.profiles
TO authenticated;

GRANT SELECT (id, code, name, is_active, display_order)
ON TABLE public.school_levels
TO authenticated;

DROP POLICY IF EXISTS step5_profiles_select_own ON public.profiles;
CREATE POLICY step5_profiles_select_own
  ON public.profiles
  FOR SELECT
  TO authenticated
  USING (id = (SELECT auth.uid()));

DROP POLICY IF EXISTS step5_profiles_update_own ON public.profiles;
CREATE POLICY step5_profiles_update_own
  ON public.profiles
  FOR UPDATE
  TO authenticated
  USING (id = (SELECT auth.uid()))
  WITH CHECK (
    id = (SELECT auth.uid())
    AND (
      school_level_id IS NULL
      OR EXISTS (
        SELECT 1
        FROM public.school_levels AS active_level
        WHERE active_level.id = profiles.school_level_id
          AND active_level.is_active IS TRUE
      )
    )
  );

DROP POLICY IF EXISTS step5_school_levels_select_active ON public.school_levels;
CREATE POLICY step5_school_levels_select_active
  ON public.school_levels
  FOR SELECT
  TO authenticated
  USING (is_active IS TRUE);

COMMIT;
