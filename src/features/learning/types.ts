export type ChapterCategory =
  'Algèbre' | 'Fonctions' | 'Géométrie' | 'Probabilités et arithmétique';

export type DifficultyLevel = 'Facile' | 'Moyen' | 'Difficile';

export interface ChapterItem {
  id: string;
  title: string;
  category: ChapterCategory;
  difficulty: DifficultyLevel;
  progress: number | null;
  symbol: string;
  summary: string;
}
