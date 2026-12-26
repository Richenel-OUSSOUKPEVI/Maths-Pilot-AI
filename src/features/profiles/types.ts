export type TutorMode = 'text' | 'voice' | 'hybrid';

export interface ActiveSchoolLevel {
  id: string;
  code: string;
  name: string;
}

export interface StudentProfile {
  id: string;
  school_level_id: string | null;
  school_year: string | null;
  first_name: string;
  last_name: string | null;
  display_name: string | null;
  country: string;
  school_name: string | null;
  preferred_language: string;
  preferred_tutor_mode: TutorMode;
  daily_goal_minutes: number;
  school_level: Pick<ActiveSchoolLevel, 'name' | 'code'> | null;
}

export interface StudentProfileUpdate {
  school_level_id: string;
  school_year: string;
  first_name: string;
  last_name: string | null;
  display_name: string;
  country: string;
  school_name: string | null;
  preferred_language: string;
  preferred_tutor_mode: TutorMode;
  daily_goal_minutes: number;
}
