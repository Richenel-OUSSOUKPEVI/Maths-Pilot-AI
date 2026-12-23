import { Logo } from '../common/Logo';
import { ConnectionBadge } from '../common/ConnectionBadge';

/** Pied de page sobre indiquant le statut prototype Sprint 2 et la connexion Supabase. */
export function Footer() {
  return (
    <footer className="border-t border-slate-200 bg-white">
      <div className="mx-auto flex max-w-6xl flex-col gap-4 px-4 py-8 md:flex-row md:items-center md:justify-between">
        <div className="flex flex-col gap-2">
          <Logo />
          <p className="text-xs text-muted">
            Interface de démonstration Sprint 2 : aucun compte réel, aucun moteur IA et aucun
            contenu vocal actif pour l&apos;instant.
          </p>
        </div>
        <div className="flex flex-col items-start gap-2 md:items-end">
          <ConnectionBadge />
          <p className="text-xs text-muted">
            © {new Date().getFullYear()} MathsPilot AI — Prototype Sprint 2.
          </p>
        </div>
      </div>
    </footer>
  );
}
