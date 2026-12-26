export type ExerciseDifficulty = 'easy' | 'medium' | 'hard';

export interface LearningExercise {
  id: string;
  chapter_id: string;
  lesson_id: string | null;
  title: string;
  prompt_markdown: string;
  exercise_type: 'mcq' | 'free_text' | 'numeric' | 'hybrid';
  difficulty: ExerciseDifficulty;
  points: number;
  order_index: number;
  is_published: boolean;
}

export interface SolutionRubric {
  original_difficulty?: string;
  useful_data?: string;
  method?: string;
  steps?: string[];
  conclusion?: string;
}

export interface ExerciseSolution {
  exercise_id: string;
  expected_answer: string | null;
  solution_steps_markdown: string;
  grading_rubric: SolutionRubric;
}

/** Retourne le libellé pédagogique français de la difficulté. */
export function getExerciseDifficultyLabel(difficulty: ExerciseDifficulty): string {
  switch (difficulty) {
    case 'easy':
      return 'Application directe';
    case 'medium':
      return 'Application et raisonnement';
    case 'hard':
      return 'Approfondissement';
  }
}
