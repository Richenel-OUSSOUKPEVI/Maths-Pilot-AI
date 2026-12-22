export interface AppConfig {
  supabaseUrl: string;
  supabaseAnonKey: string;
  isSupabaseConfigured: boolean;
}

const url = (import.meta.env.VITE_SUPABASE_URL as string | undefined) ?? '';
const anonKey = (import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined) ?? '';

export const appConfig: AppConfig = {
  supabaseUrl: url,
  supabaseAnonKey: anonKey,
  isSupabaseConfigured: url.startsWith('http') && anonKey.length > 0,
};

export const APP_NAME = 'MathsPilot AI';
export const APP_TAGLINE = 'Intelligent Mathematics Learning Assistant';
