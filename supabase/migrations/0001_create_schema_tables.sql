-- =============================================================================
-- Sprint 3 (Étape 3) : Création des 14 tables PostgreSQL de MathsPilot AI
-- Références : docs/database/01..03
-- =============================================================================

-- 1. Référentiel des niveaux scolaires
CREATE TABLE IF NOT EXISTS public.school_levels (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  cycle text NOT NULL CHECK (cycle IN ('college', 'lycee')),
  display_order integer NOT NULL UNIQUE CHECK (display_order >= 1),
  is_active boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_school_levels_active_order
  ON public.school_levels (is_active, display_order);

-- 2. Référentiel transversal des disciplines
CREATE TABLE IF NOT EXISTS public.subjects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text NOT NULL UNIQUE,
  name text NOT NULL,
  description text NULL,
  display_order integer NOT NULL DEFAULT 0 CHECK (display_order >= 0),
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_subjects_active_order
  ON public.subjects (is_active, display_order);

-- 3. Association niveau scolaire <-> discipline
CREATE TABLE IF NOT EXISTS public.level_subjects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  school_level_id uuid NOT NULL REFERENCES public.school_levels(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  curriculum_label text NULL,
  display_order integer NOT NULL DEFAULT 0 CHECK (display_order >= 0),
  is_active boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (school_level_id, subject_id)
);

CREATE INDEX IF NOT EXISTS idx_level_subjects_level_active_order
  ON public.level_subjects (school_level_id, is_active, display_order);

-- 4. Profils utilisateurs (1:1 avec auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  school_level_id uuid NULL REFERENCES public.school_levels(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  school_year text NULL CHECK (school_year IS NULL OR school_year ~ '^[0-9]{4}-[0-9]{4}$'),
  first_name text NOT NULL,
  last_name text NULL,
  display_name text NULL,
  country text NOT NULL DEFAULT 'Bénin',
  school_name text NULL,
  preferred_language text NOT NULL DEFAULT 'fr',
  preferred_tutor_mode text NOT NULL DEFAULT 'text' CHECK (preferred_tutor_mode IN ('text', 'voice', 'hybrid')),
  daily_goal_minutes integer NOT NULL DEFAULT 15 CHECK (daily_goal_minutes BETWEEN 5 AND 180),
  role text NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'teacher', 'admin')),
  current_streak_days integer NOT NULL DEFAULT 0 CHECK (current_streak_days >= 0),
  last_activity_date date NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_profiles_school_level_year
  ON public.profiles (school_level_id, school_year);

CREATE INDEX IF NOT EXISTS idx_profiles_role
  ON public.profiles (role);

-- 5. Chapitres du programme rattachés à level_subjects
CREATE TABLE IF NOT EXISTS public.chapters (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  level_subject_id uuid NOT NULL REFERENCES public.level_subjects(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  slug text NOT NULL,
  title text NOT NULL,
  domain text NOT NULL CHECK (char_length(trim(domain)) > 0),
  summary text NOT NULL,
  symbol text NOT NULL DEFAULT 'π',
  difficulty text NOT NULL DEFAULT 'medium' CHECK (difficulty IN ('easy', 'medium', 'hard')),
  order_index integer NOT NULL CHECK (order_index >= 0),
  estimated_minutes integer NOT NULL DEFAULT 20 CHECK (estimated_minutes > 0),
  is_published boolean NOT NULL DEFAULT false,
  archived_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (level_subject_id, slug),
  UNIQUE (level_subject_id, order_index)
);

CREATE INDEX IF NOT EXISTS idx_chapters_level_subject_pub
  ON public.chapters (level_subject_id, is_published, archived_at);

-- 6. Leçons associées à un chapitre
CREATE TABLE IF NOT EXISTS public.lessons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chapter_id uuid NOT NULL REFERENCES public.chapters(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  slug text NOT NULL,
  title text NOT NULL,
  content_markdown text NOT NULL,
  key_formulas jsonb NOT NULL DEFAULT '[]'::jsonb,
  order_index integer NOT NULL CHECK (order_index >= 0),
  estimated_minutes integer NOT NULL DEFAULT 10 CHECK (estimated_minutes > 0),
  is_published boolean NOT NULL DEFAULT false,
  archived_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, chapter_id),
  UNIQUE (chapter_id, slug),
  UNIQUE (chapter_id, order_index)
);

CREATE INDEX IF NOT EXISTS idx_lessons_chapter_pub
  ON public.lessons (chapter_id, is_published, archived_at);

-- 7. Exercices (avec contrainte composite garantissant la cohérence leçon-chapitre)
CREATE TABLE IF NOT EXISTS public.exercises (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chapter_id uuid NOT NULL REFERENCES public.chapters(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  lesson_id uuid NULL,
  title text NOT NULL,
  prompt_markdown text NOT NULL,
  exercise_type text NOT NULL CHECK (exercise_type IN ('mcq', 'free_text', 'numeric', 'hybrid')),
  difficulty text NOT NULL DEFAULT 'medium' CHECK (difficulty IN ('easy', 'medium', 'hard')),
  points integer NOT NULL DEFAULT 10 CHECK (points > 0),
  hints jsonb NOT NULL DEFAULT '[]'::jsonb,
  order_index integer NOT NULL CHECK (order_index >= 0),
  is_published boolean NOT NULL DEFAULT false,
  archived_at timestamptz NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT fk_exercises_lesson_same_chapter
    FOREIGN KEY (lesson_id, chapter_id)
    REFERENCES public.lessons(id, chapter_id)
    ON DELETE SET NULL (lesson_id)
    ON UPDATE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_exercises_chapter_pub_order
  ON public.exercises (chapter_id, is_published, archived_at, order_index);

CREATE INDEX IF NOT EXISTS idx_exercises_lesson_id
  ON public.exercises (lesson_id);

-- 8. Options QCM visibles par l'élève (sans indicateur de vérité)
CREATE TABLE IF NOT EXISTS public.exercise_options (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  exercise_id uuid NOT NULL REFERENCES public.exercises(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  option_label text NOT NULL,
  option_text text NOT NULL,
  order_index integer NOT NULL CHECK (order_index >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, exercise_id),
  UNIQUE (exercise_id, option_label)
);

CREATE INDEX IF NOT EXISTS idx_exercise_options_exercise_order
  ON public.exercise_options (exercise_id, order_index);

-- 9. Corrections officielles (1:0..1 avec exercises, avec contrainte composite option-exercice)
CREATE TABLE IF NOT EXISTS public.exercise_solutions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  exercise_id uuid NOT NULL UNIQUE REFERENCES public.exercises(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  correct_option_id uuid NULL,
  expected_answer text NULL,
  accepted_variants jsonb NOT NULL DEFAULT '[]'::jsonb,
  solution_steps_markdown text NOT NULL,
  grading_rubric jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT fk_exercise_solutions_option_same_exercise
    FOREIGN KEY (correct_option_id, exercise_id)
    REFERENCES public.exercise_options(id, exercise_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CHECK (correct_option_id IS NOT NULL OR expected_answer IS NOT NULL)
);

-- 10. Sessions d'apprentissage
CREATE TABLE IF NOT EXISTS public.learning_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
  chapter_id uuid NULL REFERENCES public.chapters(id) ON DELETE SET NULL ON UPDATE CASCADE,
  session_type text NOT NULL CHECK (session_type IN ('lesson', 'exercise', 'tutor', 'mixed')),
  interaction_mode text NOT NULL DEFAULT 'text' CHECK (interaction_mode IN ('text', 'voice', 'hybrid')),
  started_at timestamptz NOT NULL DEFAULT now(),
  ended_at timestamptz NULL,
  duration_seconds integer NOT NULL DEFAULT 0 CHECK (duration_seconds >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ended_at IS NULL OR ended_at >= started_at)
);

CREATE INDEX IF NOT EXISTS idx_learning_sessions_student_started
  ON public.learning_sessions (student_id, started_at DESC);

-- 11. Progression par leçon
CREATE TABLE IF NOT EXISTS public.lesson_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
  lesson_id uuid NOT NULL REFERENCES public.lessons(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  status text NOT NULL DEFAULT 'not_started' CHECK (status IN ('not_started', 'in_progress', 'completed')),
  progress_percent integer NOT NULL DEFAULT 0 CHECK (progress_percent BETWEEN 0 AND 100),
  time_spent_seconds integer NOT NULL DEFAULT 0 CHECK (time_spent_seconds >= 0),
  started_at timestamptz NULL,
  completed_at timestamptz NULL,
  last_accessed_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (student_id, lesson_id)
);

CREATE INDEX IF NOT EXISTS idx_lesson_progress_student_status
  ON public.lesson_progress (student_id, status);

-- 12. Tentatives successives sur les exercices
CREATE TABLE IF NOT EXISTS public.exercise_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
  exercise_id uuid NOT NULL REFERENCES public.exercises(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  session_id uuid NULL REFERENCES public.learning_sessions(id) ON DELETE SET NULL ON UPDATE CASCADE,
  attempt_number integer NOT NULL CHECK (attempt_number >= 1),
  selected_option_id uuid NULL,
  submitted_answer text NULL,
  answer_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_correct boolean NULL,
  score integer NOT NULL DEFAULT 0 CHECK (score >= 0),
  feedback text NULL,
  duration_seconds integer NULL CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
  submitted_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (student_id, exercise_id, attempt_number),
  CONSTRAINT fk_exercise_attempts_option_same_exercise
    FOREIGN KEY (selected_option_id, exercise_id)
    REFERENCES public.exercise_options(id, exercise_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_exercise_attempts_student_submitted
  ON public.exercise_attempts (student_id, submitted_at DESC);

-- 13. Conversations avec le tuteur IA
CREATE TABLE IF NOT EXISTS public.tutor_conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE ON UPDATE CASCADE,
  chapter_id uuid NULL REFERENCES public.chapters(id) ON DELETE SET NULL ON UPDATE CASCADE,
  lesson_id uuid NULL REFERENCES public.lessons(id) ON DELETE SET NULL ON UPDATE CASCADE,
  exercise_id uuid NULL REFERENCES public.exercises(id) ON DELETE SET NULL ON UPDATE CASCADE,
  title text NOT NULL DEFAULT 'Nouvelle discussion',
  mode text NOT NULL DEFAULT 'text' CHECK (mode IN ('text', 'voice', 'hybrid')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'archived', 'resolved')),
  context_summary jsonb NOT NULL DEFAULT '{}'::jsonb,
  last_message_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_tutor_conversations_student_status_last
  ON public.tutor_conversations (student_id, status, last_message_at DESC);

-- 14. Messages des conversations IA
CREATE TABLE IF NOT EXISTS public.tutor_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid NOT NULL REFERENCES public.tutor_conversations(id) ON DELETE CASCADE ON UPDATE CASCADE,
  sender text NOT NULL CHECK (sender IN ('student', 'tutor', 'system')),
  modality text NOT NULL DEFAULT 'text' CHECK (modality IN ('text', 'voice', 'image', 'hybrid')),
  content_text text NULL,
  formula_latex text NULL,
  audio_url text NULL,
  audio_duration_ms integer NULL CHECK (audio_duration_ms IS NULL OR audio_duration_ms >= 0),
  attachment_url text NULL,
  ai_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  sequence_number integer NOT NULL CHECK (sequence_number >= 1),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (conversation_id, sequence_number),
  CHECK (content_text IS NOT NULL OR audio_url IS NOT NULL OR attachment_url IS NOT NULL)
);

CREATE INDEX IF NOT EXISTS idx_tutor_messages_conversation_seq
  ON public.tutor_messages (conversation_id, sequence_number);

-- Activation de la sécurité au niveau des lignes (RLS) sur les 14 tables.
-- Sans politique associée à ce stade, tout accès via anon/authenticated est bloqué
-- par défaut ; les politiques RLS détaillées seront ajoutées à l'Étape 8.
ALTER TABLE public.school_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.level_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chapters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_solutions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tutor_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tutor_messages ENABLE ROW LEVEL SECURITY;

-- Privilèges restrictifs temporaires avant mise en place des politiques RLS (Étape 8)
REVOKE ALL ON TABLE
  public.school_levels,
  public.subjects,
  public.level_subjects,
  public.profiles,
  public.chapters,
  public.lessons,
  public.exercises,
  public.exercise_options,
  public.exercise_solutions,
  public.learning_sessions,
  public.lesson_progress,
  public.exercise_attempts,
  public.tutor_conversations,
  public.tutor_messages
FROM anon, authenticated;
