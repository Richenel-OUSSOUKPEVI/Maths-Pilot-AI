import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { appConfig } from '../../config/env';

/** Single shared Supabase client. Null when env variables are missing. */
export const supabase: SupabaseClient | null = appConfig.isSupabaseConfigured
  ? createClient(appConfig.supabaseUrl, appConfig.supabaseAnonKey)
  : null;
