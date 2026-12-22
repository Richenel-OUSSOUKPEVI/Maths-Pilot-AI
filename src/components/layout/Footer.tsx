import { Logo } from '../common/Logo';
import { APP_TAGLINE } from '../../config/env';

export function Footer() {
  return (
    <footer className="border-t border-slate-200 bg-white">
      <div className="mx-auto flex max-w-6xl flex-col gap-3 px-4 py-8 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <Logo />
          <p className="mt-1 text-sm text-slate-600">{APP_TAGLINE}</p>
        </div>
        <p className="text-sm text-slate-600">
          © {new Date().getFullYear()} MathsPilot AI. Sprint 1, fondations techniques.
        </p>
      </div>
    </footer>
  );
}
