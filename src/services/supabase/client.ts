import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { appConfig } from '../../config/env';
import type { Database } from '../../types/database';

/** Single shared Supabase client. Null when env variables are missing. */
export const supabase: SupabaseClient<Database> | null = appConfig.isSupabaseConfigured
  ? createClient<Database>(appConfig.supabaseUrl, appConfig.supabaseAnonKey)
  : null;
