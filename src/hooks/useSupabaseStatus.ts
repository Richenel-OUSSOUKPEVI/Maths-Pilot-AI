import { useEffect, useState } from 'react';
import { checkSupabaseConnection } from '../services/supabase/checkConnection';
import type { ConnectionResult } from '../types/database';

export function useSupabaseStatus(): ConnectionResult {
  const [result, setResult] = useState<ConnectionResult>({
    status: 'checking',
    message: 'Vérification…',
  });
  useEffect(() => {
    let active = true;
    checkSupabaseConnection().then((r) => {
      if (active) setResult(r);
    });
    return () => {
      active = false;
    };
  }, []);
  return result;
}
