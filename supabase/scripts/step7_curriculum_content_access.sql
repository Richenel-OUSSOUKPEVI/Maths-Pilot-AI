-- Sprint 3 (Contenus pédagogiques) : accès contrôlé aux leçons, exercices et corrigés.
-- À exécuter manuellement dans le SQL Editor de Supabase après 0005_seed_grade_3_math_contents.sql.
--
-- Règles de sécurité :
-- 1. Les élèves (role = 'student') ne voient QUE les contenus publiés (is_published = true, archived_at IS NULL).
-- 2. L'équipe pédagogique (role IN ('teacher', 'admin')) peut prévisualiser les contenus non publiés.
-- 3. Aucun SELECT général n'est accordé sur exercise_solutions.
-- 4. La consultation d'un corrigé passe uniquement par la fonction RPC SECURITY DEFINER `get_exercise_solution(uuid)`.

BEGIN;

ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_solutions ENABLE ROW LEVEL SECURITY;

GRANT SELECT (id, chapter_id, slug, title, content_markdown, key_formulas, order_index, estimated_minutes, is_published, archived_at)
  ON TABLE public.lessons
  TO authenticated;

GRANT SELECT (id, chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, points, hints, order_index, is_published, archived_at)
  ON TABLE public.exercises
  TO authenticated;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'lessons' AND policyname = 'step7_lessons_select_published_or_staff'
  ) THEN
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

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'exercises' AND policyname = 'step7_exercises_select_published_or_staff'
  ) THEN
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

-- Fonction RPC sécurisée pour consulter le corrigé d'un exercice précis à la demande.
CREATE OR REPLACE FUNCTION public.get_exercise_solution(p_exercise_id uuid)
RETURNS TABLE (
  exercise_id uuid,
  expected_answer text,
  solution_steps_markdown text,
  grading_rubric jsonb
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid;
  v_role text;
  v_school_level_id uuid;
  v_ex_published boolean;
  v_ch_published boolean;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentification requise.';
  END IF;

  SELECT p.role, p.school_level_id
  INTO v_role, v_school_level_id
  FROM public.profiles AS p
  WHERE p.id = v_user_id;

  IF v_role IS NULL THEN
    RAISE EXCEPTION 'Profil utilisateur introuvable.';
  END IF;

  SELECT e.is_published, c.is_published
  INTO v_ex_published, v_ch_published
  FROM public.exercises AS e
  JOIN public.chapters AS c ON c.id = e.chapter_id
  JOIN public.level_subjects AS ls ON ls.id = c.level_subject_id
  JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
  JOIN public.subjects AS s ON s.id = ls.subject_id
  WHERE e.id = p_exercise_id
    AND e.archived_at IS NULL
    AND c.archived_at IS NULL
    AND ls.is_active IS TRUE
    AND sl.is_active IS TRUE
    AND s.is_active IS TRUE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Exercice introuvable ou inactif.';
  END IF;

  IF v_role NOT IN ('teacher', 'admin') THEN
    IF v_school_level_id IS NULL THEN
      RAISE EXCEPTION 'Profil élève incomplet.';
    END IF;
    IF NOT (v_ex_published IS TRUE AND v_ch_published IS TRUE) THEN
      RAISE EXCEPTION 'Le corrigé de cet exercice non publié n''est pas accessible.';
    END IF;
  END IF;

  RETURN QUERY
  SELECT
    es.exercise_id,
    es.expected_answer,
    es.solution_steps_markdown,
    es.grading_rubric
  FROM public.exercise_solutions AS es
  WHERE es.exercise_id = p_exercise_id;
END;
$$;

REVOKE ALL ON FUNCTION public.get_exercise_solution(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_exercise_solution(uuid) TO authenticated;

COMMIT;
