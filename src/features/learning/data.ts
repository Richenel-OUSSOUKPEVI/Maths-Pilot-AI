import type { ChapterCategory } from './types';

export const CHAPTER_CATEGORIES: readonly ChapterCategory[] = [
  'Activités géométriques',
  'Activités numériques',
];

/** Normalise une chaîne pour une recherche insensible aux accents et à la casse. */
export function normalizeSearchText(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}
