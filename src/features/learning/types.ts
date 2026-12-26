export type ChapterCategory = 'Activités géométriques' | 'Activités numériques';

export interface LearningChapter {
  id: string;
  slug: string;
  title: string;
  domain: string;
  order_index: number;
  is_published: boolean;
  archived_at: string | null;
}

export interface LessonNotionDetail {
  label: string;
  explanation: string;
  formula: string;
  intuition: string;
  worked_example: string;
  common_error: string;
}

export interface LearningLesson {
  id: string;
  chapter_id: string;
  slug: string;
  title: string;
  content_markdown: string;
  key_formulas: LessonNotionDetail[];
  order_index: number;
  estimated_minutes: number;
  is_published: boolean;
}
