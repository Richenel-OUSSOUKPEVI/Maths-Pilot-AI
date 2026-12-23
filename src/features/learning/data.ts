import type { ChapterCategory, ChapterItem } from './types';

export const CHAPTER_CATEGORIES: ChapterCategory[] = [
  'Algèbre',
  'Fonctions',
  'Géométrie',
  'Probabilités et arithmétique',
];

/** Catalogue des 12 chapitres de 3e pour l'espace apprentissage Sprint 2. */
export const demoChapters: ChapterItem[] = [
  {
    id: 'eq-1',
    title: 'Équations du premier degré',
    category: 'Algèbre',
    difficulty: 'Facile',
    progress: 80,
    symbol: 'x = ?',
    summary: 'Résoudre une équation ax + b = c et vérifier la solution par substitution.',
  },
  {
    id: 'ineq',
    title: 'Inéquations',
    category: 'Algèbre',
    difficulty: 'Moyen',
    progress: 35,
    symbol: 'x < 5',
    summary: "Manipuler les inégalités et représenter l'ensemble des solutions sur une droite.",
  },
  {
    id: 'sys-eq',
    title: 'Systèmes de deux équations',
    category: 'Algèbre',
    difficulty: 'Difficile',
    progress: null,
    symbol: '(x ; y)',
    summary: 'Résoudre par substitution ou combinaison linéaire deux équations à deux inconnues.',
  },
  {
    id: 'fnc-aff',
    title: 'Fonctions affines',
    category: 'Fonctions',
    difficulty: 'Moyen',
    progress: 41,
    symbol: 'f(x)',
    summary: 'Identifier le coefficient directeur et l’ordonnée à l’origine de f(x) = ax + b.',
  },
  {
    id: 'fnc-lin',
    title: 'Fonctions linéaires',
    category: 'Fonctions',
    difficulty: 'Facile',
    progress: 60,
    symbol: 'ax',
    summary: 'Relier proportionnalité et fonction linéaire passant par l’origine.',
  },
  {
    id: 'rep-graph',
    title: 'Représentation graphique',
    category: 'Fonctions',
    difficulty: 'Moyen',
    progress: 15,
    symbol: 'y = x',
    summary: 'Lire des images et des antécédents sur la courbe ou la droite représentative.',
  },
  {
    id: 'thales',
    title: 'Théorème de Thalès',
    category: 'Géométrie',
    difficulty: 'Moyen',
    progress: 54,
    symbol: '△',
    summary: 'Calculer des longueurs dans une configuration de droites parallèles.',
  },
  {
    id: 'pythagore',
    title: 'Théorème de Pythagore',
    category: 'Géométrie',
    difficulty: 'Moyen',
    progress: 48,
    symbol: 'a²+b²',
    summary: 'Calculer un côté d’un triangle rectangle et vérifier si un triangle est rectangle.',
  },
  {
    id: 'trigo',
    title: 'Trigonométrie',
    category: 'Géométrie',
    difficulty: 'Difficile',
    progress: null,
    symbol: 'cos',
    summary: 'Utiliser cosinus, sinus et tangente dans un triangle rectangle.',
  },
  {
    id: 'proba',
    title: 'Probabilités',
    category: 'Probabilités et arithmétique',
    difficulty: 'Moyen',
    progress: 22,
    symbol: 'P',
    summary: 'Calculer la probabilité d’un événement simple ou d’issues équiprobables.',
  },
  {
    id: 'fractions',
    title: 'Fractions',
    category: 'Probabilités et arithmétique',
    difficulty: 'Facile',
    progress: 85,
    symbol: '½',
    summary: 'Additionner, multiplier, diviser et simplifier des écritures fractionnaires.',
  },
  {
    id: 'relatifs',
    title: 'Nombres relatifs',
    category: 'Probabilités et arithmétique',
    difficulty: 'Facile',
    progress: 70,
    symbol: '−3',
    summary: 'Maîtriser les règles de signes pour les sommes, produits et quotients.',
  },
];

/** Normalise une chaîne pour une recherche insensible aux accents et à la casse. */
export function normalizeSearchText(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}
