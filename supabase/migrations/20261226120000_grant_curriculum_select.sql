-- Privileges de lecture du programme pedagogique pour le role authentifie.
-- Les politiques RLS existantes restent responsables des lignes accessibles.
BEGIN;

DO $$
DECLARE
  unexpected_policies text;
BEGIN
  IF EXISTS (
    SELECT 1
    FROM (
      VALUES
        ('profiles'::name),
        ('chapters'::name),
        ('lessons'::name),
        ('exercises'::name)
    ) AS target(table_name)
    LEFT JOIN pg_class AS c
      ON c.relnamespace = 'public'::regnamespace
      AND c.relname = target.table_name
    WHERE c.oid IS NULL OR NOT c.relrowsecurity
  ) THEN
    RAISE EXCEPTION
      'Les quatre tables ciblees doivent exister avec RLS active avant la correction.';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND (
        (tablename = 'profiles' AND policyname = 'step5_profiles_select_own')
        OR (tablename = 'chapters' AND policyname = 'step6_chapters_select_curriculum')
        OR (tablename = 'lessons' AND policyname = 'step7_lessons_select_published_or_staff')
        OR (tablename = 'exercises' AND policyname = 'step7_exercises_select_published_or_staff')
      )
      AND (cmd <> 'SELECT' OR permissive <> 'PERMISSIVE')
  ) THEN
    RAISE EXCEPTION
      'Une politique curriculum existante a un type inattendu ; examiner sa commande et son mode avant la correction.';
  END IF;

  SELECT string_agg(format('%s.%s', tablename, policyname), ', ')
  INTO unexpected_policies
  FROM pg_policies
  WHERE schemaname = 'public'
    AND tablename IN ('profiles', 'chapters', 'lessons', 'exercises')
    AND NOT (
      (tablename = 'profiles' AND policyname = 'step5_profiles_select_own')
      OR (tablename = 'chapters' AND policyname = 'step6_chapters_select_curriculum')
      OR (tablename = 'lessons' AND policyname = 'step7_lessons_select_published_or_staff')
      OR (tablename = 'exercises' AND policyname = 'step7_exercises_select_published_or_staff')
    )
    AND cmd IN ('SELECT', 'ALL')
    AND permissive = 'PERMISSIVE'
    AND (
      roles @> ARRAY['authenticated']::name[]
      OR roles @> ARRAY['public']::name[]
    );

  IF unexpected_policies IS NOT NULL THEN
    RAISE EXCEPTION
      'Examiner les politiques SELECT permissives avant la correction : %',
      unexpected_policies;
  END IF;
END;
$$;

GRANT SELECT
  ON TABLE public.chapters, public.lessons, public.exercises
  TO authenticated;

-- Colonnes utilisees par les politiques RLS et les relations du programme.
GRANT SELECT (id, school_level_id, subject_id, is_active)
  ON TABLE public.level_subjects
  TO authenticated;

GRANT SELECT (id, code, is_active)
  ON TABLE public.school_levels
  TO authenticated;

GRANT SELECT (id, slug, is_active)
  ON TABLE public.subjects
  TO authenticated;

-- La politique du profil personnel continue de limiter la ligne visible.
GRANT SELECT (id, role)
  ON TABLE public.profiles
  TO authenticated;

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'profiles'
      AND policyname = 'step5_profiles_select_own'
  ) THEN
    ALTER POLICY step5_profiles_select_own ON public.profiles
      TO authenticated
      USING (id = (SELECT auth.uid()));
  ELSE
    CREATE POLICY step5_profiles_select_own
      ON public.profiles
      FOR SELECT
      TO authenticated
      USING (id = (SELECT auth.uid()));
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'chapters'
      AND policyname = 'step6_chapters_select_curriculum'
  ) THEN
    ALTER POLICY step6_chapters_select_curriculum ON public.chapters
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
            AND (
              chapters.is_published IS TRUE
              OR EXISTS (
                SELECT 1
                FROM public.profiles AS p
                WHERE p.id = (SELECT auth.uid())
                  AND p.role IN ('teacher', 'admin')
              )
            )
        )
      );
  ELSE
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
            AND (
              chapters.is_published IS TRUE
              OR EXISTS (
                SELECT 1
                FROM public.profiles AS p
                WHERE p.id = (SELECT auth.uid())
                  AND p.role IN ('teacher', 'admin')
              )
            )
        )
      );
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'lessons'
      AND policyname = 'step7_lessons_select_published_or_staff'
  ) THEN
    ALTER POLICY step7_lessons_select_published_or_staff ON public.lessons
      TO authenticated
      USING (
        archived_at IS NULL
        AND EXISTS (
          SELECT 1
          FROM public.chapters AS c
          JOIN public.level_subjects AS ls ON ls.id = c.level_subject_id
          JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
          JOIN public.subjects AS s ON s.id = ls.subject_id
          WHERE c.id = lessons.chapter_id
            AND c.archived_at IS NULL
            AND ls.is_active IS TRUE
            AND sl.is_active IS TRUE
            AND s.is_active IS TRUE
            AND (
              (lessons.is_published IS TRUE AND c.is_published IS TRUE)
              OR EXISTS (
                SELECT 1
                FROM public.profiles AS p
                WHERE p.id = (SELECT auth.uid())
                  AND p.role IN ('teacher', 'admin')
              )
            )
        )
      );
  ELSE
    CREATE POLICY step7_lessons_select_published_or_staff
      ON public.lessons
      FOR SELECT
      TO authenticated
      USING (
        archived_at IS NULL
        AND EXISTS (
          SELECT 1
          FROM public.chapters AS c
          JOIN public.level_subjects AS ls ON ls.id = c.level_subject_id
          JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
          JOIN public.subjects AS s ON s.id = ls.subject_id
          WHERE c.id = lessons.chapter_id
            AND c.archived_at IS NULL
            AND ls.is_active IS TRUE
            AND sl.is_active IS TRUE
            AND s.is_active IS TRUE
            AND (
              (lessons.is_published IS TRUE AND c.is_published IS TRUE)
              OR EXISTS (
                SELECT 1
                FROM public.profiles AS p
                WHERE p.id = (SELECT auth.uid())
                  AND p.role IN ('teacher', 'admin')
              )
            )
        )
      );
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'exercises'
      AND policyname = 'step7_exercises_select_published_or_staff'
  ) THEN
    ALTER POLICY step7_exercises_select_published_or_staff ON public.exercises
      TO authenticated
      USING (
        archived_at IS NULL
        AND EXISTS (
          SELECT 1
          FROM public.chapters AS c
          JOIN public.level_subjects AS ls ON ls.id = c.level_subject_id
          JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
          JOIN public.subjects AS s ON s.id = ls.subject_id
          WHERE c.id = exercises.chapter_id
            AND c.archived_at IS NULL
            AND ls.is_active IS TRUE
            AND sl.is_active IS TRUE
            AND s.is_active IS TRUE
            AND (
              (exercises.is_published IS TRUE AND c.is_published IS TRUE)
              OR EXISTS (
                SELECT 1
                FROM public.profiles AS p
                WHERE p.id = (SELECT auth.uid())
                  AND p.role IN ('teacher', 'admin')
              )
            )
        )
      );
  ELSE
    CREATE POLICY step7_exercises_select_published_or_staff
      ON public.exercises
      FOR SELECT
      TO authenticated
      USING (
        archived_at IS NULL
        AND EXISTS (
          SELECT 1
          FROM public.chapters AS c
          JOIN public.level_subjects AS ls ON ls.id = c.level_subject_id
          JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
          JOIN public.subjects AS s ON s.id = ls.subject_id
          WHERE c.id = exercises.chapter_id
            AND c.archived_at IS NULL
            AND ls.is_active IS TRUE
            AND sl.is_active IS TRUE
            AND s.is_active IS TRUE
            AND (
              (exercises.is_published IS TRUE AND c.is_published IS TRUE)
              OR EXISTS (
                SELECT 1
                FROM public.profiles AS p
                WHERE p.id = (SELECT auth.uid())
                  AND p.role IN ('teacher', 'admin')
              )
            )
        )
      );
  END IF;
END;
$$;

COMMIT;
