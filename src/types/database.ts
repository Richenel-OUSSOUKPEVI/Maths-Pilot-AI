type ProfileRow = {
  id: string;
  school_level_id: string | null;
  school_year: string | null;
  first_name: string;
  last_name: string | null;
  display_name: string | null;
  country: string;
  school_name: string | null;
  preferred_language: string;
  preferred_tutor_mode: 'text' | 'voice' | 'hybrid';
  daily_goal_minutes: number;
  role: 'student' | 'teacher' | 'admin';
  current_streak_days: number;
  last_activity_date: string | null;
  created_at: string;
  updated_at: string;
};

type SchoolLevelRow = {
  id: string;
  code: string;
  name: string;
  cycle: 'college' | 'lycee';
  display_order: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

type SubjectRow = {
  id: string;
  slug: string;
  name: string;
  description: string | null;
  display_order: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

type LevelSubjectRow = {
  id: string;
  school_level_id: string;
  subject_id: string;
  curriculum_label: string | null;
  display_order: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

type ChapterRow = {
  id: string;
  level_subject_id: string;
  slug: string;
  title: string;
  domain: string;
  summary: string;
  symbol: string;
  difficulty: 'easy' | 'medium' | 'hard';
  order_index: number;
  estimated_minutes: number;
  is_published: boolean;
  archived_at: string | null;
  created_at: string;
  updated_at: string;
};

type LessonRow = {
  id: string;
  chapter_id: string;
  slug: string;
  title: string;
  content_markdown: string;
  key_formulas: unknown;
  order_index: number;
  estimated_minutes: number;
  is_published: boolean;
  archived_at: string | null;
  created_at: string;
  updated_at: string;
};

type ExerciseRow = {
  id: string;
  chapter_id: string;
  lesson_id: string | null;
  title: string;
  prompt_markdown: string;
  exercise_type: 'mcq' | 'free_text' | 'numeric' | 'hybrid';
  difficulty: 'easy' | 'medium' | 'hard';
  points: number;
  hints: unknown;
  order_index: number;
  is_published: boolean;
  archived_at: string | null;
  created_at: string;
  updated_at: string;
};

type TutorConversationRow = {
  id: string;
  student_id: string;
  chapter_id: string | null;
  lesson_id: string | null;
  exercise_id: string | null;
  title: string;
  mode: 'text' | 'voice' | 'hybrid';
  status: 'active' | 'archived' | 'resolved';
  context_summary: unknown;
  last_message_at: string;
  created_at: string;
  updated_at: string;
};

type TutorMessageRow = {
  id: string;
  conversation_id: string;
  sender: 'student' | 'tutor' | 'system';
  modality: 'text' | 'voice' | 'image' | 'hybrid';
  content_text: string | null;
  formula_latex: string | null;
  audio_url: string | null;
  audio_duration_ms: number | null;
  attachment_url: string | null;
  ai_metadata: unknown;
  sequence_number: number;
  created_at: string;
};

export interface Database {
  public: {
    Tables: {
      profiles: {
        Row: ProfileRow;
        Insert: Omit<ProfileRow, 'created_at' | 'updated_at'> &
          Partial<Pick<ProfileRow, 'created_at' | 'updated_at'>>;
        Update: Partial<ProfileRow>;
        Relationships: [
          {
            foreignKeyName: 'profiles_school_level_id_fkey';
            columns: ['school_level_id'];
            isOneToOne: false;
            referencedRelation: 'school_levels';
            referencedColumns: ['id'];
          },
        ];
      };
      school_levels: {
        Row: SchoolLevelRow;
        Insert: Omit<SchoolLevelRow, 'id' | 'created_at' | 'updated_at'> &
          Partial<Pick<SchoolLevelRow, 'id' | 'created_at' | 'updated_at'>>;
        Update: Partial<SchoolLevelRow>;
        Relationships: [];
      };
      subjects: {
        Row: SubjectRow;
        Insert: Omit<SubjectRow, 'id' | 'created_at' | 'updated_at'> &
          Partial<Pick<SubjectRow, 'id' | 'created_at' | 'updated_at'>>;
        Update: Partial<SubjectRow>;
        Relationships: [];
      };
      level_subjects: {
        Row: LevelSubjectRow;
        Insert: Omit<LevelSubjectRow, 'id' | 'created_at' | 'updated_at'> &
          Partial<Pick<LevelSubjectRow, 'id' | 'created_at' | 'updated_at'>>;
        Update: Partial<LevelSubjectRow>;
        Relationships: [
          {
            foreignKeyName: 'level_subjects_school_level_id_fkey';
            columns: ['school_level_id'];
            isOneToOne: false;
            referencedRelation: 'school_levels';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'level_subjects_subject_id_fkey';
            columns: ['subject_id'];
            isOneToOne: false;
            referencedRelation: 'subjects';
            referencedColumns: ['id'];
          },
        ];
      };
      chapters: {
        Row: ChapterRow;
        Insert: Omit<ChapterRow, 'id' | 'created_at' | 'updated_at'> &
          Partial<Pick<ChapterRow, 'id' | 'created_at' | 'updated_at'>>;
        Update: Partial<ChapterRow>;
        Relationships: [
          {
            foreignKeyName: 'chapters_level_subject_id_fkey';
            columns: ['level_subject_id'];
            isOneToOne: false;
            referencedRelation: 'level_subjects';
            referencedColumns: ['id'];
          },
        ];
      };
      lessons: {
        Row: LessonRow;
        Insert: Omit<LessonRow, 'id' | 'created_at' | 'updated_at'> &
          Partial<Pick<LessonRow, 'id' | 'created_at' | 'updated_at'>>;
        Update: Partial<LessonRow>;
        Relationships: [
          {
            foreignKeyName: 'lessons_chapter_id_fkey';
            columns: ['chapter_id'];
            isOneToOne: false;
            referencedRelation: 'chapters';
            referencedColumns: ['id'];
          },
        ];
      };
      exercises: {
        Row: ExerciseRow;
        Insert: Omit<ExerciseRow, 'id' | 'created_at' | 'updated_at'> &
          Partial<Pick<ExerciseRow, 'id' | 'created_at' | 'updated_at'>>;
        Update: Partial<ExerciseRow>;
        Relationships: [
          {
            foreignKeyName: 'exercises_chapter_id_fkey';
            columns: ['chapter_id'];
            isOneToOne: false;
            referencedRelation: 'chapters';
            referencedColumns: ['id'];
          },
        ];
      };
      tutor_conversations: {
        Row: TutorConversationRow;
        Insert: {
          id?: string;
          student_id: string;
          chapter_id?: string | null;
          lesson_id?: string | null;
          exercise_id?: string | null;
          title?: string;
          mode?: TutorConversationRow['mode'];
          status?: TutorConversationRow['status'];
          context_summary?: unknown;
          last_message_at?: string;
          created_at?: string;
          updated_at?: string;
        };
        Update: Partial<TutorConversationRow>;
        Relationships: [
          {
            foreignKeyName: 'tutor_conversations_student_id_fkey';
            columns: ['student_id'];
            isOneToOne: false;
            referencedRelation: 'profiles';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'tutor_conversations_chapter_id_fkey';
            columns: ['chapter_id'];
            isOneToOne: false;
            referencedRelation: 'chapters';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'tutor_conversations_lesson_id_fkey';
            columns: ['lesson_id'];
            isOneToOne: false;
            referencedRelation: 'lessons';
            referencedColumns: ['id'];
          },
          {
            foreignKeyName: 'tutor_conversations_exercise_id_fkey';
            columns: ['exercise_id'];
            isOneToOne: false;
            referencedRelation: 'exercises';
            referencedColumns: ['id'];
          },
        ];
      };
      tutor_messages: {
        Row: TutorMessageRow;
        Insert: {
          id?: string;
          conversation_id: string;
          sender: TutorMessageRow['sender'];
          modality?: TutorMessageRow['modality'];
          content_text?: string | null;
          formula_latex?: string | null;
          audio_url?: string | null;
          audio_duration_ms?: number | null;
          attachment_url?: string | null;
          ai_metadata?: unknown;
          sequence_number: number;
          created_at?: string;
        };
        Update: Partial<TutorMessageRow>;
        Relationships: [
          {
            foreignKeyName: 'tutor_messages_conversation_id_fkey';
            columns: ['conversation_id'];
            isOneToOne: false;
            referencedRelation: 'tutor_conversations';
            referencedColumns: ['id'];
          },
        ];
      };
    };
    Views: Record<string, never>;
    Functions: {
      get_exercise_solution: {
        Args: { p_exercise_id: string };
        Returns: {
          exercise_id: string;
          expected_answer: string | null;
          solution_steps_markdown: string;
          grading_rubric: unknown;
        }[];
      };
      append_tutor_student_message: {
        Args: { p_conversation_id: string; p_content_text: string };
        Returns: {
          id: string;
          conversation_id: string;
          sender: 'student';
          modality: 'text';
          content_text: string;
          formula_latex: string | null;
          sequence_number: number;
          created_at: string;
        }[];
      };
      append_tutor_assistant_message: {
        Args: {
          p_conversation_id: string;
          p_user_id: string;
          p_student_message_id: string;
          p_content_text: string;
        };
        Returns: {
          id: string;
          conversation_id: string;
          sender: 'tutor';
          modality: 'text';
          content_text: string;
          formula_latex: string | null;
          sequence_number: number;
          created_at: string;
        }[];
      };
    };
  };
}

export type ConnectionStatus = 'unconfigured' | 'checking' | 'connected' | 'error';

export interface ConnectionResult {
  status: ConnectionStatus;
  message: string;
}
