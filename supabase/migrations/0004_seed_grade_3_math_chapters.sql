BEGIN;

DO $$
DECLARE
  active_pair_count bigint;
BEGIN
  SELECT count(*)
  INTO active_pair_count
  FROM public.level_subjects AS ls
  JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
  JOIN public.subjects AS s ON s.id = ls.subject_id
  WHERE sl.code = '3e'
    AND sl.is_active IS TRUE
    AND s.slug = 'mathematiques'
    AND s.is_active IS TRUE
    AND ls.is_active IS TRUE;

  IF active_pair_count <> 1 THEN
    RAISE EXCEPTION
      'Expected exactly one active 3e-Mathematics level_subject association; found %.',
      active_pair_count;
  END IF;
END;
$$;

WITH active_curriculum AS (
  SELECT ls.id AS level_subject_id
  FROM public.level_subjects AS ls
  JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
  JOIN public.subjects AS s ON s.id = ls.subject_id
  WHERE sl.code = '3e'
    AND sl.is_active IS TRUE
    AND s.slug = 'mathematiques'
    AND s.is_active IS TRUE
    AND ls.is_active IS TRUE
),
chapter_rows (slug, title, domain, order_index) AS (
  VALUES
    ('propriete-de-thales', 'Propriété de Thalès', 'Activités géométriques', 1),
    ('triangle-rectangle-trigonometrique', 'Triangle rectangle trigonométrique', 'Activités géométriques', 2),
    ('vecteurs', 'Vecteurs', 'Activités géométriques', 3),
    ('coordonnees-d-un-vecteur', 'Coordonnées d''un vecteur', 'Activités géométriques', 4),
    ('equations-de-droite', 'Équations de droite', 'Activités géométriques', 5),
    ('angles-inscrits', 'Angles inscrits', 'Activités géométriques', 6),
    ('symetries-et-translation', 'Symétries et translation', 'Activités géométriques', 7),
    ('rotation-et-homothetie', 'Rotation et homothétie', 'Activités géométriques', 8),
    ('pyramides-et-cones', 'Pyramides et cônes', 'Activités géométriques', 9),
    ('calcul-litteral', 'Calcul littéral', 'Activités numériques', 10),
    ('racines-carrees', 'Racines carrées', 'Activités numériques', 11),
    ('calcul-numerique', 'Calcul numérique', 'Activités numériques', 12),
    ('equations-inequations-dans-r', 'Équations, inéquations dans ℝ', 'Activités numériques', 13),
    ('equations-inequations-dans-r-x-r', 'Équations, inéquations dans ℝ × ℝ', 'Activités numériques', 14),
    ('applications-affines', 'Applications affines', 'Activités numériques', 15),
    ('statistiques', 'Statistiques', 'Activités numériques', 16)
)
INSERT INTO public.chapters (
  level_subject_id,
  slug,
  title,
  domain,
  summary,
  order_index,
  is_published,
  archived_at
)
SELECT
  active_curriculum.level_subject_id,
  chapter_rows.slug,
  chapter_rows.title,
  chapter_rows.domain,
  '',
  chapter_rows.order_index,
  false,
  NULL
FROM active_curriculum
CROSS JOIN chapter_rows
ON CONFLICT (level_subject_id, slug) DO NOTHING;

COMMIT;
