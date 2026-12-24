-- =============================================================================
-- Sprint 3 (Étape 3) : Données initiales des référentiels (idempotent)
-- Seule la classe de 3e et l'association (3e, Mathématiques) sont actives.
-- =============================================================================

-- 1. Niveaux scolaires du secondaire (6e à Terminale)
INSERT INTO public.school_levels (code, name, cycle, display_order, is_active)
VALUES
  ('6e',   'Sixième',   'college', 1, false),
  ('5e',   'Cinquième', 'college', 2, false),
  ('4e',   'Quatrième', 'college', 3, false),
  ('3e',   'Troisième', 'college', 4, true),
  ('2nde', 'Seconde',   'lycee',   5, false),
  ('1ere', 'Première',  'lycee',   6, false),
  ('Tle',  'Terminale', 'lycee',   7, false)
ON CONFLICT (code) DO NOTHING;

-- 2. Disciplines
INSERT INTO public.subjects (slug, name, description, display_order, is_active)
VALUES
  (
    'mathematiques',
    'Mathématiques',
    'Programme de mathématiques du secondaire (algèbre, fonctions, géométrie, probabilités).',
    1,
    true
  )
ON CONFLICT (slug) DO NOTHING;

-- 3. Associations niveaux <-> matières (seule 3e - Mathématiques est active)
INSERT INTO public.level_subjects (school_level_id, subject_id, curriculum_label, display_order, is_active)
SELECT
  sl.id,
  s.id,
  CASE
    WHEN sl.code = '3e' THEN 'Programme du Bénin — 3e'
    ELSE 'Programme à venir — ' || sl.code
  END,
  1,
  (sl.code = '3e')
FROM public.school_levels sl
CROSS JOIN public.subjects s
WHERE s.slug = 'mathematiques'
ON CONFLICT (school_level_id, subject_id) DO NOTHING;
