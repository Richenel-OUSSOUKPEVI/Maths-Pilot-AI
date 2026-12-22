// Placeholder: regenerate with `supabase gen types typescript` once tables exist.
export interface Database {
  public: {
    Tables: Record<string, never>;
    Views: Record<string, never>;
    Functions: Record<string, never>;
  };
}

export type ConnectionStatus = 'unconfigured' | 'checking' | 'connected' | 'error';

export interface ConnectionResult {
  status: ConnectionStatus;
  message: string;
}
