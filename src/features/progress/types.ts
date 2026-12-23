export interface RecentActivity {
  id: string;
  kind: 'Exercice' | 'Leçon' | 'Tuteur';
  title: string;
  result: string;
  completed: boolean;
  symbol: string;
  dateLabel: string;
}

export interface TopicProgress {
  id: string;
  label: string;
  percent: number;
}

export interface DashboardSnapshot {
  studentName: string;
  overallProgress: number;
  streakDays: number;
  dailyGoalMinutes: number;
  dailyGoalDescription: string;
  recentActivities: RecentActivity[];
  topicProgress: TopicProgress[];
  recommendedLesson: {
    title: string;
    domain: string;
    duration: string;
  };
}
