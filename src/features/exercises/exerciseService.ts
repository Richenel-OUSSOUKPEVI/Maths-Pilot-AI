import { supabase } from '../../services/supabase/client';
import type { ExerciseSolution, LearningExercise, SolutionRubric } from './types';

function parseRubric(raw: unknown): SolutionRubric {
  if (typeof raw !== 'object' || raw === null) return {};
  const obj = raw as Record<string, unknown>;
  return {
    original_difficulty:
      typeof obj.original_difficulty === 'string' ? obj.original_difficulty : undefined,
    useful_data: typeof obj.useful_data === 'string' ? obj.useful_data : undefined,
    method: typeof obj.method === 'string' ? obj.method : undefined,
    steps: Array.isArray(obj.steps)
      ? obj.steps.filter((s): s is string => typeof s === 'string')
      : undefined,
    conclusion: typeof obj.conclusion === 'string' ? obj.conclusion : undefined,
  };
}

/** Charge les exercices d'un chapitre triés par order_index. */
export async function getExercisesByChapterId(chapterId: string): Promise<LearningExercise[]> {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }

  const { data, error } = await supabase
    .from('exercises')
    .select(
      'id, chapter_id, lesson_id, title, prompt_markdown, exercise_type, difficulty, points, order_index, is_published',
    )
    .eq('chapter_id', chapterId)
    .is('archived_at', null)
    .order('order_index', { ascending: true });

  if (error) {
    throw new Error(`Impossible de charger les exercices du chapitre : ${error.message}`);
  }

  return data.map((row) => ({
    id: row.id,
    chapter_id: row.chapter_id,
    lesson_id: row.lesson_id,
    title: row.title,
    prompt_markdown: row.prompt_markdown,
    exercise_type: row.exercise_type,
    difficulty: row.difficulty,
    points: row.points,
    order_index: row.order_index,
    is_published: row.is_published,
  }));
}

/**
 * Consulte le corrigé d'un exercice via la fonction RPC sécurisée `get_exercise_solution`.
 * Aucun SELECT général n'est ouvert sur `exercise_solutions`.
 */
export async function getExerciseSolution(exerciseId: string): Promise<ExerciseSolution> {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }

  const { data, error } = await supabase.rpc('get_exercise_solution', {
    p_exercise_id: exerciseId,
  });

  if (error) {
    throw new Error(`Impossible de consulter le corrigé : ${error.message}`);
  }

  const rows = Array.isArray(data) ? data : [];
  if (rows.length === 0) {
    throw new Error('Aucun corrigé disponible pour cet exercice.');
  }

  const row = rows[0] as Record<string, unknown>;
  return {
    exercise_id: typeof row.exercise_id === 'string' ? row.exercise_id : exerciseId,
    expected_answer: typeof row.expected_answer === 'string' ? row.expected_answer : null,
    solution_steps_markdown:
      typeof row.solution_steps_markdown === 'string' ? row.solution_steps_markdown : '',
    grading_rubric: parseRubric(row.grading_rubric),
  };
}
