-- Sprint 3 (Étape 6) : accès minimal en lecture du référentiel pédagogique (3e–Mathématiques).
-- À exécuter manuellement dans le SQL Editor de Supabase (en tant que propriétaire de la base),
-- après la migration 0004_seed_grade_3_math_chapters.sql.
-- Aucun privilège global, aucun accès anon, aucun droit d'écriture et aucune instruction DROP.

BEGIN;

ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.level_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chapters ENABLE ROW LEVEL SECURITY;

-- Lecture limitée aux colonnes strictement nécessaires à getGradeThreeMathChapters()
GRANT SELECT (id, slug, is_active)
  ON TABLE public.subjects
  TO authenticated;

GRANT SELECT (id, school_level_id, subject_id, is_active)
  ON TABLE public.level_subjects
  TO authenticated;

GRANT SELECT (id, level_subject_id, slug, title, domain, order_index, is_published, archived_at)
  ON TABLE public.chapters
  TO authenticated;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'subjects' AND policyname = 'step6_subjects_select_active'
  ) THEN
    CREATE POLICY step6_subjects_select_active
      ON public.subjects
      FOR SELECT
      TO authenticated
      USING (is_active IS TRUE);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'level_subjects' AND policyname = 'step6_level_subjects_select_active'
  ) THEN
    CREATE POLICY step6_level_subjects_select_active
      ON public.level_subjects
      FOR SELECT
      TO authenticated
      USING (is_active IS TRUE);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'chapters' AND policyname = 'step6_chapters_select_curriculum'
  ) THEN
    CREATE POLICY step6_chapters_select_curriculum
      ON public.chapters
      FOR SELECT
      TO authenticated
      USING (
        archived_at IS NULL
        AND EXISTS (
          SELECT 1
          FROM public.level_subjects AS ls
          JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
          JOIN public.subjects AS s ON s.id = ls.subject_id
          WHERE ls.id = chapters.level_subject_id
            AND ls.is_active IS TRUE
            AND sl.is_active IS TRUE
            AND s.is_active IS TRUE
        )
      );
  END IF;
END;
$$;

COMMIT;
