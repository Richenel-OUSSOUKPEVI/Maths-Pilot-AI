import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { appConfig } from '../../config/env';
import type { Database } from '../../types/database';

/** Client Supabase centralisé. Null lorsque les variables d'environnement sont absentes. */
export const supabase: SupabaseClient<Database> | null = appConfig.isSupabaseConfigured
  ? createClient<Database>(appConfig.supabaseUrl, appConfig.supabaseAnonKey)
  : null;
