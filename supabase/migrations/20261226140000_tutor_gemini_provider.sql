-- Sprint 4 : met a jour les metadonnees du fournisseur pour Gemini.
BEGIN;

CREATE OR REPLACE FUNCTION public.append_tutor_assistant_message(
  p_conversation_id uuid,
  p_user_id uuid,
  p_student_message_id uuid,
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
  v_owner_id uuid;
  v_role text;
  v_content text;
  v_sequence_number integer;
  v_existing_id uuid;
  v_student_sequence integer;
  v_tutor_message_id uuid;
BEGIN
  IF p_user_id IS NULL THEN
    RAISE EXCEPTION 'Utilisateur requis.';
  END IF;

  v_content := NULLIF(btrim(p_content_text), '');
  IF v_content IS NULL THEN
    RAISE EXCEPTION 'La reponse du tuteur ne peut pas etre vide.';
  END IF;
  IF char_length(v_content) > 12000 THEN
    RAISE EXCEPTION 'La reponse du tuteur dépasse la longueur maximale autorisée.';
  END IF;

  SELECT c.student_id
  INTO v_owner_id
  FROM public.tutor_conversations AS c
  WHERE c.id = p_conversation_id
  FOR UPDATE;

  IF NOT FOUND OR v_owner_id IS DISTINCT FROM p_user_id THEN
    RAISE EXCEPTION 'Conversation introuvable ou inaccessible.';
  END IF;

  SELECT p.role
  INTO v_role
  FROM public.profiles AS p
  WHERE p.id = p_user_id;

  IF v_role IS DISTINCT FROM 'student' THEN
    RAISE EXCEPTION 'Un profil élève est requis.';
  END IF;

  SELECT m.sequence_number
  INTO v_student_sequence
  FROM public.tutor_messages AS m
  WHERE m.id = p_student_message_id
    AND m.conversation_id = p_conversation_id
    AND m.sender = 'student';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Message élève introuvable pour cette conversation.';
  END IF;

  SELECT m.id
  INTO v_existing_id
  FROM public.tutor_messages AS m
  WHERE m.conversation_id = p_conversation_id
    AND m.sender = 'tutor'
    AND m.ai_metadata ->> 'student_message_id' = p_student_message_id::text
  LIMIT 1;

  IF v_existing_id IS NOT NULL THEN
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
    WHERE m.id = v_existing_id;
    RETURN;
  END IF;

  SELECT COALESCE(MAX(m.sequence_number), v_student_sequence) + 1
  INTO v_sequence_number
  FROM public.tutor_messages AS m
  WHERE m.conversation_id = p_conversation_id;

  INSERT INTO public.tutor_messages AS inserted_message (
    conversation_id,
    sender,
    modality,
    content_text,
    ai_metadata,
    sequence_number
  )
  VALUES (
    p_conversation_id,
    'tutor',
    'text',
    v_content,
    jsonb_build_object(
      'student_message_id',
      p_student_message_id::text,
      'provider',
      'gemini'
    ),
    v_sequence_number
  )
  RETURNING inserted_message.id INTO v_tutor_message_id;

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
  WHERE m.id = v_tutor_message_id;
END;
$$;

REVOKE ALL ON FUNCTION public.append_tutor_assistant_message(uuid, uuid, uuid, text)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.append_tutor_assistant_message(uuid, uuid, uuid, text)
  TO service_role;

COMMIT;
