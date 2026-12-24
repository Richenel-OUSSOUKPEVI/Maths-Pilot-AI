export interface AppConfig {
  supabaseUrl: string;
  supabaseAnonKey: string;
  isSupabaseConfigured: boolean;
}

const url = ((import.meta.env.VITE_SUPABASE_URL as string | undefined) ?? '').trim();
const anonKey = ((import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined) ?? '').trim();

const isPlaceholderUrl = url.includes('votre-projet.supabase.co');
const isPlaceholderKey = anonKey.includes('votre-cle');

export const appConfig: AppConfig = {
  supabaseUrl: url,
  supabaseAnonKey: anonKey,
  isSupabaseConfigured:
    /^https?:\/\/.+/.test(url) && anonKey.length > 0 && !isPlaceholderUrl && !isPlaceholderKey,
};

export const APP_NAME = 'MathsPilot AI';
export const APP_TAGLINE = 'Intelligent Mathematics Learning Assistant';
