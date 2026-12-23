import { useState } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import { Menu, X, LogIn } from 'lucide-react';
import { Logo } from '../common/Logo';
import { LinkButton } from '../ui/Button';

const links = [
  { to: '/', label: 'Accueil' },
  { to: '/tableau-de-bord', label: 'Tableau de bord' },
  { to: '/apprendre', label: 'Apprentissage' },
  { to: '/tuteur', label: 'Tuteur IA' },
];

function getContextualCta(pathname: string): { to: string; label: string } {
  switch (pathname) {
    case '/tableau-de-bord':
      return { to: '/tuteur', label: 'Nouvelle question' };
    case '/apprendre':
      return { to: '/tuteur', label: 'Poser une question' };
    case '/tuteur':
      return { to: '/apprendre', label: "Ouvrir l'apprentissage" };
    default:
      return { to: '/tableau-de-bord', label: 'Commencer' };
  }
}

/** Barre de navigation principale responsive avec lien actif et CTA contextuel. */
export function Navbar() {
  const [open, setOpen] = useState(false);
  const { pathname } = useLocation();
  const cta = getContextualCta(pathname);

  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `rounded-lg px-3 py-2 text-sm font-semibold transition ${
      isActive ? 'bg-brand-100 text-brand-700' : 'text-muted hover:bg-surface-subtle hover:text-ink'
    }`;

  return (
    <header className="sticky top-0 z-20 border-b border-slate-200 bg-white/95 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4">
        <Logo />

        <nav className="hidden items-center gap-1 lg:flex" aria-label="Navigation principale">
          {links.map((link) => (
            <NavLink key={link.to} to={link.to} end className={linkClass}>
              {link.label}
            </NavLink>
          ))}
        </nav>

        <div className="hidden items-center gap-2 lg:flex">
          <LinkButton to="/connexion" variant="outline">
            <LogIn size={16} /> Connexion
          </LinkButton>
          <LinkButton to={cta.to}>{cta.label}</LinkButton>
        </div>

        <button
          type="button"
          className="flex h-11 w-11 items-center justify-center rounded-lg border border-slate-200 text-ink hover:bg-surface-subtle lg:hidden"
          aria-label={open ? 'Fermer le menu' : 'Ouvrir le menu'}
          aria-expanded={open}
          onClick={() => setOpen((v) => !v)}
        >
          {open ? <X size={20} /> : <Menu size={20} />}
        </button>
      </div>

      {open && (
        <nav
          className="flex flex-col gap-1.5 border-t border-slate-200 bg-white px-4 py-4 lg:hidden"
          aria-label="Navigation mobile"
        >
          {links.map((link) => (
            <NavLink
              key={link.to}
              to={link.to}
              end
              className={linkClass}
              onClick={() => setOpen(false)}
            >
              {link.label}
            </NavLink>
          ))}
          <div className="mt-2 flex flex-col gap-2 border-t border-slate-100 pt-3 sm:flex-row">
            <LinkButton
              to="/connexion"
              variant="outline"
              className="w-full sm:w-auto"
              onClick={() => setOpen(false)}
            >
              <LogIn size={16} /> Connexion
            </LinkButton>
            <LinkButton to={cta.to} className="w-full sm:w-auto" onClick={() => setOpen(false)}>
              {cta.label}
            </LinkButton>
          </div>
        </nav>
      )}
    </header>
  );
}
