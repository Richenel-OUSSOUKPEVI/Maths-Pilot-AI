import { useSupabaseStatus } from '../../hooks/useSupabaseStatus';

const labels = {
  unconfigured: 'Supabase non configuré',
  checking: 'Vérification…',
  connected: 'Supabase connecté',
  error: 'Erreur Supabase',
} as const;

const dots = {
  unconfigured: 'bg-amber-400',
  checking: 'bg-slate-400',
  connected: 'bg-emerald-500',
  error: 'bg-red-500',
} as const;

export function ConnectionBadge() {
  const { status, message } = useSupabaseStatus();
  return (
    <span
      title={message}
      className="inline-flex items-center gap-2 rounded-full border border-slate-200 bg-white px-3 py-1 text-sm text-slate-700"
    >
      <span className={`h-2 w-2 rounded-full ${dots[status]}`} aria-hidden="true" />
      {labels[status]}
    </span>
  );
}
