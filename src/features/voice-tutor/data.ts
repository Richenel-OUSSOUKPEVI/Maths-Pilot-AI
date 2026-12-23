import type { TutorGuideStep, TutorMessage } from './types';

export const INITIAL_TUTOR_MESSAGES: TutorMessage[] = [
  {
    id: 'msg-1',
    sender: 'user',
    text: "Je n'arrive pas à résoudre : 2x + 5 = 13",
  },
  {
    id: 'msg-2',
    sender: 'tutor',
    text: 'On y va étape par étape. Pour isoler 2x, que dois-tu faire avec le + 5 ?',
  },
  {
    id: 'msg-3',
    sender: 'user',
    text: 'Je soustrais 5 des deux côtés, donc 2x = 8',
  },
  {
    id: 'msg-4',
    sender: 'tutor',
    text: 'Exact ! Il ne reste plus qu’à diviser par 2 pour trouver x, puis vérifier :',
    formula: 'x = 8 / 2 = 4   →   2 × 4 + 5 = 13 ✓ L’égalité est vérifiée.',
  },
];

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

/** Génère une réponse simulée locale pour la démonstration Sprint 2 (sans moteur IA). */
export function buildDemoTutorReply(prompt: string): TutorMessage {
  const lower = prompt.toLowerCase();

  if (lower.includes('thalès') || lower.includes('thales')) {
    return {
      id: `tutor-${Date.now()}`,
      sender: 'tutor',
      text: 'Réponse démo (Sprint 2) : le théorème de Thalès s’applique quand deux droites sécantes sont coupées par deux droites parallèles. On écrit l’égalité des trois rapports :',
      formula: 'AM / AB = AN / AC = MN / BC',
    };
  }

  if (lower.includes('affine') || lower.includes('linéaire')) {
    return {
      id: `tutor-${Date.now()}`,
      sender: 'tutor',
      text: 'Réponse démo (Sprint 2) : une fonction affine s’écrit f(x) = ax + b. Si b = 0, la droite passe par l’origine et la fonction est dite linéaire :',
      formula: 'f(x) = ax + b   (a = pente, b = ordonnée à l’origine)',
    };
  }

  return {
    id: `tutor-${Date.now()}`,
    sender: 'tutor',
    text: `Réponse démo (Sprint 2) pour « ${prompt} » : commence par identifier les données connues et l’inconnue recherchée. Le véritable moteur IA sera connecté au prochain sprint.`,
  };
}
