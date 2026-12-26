-- =============================================================================
-- Sprint 3 : Importation des 49 notions, 32 exercices et 32 corrigés (3e Maths)
-- Tous les contenus restent non publiés (is_published = false, archived_at = NULL).
-- Idempotente avec contrôle strict des divergences sur clés stables.
-- =============================================================================

BEGIN;

DO $$
DECLARE
  v_level_subject_id uuid;
  v_chapter_id uuid;
  v_exercise_id uuid;
  v_existing_lesson RECORD;
  v_existing_exercise RECORD;
  v_existing_solution RECORD;
  v_chapter_count bigint;
  v_lesson_slug text;
  v_lesson_title text;
  v_lesson_content text;
  v_lesson_formulas jsonb;
  v_ex_title text;
  v_ex_prompt text;
  v_ex_diff text;
  v_sol_expected text;
  v_sol_steps text;
  v_sol_rubric jsonb;
BEGIN
  SELECT ls.id
  INTO v_level_subject_id
  FROM public.level_subjects AS ls
  JOIN public.school_levels AS sl ON sl.id = ls.school_level_id
  JOIN public.subjects AS s ON s.id = ls.subject_id
  WHERE sl.code = '3e' AND sl.is_active IS TRUE
    AND s.slug = 'mathematiques' AND s.is_active IS TRUE
    AND ls.is_active IS TRUE;

  IF v_level_subject_id IS NULL THEN
    RAISE EXCEPTION 'Association active 3e-mathematiques introuvable.';
  END IF;

  SELECT count(*) INTO v_chapter_count
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND archived_at IS NULL;

  IF v_chapter_count <> 16 THEN
    RAISE EXCEPTION '16 chapitres attendus pour 3e-mathematiques, trouvé %.', v_chapter_count;
  END IF;

  -- Chapitre 1 : Propriété de Thalès
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 1 AND title = 'Propriété de Thalès';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 1, 'Propriété de Thalès';
  END IF;

  v_lesson_slug := '1-1-thales-dans-le-triangle';
  v_lesson_title := 'Thalès dans le triangle';
  v_lesson_content := '**Explication** : Une parallèle à un côté d''un triangle découpe les deux autres côtés proportionnellement.

**Propriété / Formule** : Si $M\in[AB]$, $N\in[AC]$ et $(MN)\parallel(BC)$, alors $\frac{AM}{AB}=\frac{AN}{AC}=\frac{MN}{BC}$.

**Intuition** : Le petit triangle est une réduction du grand.

**Exemple résolu** : $AM=2$, $AB=5$, $BC=10$ : $MN=10\times\frac25=4$.

**Erreur fréquente** : Écrire $\frac{AM}{MB}=\frac{MN}{BC}$.';
  v_lesson_formulas := '[{"label":"Thalès dans le triangle","explanation":"Une parallèle à un côté d''un triangle découpe les deux autres côtés proportionnellement.","formula":"Si $M\\in[AB]$, $N\\in[AC]$ et $(MN)\\parallel(BC)$, alors $\\frac{AM}{AB}=\\frac{AN}{AC}=\\frac{MN}{BC}$.","intuition":"Le petit triangle est une réduction du grand.","worked_example":"$AM=2$, $AB=5$, $BC=10$ : $MN=10\\times\\frac25=4$.","common_error":"Écrire $\\frac{AM}{MB}=\\frac{MN}{BC}$."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 1).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '1-2-utilisation-montrer-un-parallelisme';
  v_lesson_title := 'Utilisation : montrer un parallélisme';
  v_lesson_content := '**Explication** : La réciproque permet de prouver que deux droites sont parallèles.

**Propriété / Formule** : Si $A,M,B$ et $A,N,C$ sont alignés dans le même ordre et $\frac{AM}{AB}=\frac{AN}{AC}$, alors $(MN)\parallel(BC)$.

**Intuition** : Des côtés partagés dans le même rapport donnent des droites de même direction.

**Exemple résolu** : $\frac{3}{9}=\frac{4}{12}=\frac13$ donc $(MN)\parallel(BC)$.

**Erreur fréquente** : Oublier de vérifier l''ordre des points.';
  v_lesson_formulas := '[{"label":"Utilisation : montrer un parallélisme","explanation":"La réciproque permet de prouver que deux droites sont parallèles.","formula":"Si $A,M,B$ et $A,N,C$ sont alignés dans le même ordre et $\\frac{AM}{AB}=\\frac{AN}{AC}$, alors $(MN)\\parallel(BC)$.","intuition":"Des côtés partagés dans le même rapport donnent des droites de même direction.","worked_example":"$\\frac{3}{9}=\\frac{4}{12}=\\frac13$ donc $(MN)\\parallel(BC)$.","common_error":"Oublier de vérifier l''ordre des points."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 1).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '1-3-triangles-semblables';
  v_lesson_title := 'Triangles semblables';
  v_lesson_content := '**Explication** : Deux triangles sont semblables si leurs angles sont deux à deux égaux.

**Propriété / Formule** : Leurs côtés correspondants sont proportionnels. Deux angles égaux suffisent.

**Intuition** : Même forme, tailles éventuellement différentes.

**Exemple résolu** : Côtés $3,4,5$ et rapport $2$ : $6,8,10$.

**Erreur fréquente** : Associer des côtés qui ne se correspondent pas.';
  v_lesson_formulas := '[{"label":"Triangles semblables","explanation":"Deux triangles sont semblables si leurs angles sont deux à deux égaux.","formula":"Leurs côtés correspondants sont proportionnels. Deux angles égaux suffisent.","intuition":"Même forme, tailles éventuellement différentes.","worked_example":"Côtés $3,4,5$ et rapport $2$ : $6,8,10$.","common_error":"Associer des côtés qui ne se correspondent pas."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 1).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_lesson_slug := '1-4-cas-general';
  v_lesson_title := 'Cas général';
  v_lesson_content := '**Explication** : La propriété s''applique aussi quand les points sont de part et d''autre du sommet.

**Propriété / Formule** : Si $(BM)$ et $(CN)$ se coupent en $A$ et $(MN)\parallel(BC)$, alors $\frac{AM}{AB}=\frac{AN}{AC}=\frac{MN}{BC}$.

**Intuition** : C''est la configuration en papillon.

**Exemple résolu** : $AM=3$, $AB=6$, $BC=8$ : $MN=4$.

**Erreur fréquente** : Mélanger l''ordre des points dans les rapports.';
  v_lesson_formulas := '[{"label":"Cas général","explanation":"La propriété s''applique aussi quand les points sont de part et d''autre du sommet.","formula":"Si $(BM)$ et $(CN)$ se coupent en $A$ et $(MN)\\parallel(BC)$, alors $\\frac{AM}{AB}=\\frac{AN}{AC}=\\frac{MN}{BC}$.","intuition":"C''est la configuration en papillon.","worked_example":"$AM=3$, $AB=6$, $BC=8$ : $MN=4$.","common_error":"Mélanger l''ordre des points dans les rapports."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 4);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 4 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 1).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 4, false, NULL);
  END IF;

  v_ex_title := 'Calculer des longueurs';
  v_ex_prompt := 'Dans $ABC$, $M\in[AB]$, $N\in[AC]$, $(MN)\parallel(BC)$, $AM=4$ cm, $AB=10$ cm, $AC=15$ cm, $BC=12$ cm. Calculer $AN$ et $MN$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 1).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$AN=6$ cm et $MN=4{,}8$ cm.';
  v_sol_steps := '**Données utiles** : $AM=4$, $AB=10$, $AC=15$, $BC=12$.

**Méthode** : Propriété de Thalès.

1. Les hypothèses donnent $\frac{AM}{AB}=\frac{AN}{AC}=\frac{MN}{BC}$.

2. $\frac{AM}{AB}=\frac{4}{10}=\frac25$.

3. $AN=15\times\frac25=6$.

4. $MN=12\times\frac25=4{,}8$.

**Conclusion** : $AN=6$ cm et $MN=4{,}8$ cm.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"$AM=4$, $AB=10$, $AC=15$, $BC=12$.","method":"Propriété de Thalès.","steps":["Les hypothèses donnent $\\frac{AM}{AB}=\\frac{AN}{AC}=\\frac{MN}{BC}$.","$\\frac{AM}{AB}=\\frac{4}{10}=\\frac25$.","$AN=15\\times\\frac25=6$.","$MN=12\\times\\frac25=4{,}8$."],"conclusion":"$AN=6$ cm et $MN=4{,}8$ cm."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 1).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Hauteur d''un arbre';
  v_ex_prompt := 'Au même instant, un bâton vertical de 1,5 m a une ombre de 2 m et un arbre vertical a une ombre de 12 m, sur sol horizontal. Calculer la hauteur de l''arbre et justifier.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 1).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'L''arbre mesure 9 m.';
  v_sol_steps := '**Données utiles** : Bâton 1,5 m ; ombres 2 m et 12 m.

**Méthode** : Triangles semblables.

1. Les deux triangles ont un angle droit (objet vertical, sol horizontal).

2. Les rayons du soleil, parallèles, font le même angle avec le sol : les triangles sont semblables.

3. $\frac{h}{1{,}5}=\frac{12}{2}=6$.

4. $h=1{,}5\times6=9$.

**Conclusion** : L''arbre mesure 9 m.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Bâton 1,5 m ; ombres 2 m et 12 m.","method":"Triangles semblables.","steps":["Les deux triangles ont un angle droit (objet vertical, sol horizontal).","Les rayons du soleil, parallèles, font le même angle avec le sol : les triangles sont semblables.","$\\frac{h}{1{,}5}=\\frac{12}{2}=6$.","$h=1{,}5\\times6=9$."],"conclusion":"L''arbre mesure 9 m."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 1).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 2 : Triangle rectangle trigonométrique
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 2 AND title = 'Triangle rectangle trigonométrique';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 2, 'Triangle rectangle trigonométrique';
  END IF;

  v_lesson_slug := '2-1-propriete-de-pythagore';
  v_lesson_title := 'Propriété de Pythagore';
  v_lesson_content := '**Explication** : Elle relie les trois côtés d''un triangle rectangle.

**Propriété / Formule** : $ABC$ rectangle en $A$ si et seulement si $BC^2=AB^2+AC^2$.

**Intuition** : Le carré de l''hypoténuse vaut la somme des deux autres carrés.

**Exemple résolu** : $AB=3$, $AC=4$ : $BC=\sqrt{25}=5$.

**Erreur fréquente** : Écrire $BC=AB+AC$.';
  v_lesson_formulas := '[{"label":"Propriété de Pythagore","explanation":"Elle relie les trois côtés d''un triangle rectangle.","formula":"$ABC$ rectangle en $A$ si et seulement si $BC^2=AB^2+AC^2$.","intuition":"Le carré de l''hypoténuse vaut la somme des deux autres carrés.","worked_example":"$AB=3$, $AC=4$ : $BC=\\sqrt{25}=5$.","common_error":"Écrire $BC=AB+AC$."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 2).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '2-2-cosinus-et-sinus';
  v_lesson_title := 'Cosinus et sinus';
  v_lesson_content := '**Explication** : Pour un angle aigu d''un triangle rectangle, ce sont des rapports avec l''hypoténuse.

**Propriété / Formule** : $\cos\hat B=\frac{\text{adjacent}}{\text{hypoténuse}}$, $\sin\hat B=\frac{\text{opposé}}{\text{hypoténuse}}$, $\cos^2\hat B+\sin^2\hat B=1$.

**Intuition** : Ils dépendent de l''angle, pas de la taille du triangle.

**Exemple résolu** : Côtés $3,4,5$ : $\cos=\frac35$, $\sin=\frac45$.

**Erreur fréquente** : Confondre côté adjacent et côté opposé.';
  v_lesson_formulas := '[{"label":"Cosinus et sinus","explanation":"Pour un angle aigu d''un triangle rectangle, ce sont des rapports avec l''hypoténuse.","formula":"$\\cos\\hat B=\\frac{\\text{adjacent}}{\\text{hypoténuse}}$, $\\sin\\hat B=\\frac{\\text{opposé}}{\\text{hypoténuse}}$, $\\cos^2\\hat B+\\sin^2\\hat B=1$.","intuition":"Ils dépendent de l''angle, pas de la taille du triangle.","worked_example":"Côtés $3,4,5$ : $\\cos=\\frac35$, $\\sin=\\frac45$.","common_error":"Confondre côté adjacent et côté opposé."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 2).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '2-3-tangente';
  v_lesson_title := 'Tangente';
  v_lesson_content := '**Explication** : Rapport du côté opposé au côté adjacent.

**Propriété / Formule** : $\tan\hat B=\frac{\text{opposé}}{\text{adjacent}}=\frac{\sin\hat B}{\cos\hat B}$.

**Intuition** : Elle mesure une pente.

**Exemple résolu** : Opposé $4$, adjacent $3$ : $\tan=\frac43$.

**Erreur fréquente** : Utiliser l''hypoténuse dans la tangente.';
  v_lesson_formulas := '[{"label":"Tangente","explanation":"Rapport du côté opposé au côté adjacent.","formula":"$\\tan\\hat B=\\frac{\\text{opposé}}{\\text{adjacent}}=\\frac{\\sin\\hat B}{\\cos\\hat B}$.","intuition":"Elle mesure une pente.","worked_example":"Opposé $4$, adjacent $3$ : $\\tan=\\frac43$.","common_error":"Utiliser l''hypoténuse dans la tangente."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 2).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_lesson_slug := '2-4-utilisation-de-la-trigonometrie';
  v_lesson_title := 'Utilisation de la trigonométrie';
  v_lesson_content := '**Explication** : Elle permet de trouver une longueur ou un angle.

**Propriété / Formule** : $\sin30^\circ=\frac12$, $\cos60^\circ=\frac12$, $\tan45^\circ=1$.

**Intuition** : On choisit le rapport qui contient la donnée et l''inconnue.

**Exemple résolu** : Hypoténuse $8$, angle $30^\circ$ : opposé $=4$.

**Erreur fréquente** : Calculatrice non réglée en degrés.';
  v_lesson_formulas := '[{"label":"Utilisation de la trigonométrie","explanation":"Elle permet de trouver une longueur ou un angle.","formula":"$\\sin30^\\circ=\\frac12$, $\\cos60^\\circ=\\frac12$, $\\tan45^\\circ=1$.","intuition":"On choisit le rapport qui contient la donnée et l''inconnue.","worked_example":"Hypoténuse $8$, angle $30^\\circ$ : opposé $=4$.","common_error":"Calculatrice non réglée en degrés."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 4);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 4 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 2).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 4, false, NULL);
  END IF;

  v_ex_title := 'Côtés et rapports';
  v_ex_prompt := '$ABC$ rectangle en $A$, $AB=6$ cm, $AC=8$ cm. Calculer $BC$, $\cos\hat B$, $\sin\hat B$, $\tan\hat B$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 2).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$BC=10$ cm, $\cos\hat B=0{,}6$, $\sin\hat B=0{,}8$, $\tan\hat B=\frac43$.';
  v_sol_steps := '**Données utiles** : AB = 6, AC = 8.

**Méthode** : Pythagore puis définitions.

1. $BC^2=36+64=100$ donc $BC=10$.

2. $\cos\hat B=\frac{6}{10}=0{,}6$.

3. $\sin\hat B=\frac{8}{10}=0{,}8$.

4. $\tan\hat B=\frac86=\frac43$.

**Conclusion** : $BC=10$ cm, $\cos\hat B=0{,}6$, $\sin\hat B=0{,}8$, $\tan\hat B=\frac43$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"AB = 6, AC = 8.","method":"Pythagore puis définitions.","steps":["$BC^2=36+64=100$ donc $BC=10$.","$\\cos\\hat B=\\frac{6}{10}=0{,}6$.","$\\sin\\hat B=\\frac{8}{10}=0{,}8$.","$\\tan\\hat B=\\frac86=\\frac43$."],"conclusion":"$BC=10$ cm, $\\cos\\hat B=0{,}6$, $\\sin\\hat B=0{,}8$, $\\tan\\hat B=\\frac43$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 2).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Échelle contre un mur';
  v_ex_prompt := 'Une échelle de 6 m est appuyée contre un mur vertical et fait un angle de $60^\circ$ avec le sol horizontal. Calculer la distance du pied de l''échelle au mur puis la hauteur atteinte. Justifier.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 2).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Distance : 3 m ; hauteur : $3\sqrt3\approx5{,}20$ m.';
  v_sol_steps := '**Données utiles** : Hypoténuse 6 m, angle 60°.

**Méthode** : Cosinus puis Pythagore.

1. Le mur et le sol sont perpendiculaires : le triangle est rectangle.

2. $d=6\cos60^\circ=3$.

3. $h^2=6^2-3^2=27$.

4. $h=3\sqrt3\approx5{,}20$.

**Conclusion** : Distance : 3 m ; hauteur : $3\sqrt3\approx5{,}20$ m.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Hypoténuse 6 m, angle 60°.","method":"Cosinus puis Pythagore.","steps":["Le mur et le sol sont perpendiculaires : le triangle est rectangle.","$d=6\\cos60^\\circ=3$.","$h^2=6^2-3^2=27$.","$h=3\\sqrt3\\approx5{,}20$."],"conclusion":"Distance : 3 m ; hauteur : $3\\sqrt3\\approx5{,}20$ m."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 2).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 3 : Vecteurs
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 3 AND title = 'Vecteurs';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 3, 'Vecteurs';
  END IF;

  v_lesson_slug := '3-1-somme-de-vecteurs';
  v_lesson_title := 'Somme de vecteurs';
  v_lesson_content := '**Explication** : Un vecteur a une direction, un sens et une longueur. La somme enchaîne deux déplacements.

**Propriété / Formule** : Relation de Chasles : $\vec{AB}+\vec{BC}=\vec{AC}$.

**Intuition** : Aller de A à B puis de B à C revient à aller de A à C.

**Exemple résolu** : $\vec{MN}+\vec{NP}=\vec{MP}$.

**Erreur fréquente** : Additionner les longueurs au lieu des vecteurs.';
  v_lesson_formulas := '[{"label":"Somme de vecteurs","explanation":"Un vecteur a une direction, un sens et une longueur. La somme enchaîne deux déplacements.","formula":"Relation de Chasles : $\\vec{AB}+\\vec{BC}=\\vec{AC}$.","intuition":"Aller de A à B puis de B à C revient à aller de A à C.","worked_example":"$\\vec{MN}+\\vec{NP}=\\vec{MP}$.","common_error":"Additionner les longueurs au lieu des vecteurs."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 3).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '3-2-produit-par-un-nombre';
  v_lesson_title := 'Produit par un nombre';
  v_lesson_content := '**Explication** : $k\vec u$ a la direction de $\vec u$ (pour $k\neq0$ et $\vec u\neq\vec0$).

**Propriété / Formule** : Longueur multipliée par $|k|$ ; même sens si $k>0$, sens contraire si $k<0$.

**Intuition** : On étire ou on retourne la flèche.

**Exemple résolu** : $-2\vec{AB}$ : deux fois plus long, sens contraire.

**Erreur fréquente** : Oublier le changement de sens si k est négatif.';
  v_lesson_formulas := '[{"label":"Produit par un nombre","explanation":"$k\\vec u$ a la direction de $\\vec u$ (pour $k\\neq0$ et $\\vec u\\neq\\vec0$).","formula":"Longueur multipliée par $|k|$ ; même sens si $k>0$, sens contraire si $k<0$.","intuition":"On étire ou on retourne la flèche.","worked_example":"$-2\\vec{AB}$ : deux fois plus long, sens contraire.","common_error":"Oublier le changement de sens si k est négatif."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 3).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '3-3-vecteurs-et-configurations';
  v_lesson_title := 'Vecteurs et configurations';
  v_lesson_content := '**Explication** : Les égalités vectorielles traduisent des figures.

**Propriété / Formule** : $ABCD$ parallélogramme $\iff\vec{AB}=\vec{DC}$. $I$ milieu de $[AB]\iff\vec{AI}=\vec{IB}$. $\vec{AC}=k\vec{AB}$ : $A,B,C$ alignés.

**Intuition** : Le calcul remplace une démonstration sur la figure.

**Exemple résolu** : $\vec{AC}=3\vec{AB}$ : points alignés.

**Erreur fréquente** : Écrire $\vec{AB}=\vec{CD}$ pour le parallélogramme ABCD.';
  v_lesson_formulas := '[{"label":"Vecteurs et configurations","explanation":"Les égalités vectorielles traduisent des figures.","formula":"$ABCD$ parallélogramme $\\iff\\vec{AB}=\\vec{DC}$. $I$ milieu de $[AB]\\iff\\vec{AI}=\\vec{IB}$. $\\vec{AC}=k\\vec{AB}$ : $A,B,C$ alignés.","intuition":"Le calcul remplace une démonstration sur la figure.","worked_example":"$\\vec{AC}=3\\vec{AB}$ : points alignés.","common_error":"Écrire $\\vec{AB}=\\vec{CD}$ pour le parallélogramme ABCD."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 3).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Réduire avec Chasles';
  v_ex_prompt := 'Simplifier $\vec u=\vec{AB}+\vec{BC}+\vec{CD}$ et $\vec v=\vec{MN}-\vec{PN}$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 3).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$\vec u=\vec{AD}$, $\vec v=\vec{MP}$.';
  v_sol_steps := '**Données utiles** : Vecteurs à extrémités communes.

**Méthode** : Chasles et vecteur opposé.

1. $\vec{AB}+\vec{BC}=\vec{AC}$.

2. $\vec{AC}+\vec{CD}=\vec{AD}$.

3. $-\vec{PN}=\vec{NP}$.

4. $\vec v=\vec{MN}+\vec{NP}=\vec{MP}$.

**Conclusion** : $\vec u=\vec{AD}$, $\vec v=\vec{MP}$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"Vecteurs à extrémités communes.","method":"Chasles et vecteur opposé.","steps":["$\\vec{AB}+\\vec{BC}=\\vec{AC}$.","$\\vec{AC}+\\vec{CD}=\\vec{AD}$.","$-\\vec{PN}=\\vec{NP}$.","$\\vec v=\\vec{MN}+\\vec{NP}=\\vec{MP}$."],"conclusion":"$\\vec u=\\vec{AD}$, $\\vec v=\\vec{MP}$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 3).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Droite des milieux';
  v_ex_prompt := 'Dans $ABC$, $I$ et $J$ sont les milieux de $[AB]$ et $[AC]$. Démontrer que $\vec{IJ}=\frac12\vec{BC}$.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 3).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$\vec{IJ}=\frac12\vec{BC}$ : $(IJ)\parallel(BC)$ et $IJ=\frac{BC}{2}$.';
  v_sol_steps := '**Données utiles** : I et J milieux.

**Méthode** : Chasles.

1. $\vec{IJ}=\vec{IA}+\vec{AJ}$.

2. $\vec{IA}=\frac12\vec{BA}$ et $\vec{AJ}=\frac12\vec{AC}$.

3. $\vec{IJ}=\frac12(\vec{BA}+\vec{AC})$.

4. $\vec{BA}+\vec{AC}=\vec{BC}$.

**Conclusion** : $\vec{IJ}=\frac12\vec{BC}$ : $(IJ)\parallel(BC)$ et $IJ=\frac{BC}{2}$.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"I et J milieux.","method":"Chasles.","steps":["$\\vec{IJ}=\\vec{IA}+\\vec{AJ}$.","$\\vec{IA}=\\frac12\\vec{BA}$ et $\\vec{AJ}=\\frac12\\vec{AC}$.","$\\vec{IJ}=\\frac12(\\vec{BA}+\\vec{AC})$.","$\\vec{BA}+\\vec{AC}=\\vec{BC}$."],"conclusion":"$\\vec{IJ}=\\frac12\\vec{BC}$ : $(IJ)\\parallel(BC)$ et $IJ=\\frac{BC}{2}$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 3).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 4 : Coordonnées d'un vecteur
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 4 AND title = 'Coordonnées d''un vecteur';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 4, 'Coordonnées d''un vecteur';
  END IF;

  v_lesson_slug := '4-1-coordonnees-d-un-vecteur';
  v_lesson_title := 'Coordonnées d''un vecteur';
  v_lesson_content := '**Explication** : On soustrait les coordonnées de l''origine à celles de l''extrémité.

**Propriété / Formule** : $\vec{AB}(x_B-x_A;\ y_B-y_A)$.

**Intuition** : Déplacement horizontal puis vertical.

**Exemple résolu** : $A(1;2)$, $B(4;6)$ : $\vec{AB}(3;4)$.

**Erreur fréquente** : Faire A moins B.';
  v_lesson_formulas := '[{"label":"Coordonnées d''un vecteur","explanation":"On soustrait les coordonnées de l''origine à celles de l''extrémité.","formula":"$\\vec{AB}(x_B-x_A;\\ y_B-y_A)$.","intuition":"Déplacement horizontal puis vertical.","worked_example":"$A(1;2)$, $B(4;6)$ : $\\vec{AB}(3;4)$.","common_error":"Faire A moins B."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 4).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '4-2-colinearite-et-orthogonalite';
  v_lesson_title := 'Colinéarité et orthogonalité';
  v_lesson_content := '**Explication** : Deux vecteurs $\vec u(x;y)$ et $\vec v(x'';y'')$.

**Propriété / Formule** : Colinéaires $\iff xy''-yx''=0$. En repère orthonormé, orthogonaux $\iff xx''+yy''=0$.

**Intuition** : Même direction, ou directions perpendiculaires.

**Exemple résolu** : $(1;2)$ et $(3;6)$ : $6-6=0$, colinéaires.

**Erreur fréquente** : Confondre les deux formules.';
  v_lesson_formulas := '[{"label":"Colinéarité et orthogonalité","explanation":"Deux vecteurs $\\vec u(x;y)$ et $\\vec v(x'';y'')$.","formula":"Colinéaires $\\iff xy''-yx''=0$. En repère orthonormé, orthogonaux $\\iff xx''+yy''=0$.","intuition":"Même direction, ou directions perpendiculaires.","worked_example":"$(1;2)$ et $(3;6)$ : $6-6=0$, colinéaires.","common_error":"Confondre les deux formules."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 4).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '4-3-calculs-dans-un-repere';
  v_lesson_title := 'Calculs dans un repère';
  v_lesson_content := '**Explication** : Milieu et distance se calculent avec les coordonnées.

**Propriété / Formule** : $I\left(\frac{x_A+x_B}{2};\frac{y_A+y_B}{2}\right)$ ; en repère orthonormé $AB=\sqrt{(x_B-x_A)^2+(y_B-y_A)^2}$.

**Intuition** : La distance vient de Pythagore.

**Exemple résolu** : $A(0;0)$, $B(6;8)$ : $I(3;4)$, $AB=10$.

**Erreur fréquente** : Soustraire pour le milieu.';
  v_lesson_formulas := '[{"label":"Calculs dans un repère","explanation":"Milieu et distance se calculent avec les coordonnées.","formula":"$I\\left(\\frac{x_A+x_B}{2};\\frac{y_A+y_B}{2}\\right)$ ; en repère orthonormé $AB=\\sqrt{(x_B-x_A)^2+(y_B-y_A)^2}$.","intuition":"La distance vient de Pythagore.","worked_example":"$A(0;0)$, $B(6;8)$ : $I(3;4)$, $AB=10$.","common_error":"Soustraire pour le milieu."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 4).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Vecteur, milieu, distance';
  v_ex_prompt := 'Repère orthonormé : $A(-1;2)$, $B(3;5)$. Calculer $\vec{AB}$, le milieu $I$ de $[AB]$ et $AB$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 4).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$\vec{AB}(4;3)$, $I(1;3{,}5)$, $AB=5$.';
  v_sol_steps := '**Données utiles** : A(-1;2), B(3;5).

**Méthode** : Formules du repère.

1. $\vec{AB}(3-(-1);5-2)=(4;3)$.

2. $I(1;\ 3{,}5)$.

3. $AB=\sqrt{16+9}=5$.

**Conclusion** : $\vec{AB}(4;3)$, $I(1;3{,}5)$, $AB=5$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"A(-1;2), B(3;5).","method":"Formules du repère.","steps":["$\\vec{AB}(3-(-1);5-2)=(4;3)$.","$I(1;\\ 3{,}5)$.","$AB=\\sqrt{16+9}=5$."],"conclusion":"$\\vec{AB}(4;3)$, $I(1;3{,}5)$, $AB=5$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 4).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Nature d''un triangle';
  v_ex_prompt := 'Repère orthonormé : $A(1;1)$, $B(5;3)$, $C(0;3)$. Démontrer que $ABC$ est rectangle en $A$.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 4).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'ABC est rectangle en A.';
  v_sol_steps := '**Données utiles** : Trois points.

**Méthode** : Orthogonalité.

1. $\vec{AB}(4;2)$.

2. $\vec{AC}(-1;2)$.

3. $4\times(-1)+2\times2=0$.

4. Les vecteurs sont orthogonaux.

**Conclusion** : ABC est rectangle en A.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Trois points.","method":"Orthogonalité.","steps":["$\\vec{AB}(4;2)$.","$\\vec{AC}(-1;2)$.","$4\\times(-1)+2\\times2=0$.","Les vecteurs sont orthogonaux."],"conclusion":"ABC est rectangle en A."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 4).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 5 : Équations de droite
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 5 AND title = 'Équations de droite';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 5, 'Équations de droite';
  END IF;

  v_lesson_slug := '5-1-equation-du-premier-degre-dans';
  v_lesson_title := 'Équation du premier degré dans ℝ × ℝ';
  v_lesson_content := '**Explication** : $ax+by+c=0$ avec $(a;b)\neq(0;0)$. Une solution est un couple.

**Propriété / Formule** : Les solutions sont les points d''une droite.

**Intuition** : Il y a une infinité de couples solutions.

**Exemple résolu** : $x+y-3=0$ : $(1;2)$ est solution.

**Erreur fréquente** : Inverser x et y dans le couple.';
  v_lesson_formulas := '[{"label":"Équation du premier degré dans ℝ × ℝ","explanation":"$ax+by+c=0$ avec $(a;b)\\neq(0;0)$. Une solution est un couple.","formula":"Les solutions sont les points d''une droite.","intuition":"Il y a une infinité de couples solutions.","worked_example":"$x+y-3=0$ : $(1;2)$ est solution.","common_error":"Inverser x et y dans le couple."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 5).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '5-2-equations-d-une-droite';
  v_lesson_title := 'Équations d''une droite';
  v_lesson_content := '**Explication** : Toute droite non verticale a une équation réduite.

**Propriété / Formule** : $y=mx+p$ avec $m=\frac{y_B-y_A}{x_B-x_A}$ ; droite verticale : $x=k$.

**Intuition** : m indique la pente, p l''ordonnée à l''origine.

**Exemple résolu** : $m=2$, $p=1$ : $y=2x+1$.

**Erreur fréquente** : Inverser le rapport du coefficient directeur.';
  v_lesson_formulas := '[{"label":"Équations d''une droite","explanation":"Toute droite non verticale a une équation réduite.","formula":"$y=mx+p$ avec $m=\\frac{y_B-y_A}{x_B-x_A}$ ; droite verticale : $x=k$.","intuition":"m indique la pente, p l''ordonnée à l''origine.","worked_example":"$m=2$, $p=1$ : $y=2x+1$.","common_error":"Inverser le rapport du coefficient directeur."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 5).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '5-3-positions-relatives';
  v_lesson_title := 'Positions relatives';
  v_lesson_content := '**Explication** : Deux droites sont sécantes ou parallèles (éventuellement confondues).

**Propriété / Formule** : Parallèles $\iff m=m''$ ; en repère orthonormé, perpendiculaires $\iff mm''=-1$.

**Intuition** : Même pente, même direction.

**Exemple résolu** : $y=3x+1$ et $y=3x-2$ : parallèles distinctes.

**Erreur fréquente** : Oublier de comparer p pour distinguer les droites confondues.';
  v_lesson_formulas := '[{"label":"Positions relatives","explanation":"Deux droites sont sécantes ou parallèles (éventuellement confondues).","formula":"Parallèles $\\iff m=m''$ ; en repère orthonormé, perpendiculaires $\\iff mm''=-1$.","intuition":"Même pente, même direction.","worked_example":"$y=3x+1$ et $y=3x-2$ : parallèles distinctes.","common_error":"Oublier de comparer p pour distinguer les droites confondues."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 5).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Droite passant par deux points';
  v_ex_prompt := 'Déterminer l''équation de $(AB)$ avec $A(1;3)$ et $B(3;7)$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 5).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$(AB):y=2x+1$.';
  v_sol_steps := '**Données utiles** : A(1;3), B(3;7).

**Méthode** : y = mx + p.

1. $m=\frac{7-3}{3-1}=2$.

2. $3=2\times1+p$ donc $p=1$.

3. Vérification : $2\times3+1=7$.

**Conclusion** : $(AB):y=2x+1$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"A(1;3), B(3;7).","method":"y = mx + p.","steps":["$m=\\frac{7-3}{3-1}=2$.","$3=2\\times1+p$ donc $p=1$.","Vérification : $2\\times3+1=7$."],"conclusion":"$(AB):y=2x+1$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 5).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Perpendiculaire et intersection';
  v_ex_prompt := 'Repère orthonormé. $(d):y=2x+1$. Déterminer la perpendiculaire $(d'')$ à $(d)$ passant par $C(4;4)$, puis le point d''intersection.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 5).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$(d''):y=-\frac12x+6$ ; intersection $(2;5)$.';
  v_sol_steps := '**Données utiles** : m = 2, C(4;4).

**Méthode** : Condition mm'' = -1 puis système.

1. $m''=-\frac12$.

2. $4=-\frac12\times4+p''$ donc $p''=6$.

3. $2x+1=-\frac12x+6$ donne $x=2$.

4. $y=5$.

**Conclusion** : $(d''):y=-\frac12x+6$ ; intersection $(2;5)$.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"m = 2, C(4;4).","method":"Condition mm'' = -1 puis système.","steps":["$m''=-\\frac12$.","$4=-\\frac12\\times4+p''$ donc $p''=6$.","$2x+1=-\\frac12x+6$ donne $x=2$.","$y=5$."],"conclusion":"$(d''):y=-\\frac12x+6$ ; intersection $(2;5)$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 5).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 6 : Angles inscrits
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 6 AND title = 'Angles inscrits';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 6, 'Angles inscrits';
  END IF;

  v_lesson_slug := '6-1-angles-inscrits-dans-un-cercle';
  v_lesson_title := 'Angles inscrits dans un cercle';
  v_lesson_content := '**Explication** : Un angle inscrit a son sommet sur le cercle et ses côtés recoupent le cercle.

**Propriété / Formule** : Il mesure la moitié de l''angle au centre interceptant le même arc. Deux angles inscrits interceptant le même arc sont égaux.

**Intuition** : Depuis le cercle, on voit l''arc sous un angle deux fois plus petit que depuis le centre.

**Exemple résolu** : Angle au centre $80^\circ$ : angle inscrit $40^\circ$.

**Erreur fréquente** : Comparer des angles qui n''interceptent pas le même arc.';
  v_lesson_formulas := '[{"label":"Angles inscrits dans un cercle","explanation":"Un angle inscrit a son sommet sur le cercle et ses côtés recoupent le cercle.","formula":"Il mesure la moitié de l''angle au centre interceptant le même arc. Deux angles inscrits interceptant le même arc sont égaux.","intuition":"Depuis le cercle, on voit l''arc sous un angle deux fois plus petit que depuis le centre.","worked_example":"Angle au centre $80^\\circ$ : angle inscrit $40^\\circ$.","common_error":"Comparer des angles qui n''interceptent pas le même arc."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 6).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '6-2-angles-inscrits-et-configurations';
  v_lesson_title := 'Angles inscrits et configurations';
  v_lesson_content := '**Explication** : La propriété permet d''étudier triangles et quadrilatères inscrits.

**Propriété / Formule** : Un triangle inscrit dont un côté est un diamètre est rectangle. Dans un quadrilatère convexe inscrit, deux angles opposés sont supplémentaires.

**Intuition** : Un diamètre correspond à un angle au centre de 180°.

**Exemple résolu** : $\hat A=70^\circ$ dans un quadrilatère inscrit : $\hat C=110^\circ$.

**Erreur fréquente** : Appliquer la règle à un quadrilatère non inscrit.';
  v_lesson_formulas := '[{"label":"Angles inscrits et configurations","explanation":"La propriété permet d''étudier triangles et quadrilatères inscrits.","formula":"Un triangle inscrit dont un côté est un diamètre est rectangle. Dans un quadrilatère convexe inscrit, deux angles opposés sont supplémentaires.","intuition":"Un diamètre correspond à un angle au centre de 180°.","worked_example":"$\\hat A=70^\\circ$ dans un quadrilatère inscrit : $\\hat C=110^\\circ$.","common_error":"Appliquer la règle à un quadrilatère non inscrit."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 6).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_ex_title := 'Angles sur un cercle';
  v_ex_prompt := '$A,B,C,D$ sur un cercle de centre $O$, $C$ et $D$ sur le grand arc $AB$, $\widehat{AOB}=100^\circ$. Calculer $\widehat{ACB}$ et $\widehat{ADB}$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 6).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$\widehat{ACB}=\widehat{ADB}=50^\circ$.';
  v_sol_steps := '**Données utiles** : Angle au centre 100°.

**Méthode** : Théorème de l''angle inscrit.

1. $\widehat{ACB}$ intercepte le petit arc $AB$.

2. $\widehat{ACB}=50^\circ$.

3. $\widehat{ADB}$ intercepte le même arc : $50^\circ$.

**Conclusion** : $\widehat{ACB}=\widehat{ADB}=50^\circ$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"Angle au centre 100°.","method":"Théorème de l''angle inscrit.","steps":["$\\widehat{ACB}$ intercepte le petit arc $AB$.","$\\widehat{ACB}=50^\\circ$.","$\\widehat{ADB}$ intercepte le même arc : $50^\\circ$."],"conclusion":"$\\widehat{ACB}=\\widehat{ADB}=50^\\circ$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 6).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Diamètre';
  v_ex_prompt := '$[AB]$ est un diamètre, $AB=10$ cm, $C$ sur le cercle, $AC=6$ cm, $\widehat{CAB}=\alpha$. Montrer que $ABC$ est rectangle, calculer $BC$ et $\cos\alpha$.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 6).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Rectangle en $C$, $BC=8$ cm, $\cos\alpha=0{,}6$.';
  v_sol_steps := '**Données utiles** : AB = 10, AC = 6.

**Méthode** : Angle inscrit dans un demi-cercle et Pythagore.

1. $[AB]$ diamètre et $C$ sur le cercle : $\widehat{ACB}=90^\circ$.

2. $BC^2=100-36=64$.

3. $BC=8$.

4. $\cos\alpha=\frac{6}{10}$.

**Conclusion** : Rectangle en $C$, $BC=8$ cm, $\cos\alpha=0{,}6$.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"AB = 10, AC = 6.","method":"Angle inscrit dans un demi-cercle et Pythagore.","steps":["$[AB]$ diamètre et $C$ sur le cercle : $\\widehat{ACB}=90^\\circ$.","$BC^2=100-36=64$.","$BC=8$.","$\\cos\\alpha=\\frac{6}{10}$."],"conclusion":"Rectangle en $C$, $BC=8$ cm, $\\cos\\alpha=0{,}6$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 6).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 7 : Symétries et translation
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 7 AND title = 'Symétries et translation';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 7, 'Symétries et translation';
  END IF;

  v_lesson_slug := '7-1-symetries-translations-et-configurations';
  v_lesson_title := 'Symétries, translations et configurations';
  v_lesson_content := '**Explication** : Symétrie axiale : l''axe est la médiatrice de [MM'']. Symétrie centrale : le centre est le milieu de [MM'']. Translation de vecteur u : MM'' égale u.

**Propriété / Formule** : Elles conservent longueurs, angles, alignement et aires.

**Intuition** : La figure se déplace ou se retourne sans se déformer.

**Exemple résolu** : Par la translation de vecteur $\vec{AB}$, l''image de $A$ est $B$.

**Erreur fréquente** : Confondre symétrie axiale et centrale.';
  v_lesson_formulas := '[{"label":"Symétries, translations et configurations","explanation":"Symétrie axiale : l''axe est la médiatrice de [MM'']. Symétrie centrale : le centre est le milieu de [MM'']. Translation de vecteur u : MM'' égale u.","formula":"Elles conservent longueurs, angles, alignement et aires.","intuition":"La figure se déplace ou se retourne sans se déformer.","worked_example":"Par la translation de vecteur $\\vec{AB}$, l''image de $A$ est $B$.","common_error":"Confondre symétrie axiale et centrale."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 7).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '7-2-utilisation';
  v_lesson_title := 'Utilisation';
  v_lesson_content := '**Explication** : Elles servent à démontrer des égalités et des parallélismes.

**Propriété / Formule** : La symétrique d''une droite par rapport à un point est une droite parallèle.

**Intuition** : On transporte une propriété d''une partie de figure à une autre.

**Exemple résolu** : Les diagonales d''un parallélogramme se coupent en leur milieu : il a un centre de symétrie.

**Erreur fréquente** : Affirmer une égalité sans préciser la transformation.';
  v_lesson_formulas := '[{"label":"Utilisation","explanation":"Elles servent à démontrer des égalités et des parallélismes.","formula":"La symétrique d''une droite par rapport à un point est une droite parallèle.","intuition":"On transporte une propriété d''une partie de figure à une autre.","worked_example":"Les diagonales d''un parallélogramme se coupent en leur milieu : il a un centre de symétrie.","common_error":"Affirmer une égalité sans préciser la transformation."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 7).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '7-3-transformations-successives';
  v_lesson_title := 'Transformations successives';
  v_lesson_content := '**Explication** : On applique une transformation puis une autre.

**Propriété / Formule** : Deux translations : translation de vecteur $\vec u+\vec v$. Deux symétries centrales de centres $A$ puis $B$ : translation de vecteur $2\vec{AB}$.

**Intuition** : Le résultat peut être une seule transformation.

**Exemple résolu** : Vecteurs $(1;2)$ puis $(3;-1)$ : $(4;1)$.

**Erreur fréquente** : Croire que l''ordre n''a jamais d''importance.';
  v_lesson_formulas := '[{"label":"Transformations successives","explanation":"On applique une transformation puis une autre.","formula":"Deux translations : translation de vecteur $\\vec u+\\vec v$. Deux symétries centrales de centres $A$ puis $B$ : translation de vecteur $2\\vec{AB}$.","intuition":"Le résultat peut être une seule transformation.","worked_example":"Vecteurs $(1;2)$ puis $(3;-1)$ : $(4;1)$.","common_error":"Croire que l''ordre n''a jamais d''importance."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 7).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Images dans un repère';
  v_ex_prompt := '$M(2;3)$. Donner son image par : la symétrie d''axe des abscisses ; la symétrie de centre $O$ ; la translation de vecteur $(4;-1)$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 7).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '(2;-3), (-2;-3), (6;2).';
  v_sol_steps := '**Données utiles** : M(2;3).

**Méthode** : Effet sur les coordonnées.

1. Axe des abscisses : seul y change de signe : (2;-3).

2. Centre O : les deux changent de signe : (-2;-3).

3. Translation : (2+4;3-1)=(6;2).

**Conclusion** : (2;-3), (-2;-3), (6;2).';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"M(2;3).","method":"Effet sur les coordonnées.","steps":["Axe des abscisses : seul y change de signe : (2;-3).","Centre O : les deux changent de signe : (-2;-3).","Translation : (2+4;3-1)=(6;2)."],"conclusion":"(2;-3), (-2;-3), (6;2)."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 7).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Deux symétries centrales';
  v_ex_prompt := '$A(1;0)$, $B(4;2)$, $M(2;3)$. $M_1$ symétrique de $M$ par rapport à $A$, $M_2$ symétrique de $M_1$ par rapport à $B$. Vérifier que $\vec{MM_2}=2\vec{AB}$.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 7).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$\vec{MM_2}=2\vec{AB}$.';
  v_sol_steps := '**Données utiles** : A, B, M.

**Méthode** : Formules du milieu.

1. $M_1=(2-2;0-3)=(0;-3)$.

2. $M_2=(8-0;4+3)=(8;7)$.

3. $\vec{MM_2}(6;4)$.

4. $\vec{AB}(3;2)$ donc $2\vec{AB}(6;4)$.

**Conclusion** : $\vec{MM_2}=2\vec{AB}$.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"A, B, M.","method":"Formules du milieu.","steps":["$M_1=(2-2;0-3)=(0;-3)$.","$M_2=(8-0;4+3)=(8;7)$.","$\\vec{MM_2}(6;4)$.","$\\vec{AB}(3;2)$ donc $2\\vec{AB}(6;4)$."],"conclusion":"$\\vec{MM_2}=2\\vec{AB}$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 7).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 8 : Rotation et homothétie
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 8 AND title = 'Rotation et homothétie';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 8, 'Rotation et homothétie';
  END IF;

  v_lesson_slug := '8-1-rotations';
  v_lesson_title := 'Rotations';
  v_lesson_content := '**Explication** : Une rotation est définie par un centre O, un angle et un sens.

**Propriété / Formule** : $OM''=OM$ et $\widehat{MOM''}=\alpha$. Elle conserve longueurs, angles et aires.

**Intuition** : La figure tourne autour d''un point.

**Exemple résolu** : Quart de tour direct : $(1;0)$ devient $(0;1)$ autour de $O$.

**Erreur fréquente** : Oublier le sens.';
  v_lesson_formulas := '[{"label":"Rotations","explanation":"Une rotation est définie par un centre O, un angle et un sens.","formula":"$OM''=OM$ et $\\widehat{MOM''}=\\alpha$. Elle conserve longueurs, angles et aires.","intuition":"La figure tourne autour d''un point.","worked_example":"Quart de tour direct : $(1;0)$ devient $(0;1)$ autour de $O$.","common_error":"Oublier le sens."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 8).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '8-2-homotheties';
  v_lesson_title := 'Homothéties';
  v_lesson_content := '**Explication** : Homothétie de centre O et de rapport k non nul.

**Propriété / Formule** : $\vec{OM''}=k\vec{OM}$ ; longueurs multipliées par $|k|$, aires par $k^2$, angles conservés.

**Intuition** : Agrandissement ou réduction à partir d''un point.

**Exemple résolu** : $k=3$ : un segment de $2$ cm devient $6$ cm.

**Erreur fréquente** : Multiplier les aires par k au lieu de k².';
  v_lesson_formulas := '[{"label":"Homothéties","explanation":"Homothétie de centre O et de rapport k non nul.","formula":"$\\vec{OM''}=k\\vec{OM}$ ; longueurs multipliées par $|k|$, aires par $k^2$, angles conservés.","intuition":"Agrandissement ou réduction à partir d''un point.","worked_example":"$k=3$ : un segment de $2$ cm devient $6$ cm.","common_error":"Multiplier les aires par k au lieu de k²."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 8).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_ex_title := 'Image par homothétie';
  v_ex_prompt := 'Homothétie de centre $O$, rapport $-2$. Donner l''image de $A(3;-1)$ et la longueur de l''image d''un segment de 5 cm.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 8).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$A''(-6;2)$ ; 10 cm.';
  v_sol_steps := '**Données utiles** : k = -2.

**Méthode** : Définition.

1. $A''=(-2\times3;-2\times(-1))=(-6;2)$.

2. Longueur $=|-2|\times5=10$.

**Conclusion** : $A''(-6;2)$ ; 10 cm.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"k = -2.","method":"Définition.","steps":["$A''=(-2\\times3;-2\\times(-1))=(-6;2)$.","Longueur $=|-2|\\times5=10$."],"conclusion":"$A''(-6;2)$ ; 10 cm."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 8).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Aire d''un agrandissement';
  v_ex_prompt := 'Un triangle rectangle a pour côtés de l''angle droit 3 cm et 4 cm. Il est agrandi par une homothétie de rapport $2{,}5$. Calculer la nouvelle aire et justifier.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 8).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Nouvelle aire : $37{,}5$ cm².';
  v_sol_steps := '**Données utiles** : Côtés 3 et 4, k = 2,5.

**Méthode** : Aires multipliées par k².

1. Aire initiale : $\frac{3\times4}{2}=6$.

2. $k^2=6{,}25$.

3. $6\times6{,}25=37{,}5$.

4. Contrôle : $\frac{7{,}5\times10}{2}=37{,}5$.

**Conclusion** : Nouvelle aire : $37{,}5$ cm².';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Côtés 3 et 4, k = 2,5.","method":"Aires multipliées par k².","steps":["Aire initiale : $\\frac{3\\times4}{2}=6$.","$k^2=6{,}25$.","$6\\times6{,}25=37{,}5$.","Contrôle : $\\frac{7{,}5\\times10}{2}=37{,}5$."],"conclusion":"Nouvelle aire : $37{,}5$ cm²."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 8).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 9 : Pyramides et cônes
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 9 AND title = 'Pyramides et cônes';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 9, 'Pyramides et cônes';
  END IF;

  v_lesson_slug := '9-1-pyramides-et-cones';
  v_lesson_title := 'Pyramides et cônes';
  v_lesson_content := '**Explication** : Ces solides ont un sommet et une base : un polygone ou un disque.

**Propriété / Formule** : $V=\frac13\times B\times h$ ; pour le cône $B=\pi r^2$.

**Intuition** : Ils occupent le tiers du prisme ou du cylindre de même base et même hauteur.

**Exemple résolu** : $B=9$, $h=4$ : $V=12$.

**Erreur fréquente** : Utiliser l''arête ou la génératrice à la place de la hauteur.';
  v_lesson_formulas := '[{"label":"Pyramides et cônes","explanation":"Ces solides ont un sommet et une base : un polygone ou un disque.","formula":"$V=\\frac13\\times B\\times h$ ; pour le cône $B=\\pi r^2$.","intuition":"Ils occupent le tiers du prisme ou du cylindre de même base et même hauteur.","worked_example":"$B=9$, $h=4$ : $V=12$.","common_error":"Utiliser l''arête ou la génératrice à la place de la hauteur."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 9).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '9-2-sections-planes';
  v_lesson_title := 'Sections planes';
  v_lesson_content := '**Explication** : La section par un plan parallèle à la base est une réduction de la base.

**Propriété / Formule** : Rapport $k$ : longueurs $\times k$, aires $\times k^2$, volumes $\times k^3$.

**Intuition** : On obtient un petit solide semblable au grand.

**Exemple résolu** : $k=\frac12$ : volume divisé par $8$.

**Erreur fréquente** : Multiplier le volume par k.';
  v_lesson_formulas := '[{"label":"Sections planes","explanation":"La section par un plan parallèle à la base est une réduction de la base.","formula":"Rapport $k$ : longueurs $\\times k$, aires $\\times k^2$, volumes $\\times k^3$.","intuition":"On obtient un petit solide semblable au grand.","worked_example":"$k=\\frac12$ : volume divisé par $8$.","common_error":"Multiplier le volume par k."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 9).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_ex_title := 'Volume d''un cône';
  v_ex_prompt := 'Un cône a un rayon de 3 cm et une hauteur de 4 cm. Calculer son volume et sa génératrice.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 9).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$V=12\pi\approx37{,}7$ cm³ ; $g=5$ cm.';
  v_sol_steps := '**Données utiles** : r = 3, h = 4.

**Méthode** : Formule du volume et Pythagore.

1. $V=\frac13\pi\times9\times4=12\pi$.

2. $V\approx37{,}7$.

3. $g^2=9+16=25$ donc $g=5$.

**Conclusion** : $V=12\pi\approx37{,}7$ cm³ ; $g=5$ cm.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"r = 3, h = 4.","method":"Formule du volume et Pythagore.","steps":["$V=\\frac13\\pi\\times9\\times4=12\\pi$.","$V\\approx37{,}7$.","$g^2=9+16=25$ donc $g=5$."],"conclusion":"$V=12\\pi\\approx37{,}7$ cm³ ; $g=5$ cm."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 9).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Pyramide coupée';
  v_ex_prompt := 'Une pyramide à base carrée de côté 6 cm a une hauteur de 9 cm. On la coupe parallèlement à la base à 3 cm du sommet. Calculer le volume de la petite pyramide et du tronc.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 9).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Petite pyramide : 4 cm³ ; tronc : 104 cm³.';
  v_sol_steps := '**Données utiles** : c = 6, h = 9, petite hauteur 3.

**Méthode** : Réduction de rapport k.

1. $V=\frac13\times36\times9=108$.

2. $k=\frac39=\frac13$ (hauteurs mesurées depuis le sommet).

3. $V''=\frac{108}{27}=4$.

4. Tronc : $108-4=104$.

**Conclusion** : Petite pyramide : 4 cm³ ; tronc : 104 cm³.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"c = 6, h = 9, petite hauteur 3.","method":"Réduction de rapport k.","steps":["$V=\\frac13\\times36\\times9=108$.","$k=\\frac39=\\frac13$ (hauteurs mesurées depuis le sommet).","$V''=\\frac{108}{27}=4$.","Tronc : $108-4=104$."],"conclusion":"Petite pyramide : 4 cm³ ; tronc : 104 cm³."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 9).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 10 : Calcul littéral
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 10 AND title = 'Calcul littéral';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 10, 'Calcul littéral';
  END IF;

  v_lesson_slug := '10-1-quotients';
  v_lesson_title := 'Quotients';
  v_lesson_content := '**Explication** : Un quotient n''existe que si son dénominateur n''est pas nul.

**Propriété / Formule** : $\frac ab+\frac cd=\frac{ad+bc}{bd}$, $\frac ab\times\frac cd=\frac{ac}{bd}$ ($b,d\neq0$).

**Intuition** : On met au même dénominateur avant d''additionner.

**Exemple résolu** : $\frac1x+\frac12=\frac{2+x}{2x}$, $x\neq0$.

**Erreur fréquente** : Simplifier des termes d''une somme : $\frac{x+2}{2}\neq x$.';
  v_lesson_formulas := '[{"label":"Quotients","explanation":"Un quotient n''existe que si son dénominateur n''est pas nul.","formula":"$\\frac ab+\\frac cd=\\frac{ad+bc}{bd}$, $\\frac ab\\times\\frac cd=\\frac{ac}{bd}$ ($b,d\\neq0$).","intuition":"On met au même dénominateur avant d''additionner.","worked_example":"$\\frac1x+\\frac12=\\frac{2+x}{2x}$, $x\\neq0$.","common_error":"Simplifier des termes d''une somme : $\\frac{x+2}{2}\\neq x$."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 10).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '10-2-calcul-litteral';
  v_lesson_title := 'Calcul littéral';
  v_lesson_content := '**Explication** : Développer transforme un produit en somme ; factoriser fait l''inverse.

**Propriété / Formule** : $(a+b)^2=a^2+2ab+b^2$, $(a-b)^2=a^2-2ab+b^2$, $(a-b)(a+b)=a^2-b^2$.

**Intuition** : Une même expression a plusieurs écritures.

**Exemple résolu** : $x^2-9=(x-3)(x+3)$.

**Erreur fréquente** : $(a+b)^2\neq a^2+b^2$.';
  v_lesson_formulas := '[{"label":"Calcul littéral","explanation":"Développer transforme un produit en somme ; factoriser fait l''inverse.","formula":"$(a+b)^2=a^2+2ab+b^2$, $(a-b)^2=a^2-2ab+b^2$, $(a-b)(a+b)=a^2-b^2$.","intuition":"Une même expression a plusieurs écritures.","worked_example":"$x^2-9=(x-3)(x+3)$.","common_error":"$(a+b)^2\\neq a^2+b^2$."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 10).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '10-3-exemples-d-expressions-litterales';
  v_lesson_title := 'Exemples d’expressions littérales';
  v_lesson_content := '**Explication** : On choisit la forme adaptée : valeur, simplification, annulation.

**Propriété / Formule** : $AB=0\iff A=0$ ou $B=0$.

**Intuition** : La forme factorisée montre quand l''expression s''annule.

**Exemple résolu** : $(x-1)(x+2)=0$ : $x=1$ ou $x=-2$.

**Erreur fréquente** : Oublier une des deux solutions.';
  v_lesson_formulas := '[{"label":"Exemples d’expressions littérales","explanation":"On choisit la forme adaptée : valeur, simplification, annulation.","formula":"$AB=0\\iff A=0$ ou $B=0$.","intuition":"La forme factorisée montre quand l''expression s''annule.","worked_example":"$(x-1)(x+2)=0$ : $x=1$ ou $x=-2$.","common_error":"Oublier une des deux solutions."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 10).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Développer et factoriser';
  v_ex_prompt := 'Développer $A=(2x+3)^2$ et factoriser $B=25x^2-16$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 10).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$A=4x^2+12x+9$ ; $B=(5x-4)(5x+4)$.';
  v_sol_steps := '**Données utiles** : A et B.

**Méthode** : Identités remarquables.

1. $A=4x^2+2\times2x\times3+9$.

2. $A=4x^2+12x+9$.

3. $B=(5x)^2-4^2$.

4. $B=(5x-4)(5x+4)$.

**Conclusion** : $A=4x^2+12x+9$ ; $B=(5x-4)(5x+4)$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"A et B.","method":"Identités remarquables.","steps":["$A=4x^2+2\\times2x\\times3+9$.","$A=4x^2+12x+9$.","$B=(5x)^2-4^2$.","$B=(5x-4)(5x+4)$."],"conclusion":"$A=4x^2+12x+9$ ; $B=(5x-4)(5x+4)$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 10).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Fraction rationnelle';
  v_ex_prompt := 'Soit $F=\frac{x^2-4}{(x-2)(x+1)}$. Donner les valeurs interdites, simplifier $F$, puis résoudre $F=0$.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 10).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$F=\frac{x+2}{x+1}$ ($x\neq-1;2$) ; solution $-2$.';
  v_sol_steps := '**Données utiles** : Expression F.

**Méthode** : Factorisation.

1. Valeurs interdites : $2$ et $-1$.

2. $x^2-4=(x-2)(x+2)$.

3. Pour $x\neq2$ et $x\neq-1$ : $F=\frac{x+2}{x+1}$.

4. $F=0$ si $x+2=0$, soit $x=-2$, valeur autorisée.

**Conclusion** : $F=\frac{x+2}{x+1}$ ($x\neq-1;2$) ; solution $-2$.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Expression F.","method":"Factorisation.","steps":["Valeurs interdites : $2$ et $-1$.","$x^2-4=(x-2)(x+2)$.","Pour $x\\neq2$ et $x\\neq-1$ : $F=\\frac{x+2}{x+1}$.","$F=0$ si $x+2=0$, soit $x=-2$, valeur autorisée."],"conclusion":"$F=\\frac{x+2}{x+1}$ ($x\\neq-1;2$) ; solution $-2$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 10).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 11 : Racines carrées
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 11 AND title = 'Racines carrées';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 11, 'Racines carrées';
  END IF;

  v_lesson_slug := '11-1-racine-carree';
  v_lesson_title := 'Racine carrée';
  v_lesson_content := '**Explication** : Pour $a\ge0$, $\sqrt a$ est le nombre positif dont le carré est $a$.

**Propriété / Formule** : $(\sqrt a)^2=a$ et $\sqrt{x^2}=|x|$.

**Intuition** : C''est le côté d''un carré d''aire a.

**Exemple résolu** : $\sqrt{49}=7$.

**Erreur fréquente** : $\sqrt{(-3)^2}=-3$ (faux : c''est 3).';
  v_lesson_formulas := '[{"label":"Racine carrée","explanation":"Pour $a\\ge0$, $\\sqrt a$ est le nombre positif dont le carré est $a$.","formula":"$(\\sqrt a)^2=a$ et $\\sqrt{x^2}=|x|$.","intuition":"C''est le côté d''un carré d''aire a.","worked_example":"$\\sqrt{49}=7$.","common_error":"$\\sqrt{(-3)^2}=-3$ (faux : c''est 3)."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 11).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '11-2-operations';
  v_lesson_title := 'Opérations';
  v_lesson_content := '**Explication** : La racine respecte produits et quotients.

**Propriété / Formule** : $\sqrt{ab}=\sqrt a\sqrt b$ ($a,b\ge0$), $\sqrt{\frac ab}=\frac{\sqrt a}{\sqrt b}$ ($b>0$).

**Intuition** : On peut séparer les facteurs, pas les termes.

**Exemple résolu** : $\sqrt{12}=\sqrt4\sqrt3=2\sqrt3$.

**Erreur fréquente** : $\sqrt{a+b}\neq\sqrt a+\sqrt b$ en général.';
  v_lesson_formulas := '[{"label":"Opérations","explanation":"La racine respecte produits et quotients.","formula":"$\\sqrt{ab}=\\sqrt a\\sqrt b$ ($a,b\\ge0$), $\\sqrt{\\frac ab}=\\frac{\\sqrt a}{\\sqrt b}$ ($b>0$).","intuition":"On peut séparer les facteurs, pas les termes.","worked_example":"$\\sqrt{12}=\\sqrt4\\sqrt3=2\\sqrt3$.","common_error":"$\\sqrt{a+b}\\neq\\sqrt a+\\sqrt b$ en général."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 11).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '11-3-calculs';
  v_lesson_title := 'Calculs';
  v_lesson_content := '**Explication** : On réduit les termes de même racine et on élimine la racine du dénominateur.

**Propriété / Formule** : $\frac{1}{\sqrt a}=\frac{\sqrt a}{a}$ ($a>0$).

**Intuition** : Les racines identiques se regroupent comme des x.

**Exemple résolu** : $3\sqrt2+5\sqrt2=8\sqrt2$.

**Erreur fréquente** : Écrire $\sqrt2+\sqrt3=\sqrt5$.';
  v_lesson_formulas := '[{"label":"Calculs","explanation":"On réduit les termes de même racine et on élimine la racine du dénominateur.","formula":"$\\frac{1}{\\sqrt a}=\\frac{\\sqrt a}{a}$ ($a>0$).","intuition":"Les racines identiques se regroupent comme des x.","worked_example":"$3\\sqrt2+5\\sqrt2=8\\sqrt2$.","common_error":"Écrire $\\sqrt2+\\sqrt3=\\sqrt5$."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 11).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Simplifier';
  v_ex_prompt := 'Simplifier $A=\sqrt{50}+\sqrt{18}-\sqrt8$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 11).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$A=6\sqrt2$.';
  v_sol_steps := '**Données utiles** : A.

**Méthode** : Extraire les carrés.

1. $\sqrt{50}=5\sqrt2$.

2. $\sqrt{18}=3\sqrt2$.

3. $\sqrt8=2\sqrt2$.

4. $A=(5+3-2)\sqrt2$.

**Conclusion** : $A=6\sqrt2$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"A.","method":"Extraire les carrés.","steps":["$\\sqrt{50}=5\\sqrt2$.","$\\sqrt{18}=3\\sqrt2$.","$\\sqrt8=2\\sqrt2$.","$A=(5+3-2)\\sqrt2$."],"conclusion":"$A=6\\sqrt2$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 11).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Aire et dénominateur';
  v_ex_prompt := 'Un rectangle a pour dimensions $\sqrt5+2$ et $\sqrt5-2$. Montrer que son aire est entière, puis écrire $\frac{1}{\sqrt5-2}$ sans racine au dénominateur.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 11).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Aire $=1$ ; $\frac{1}{\sqrt5-2}=\sqrt5+2$.';
  v_sol_steps := '**Données utiles** : Dimensions positives.

**Méthode** : Identité remarquable.

1. Aire $=(\sqrt5)^2-2^2$.

2. Aire $=5-4=1$.

3. $\frac{1}{\sqrt5-2}=\frac{\sqrt5+2}{(\sqrt5-2)(\sqrt5+2)}$.

4. Le dénominateur vaut $1$.

**Conclusion** : Aire $=1$ ; $\frac{1}{\sqrt5-2}=\sqrt5+2$.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Dimensions positives.","method":"Identité remarquable.","steps":["Aire $=(\\sqrt5)^2-2^2$.","Aire $=5-4=1$.","$\\frac{1}{\\sqrt5-2}=\\frac{\\sqrt5+2}{(\\sqrt5-2)(\\sqrt5+2)}$.","Le dénominateur vaut $1$."],"conclusion":"Aire $=1$ ; $\\frac{1}{\\sqrt5-2}=\\sqrt5+2$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 11).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 12 : Calcul numérique
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 12 AND title = 'Calcul numérique';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 12, 'Calcul numérique';
  END IF;

  v_lesson_slug := '12-1-valeur-absolue';
  v_lesson_title := 'Valeur absolue';
  v_lesson_content := '**Explication** : $|x|$ est la distance de $x$ à $0$.

**Propriété / Formule** : $|x|=x$ si $x\ge0$, $-x$ sinon.

**Intuition** : Une distance n''est jamais négative.

**Exemple résolu** : $|3-7|=4$.

**Erreur fréquente** : Croire que $|-x|=x$ toujours.';
  v_lesson_formulas := '[{"label":"Valeur absolue","explanation":"$|x|$ est la distance de $x$ à $0$.","formula":"$|x|=x$ si $x\\ge0$, $-x$ sinon.","intuition":"Une distance n''est jamais négative.","worked_example":"$|3-7|=4$.","common_error":"Croire que $|-x|=x$ toujours."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 12).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '12-2-intervalles';
  v_lesson_title := 'Intervalles';
  v_lesson_content := '**Explication** : Ils désignent des ensembles de réels entre des bornes.

**Propriété / Formule** : $|x-a|\le r\iff x\in[a-r;a+r]$ ($r\ge0$).

**Intuition** : Les points à distance au plus r de a.

**Exemple résolu** : $|x-2|\le3$ : $x\in[-1;5]$.

**Erreur fréquente** : Fermer un crochet du côté de l''infini.';
  v_lesson_formulas := '[{"label":"Intervalles","explanation":"Ils désignent des ensembles de réels entre des bornes.","formula":"$|x-a|\\le r\\iff x\\in[a-r;a+r]$ ($r\\ge0$).","intuition":"Les points à distance au plus r de a.","worked_example":"$|x-2|\\le3$ : $x\\in[-1;5]$.","common_error":"Fermer un crochet du côté de l''infini."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 12).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '12-3-comparaison';
  v_lesson_title := 'Comparaison';
  v_lesson_content := '**Explication** : Comparer revient à étudier le signe de la différence.

**Propriété / Formule** : Pour a et b positifs, a < b équivaut à a² < b².

**Intuition** : Entre positifs, les carrés gardent l''ordre.

**Exemple résolu** : $(2\sqrt3)^2=12<16$ donc $2\sqrt3<4$.

**Erreur fréquente** : Comparer par les carrés des nombres négatifs sans changer l''ordre.';
  v_lesson_formulas := '[{"label":"Comparaison","explanation":"Comparer revient à étudier le signe de la différence.","formula":"Pour a et b positifs, a < b équivaut à a² < b².","intuition":"Entre positifs, les carrés gardent l''ordre.","worked_example":"$(2\\sqrt3)^2=12<16$ donc $2\\sqrt3<4$.","common_error":"Comparer par les carrés des nombres négatifs sans changer l''ordre."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 12).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_lesson_slug := '12-4-calcul-approche';
  v_lesson_title := 'Calcul approché';
  v_lesson_content := '**Explication** : On encadre un nombre avec une précision donnée.

**Propriété / Formule** : Si $a<x<b$ et $c<y<d$, alors $a+c<x+y<b+d$.

**Intuition** : On connaît la valeur à une marge près.

**Exemple résolu** : $1{,}41<\sqrt2<1{,}42$.

**Erreur fréquente** : Soustraire membre à membre deux encadrements.';
  v_lesson_formulas := '[{"label":"Calcul approché","explanation":"On encadre un nombre avec une précision donnée.","formula":"Si $a<x<b$ et $c<y<d$, alors $a+c<x+y<b+d$.","intuition":"On connaît la valeur à une marge près.","worked_example":"$1{,}41<\\sqrt2<1{,}42$.","common_error":"Soustraire membre à membre deux encadrements."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 4);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 4 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 12).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 4, false, NULL);
  END IF;

  v_lesson_slug := '12-5-denombrement';
  v_lesson_title := 'Dénombrement';
  v_lesson_content := '**Explication** : On compte sans oublier ni répéter.

**Propriété / Formule** : Choix successifs indépendants : on multiplie. Ensembles : total = A + B - les deux.

**Intuition** : Un arbre ou un tableau organise le comptage.

**Exemple résolu** : $3$ chemises et $2$ pantalons : $6$ tenues.

**Erreur fréquente** : Compter deux fois les éléments communs.';
  v_lesson_formulas := '[{"label":"Dénombrement","explanation":"On compte sans oublier ni répéter.","formula":"Choix successifs indépendants : on multiplie. Ensembles : total = A + B - les deux.","intuition":"Un arbre ou un tableau organise le comptage.","worked_example":"$3$ chemises et $2$ pantalons : $6$ tenues.","common_error":"Compter deux fois les éléments communs."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 5);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 5 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 12).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 5, false, NULL);
  END IF;

  v_ex_title := 'Valeur absolue et encadrement';
  v_ex_prompt := 'Résoudre $|x-1|\le4$, puis encadrer $2x+1$ pour ces valeurs.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 12).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$x\in[-3;5]$ et $2x+1\in[-5;11]$.';
  v_sol_steps := '**Données utiles** : Inégalité.

**Méthode** : Intervalles.

1. $-4\le x-1\le4$.

2. $-3\le x\le5$.

3. On multiplie par 2 : $-6\le2x\le10$.

4. On ajoute 1 : $-5\le2x+1\le11$.

**Conclusion** : $x\in[-3;5]$ et $2x+1\in[-5;11]$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"Inégalité.","method":"Intervalles.","steps":["$-4\\le x-1\\le4$.","$-3\\le x\\le5$.","On multiplie par 2 : $-6\\le2x\\le10$.","On ajoute 1 : $-5\\le2x+1\\le11$."],"conclusion":"$x\\in[-3;5]$ et $2x+1\\in[-5;11]$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 12).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Dénombrement dans une classe';
  v_ex_prompt := 'Dans une classe de 40 élèves, 25 pratiquent le football, 18 le handball et 8 les deux. Combien ne pratiquent aucun des deux ? Justifier.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 12).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '5 élèves.';
  v_sol_steps := '**Données utiles** : 40, 25, 18, 8.

**Méthode** : Formule de la réunion.

1. Au moins un sport : 25+18-8.

2. Cela donne 35.

3. On soustrait les 8 comptés deux fois.

4. Aucun : 40-35=5.

**Conclusion** : 5 élèves.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"40, 25, 18, 8.","method":"Formule de la réunion.","steps":["Au moins un sport : 25+18-8.","Cela donne 35.","On soustrait les 8 comptés deux fois.","Aucun : 40-35=5."],"conclusion":"5 élèves."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 12).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 13 : Équations, inéquations dans ℝ
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 13 AND title = 'Équations, inéquations dans ℝ';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 13, 'Équations, inéquations dans ℝ';
  END IF;

  v_lesson_slug := '13-1-equations-du-1er-degre';
  v_lesson_title := 'Équations du 1er degré';
  v_lesson_content := '**Explication** : Résoudre, c''est trouver les valeurs qui rendent l''égalité vraie.

**Propriété / Formule** : $ax+b=0$, $a\neq0$ : $x=-\frac ba$.

**Intuition** : La balance reste équilibrée si on agit des deux côtés.

**Exemple résolu** : $2x-6=0$ : $x=3$.

**Erreur fréquente** : Ne pas changer de signe en déplaçant un terme.';
  v_lesson_formulas := '[{"label":"Équations du 1er degré","explanation":"Résoudre, c''est trouver les valeurs qui rendent l''égalité vraie.","formula":"$ax+b=0$, $a\\neq0$ : $x=-\\frac ba$.","intuition":"La balance reste équilibrée si on agit des deux côtés.","worked_example":"$2x-6=0$ : $x=3$.","common_error":"Ne pas changer de signe en déplaçant un terme."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 13).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '13-2-inequations-du-1er-degre';
  v_lesson_title := 'Inéquations du 1er degré';
  v_lesson_content := '**Explication** : La solution est en général un intervalle.

**Propriété / Formule** : Multiplier ou diviser par un nombre négatif change le sens de l''inégalité.

**Intuition** : Multiplier par -1 renverse l''ordre.

**Exemple résolu** : $-2x<4\iff x>-2$.

**Erreur fréquente** : Oublier de changer le sens.';
  v_lesson_formulas := '[{"label":"Inéquations du 1er degré","explanation":"La solution est en général un intervalle.","formula":"Multiplier ou diviser par un nombre négatif change le sens de l''inégalité.","intuition":"Multiplier par -1 renverse l''ordre.","worked_example":"$-2x<4\\iff x>-2$.","common_error":"Oublier de changer le sens."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 13).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '13-3-problemes';
  v_lesson_title := 'Problèmes';
  v_lesson_content := '**Explication** : On traduit un énoncé.

**Propriété / Formule** : Choisir l''inconnue, écrire, résoudre, vérifier, conclure.

**Intuition** : L''inconnue représente la quantité cherchée.

**Exemple résolu** : Le double d’un nombre vaut 14 : $2x=14$.

**Erreur fréquente** : Ne pas vérifier que la solution a un sens.';
  v_lesson_formulas := '[{"label":"Problèmes","explanation":"On traduit un énoncé.","formula":"Choisir l''inconnue, écrire, résoudre, vérifier, conclure.","intuition":"L''inconnue représente la quantité cherchée.","worked_example":"Le double d’un nombre vaut 14 : $2x=14$.","common_error":"Ne pas vérifier que la solution a un sens."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 13).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Résolutions';
  v_ex_prompt := 'Résoudre $5x-7=2x+8$ puis $3-4x\le11$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 13).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$x=5$ ; $S=[-2;+\infty[$.';
  v_sol_steps := '**Données utiles** : Deux relations.

**Méthode** : Règles d''équivalence.

1. $3x=15$.

2. $x=5$.

3. $-4x\le8$.

4. On divise par $-4$ en changeant le sens : $x\ge-2$.

**Conclusion** : $x=5$ ; $S=[-2;+\infty[$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"Deux relations.","method":"Règles d''équivalence.","steps":["$3x=15$.","$x=5$.","$-4x\\le8$.","On divise par $-4$ en changeant le sens : $x\\ge-2$."],"conclusion":"$x=5$ ; $S=[-2;+\\infty[$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 13).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Choix d''un tarif';
  v_ex_prompt := 'Un cyber propose 200 F l''heure, ou un abonnement de 1 000 F puis 75 F l''heure. À partir de combien d''heures entières l''abonnement est-il strictement moins cher ?';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 13).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'À partir de 9 heures.';
  v_sol_steps := '**Données utiles** : Tarifs 200x et 1000+75x.

**Méthode** : Inéquation.

1. $1000+75x<200x$.

2. $1000<125x$.

3. $x>8$.

4. x est entier : à partir de 9 heures.

**Conclusion** : À partir de 9 heures.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Tarifs 200x et 1000+75x.","method":"Inéquation.","steps":["$1000+75x<200x$.","$1000<125x$.","$x>8$.","x est entier : à partir de 9 heures."],"conclusion":"À partir de 9 heures."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 13).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 14 : Équations, inéquations dans ℝ × ℝ
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 14 AND title = 'Équations, inéquations dans ℝ × ℝ';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 14, 'Équations, inéquations dans ℝ × ℝ';
  END IF;

  v_lesson_slug := '14-1-systemes-d-equations';
  v_lesson_title := 'Systèmes d''équations';
  v_lesson_content := '**Explication** : On cherche le couple vérifiant deux équations.

**Propriété / Formule** : Méthodes : substitution ou combinaison.

**Intuition** : C''est le point commun à deux droites, s''il existe.

**Exemple résolu** : $x+y=5$, $x-y=1$ : $(3;2)$.

**Erreur fréquente** : Ne vérifier qu''une seule équation.';
  v_lesson_formulas := '[{"label":"Systèmes d''équations","explanation":"On cherche le couple vérifiant deux équations.","formula":"Méthodes : substitution ou combinaison.","intuition":"C''est le point commun à deux droites, s''il existe.","worked_example":"$x+y=5$, $x-y=1$ : $(3;2)$.","common_error":"Ne vérifier qu''une seule équation."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 14).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '14-2-inequations-dans';
  v_lesson_title := 'Inéquations dans ℝ × ℝ';
  v_lesson_content := '**Explication** : $ax+by+c>0$ a pour solutions des couples.

**Propriété / Formule** : La droite ax+by+c=0 partage le plan en deux demi-plans ; un point test désigne le bon.

**Intuition** : La droite est une frontière.

**Exemple résolu** : $x+y-2<0$ : $O$ convient, donc le demi-plan contenant $O$, frontière exclue.

**Erreur fréquente** : Inclure la frontière d''une inégalité stricte.';
  v_lesson_formulas := '[{"label":"Inéquations dans ℝ × ℝ","explanation":"$ax+by+c>0$ a pour solutions des couples.","formula":"La droite ax+by+c=0 partage le plan en deux demi-plans ; un point test désigne le bon.","intuition":"La droite est une frontière.","worked_example":"$x+y-2<0$ : $O$ convient, donc le demi-plan contenant $O$, frontière exclue.","common_error":"Inclure la frontière d''une inégalité stricte."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 14).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '14-3-problemes';
  v_lesson_title := 'Problèmes';
  v_lesson_content := '**Explication** : Deux inconnues demandent en général deux relations.

**Propriété / Formule** : Nommer, écrire le système, résoudre, vérifier.

**Intuition** : Chaque phrase utile donne une équation.

**Exemple résolu** : Total d''objets et total de prix.

**Erreur fréquente** : Mélanger les unités.';
  v_lesson_formulas := '[{"label":"Problèmes","explanation":"Deux inconnues demandent en général deux relations.","formula":"Nommer, écrire le système, résoudre, vérifier.","intuition":"Chaque phrase utile donne une équation.","worked_example":"Total d''objets et total de prix.","common_error":"Mélanger les unités."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 14).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Résoudre un système';
  v_ex_prompt := 'Résoudre $\begin{cases}2x+y=11\\x-y=1\end{cases}$';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 14).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$S=\{(4;3)\}$.';
  v_sol_steps := '**Données utiles** : Deux équations.

**Méthode** : Combinaison.

1. En additionnant : $3x=12$.

2. $x=4$.

3. $y=11-8=3$.

4. Vérification : $4-3=1$.

**Conclusion** : $S=\{(4;3)\}$.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"Deux équations.","method":"Combinaison.","steps":["En additionnant : $3x=12$.","$x=4$.","$y=11-8=3$.","Vérification : $4-3=1$."],"conclusion":"$S=\\{(4;3)\\}$."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 14).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Achats';
  v_ex_prompt := 'Trois cahiers et deux stylos coûtent 1 100 F. Un cahier et quatre stylos coûtent 700 F. Trouver le prix de chaque article.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 14).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Cahier : 300 F ; stylo : 100 F.';
  v_sol_steps := '**Données utiles** : Deux achats.

**Méthode** : Système et substitution.

1. $3x+2y=1100$ et $x+4y=700$.

2. $x=700-4y$.

3. $2100-12y+2y=1100$ donc $y=100$.

4. $x=300$.

**Conclusion** : Cahier : 300 F ; stylo : 100 F.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Deux achats.","method":"Système et substitution.","steps":["$3x+2y=1100$ et $x+4y=700$.","$x=700-4y$.","$2100-12y+2y=1100$ donc $y=100$.","$x=300$."],"conclusion":"Cahier : 300 F ; stylo : 100 F."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 14).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 15 : Applications affines
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 15 AND title = 'Applications affines';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 15, 'Applications affines';
  END IF;

  v_lesson_slug := '15-1-applications-affines';
  v_lesson_title := 'Applications affines';
  v_lesson_content := '**Explication** : $f(x)=ax+b$.

**Propriété / Formule** : $a=\frac{f(x_2)-f(x_1)}{x_2-x_1}$ ($x_1\neq x_2$) ; la représentation est une droite.

**Intuition** : Valeur de départ b, variation a par unité.

**Exemple résolu** : $f(x)=2x+1$ : $f(3)=7$.

**Erreur fréquente** : Confondre image et antécédent.';
  v_lesson_formulas := '[{"label":"Applications affines","explanation":"$f(x)=ax+b$.","formula":"$a=\\frac{f(x_2)-f(x_1)}{x_2-x_1}$ ($x_1\\neq x_2$) ; la représentation est une droite.","intuition":"Valeur de départ b, variation a par unité.","worked_example":"$f(x)=2x+1$ : $f(3)=7$.","common_error":"Confondre image et antécédent."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 15).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '15-2-applications-lineaires';
  v_lesson_title := 'Applications linéaires';
  v_lesson_content := '**Explication** : $f(x)=ax$ : cas $b=0$.

**Propriété / Formule** : La droite passe par l''origine.

**Intuition** : C''est la proportionnalité.

**Exemple résolu** : $f(x)=150x$ : prix de x objets à 150 F.

**Erreur fréquente** : Appeler linéaire une application avec b non nul.';
  v_lesson_formulas := '[{"label":"Applications linéaires","explanation":"$f(x)=ax$ : cas $b=0$.","formula":"La droite passe par l''origine.","intuition":"C''est la proportionnalité.","worked_example":"$f(x)=150x$ : prix de x objets à 150 F.","common_error":"Appeler linéaire une application avec b non nul."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 15).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '15-3-resolution-graphique';
  v_lesson_title := 'Résolution graphique';
  v_lesson_content := '**Explication** : On compare deux droites.

**Propriété / Formule** : f(x)=g(x) à l''intersection ; f(x)<g(x) là où la droite de f est en dessous.

**Intuition** : Le dessin montre la meilleure option.

**Exemple résolu** : Deux tarifs égaux au point de croisement.

**Erreur fréquente** : Lire l''ordonnée au lieu de l''abscisse.';
  v_lesson_formulas := '[{"label":"Résolution graphique","explanation":"On compare deux droites.","formula":"f(x)=g(x) à l''intersection ; f(x)<g(x) là où la droite de f est en dessous.","intuition":"Le dessin montre la meilleure option.","worked_example":"Deux tarifs égaux au point de croisement.","common_error":"Lire l''ordonnée au lieu de l''abscisse."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 15).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Déterminer f';
  v_ex_prompt := '$f$ affine vérifie $f(1)=5$ et $f(4)=14$. Déterminer $f$ puis l''antécédent de $20$.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 15).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := '$f(x)=3x+2$ ; antécédent : 6.';
  v_sol_steps := '**Données utiles** : Deux images.

**Méthode** : Coefficient puis b.

1. $a=\frac{14-5}{3}=3$.

2. $b=5-3=2$.

3. $3x+2=20$.

4. $x=6$.

**Conclusion** : $f(x)=3x+2$ ; antécédent : 6.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"Deux images.","method":"Coefficient puis b.","steps":["$a=\\frac{14-5}{3}=3$.","$b=5-3=2$.","$3x+2=20$.","$x=6$."],"conclusion":"$f(x)=3x+2$ ; antécédent : 6."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 15).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Deux offres de transport';
  v_ex_prompt := 'Sur $[0;20]$ (en km), $f(x)=100x+500$ et $g(x)=150x$ (en F). Trouver l’intersection des droites et dire quelle offre est la moins chère.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 15).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Moins de 10 km : g ; 10 km : égalité ; plus de 10 km : f.';
  v_sol_steps := '**Données utiles** : f et g.

**Méthode** : Résolution graphique contrôlée par le calcul.

1. Droite de $f$ : $(0;500)$, $(20;2500)$ ; droite de $g$ : $(0;0)$, $(20;3000)$.

2. $100x+500=150x$ donne $x=10$.

3. Ordonnée commune : 1500.

4. Avant 10 km la droite de g est en dessous ; après, celle de f.

**Conclusion** : Moins de 10 km : g ; 10 km : égalité ; plus de 10 km : f.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"f et g.","method":"Résolution graphique contrôlée par le calcul.","steps":["Droite de $f$ : $(0;500)$, $(20;2500)$ ; droite de $g$ : $(0;0)$, $(20;3000)$.","$100x+500=150x$ donne $x=10$.","Ordonnée commune : 1500.","Avant 10 km la droite de g est en dessous ; après, celle de f."],"conclusion":"Moins de 10 km : g ; 10 km : égalité ; plus de 10 km : f."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 15).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  -- Chapitre 16 : Statistiques
  SELECT id INTO v_chapter_id
  FROM public.chapters
  WHERE level_subject_id = v_level_subject_id AND order_index = 16 AND title = 'Statistiques';
  IF v_chapter_id IS NULL THEN
    RAISE EXCEPTION 'Chapitre % (%) introuvable.', 16, 'Statistiques';
  END IF;

  v_lesson_slug := '16-1-caractere-qualitatif';
  v_lesson_title := 'Caractère qualitatif';
  v_lesson_content := '**Explication** : Ses valeurs ne sont pas des nombres (couleur, sport).

**Propriété / Formule** : Fréquence $f=\frac{n}{N}$ ; angle circulaire $=360f$ degrés.

**Intuition** : La fréquence est la part du total.

**Exemple résolu** : $10$ sur $40$ : $25\%$, $90^\circ$.

**Erreur fréquente** : Calculer une moyenne de catégories.';
  v_lesson_formulas := '[{"label":"Caractère qualitatif","explanation":"Ses valeurs ne sont pas des nombres (couleur, sport).","formula":"Fréquence $f=\\frac{n}{N}$ ; angle circulaire $=360f$ degrés.","intuition":"La fréquence est la part du total.","worked_example":"$10$ sur $40$ : $25\\%$, $90^\\circ$.","common_error":"Calculer une moyenne de catégories."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 1);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 1 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 16).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 1, false, NULL);
  END IF;

  v_lesson_slug := '16-2-caractere-quantitatif';
  v_lesson_title := 'Caractère quantitatif';
  v_lesson_content := '**Explication** : Ses valeurs sont des nombres.

**Propriété / Formule** : $\bar x=\frac{\sum n_ix_i}{N}$ ; le mode a le plus grand effectif ; la médiane partage la série ordonnée en deux.

**Intuition** : La moyenne est un partage égal.

**Exemple résolu** : $2,4,9$ : moyenne $5$, médiane $4$.

**Erreur fréquente** : Chercher la médiane sans ordonner.';
  v_lesson_formulas := '[{"label":"Caractère quantitatif","explanation":"Ses valeurs sont des nombres.","formula":"$\\bar x=\\frac{\\sum n_ix_i}{N}$ ; le mode a le plus grand effectif ; la médiane partage la série ordonnée en deux.","intuition":"La moyenne est un partage égal.","worked_example":"$2,4,9$ : moyenne $5$, médiane $4$.","common_error":"Chercher la médiane sans ordonner."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 2);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 2 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 16).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 2, false, NULL);
  END IF;

  v_lesson_slug := '16-3-regroupement-en-classes';
  v_lesson_title := 'Regroupement en classes';
  v_lesson_content := '**Explication** : On groupe des valeurs en intervalles.

**Propriété / Formule** : La moyenne est estimée avec les centres de classes.

**Intuition** : On simplifie, au prix d’une perte de précision.

**Exemple résolu** : Centre de $[10;20[$ : $15$.

**Erreur fréquente** : Compter une borne dans deux classes.';
  v_lesson_formulas := '[{"label":"Regroupement en classes","explanation":"On groupe des valeurs en intervalles.","formula":"La moyenne est estimée avec les centres de classes.","intuition":"On simplifie, au prix d’une perte de précision.","worked_example":"Centre de $[10;20[$ : $15$.","common_error":"Compter une borne dans deux classes."}]'::jsonb;
  SELECT id, slug, title, order_index, content_markdown INTO v_existing_lesson
  FROM public.lessons
  WHERE chapter_id = v_chapter_id AND (slug = v_lesson_slug OR order_index = 3);
  IF FOUND THEN
    IF v_existing_lesson.slug <> v_lesson_slug OR v_existing_lesson.title <> v_lesson_title OR v_existing_lesson.order_index <> 3 OR v_existing_lesson.content_markdown <> v_lesson_content THEN
      RAISE EXCEPTION 'Conflit de contenu sur la leçon % (chapitre 16).', v_lesson_slug;
    END IF;
  ELSE
    INSERT INTO public.lessons (chapter_id, slug, title, content_markdown, key_formulas, order_index, is_published, archived_at)
    VALUES (v_chapter_id, v_lesson_slug, v_lesson_title, v_lesson_content, v_lesson_formulas, 3, false, NULL);
  END IF;

  v_ex_title := 'Moyenne et médiane';
  v_ex_prompt := 'Notes de 7 élèves : 8, 12, 10, 15, 12, 9, 11. Calculer la moyenne, le mode et la médiane.';
  v_ex_diff := 'easy';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 1 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 16).', 1;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 1, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Moyenne 11, mode 12, médiane 11.';
  v_sol_steps := '**Données utiles** : 7 notes.

**Méthode** : Définitions.

1. Somme : 77.

2. Moyenne : 77/7=11.

3. Série ordonnée : 8,9,10,11,12,12,15.

4. La 4e valeur est 11 ; 12 apparaît deux fois.

**Conclusion** : Moyenne 11, mode 12, médiane 11.';
  v_sol_rubric := '{"original_difficulty":"application_directe","useful_data":"7 notes.","method":"Définitions.","steps":["Somme : 77.","Moyenne : 77/7=11.","Série ordonnée : 8,9,10,11,12,12,15.","La 4e valeur est 11 ; 12 apparaît deux fois."],"conclusion":"Moyenne 11, mode 12, médiane 11."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 16).', 1;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

  v_ex_title := 'Tailles regroupées';
  v_ex_prompt := 'Tailles (cm) de 20 élèves : [140;150[ : 4 ; [150;160[ : 10 ; [160;170[ : 6. Estimer la moyenne, donner la classe modale et le pourcentage d''élèves de moins de 160 cm.';
  v_ex_diff := 'medium';
  SELECT id, title, prompt_markdown, difficulty INTO v_existing_exercise
  FROM public.exercises
  WHERE chapter_id = v_chapter_id AND order_index = 2 AND archived_at IS NULL;
  IF FOUND THEN
    IF v_existing_exercise.title <> v_ex_title OR v_existing_exercise.prompt_markdown <> v_ex_prompt OR v_existing_exercise.difficulty <> v_ex_diff THEN
      RAISE EXCEPTION 'Conflit de contenu sur l''exercice % (chapitre 16).', 2;
    END IF;
    v_exercise_id := v_existing_exercise.id;
  ELSE
    INSERT INTO public.exercises (chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, order_index, is_published, archived_at)
    VALUES (v_chapter_id, NULL, v_ex_title, v_ex_prompt, 'free_text', v_ex_diff, 2, false, NULL)
    RETURNING id INTO v_exercise_id;
  END IF;
  v_sol_expected := 'Moyenne estimée 156 cm ; classe modale [150;160[ ; 70 %.';
  v_sol_steps := '**Données utiles** : Effectifs 4, 10, 6.

**Méthode** : Centres de classes.

1. Centres : 145, 155, 165.

2. Somme : 580+1550+990=3120.

3. Moyenne : 3120/20=156.

4. Moins de 160 cm : 14/20=70 %.

**Conclusion** : Moyenne estimée 156 cm ; classe modale [150;160[ ; 70 %.';
  v_sol_rubric := '{"original_difficulty":"application_et_raisonnement","useful_data":"Effectifs 4, 10, 6.","method":"Centres de classes.","steps":["Centres : 145, 155, 165.","Somme : 580+1550+990=3120.","Moyenne : 3120/20=156.","Moins de 160 cm : 14/20=70 %."],"conclusion":"Moyenne estimée 156 cm ; classe modale [150;160[ ; 70 %."}'::jsonb;
  SELECT id, expected_answer, solution_steps_markdown INTO v_existing_solution
  FROM public.exercise_solutions
  WHERE exercise_id = v_exercise_id;
  IF FOUND THEN
    IF v_existing_solution.expected_answer <> v_sol_expected OR v_existing_solution.solution_steps_markdown <> v_sol_steps THEN
      RAISE EXCEPTION 'Conflit de contenu sur le corrigé de l''exercice % (chapitre 16).', 2;
    END IF;
  ELSE
    INSERT INTO public.exercise_solutions (exercise_id, correct_option_id, expected_answer, solution_steps_markdown, grading_rubric)
    VALUES (v_exercise_id, NULL, v_sol_expected, v_sol_steps, v_sol_rubric);
  END IF;

END;
$$;

COMMIT;
