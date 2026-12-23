import { supabase } from './client';
import { appConfig } from '../../config/env';
import type { ConnectionResult } from '../../types/database';

/** Timeout for the liveness probe, kept short so the UI never hangs. */
const CONNECTION_TIMEOUT_MS = 8000;

/**
 * PostgREST probe. `__connection_probe` is reserved for this check and never
 * exists in the schema: the request therefore never depends on a business
 * table, while still passing through the API gateway, which is what validates
 * the `apikey` header before PostgREST answers.
 */
const PROBE_PATH = '/rest/v1/__connection_probe?select=*&limit=1';

const CONNECTED_MESSAGE = 'Supabase est joignable et la clé anon est acceptée.';

/** Defensive: the anon key must never end up in a message surfaced by the UI. */
function redact(message: string): string {
  const key = appConfig.supabaseAnonKey;
  if (!key || !message.includes(key)) return message;
  return message.split(key).join('[redacted]');
}

export async function checkSupabaseConnection(): Promise<ConnectionResult> {
  if (!supabase) {
    return {
      status: 'unconfigured',
      message: 'Variables VITE_SUPABASE_URL et VITE_SUPABASE_ANON_KEY absentes.',
    };
  }

  const baseUrl = appConfig.supabaseUrl.replace(/\/+$/, '');
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), CONNECTION_TIMEOUT_MS);

  try {
    const response = await fetch(`${baseUrl}${PROBE_PATH}`, {
      method: 'GET',
      headers: { apikey: appConfig.supabaseAnonKey, Accept: 'application/json' },
      cache: 'no-store',
      signal: controller.signal,
    });

    // 401/403: rejected by the gateway, the request never reached the database.
    if (response.status === 401 || response.status === 403) {
      return {
        status: 'error',
        message: `Clé anon refusée par Supabase (HTTP ${response.status}) : vérifiez VITE_SUPABASE_ANON_KEY.`,
      };
    }

    if (response.ok) {
      return { status: 'connected', message: CONNECTED_MESSAGE };
    }

    if (response.status === 404) {
      // PostgREST reached its schema cache and reported the unknown table
      // (PGRST205 on v12+, 42P01 on older versions): the gateway accepted the
      // key, so both the URL and the anon key are valid.
      const body = (await response.json().catch(() => null)) as { code?: unknown } | null;
      if (body !== null && typeof body.code === 'string') {
        return { status: 'connected', message: CONNECTED_MESSAGE };
      }
      return {
        status: 'error',
        message: "Réponse 404 inattendue : l'URL ne pointe pas vers une API Supabase.",
      };
    }

    return {
      status: 'error',
      message: `Supabase a répondu ${response.status} : vérifiez l'URL du projet.`,
    };
  } catch (e) {
    if (controller.signal.aborted) {
      return {
        status: 'error',
        message: `Délai dépassé (${CONNECTION_TIMEOUT_MS} ms) : Supabase ne répond pas.`,
      };
    }
    const message = e instanceof Error ? e.message : 'Erreur réseau inconnue.';
    return { status: 'error', message: redact(message) };
  } finally {
    clearTimeout(timeoutId);
  }
}
