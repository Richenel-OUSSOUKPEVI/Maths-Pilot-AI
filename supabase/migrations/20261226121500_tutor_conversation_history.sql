-- Sprint 3, etape 7 : historique prive des conversations du tuteur.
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
        ('tutor_conversations'::name),
        ('tutor_messages'::name)
    ) AS target(table_name)
    LEFT JOIN pg_class AS c
      ON c.relnamespace = 'public'::regnamespace
      AND c.relname = target.table_name
    WHERE c.oid IS NULL OR NOT c.relrowsecurity
  ) THEN
    RAISE EXCEPTION
      'Les tables profiles, tutor_conversations et tutor_messages doivent exister avec RLS active.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'profiles'
      AND policyname = 'step5_profiles_select_own'
      AND cmd = 'SELECT'
      AND permissive = 'PERMISSIVE'
      AND roles @> ARRAY['authenticated']::name[]
  ) THEN
    RAISE EXCEPTION
      'Appliquer ou vérifier la politique step5_profiles_select_own avant la migration du tuteur.';
  END IF;

  SELECT string_agg(policyname, ', ')
  INTO unexpected_policies
  FROM pg_policies
  WHERE schemaname = 'public'
    AND tablename = 'profiles'
    AND policyname <> 'step5_profiles_select_own'
    AND cmd IN ('SELECT', 'ALL')
    AND permissive = 'PERMISSIVE'
    AND (
      roles @> ARRAY['authenticated']::name[]
      OR roles @> ARRAY['public']::name[]
    );

  IF unexpected_policies IS NOT NULL THEN
    RAISE EXCEPTION
      'Examiner les politiques permissives de lecture des profils : %',
      unexpected_policies;
  END IF;

  IF EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND (
        (tablename = 'tutor_conversations' AND policyname = 'step7_tutor_conversations_select_own')
        OR (tablename = 'tutor_conversations' AND policyname = 'step7_tutor_conversations_insert_own')
        OR (tablename = 'tutor_messages' AND policyname = 'step7_tutor_messages_select_own')
      )
      AND (
        (policyname = 'step7_tutor_conversations_insert_own' AND cmd <> 'INSERT')
        OR (policyname <> 'step7_tutor_conversations_insert_own' AND cmd <> 'SELECT')
        OR permissive <> 'PERMISSIVE'
      )
  ) THEN
    RAISE EXCEPTION
      'Une politique tutor existante a un type inattendu ; examiner sa commande et son mode.';
  END IF;

  SELECT string_agg(format('%s.%s', tablename, policyname), ', ')
  INTO unexpected_policies
  FROM pg_policies
  WHERE schemaname = 'public'
    AND tablename IN ('tutor_conversations', 'tutor_messages')
    AND policyname NOT IN (
      'step7_tutor_conversations_select_own',
      'step7_tutor_conversations_insert_own',
      'step7_tutor_messages_select_own'
    )
    AND permissive = 'PERMISSIVE'
    AND (
      roles @> ARRAY['authenticated']::name[]
      OR roles @> ARRAY['public']::name[]
    );

  IF unexpected_policies IS NOT NULL THEN
    RAISE EXCEPTION
      'Examiner les politiques permissives des conversations avant correction : %',
      unexpected_policies;
  END IF;
END;
$$;

REVOKE ALL PRIVILEGES
  ON TABLE public.tutor_conversations, public.tutor_messages
  FROM PUBLIC, anon, authenticated;

REVOKE SELECT (
  id, student_id, chapter_id, lesson_id, exercise_id, title, mode, status,
  context_summary, last_message_at, created_at, updated_at
), INSERT (
  id, student_id, chapter_id, lesson_id, exercise_id, title, mode, status,
  context_summary, last_message_at, created_at, updated_at
), UPDATE (
  id, student_id, chapter_id, lesson_id, exercise_id, title, mode, status,
  context_summary, last_message_at, created_at, updated_at
)
  ON TABLE public.tutor_conversations
  FROM PUBLIC, anon, authenticated;

REVOKE SELECT (
  id, conversation_id, sender, modality, content_text, formula_latex,
  audio_url, audio_duration_ms, attachment_url, ai_metadata, sequence_number,
  created_at
), INSERT (
  id, conversation_id, sender, modality, content_text, formula_latex,
  audio_url, audio_duration_ms, attachment_url, ai_metadata, sequence_number,
  created_at
), UPDATE (
  id, conversation_id, sender, modality, content_text, formula_latex,
  audio_url, audio_duration_ms, attachment_url, ai_metadata, sequence_number,
  created_at
)
  ON TABLE public.tutor_messages
  FROM PUBLIC, anon, authenticated;

GRANT SELECT (id, student_id, title, mode, status, last_message_at, created_at)
  ON TABLE public.tutor_conversations
  TO authenticated;

GRANT INSERT (student_id, title, mode)
  ON TABLE public.tutor_conversations
  TO authenticated;

GRANT SELECT (
  id,
  conversation_id,
  sender,
  modality,
  content_text,
  formula_latex,
  audio_url,
  attachment_url,
  sequence_number,
  created_at
)
  ON TABLE public.tutor_messages
  TO authenticated;

GRANT SELECT (id, role)
  ON TABLE public.profiles
  TO authenticated;

ALTER POLICY step5_profiles_select_own
  ON public.profiles
  TO authenticated
  USING (id = (SELECT auth.uid()));

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tutor_conversations'
      AND policyname = 'step7_tutor_conversations_select_own'
  ) THEN
    CREATE POLICY step7_tutor_conversations_select_own
      ON public.tutor_conversations
      FOR SELECT
      TO authenticated
      USING (
        student_id = (SELECT auth.uid())
        AND EXISTS (
          SELECT 1
          FROM public.profiles AS p
          WHERE p.id = (SELECT auth.uid())
            AND p.role = 'student'
        )
      );
  ELSE
    ALTER POLICY step7_tutor_conversations_select_own
      ON public.tutor_conversations
      TO authenticated
      USING (
        student_id = (SELECT auth.uid())
        AND EXISTS (
            SELECT 1
            FROM public.profiles AS p
            WHERE p.id = (SELECT auth.uid())
              AND p.role = 'student'
        )
      );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tutor_conversations'
      AND policyname = 'step7_tutor_conversations_insert_own'
  ) THEN
    CREATE POLICY step7_tutor_conversations_insert_own
      ON public.tutor_conversations
      FOR INSERT
      TO authenticated
      WITH CHECK (
        student_id = (SELECT auth.uid())
        AND EXISTS (
          SELECT 1
          FROM public.profiles AS p
          WHERE p.id = (SELECT auth.uid())
            AND p.role = 'student'
        )
      );
  ELSE
    ALTER POLICY step7_tutor_conversations_insert_own
      ON public.tutor_conversations
      TO authenticated
      WITH CHECK (
        student_id = (SELECT auth.uid())
        AND EXISTS (
            SELECT 1
            FROM public.profiles AS p
            WHERE p.id = (SELECT auth.uid())
              AND p.role = 'student'
        )
      );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tutor_messages'
      AND policyname = 'step7_tutor_messages_select_own'
  ) THEN
    CREATE POLICY step7_tutor_messages_select_own
      ON public.tutor_messages
      FOR SELECT
      TO authenticated
      USING (
        EXISTS (
          SELECT 1
          FROM public.tutor_conversations AS c
          JOIN public.profiles AS p ON p.id = c.student_id
          WHERE c.id = tutor_messages.conversation_id
            AND c.student_id = (SELECT auth.uid())
            AND p.role = 'student'
        )
      );
  ELSE
    ALTER POLICY step7_tutor_messages_select_own
      ON public.tutor_messages
      TO authenticated
      USING (
        EXISTS (
          SELECT 1
          FROM public.tutor_conversations AS c
          JOIN public.profiles AS p ON p.id = c.student_id
          WHERE c.id = tutor_messages.conversation_id
            AND c.student_id = (SELECT auth.uid())
            AND p.role = 'student'
        )
      );
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.append_tutor_student_message(
  p_conversation_id uuid,
  p_content_text text
)
RETURNS TABLE (
  id uuid,
  conversation_id uuid,
  sender text,
  modality text,
  content_text text,
  formula_latex text,
  sequence_number integer,
  created_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id uuid;
  v_owner_id uuid;
  v_role text;
  v_content text;
  v_sequence_number integer;
  v_message_id uuid;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentification requise.';
  END IF;

  SELECT p.role
  INTO v_role
  FROM public.profiles AS p
  WHERE p.id = v_user_id;

  IF v_role IS DISTINCT FROM 'student' THEN
    RAISE EXCEPTION 'Un profil élève est requis pour écrire dans le tuteur.';
  END IF;

  v_content := NULLIF(btrim(p_content_text), '');
  IF v_content IS NULL THEN
    RAISE EXCEPTION 'Le message ne peut pas être vide.';
  END IF;
  IF char_length(v_content) > 4000 THEN
    RAISE EXCEPTION 'Le message dépasse la longueur maximale autorisée.';
  END IF;

  SELECT c.student_id
  INTO v_owner_id
  FROM public.tutor_conversations AS c
  WHERE c.id = p_conversation_id
  FOR UPDATE;

  IF NOT FOUND OR v_owner_id IS DISTINCT FROM v_user_id THEN
    RAISE EXCEPTION 'Conversation introuvable ou inaccessible.';
  END IF;

  SELECT COALESCE(MAX(m.sequence_number), 0) + 1
  INTO v_sequence_number
  FROM public.tutor_messages AS m
  WHERE m.conversation_id = p_conversation_id;

  INSERT INTO public.tutor_messages AS inserted_message (
    conversation_id,
    sender,
    modality,
    content_text,
    sequence_number
  )
  VALUES (
    p_conversation_id,
    'student',
    'text',
    v_content,
    v_sequence_number
  )
  RETURNING inserted_message.id INTO v_message_id;

  UPDATE public.tutor_conversations AS c
  SET
    title = CASE
      WHEN v_sequence_number = 1 AND c.title = 'Nouvelle discussion'
        THEN left(v_content, 80)
      ELSE c.title
    END,
    last_message_at = now(),
    updated_at = now()
  WHERE c.id = p_conversation_id;

  RETURN QUERY
  SELECT
    m.id,
    m.conversation_id,
    m.sender,
    m.modality,
    m.content_text,
    m.formula_latex,
    m.sequence_number,
    m.created_at
  FROM public.tutor_messages AS m
  WHERE m.id = v_message_id;
END;
$$;

REVOKE ALL ON FUNCTION public.append_tutor_student_message(uuid, text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.append_tutor_student_message(uuid, text)
  TO authenticated;

COMMIT;
