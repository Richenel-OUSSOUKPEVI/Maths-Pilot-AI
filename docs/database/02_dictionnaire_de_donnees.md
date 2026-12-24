# Sprint 3 (Étape 2) — Dictionnaire de données PostgreSQL (14 tables)

Toutes les tables utilisent des clés primaires `uuid` (`DEFAULT gen_random_uuid()`, sauf `profiles.id` lié à `auth.users.id`) et des horodatages `timestamptz` (`DEFAULT now()`).

---

## 1. `school_levels`
- **Rôle** : Référentiel des niveaux scolaires du secondaire (`6e`, `5e`, `4e`, `3e`, `Seconde`, `Première`, `Terminale`). Seule `3e` a `is_active = true` au lancement.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `code` : `text` | `UNIQUE` | `NOT NULL`
  - `name` : `text` | `NOT NULL`
  - `cycle` : `text` | `NOT NULL` | `CHECK (cycle IN ('college', 'lycee'))`
  - `display_order` : `integer` | `UNIQUE` | `NOT NULL` | `CHECK (display_order >= 1)`
  - `is_active` : `boolean` | `NOT NULL` | `DEFAULT false`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Index** : `UNIQUE (code)`, `UNIQUE (display_order)`, index sur `(is_active, display_order)`.

---

## 2. `subjects`
- **Rôle** : Référentiel transversal des disciplines scolaires (indépendant du niveau).
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `slug` : `text` | `UNIQUE` | `NOT NULL`
  - `name` : `text` | `NOT NULL`
  - `description` : `text` | `NULL`
  - `display_order` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (display_order >= 0)`
  - `is_active` : `boolean` | `NOT NULL` | `DEFAULT true`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Index** : `UNIQUE (slug)`, index sur `(is_active, display_order)`.

---

## 3. `level_subjects`
- **Rôle** : Table associative matérialisant le programme d'une matière pour un niveau scolaire donné.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `school_level_id` : `uuid` | FK → `school_levels(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `subject_id` : `uuid` | FK → `subjects(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `curriculum_label` : `text` | `NULL`
  - `display_order` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (display_order >= 0)`
  - `is_active` : `boolean` | `NOT NULL` | `DEFAULT false`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `UNIQUE (school_level_id, subject_id)`, index sur `(school_level_id, is_active, display_order)`.

---

## 4. `profiles`
- **Rôle** : Profil utilisateur (`1:1` avec `auth.users`). `school_level_id` reste `NULL` tant que l'élève n'a pas finalisé son profil.
- **Colonnes** :
  - `id` : `uuid` | PK, FK → `auth.users(id)` (`ON DELETE CASCADE ON UPDATE CASCADE`) | `NOT NULL`
  - `school_level_id` : `uuid` | FK → `school_levels(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NULL` *(obligatoire pour accéder aux contenus pédagogiques ; aucun niveau attribué automatiquement)*
  - `school_year` : `text` | `NULL` | `CHECK (school_year IS NULL OR school_year ~ '^[0-9]{4}-[0-9]{4}$')`
  - `first_name` : `text` | `NOT NULL`
  - `last_name` : `text` | `NULL`
  - `display_name` : `text` | `NULL`
  - `country` : `text` | `NOT NULL` | `DEFAULT 'Bénin'`
  - `school_name` : `text` | `NULL`
  - `preferred_language` : `text` | `NOT NULL` | `DEFAULT 'fr'`
  - `preferred_tutor_mode` : `text` | `NOT NULL` | `DEFAULT 'text'` | `CHECK (preferred_tutor_mode IN ('text', 'voice', 'hybrid'))`
  - `daily_goal_minutes` : `integer` | `NOT NULL` | `DEFAULT 15` | `CHECK (daily_goal_minutes BETWEEN 5 AND 180)`
  - `role` : `text` | `NOT NULL` | `DEFAULT 'student'` | `CHECK (role IN ('student', 'teacher', 'admin'))` *(modification vers `teacher`/`admin` réservée au serveur)*
  - `current_streak_days` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (current_streak_days >= 0)`
  - `last_activity_date` : `date` | `NULL`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Index** : PK sur `id`, index sur `(school_level_id, school_year)`, index sur `(role)`.

---

## 5. `chapters`
- **Rôle** : Chapitres d'une association matière-niveau (`level_subjects`), avec archivage logique.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `level_subject_id` : `uuid` | FK → `level_subjects(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `slug` : `text` | `NOT NULL`
  - `title` : `text` | `NOT NULL`
  - `domain` : `text` | `NOT NULL` | `CHECK (char_length(trim(domain)) > 0)` *(ex. `Algèbre`, `Mécanique`, `Grammaire`…)*
  - `summary` : `text` | `NOT NULL`
  - `symbol` : `text` | `NOT NULL` | `DEFAULT 'π'`
  - `difficulty` : `text` | `NOT NULL` | `DEFAULT 'medium'` | `CHECK (difficulty IN ('easy', 'medium', 'hard'))`
  - `order_index` : `integer` | `NOT NULL` | `CHECK (order_index >= 0)`
  - `estimated_minutes` : `integer` | `NOT NULL` | `DEFAULT 20` | `CHECK (estimated_minutes > 0)`
  - `is_published` : `boolean` | `NOT NULL` | `DEFAULT false`
  - `archived_at` : `timestamptz` | `NULL` *(suppression logique)*
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `UNIQUE (level_subject_id, slug)`, `UNIQUE (level_subject_id, order_index)`, index sur `(level_subject_id, is_published, archived_at)`.

---

## 6. `lessons`
- **Rôle** : Fiches de cours et formules clés associées à un chapitre, avec archivage logique.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `chapter_id` : `uuid` | FK → `chapters(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `slug` : `text` | `NOT NULL`
  - `title` : `text` | `NOT NULL`
  - `content_markdown` : `text` | `NOT NULL`
  - `key_formulas` : `jsonb` | `NOT NULL` | `DEFAULT '[]'::jsonb`
  - `order_index` : `integer` | `NOT NULL` | `CHECK (order_index >= 0)`
  - `estimated_minutes` : `integer` | `NOT NULL` | `DEFAULT 10` | `CHECK (estimated_minutes > 0)`
  - `is_published` : `boolean` | `NOT NULL` | `DEFAULT false`
  - `archived_at` : `timestamptz` | `NULL` *(suppression logique)*
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `UNIQUE (id, chapter_id)` *(support de la FK composite sur `exercises`)*, `UNIQUE (chapter_id, slug)`, `UNIQUE (chapter_id, order_index)`, index sur `(chapter_id, is_published, archived_at)`.

---

## 7. `exercises`
- **Rôle** : Énoncés d'exercices (QCM, réponse libre, numérique ou hybride), avec cohérence garantie envers `chapters` et `lessons`.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `chapter_id` : `uuid` | FK → `chapters(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `lesson_id` : `uuid` | `NULL`
  - `title` : `text` | `NOT NULL`
  - `prompt_markdown` : `text` | `NOT NULL`
  - `exercise_type` : `text` | `NOT NULL` | `CHECK (exercise_type IN ('mcq', 'free_text', 'numeric', 'hybrid'))`
  - `difficulty` : `text` | `NOT NULL` | `DEFAULT 'medium'` | `CHECK (difficulty IN ('easy', 'medium', 'hard'))`
  - `points` : `integer` | `NOT NULL` | `DEFAULT 10` | `CHECK (points > 0)`
  - `hints` : `jsonb` | `NOT NULL` | `DEFAULT '[]'::jsonb`
  - `order_index` : `integer` | `NOT NULL` | `CHECK (order_index >= 0)`
  - `is_published` : `boolean` | `NOT NULL` | `DEFAULT false` *(publication conditionnée à l'existence de `exercise_solutions` si correction requise)*
  - `archived_at` : `timestamptz` | `NULL` *(suppression logique)*
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** :
  - `FOREIGN KEY (lesson_id, chapter_id) REFERENCES lessons(id, chapter_id) ON DELETE SET NULL (lesson_id) ON UPDATE CASCADE` *(garantit que `lesson_id` appartient au même `chapter_id` lorsqu'il est renseigné)*.
  - Index sur `(chapter_id, is_published, archived_at, order_index)`, `(lesson_id)`.

---

## 8. `exercise_options`
- **Rôle** : Choix de réponses proposés à l'élève pour les exercices QCM (sans indicateur de bonne réponse).
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `exercise_id` : `uuid` | FK → `exercises(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `option_label` : `text` | `NOT NULL`
  - `option_text` : `text` | `NOT NULL`
  - `order_index` : `integer` | `NOT NULL` | `CHECK (order_index >= 0)`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `UNIQUE (id, exercise_id)` *(support des FK composites)*, `UNIQUE (exercise_id, option_label)`, index sur `(exercise_id, order_index)`.

---

## 9. `exercise_solutions`
- **Rôle** : Corrections officielles (`1 : 0..1` avec `exercises`), strictement isolées des élèves par RLS.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `exercise_id` : `uuid` | `UNIQUE` | FK → `exercises(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `correct_option_id` : `uuid` | `NULL`
  - `expected_answer` : `text` | `NULL`
  - `accepted_variants` : `jsonb` | `NOT NULL` | `DEFAULT '[]'::jsonb`
  - `solution_steps_markdown` : `text` | `NOT NULL`
  - `grading_rubric` : `jsonb` | `NOT NULL` | `DEFAULT '{}'::jsonb`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** :
  - `UNIQUE (exercise_id)`
  - `FOREIGN KEY (correct_option_id, exercise_id) REFERENCES exercise_options(id, exercise_id) ON DELETE RESTRICT ON UPDATE CASCADE` *(garantit que l'option correcte appartient à `exercise_id`)*.
  - `CHECK (correct_option_id IS NOT NULL OR expected_answer IS NOT NULL)`

---

## 10. `lesson_progress`
- **Rôle** : État d'avancement d'un élève sur une leçon donnée (historique préservé).
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `student_id` : `uuid` | FK → `profiles(id)` (`ON DELETE CASCADE ON UPDATE CASCADE`) | `NOT NULL`
  - `lesson_id` : `uuid` | FK → `lessons(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `status` : `text` | `NOT NULL` | `DEFAULT 'not_started'` | `CHECK (status IN ('not_started', 'in_progress', 'completed'))`
  - `progress_percent` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (progress_percent BETWEEN 0 AND 100)`
  - `time_spent_seconds` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (time_spent_seconds >= 0)`
  - `started_at` : `timestamptz` | `NULL`
  - `completed_at` : `timestamptz` | `NULL`
  - `last_accessed_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `UNIQUE (student_id, lesson_id)`, index sur `(student_id, status)`.

---

## 11. `exercise_attempts`
- **Rôle** : Historique complet des tentatives successives d'un élève sur un exercice.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `student_id` : `uuid` | FK → `profiles(id)` (`ON DELETE CASCADE ON UPDATE CASCADE`) | `NOT NULL`
  - `exercise_id` : `uuid` | FK → `exercises(id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`) | `NOT NULL`
  - `session_id` : `uuid` | FK → `learning_sessions(id)` (`ON DELETE SET NULL ON UPDATE CASCADE`) | `NULL`
  - `attempt_number` : `integer` | `NOT NULL` | `CHECK (attempt_number >= 1)`
  - `selected_option_id` : `uuid` | `NULL`
  - `submitted_answer` : `text` | `NULL`
  - `answer_metadata` : `jsonb` | `NOT NULL` | `DEFAULT '{}'::jsonb`
  - `is_correct` : `boolean` | `NULL`
  - `score` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (score >= 0)`
  - `feedback` : `text` | `NULL`
  - `duration_seconds` : `integer` | `NULL` | `CHECK (duration_seconds IS NULL OR duration_seconds >= 0)`
  - `submitted_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** :
  - `UNIQUE (student_id, exercise_id, attempt_number)`
  - `FOREIGN KEY (selected_option_id, exercise_id) REFERENCES exercise_options(id, exercise_id) ON DELETE RESTRICT ON UPDATE CASCADE` *(garantit que l'option sélectionnée appartient à `exercise_id`)*.
  - Index sur `(student_id, submitted_at DESC)`.

---

## 12. `learning_sessions`
- **Rôle** : Journal des sessions de travail (durée, modalité, objectif quotidien et série).
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `student_id` : `uuid` | FK → `profiles(id)` (`ON DELETE CASCADE ON UPDATE CASCADE`) | `NOT NULL`
  - `chapter_id` : `uuid` | FK → `chapters(id)` (`ON DELETE SET NULL ON UPDATE CASCADE`) | `NULL`
  - `session_type` : `text` | `NOT NULL` | `CHECK (session_type IN ('lesson', 'exercise', 'tutor', 'mixed'))`
  - `interaction_mode` : `text` | `NOT NULL` | `DEFAULT 'text'` | `CHECK (interaction_mode IN ('text', 'voice', 'hybrid'))`
  - `started_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `ended_at` : `timestamptz` | `NULL`
  - `duration_seconds` : `integer` | `NOT NULL` | `DEFAULT 0` | `CHECK (duration_seconds >= 0)`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `CHECK (ended_at IS NULL OR ended_at >= started_at)`, index sur `(student_id, started_at DESC)`.

---

## 13. `tutor_conversations`
- **Rôle** : Fils de discussion entre un élève et le tuteur IA, contextualisés sur le programme.
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `student_id` : `uuid` | FK → `profiles(id)` (`ON DELETE CASCADE ON UPDATE CASCADE`) | `NOT NULL`
  - `chapter_id` : `uuid` | FK → `chapters(id)` (`ON DELETE SET NULL ON UPDATE CASCADE`) | `NULL`
  - `lesson_id` : `uuid` | FK → `lessons(id)` (`ON DELETE SET NULL ON UPDATE CASCADE`) | `NULL`
  - `exercise_id` : `uuid` | FK → `exercises(id)` (`ON DELETE SET NULL ON UPDATE CASCADE`) | `NULL`
  - `title` : `text` | `NOT NULL` | `DEFAULT 'Nouvelle discussion'`
  - `mode` : `text` | `NOT NULL` | `DEFAULT 'text'` | `CHECK (mode IN ('text', 'voice', 'hybrid'))`
  - `status` : `text` | `NOT NULL` | `DEFAULT 'active'` | `CHECK (status IN ('active', 'archived', 'resolved'))`
  - `context_summary` : `jsonb` | `NOT NULL` | `DEFAULT '{}'::jsonb`
  - `last_message_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
  - `updated_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Index** : `(student_id, status, last_message_at DESC)`.

---

## 14. `tutor_messages`
- **Rôle** : Messages individuels d'une conversation IA (texte, audio privé, image/hybride privé et formules LaTeX).
- **Colonnes** :
  - `id` : `uuid` | PK | `DEFAULT gen_random_uuid()` | `NOT NULL`
  - `conversation_id` : `uuid` | FK → `tutor_conversations(id)` (`ON DELETE CASCADE ON UPDATE CASCADE`) | `NOT NULL`
  - `sender` : `text` | `NOT NULL` | `CHECK (sender IN ('student', 'tutor', 'system'))`
  - `modality` : `text` | `NOT NULL` | `DEFAULT 'text'` | `CHECK (modality IN ('text', 'voice', 'image', 'hybrid'))`
  - `content_text` : `text` | `NULL`
  - `formula_latex` : `text` | `NULL`
  - `audio_url` : `text` | `NULL` *(chemin objet dans un bucket privé Supabase Storage, accès par URL signée)*
  - `audio_duration_ms` : `integer` | `NULL` | `CHECK (audio_duration_ms IS NULL OR audio_duration_ms >= 0)`
  - `attachment_url` : `text` | `NULL` *(chemin objet dans un bucket privé Supabase Storage, accès par URL signée)*
  - `ai_metadata` : `jsonb` | `NOT NULL` | `DEFAULT '{}'::jsonb`
  - `sequence_number` : `integer` | `NOT NULL` | `CHECK (sequence_number >= 1)`
  - `created_at` : `timestamptz` | `NOT NULL` | `DEFAULT now()`
- **Contraintes & Index** : `UNIQUE (conversation_id, sequence_number)`, `CHECK (content_text IS NOT NULL OR audio_url IS NOT NULL OR attachment_url IS NOT NULL)`, index sur `(conversation_id, sequence_number)`.
