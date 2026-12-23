import type { DashboardSnapshot } from './types';

/** Données de démonstration Sprint 2 pour le tableau de bord élève. */
export const demoDashboardData: DashboardSnapshot = {
  studentName: 'Aïcha',
  overallProgress: 68,
  streakDays: 6,
  dailyGoalMinutes: 15,
  dailyGoalDescription: 'Terminer le chapitre « Équations » et réussir le quiz.',
  recentActivities: [
    {
      id: 'act-1',
      kind: 'Exercice',
      title: 'Exercice — Équations du premier degré',
      result: '8/10 ✓',
      completed: true,
      symbol: 'x = ?',
      dateLabel: "Aujourd'hui",
    },
    {
      id: 'act-2',
      kind: 'Leçon',
      title: 'Leçon — Théorème de Thalès',
      result: 'Terminé ✓',
      completed: true,
      symbol: '△',
      dateLabel: 'Hier',
    },
    {
      id: 'act-3',
      kind: 'Tuteur',
      title: 'Tuteur — Additionneur de fractions',
      result: 'Résolu ✓',
      completed: true,
      symbol: '½',
      dateLabel: 'Il y a 2 jours',
    },
    {
      id: 'act-4',
      kind: 'Exercice',
      title: 'Exercice — Fonctions affines',
      result: '6/10',
      completed: false,
      symbol: 'f(x)',
      dateLabel: 'Il y a 3 jours',
    },
  ],
  topicProgress: [
    { id: 'alg', label: 'Algèbre', percent: 72 },
    { id: 'geo', label: 'Géométrie', percent: 54 },
    { id: 'fnc', label: 'Fonctions', percent: 41 },
  ],
  recommendedLesson: {
    title: 'Fonctions affines : lire f(2)',
    domain: 'Fonctions',
    duration: '10 min',
  },
};
