BEGIN;

GRANT SELECT (id, student_id)
  ON TABLE public.tutor_conversations
  TO service_role;

GRANT SELECT (id, role)
  ON TABLE public.profiles
  TO service_role;

GRANT SELECT (
  id, conversation_id, sender, modality, content_text, formula_latex,
  ai_metadata, sequence_number, created_at
)
  ON TABLE public.tutor_messages
  TO service_role;

GRANT SELECT (id, title, domain, summary, is_published, archived_at)
  ON TABLE public.chapters
  TO service_role;

GRANT SELECT (chapter_id, title, content_markdown, is_published, archived_at)
  ON TABLE public.lessons
  TO service_role;

GRANT SELECT (chapter_id, title, prompt_markdown, is_published, archived_at)
  ON TABLE public.exercises
  TO service_role;

COMMIT;
