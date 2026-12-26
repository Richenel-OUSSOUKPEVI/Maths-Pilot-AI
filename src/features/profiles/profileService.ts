import { supabase } from '../../services/supabase/client';
import type { ActiveSchoolLevel, StudentProfile, StudentProfileUpdate } from './types';

const PROFILE_SELECT =
  'id, school_level_id, school_year, first_name, last_name, display_name, country, school_name, preferred_language, preferred_tutor_mode, daily_goal_minutes, school_level:school_levels(name, code)' as const;

function requireSupabase() {
  if (!supabase) {
    throw new Error('Service Supabase non configuré. Vérifiez les variables d’environnement.');
  }
  return supabase;
}

export async function getStudentProfile(userId: string): Promise<StudentProfile | null> {
  const client = requireSupabase();
  const { data, error } = await client
    .from('profiles')
    .select(PROFILE_SELECT)
    .eq('id', userId)
    .maybeSingle();

  if (error) throw new Error(`Impossible de charger le profil : ${error.message}`);
  return data;
}

export async function getActiveSchoolLevels(): Promise<ActiveSchoolLevel[]> {
  const client = requireSupabase();
  const { data, error } = await client
    .from('school_levels')
    .select('id, code, name')
    .eq('is_active', true)
    .order('display_order', { ascending: true });

  if (error) throw new Error(`Impossible de charger les niveaux scolaires : ${error.message}`);
  return data;
}

export async function updateStudentProfile(
  userId: string,
  updates: StudentProfileUpdate,
): Promise<StudentProfile> {
  const client = requireSupabase();
  const { data, error } = await client
    .from('profiles')
    .update({ ...updates, updated_at: new Date().toISOString() })
    .eq('id', userId)
    .select(PROFILE_SELECT)
    .single();

  if (error) throw new Error(`Impossible d’enregistrer le profil : ${error.message}`);
  return data;
}
