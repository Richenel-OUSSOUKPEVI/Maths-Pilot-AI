import { useState } from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import { Menu, X, LogIn, LogOut, UserRound, Moon, Sun } from 'lucide-react';
import { Logo } from '../common/Logo';
import { Button, LinkButton } from '../ui/Button';
import { useAuth, useTheme } from '../../contexts';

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

function ThemeToggleButton({ compact = false }: { compact?: boolean }) {
  const { theme, toggleTheme } = useTheme();
  const nextMode = theme === 'night' ? 'ensoleillé' : 'nocturne';
  const label = `Passer au mode ${nextMode}`;

  return (
    <button
      type="button"
      className={`inline-flex h-11 items-center justify-center gap-2 rounded-lg border border-slate-200 px-3 text-ink transition hover:bg-surface-subtle ${
        compact ? 'w-11 px-0' : 'text-sm font-semibold'
      }`}
      aria-label={label}
      aria-pressed={theme === 'night'}
      title={label}
      onClick={toggleTheme}
    >
      {theme === 'night' ? (
        <Sun size={18} aria-hidden="true" />
      ) : (
        <Moon size={18} aria-hidden="true" />
      )}
      {!compact && <span>{label}</span>}
    </button>
  );
}

/** Barre de navigation principale responsive avec lien actif et CTA contextuel. */
export function Navbar() {
  const [open, setOpen] = useState(false);
  const { pathname } = useLocation();
  const { user, signOut, loading } = useAuth();
  const cta = getContextualCta(pathname);

  const handleSignOut = async () => {
    const result = await signOut();
    if (result.ok) {
      setOpen(false);
      window.location.assign('/');
    }
  };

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
          <ThemeToggleButton />
          {user ? (
            <>
              <LinkButton to="/profil" variant="outline">
                <UserRound size={16} /> Mon profil
              </LinkButton>
              <Button type="button" variant="outline" onClick={handleSignOut} disabled={loading}>
                <LogOut size={16} /> Déconnexion
              </Button>
            </>
          ) : (
            <LinkButton to="/connexion" variant="outline">
              <LogIn size={16} /> Connexion
            </LinkButton>
          )}
          <LinkButton to={cta.to}>{cta.label}</LinkButton>
        </div>

        <div className="flex items-center gap-2 lg:hidden">
          <ThemeToggleButton compact />
          <button
            type="button"
            className="flex h-11 w-11 items-center justify-center rounded-lg border border-slate-200 text-ink hover:bg-surface-subtle"
            aria-label={open ? 'Fermer le menu' : 'Ouvrir le menu'}
            aria-expanded={open}
            onClick={() => setOpen((v) => !v)}
          >
            {open ? <X size={20} /> : <Menu size={20} />}
          </button>
        </div>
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
            {user ? (
              <>
                <LinkButton
                  to="/profil"
                  variant="outline"
                  className="w-full sm:w-auto"
                  onClick={() => setOpen(false)}
                >
                  <UserRound size={16} /> Mon profil
                </LinkButton>
                <Button
                  type="button"
                  variant="outline"
                  className="w-full sm:w-auto"
                  onClick={handleSignOut}
                  disabled={loading}
                >
                  <LogOut size={16} /> Déconnexion
                </Button>
              </>
            ) : (
              <LinkButton
                to="/connexion"
                variant="outline"
                className="w-full sm:w-auto"
                onClick={() => setOpen(false)}
              >
                <LogIn size={16} /> Connexion
              </LinkButton>
            )}
            <LinkButton to={cta.to} className="w-full sm:w-auto" onClick={() => setOpen(false)}>
              {cta.label}
            </LinkButton>
          </div>
        </nav>
      )}
    </header>
  );
}
