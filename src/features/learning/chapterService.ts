import { supabase } from '../../services/supabase/client';
import type { LearningChapter } from './types';

export async function getGradeThreeMathChapters(): Promise<LearningChapter[]> {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }

  const { data, error } = await supabase
    .from('chapters')
    .select(
      `
        id,
        slug,
        title,
        domain,
        order_index,
        is_published,
        archived_at,
        level_subject:level_subjects!inner(
          is_active,
          school_level:school_levels!inner(code, is_active),
          subject:subjects!inner(slug, is_active)
        )
      `,
    )
    .eq('level_subject.is_active', true)
    .eq('level_subject.school_level.code', '3e')
    .eq('level_subject.school_level.is_active', true)
    .eq('level_subject.subject.slug', 'mathematiques')
    .eq('level_subject.subject.is_active', true)
    .is('archived_at', null)
    .order('order_index', { ascending: true });

  if (error) {
    throw new Error(`Impossible de charger les chapitres du programme de 3e : ${error.message}`);
  }

  return data.map(({ id, slug, title, domain, order_index, is_published, archived_at }) => ({
    id,
    slug,
    title,
    domain,
    order_index,
    is_published,
    archived_at,
  }));
}

/** Récupère un chapitre du programme de 3e par son slug. */
export async function getGradeThreeChapterBySlug(slug: string): Promise<LearningChapter | null> {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }

  const { data, error } = await supabase
    .from('chapters')
    .select(
      `
        id,
        slug,
        title,
        domain,
        order_index,
        is_published,
        archived_at,
        level_subject:level_subjects!inner(
          is_active,
          school_level:school_levels!inner(code, is_active),
          subject:subjects!inner(slug, is_active)
        )
      `,
    )
    .eq('slug', slug)
    .eq('level_subject.is_active', true)
    .eq('level_subject.school_level.code', '3e')
    .eq('level_subject.school_level.is_active', true)
    .eq('level_subject.subject.slug', 'mathematiques')
    .eq('level_subject.subject.is_active', true)
    .is('archived_at', null)
    .maybeSingle();

  if (error) {
    throw new Error(`Impossible de charger ce chapitre : ${error.message}`);
  }

  if (!data) return null;

  return {
    id: data.id,
    slug: data.slug,
    title: data.title,
    domain: data.domain,
    order_index: data.order_index,
    is_published: data.is_published,
    archived_at: data.archived_at,
  };
}
