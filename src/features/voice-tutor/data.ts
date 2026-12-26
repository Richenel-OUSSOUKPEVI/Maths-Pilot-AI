import type { TutorGuideStep } from './types';

export const QUICK_PROMPT_CHIPS = [
  'Explique-moi Thalès',
  "Une fonction affine, c'est quoi ?",
  'Corrige mon calcul',
];

export const SIDEBAR_EXAMPLES = [
  'Résoudre 3x − 4 = 11',
  'Calculer cos(30°) dans un triangle',
  'Différence entre affine et linéaire',
  'Additionner 2/3 + 5/6',
];

export const TUTOR_GUIDE_STEPS: TutorGuideStep[] = [
  {
    number: '1',
    title: 'Tu poses ta question',
    text: 'Écris un énoncé, un calcul ou une notion que tu veux comprendre.',
  },
  {
    number: '2',
    title: 'Le tuteur te guide',
    text: 'Il décompose le raisonnement sans brûler les étapes.',
  },
  {
    number: '3',
    title: 'Tu vérifies ton résultat',
    text: 'Tu valides la méthode pour réussir seul en contrôle.',
  },
];
