import { supabase } from '../../services/supabase/client';
import type { Database } from '../../types/database';

export type TutorConversation = Pick<
  Database['public']['Tables']['tutor_conversations']['Row'],
  'id' | 'student_id' | 'title' | 'mode' | 'status' | 'last_message_at' | 'created_at'
>;

export type TutorHistoryMessage = Pick<
  Database['public']['Tables']['tutor_messages']['Row'],
  | 'id'
  | 'conversation_id'
  | 'sender'
  | 'modality'
  | 'content_text'
  | 'formula_latex'
  | 'audio_url'
  | 'attachment_url'
  | 'sequence_number'
  | 'created_at'
>;

function requireSupabase() {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }
  return supabase;
}

export async function getTutorConversations(studentId: string): Promise<TutorConversation[]> {
  const { data, error } = await requireSupabase()
    .from('tutor_conversations')
    .select('id, student_id, title, mode, status, last_message_at, created_at')
    .eq('student_id', studentId)
    .order('last_message_at', { ascending: false })
    .order('created_at', { ascending: false });

  if (error) {
    throw new Error(`Impossible de charger l’historique du tuteur : ${error.message}`);
  }

  return data;
}

export async function createTutorConversation(studentId: string): Promise<TutorConversation> {
  const { data, error } = await requireSupabase()
    .from('tutor_conversations')
    .insert({
      student_id: studentId,
      title: 'Nouvelle discussion',
      mode: 'text',
    })
    .select('id, student_id, title, mode, status, last_message_at, created_at')
    .single();

  if (error) {
    throw new Error(`Impossible de créer une conversation : ${error.message}`);
  }

  return data;
}

export async function getTutorMessages(conversationId: string): Promise<TutorHistoryMessage[]> {
  const { data, error } = await requireSupabase()
    .from('tutor_messages')
    .select(
      'id, conversation_id, sender, modality, content_text, formula_latex, audio_url, attachment_url, sequence_number, created_at',
    )
    .eq('conversation_id', conversationId)
    .order('sequence_number', { ascending: true });

  if (error) {
    throw new Error(`Impossible de charger les messages : ${error.message}`);
  }

  return data;
}

export async function appendTutorStudentMessage(
  conversationId: string,
  contentText: string,
): Promise<TutorHistoryMessage> {
  const { data, error } = await requireSupabase().rpc('append_tutor_student_message', {
    p_conversation_id: conversationId,
    p_content_text: contentText,
  });

  if (error) {
    throw new Error(`Impossible d’enregistrer le message : ${error.message}`);
  }

  const row = data[0];
  if (!row) {
    throw new Error('La sauvegarde du message n’a retourné aucun résultat.');
  }

  return {
    id: row.id,
    conversation_id: row.conversation_id,
    sender: row.sender,
    modality: row.modality,
    content_text: row.content_text,
    formula_latex: row.formula_latex,
    audio_url: null,
    attachment_url: null,
    sequence_number: row.sequence_number,
    created_at: row.created_at,
  };
}
