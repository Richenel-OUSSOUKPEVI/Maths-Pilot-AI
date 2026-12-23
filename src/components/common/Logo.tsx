import { Link } from 'react-router-dom';

/** Logo textuel et icône π de MathsPilot AI. */
export function Logo() {
  return (
    <Link
      to="/"
      className="inline-flex items-center gap-2.5 text-left focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-600 focus-visible:ring-offset-2"
      aria-label="MathsPilot AI, accueil"
    >
      <span
        className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-brand-600 font-display text-lg font-bold text-white"
        aria-hidden="true"
      >
        π
      </span>
      <span className="flex flex-col leading-tight">
        <span className="font-display text-base font-bold tracking-tight text-ink">
          MathsPilot <span className="text-brand-600">AI</span>
        </span>
        <span className="text-xs font-normal text-muted">Maths · Classe de 3e · Bénin</span>
      </span>
    </Link>
  );
}
