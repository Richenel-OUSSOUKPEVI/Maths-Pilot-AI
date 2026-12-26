BEGIN;

-- Sprint 3 (Étape 5) : création idempotente des profils depuis Supabase Auth.
-- Cette migration ne modifie ni les 14 tables ni leurs privilèges/politiques RLS.

CREATE OR REPLACE FUNCTION public.handle_new_auth_user_profile()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  full_name text;
  metadata_first_name text;
  metadata_last_name text;
  first_name text;
  last_name text;
  display_name text;
BEGIN
  full_name := NULLIF(
    regexp_replace(trim(COALESCE(NEW.raw_user_meta_data ->> 'full_name', '')), '\s+', ' ', 'g'),
    ''
  );
  metadata_first_name := NULLIF(
    regexp_replace(trim(COALESCE(NEW.raw_user_meta_data ->> 'first_name', '')), '\s+', ' ', 'g'),
    ''
  );
  metadata_last_name := NULLIF(
    regexp_replace(trim(COALESCE(NEW.raw_user_meta_data ->> 'last_name', '')), '\s+', ' ', 'g'),
    ''
  );
  -- `first_name` is NOT NULL; an empty string represents missing metadata until onboarding.
  first_name := COALESCE(
    metadata_first_name,
    NULLIF(split_part(COALESCE(full_name, ''), ' ', 1), ''),
    ''
  );
  last_name := COALESCE(
    metadata_last_name,
    NULLIF(regexp_replace(COALESCE(full_name, ''), '^[^ ]+[ ]*', ''), '')
  );
  display_name := COALESCE(
    full_name,
    NULLIF(trim(concat_ws(' ', metadata_first_name, metadata_last_name)), '')
  );

  INSERT INTO public.profiles (id, first_name, last_name, display_name, role)
  VALUES (NEW.id, first_name, last_name, display_name, 'student')
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.handle_new_auth_user_profile() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS on_auth_user_created_profile ON auth.users;
CREATE TRIGGER on_auth_user_created_profile
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_auth_user_profile();

-- Les comptes déjà présents reçoivent uniquement un profil manquant.
WITH user_metadata AS (
  SELECT
    auth_user.id,
    NULLIF(
      regexp_replace(trim(COALESCE(auth_user.raw_user_meta_data ->> 'full_name', '')), '\s+', ' ', 'g'),
      ''
    ) AS full_name,
    NULLIF(
      regexp_replace(trim(COALESCE(auth_user.raw_user_meta_data ->> 'first_name', '')), '\s+', ' ', 'g'),
      ''
    ) AS metadata_first_name,
    NULLIF(
      regexp_replace(trim(COALESCE(auth_user.raw_user_meta_data ->> 'last_name', '')), '\s+', ' ', 'g'),
      ''
    ) AS metadata_last_name
  FROM auth.users AS auth_user
),
profile_names AS (
  SELECT
    id,
    COALESCE(metadata_first_name, NULLIF(split_part(COALESCE(full_name, ''), ' ', 1), ''), '') AS first_name,
    COALESCE(
      metadata_last_name,
      NULLIF(regexp_replace(COALESCE(full_name, ''), '^[^ ]+[ ]*', ''), '')
    ) AS last_name,
    COALESCE(full_name, NULLIF(trim(concat_ws(' ', metadata_first_name, metadata_last_name)), '')) AS display_name
  FROM user_metadata
)
INSERT INTO public.profiles (id, first_name, last_name, display_name, role)
SELECT id, first_name, last_name, display_name, 'student'
FROM profile_names
ON CONFLICT (id) DO NOTHING;

CREATE OR REPLACE FUNCTION public.prevent_client_profile_role_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.role IS DISTINCT FROM OLD.role
     AND COALESCE(auth.role(), '') <> 'service_role' THEN
    RAISE EXCEPTION 'Profile roles can only be changed by a trusted server.';
  END IF;

  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.prevent_client_profile_role_change() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS prevent_client_profile_role_change ON public.profiles;
CREATE TRIGGER prevent_client_profile_role_change
  BEFORE UPDATE OF role ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.prevent_client_profile_role_change();

COMMIT;
