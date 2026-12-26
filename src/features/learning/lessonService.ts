import { supabase } from '../../services/supabase/client';
import type { LearningLesson, LessonNotionDetail } from './types';

function parseNotionDetails(raw: unknown): LessonNotionDetail[] {
  if (!Array.isArray(raw)) return [];
  return raw
    .filter((item): item is Record<string, unknown> => typeof item === 'object' && item !== null)
    .map((item) => ({
      label: typeof item.label === 'string' ? item.label : '',
      explanation: typeof item.explanation === 'string' ? item.explanation : '',
      formula: typeof item.formula === 'string' ? item.formula : '',
      intuition: typeof item.intuition === 'string' ? item.intuition : '',
      worked_example: typeof item.worked_example === 'string' ? item.worked_example : '',
      common_error: typeof item.common_error === 'string' ? item.common_error : '',
    }));
}

/** Charge les leçons (notions) d'un chapitre triées par order_index. */
export async function getLessonsByChapterId(chapterId: string): Promise<LearningLesson[]> {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }

  const { data, error } = await supabase
    .from('lessons')
    .select(
      'id, chapter_id, slug, title, content_markdown, key_formulas, order_index, estimated_minutes, is_published',
    )
    .eq('chapter_id', chapterId)
    .is('archived_at', null)
    .order('order_index', { ascending: true });

  if (error) {
    throw new Error(`Impossible de charger les notions du chapitre : ${error.message}`);
  }

  return data.map((row) => ({
    id: row.id,
    chapter_id: row.chapter_id,
    slug: row.slug,
    title: row.title,
    content_markdown: row.content_markdown,
    key_formulas: parseNotionDetails(row.key_formulas),
    order_index: row.order_index,
    estimated_minutes: row.estimated_minutes,
    is_published: row.is_published,
  }));
}
