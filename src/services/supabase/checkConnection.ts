import { appConfig } from '../../config/env';
import type { ConnectionResult } from '../../types/database';
import { supabase } from './client';

const CONNECTION_TIMEOUT_MS = 8000;

/** Vérifie la configuration locale et la joignabilité du projet Supabase distant. */
export async function checkSupabaseConnection(): Promise<ConnectionResult> {
  if (!supabase || !appConfig.isSupabaseConfigured) {
    return {
      status: 'unconfigured',
      message: 'Variables VITE_SUPABASE_URL et VITE_SUPABASE_ANON_KEY absentes ou incomplètes.',
    };
  }

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), CONNECTION_TIMEOUT_MS);

  try {
    const baseUrl = appConfig.supabaseUrl.replace(/\/+$/, '');
    const response = await fetch(`${baseUrl}/auth/v1/health`, {
      method: 'GET',
      headers: {
        apikey: appConfig.supabaseAnonKey,
      },
      signal: controller.signal,
    });

    if (!response.ok) {
      return {
        status: 'error',
        message: `Le projet Supabase a répondu avec le statut HTTP ${response.status}.`,
      };
    }

    const { error } = await supabase.auth.getSession();
    if (error) {
      return { status: 'error', message: error.message };
    }

    return { status: 'connected', message: 'Supabase est joignable.' };
  } catch (e) {
    if (e instanceof Error && e.name === 'AbortError') {
      return {
        status: 'error',
        message: "Délai d'attente dépassé lors de la connexion à Supabase.",
      };
    }
    const message = e instanceof Error ? e.message : 'Erreur réseau inconnue.';
    return { status: 'error', message };
  } finally {
    clearTimeout(timeoutId);
  }
}
