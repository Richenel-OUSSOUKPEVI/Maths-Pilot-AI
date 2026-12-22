import { supabase } from './client';
import type { ConnectionResult } from '../../types/database';

export async function checkSupabaseConnection(): Promise<ConnectionResult> {
  if (!supabase) {
    return {
      status: 'unconfigured',
      message: 'Variables VITE_SUPABASE_URL et VITE_SUPABASE_ANON_KEY absentes.',
    };
  }
  try {
    const { error } = await supabase.auth.getSession();
    if (error) return { status: 'error', message: error.message };
    return { status: 'connected', message: 'Supabase est joignable.' };
  } catch (e) {
    const message = e instanceof Error ? e.message : 'Erreur réseau inconnue.';
    return { status: 'error', message };
  }
}
