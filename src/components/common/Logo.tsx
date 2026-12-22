import { Link } from 'react-router-dom';

export function Logo() {
  return (
    <Link
      to="/"
      className="font-display text-xl font-extrabold tracking-tight text-ink"
      aria-label="MathsPilot AI, accueil"
    >
      Maths<span className="text-brand-600">Pilot</span>
      <span className="ml-1 rounded-md bg-ink px-1.5 py-0.5 align-middle text-xs text-white">
        AI
      </span>
    </Link>
  );
}
