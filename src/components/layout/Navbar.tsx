import { useState } from 'react';
import { NavLink } from 'react-router-dom';
import { Menu, X, LogIn } from 'lucide-react';
import { Logo } from '../common/Logo';
import { LinkButton } from '../ui/Button';

const links = [
  { to: '/', label: 'Accueil' },
  { to: '/apprendre', label: 'Apprendre' },
  { to: '/tuteur', label: 'Tuteur IA' },
  { to: '/tableau-de-bord', label: 'Tableau de bord' },
];

export function Navbar() {
  const [open, setOpen] = useState(false);
  const linkClass = ({ isActive }: { isActive: boolean }) =>
    `rounded-lg px-3 py-2 text-base font-medium transition ${
      isActive ? 'bg-brand-50 text-brand-700' : 'text-slate-700 hover:text-brand-700'
    }`;

  return (
    <header className="sticky top-0 z-20 border-b border-slate-200 bg-paper/90 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4">
        <Logo />
        <nav className="hidden items-center gap-1 md:flex" aria-label="Navigation principale">
          {links.map((l) => (
            <NavLink key={l.to} to={l.to} end className={linkClass}>
              {l.label}
            </NavLink>
          ))}
        </nav>
        <div className="hidden md:block">
          <LinkButton to="/connexion" variant="secondary" onClick={() => setOpen(false)}>
            <LogIn size={18} /> Connexion
          </LinkButton>
        </div>
        <button
          className="flex h-11 w-11 items-center justify-center rounded-lg md:hidden"
          aria-label={open ? 'Fermer le menu' : 'Ouvrir le menu'}
          aria-expanded={open}
          onClick={() => setOpen((v) => !v)}
        >
          {open ? <X /> : <Menu />}
        </button>
      </div>
      {open && (
        <nav
          className="flex flex-col gap-1 border-t border-slate-200 px-4 py-3 md:hidden"
          aria-label="Navigation mobile"
        >
          {links.map((l) => (
            <NavLink key={l.to} to={l.to} end className={linkClass} onClick={() => setOpen(false)}>
              {l.label}
            </NavLink>
          ))}
          <LinkButton to="/connexion" variant="secondary" onClick={() => setOpen(false)}>
            <LogIn size={18} /> Connexion
          </LinkButton>
        </nav>
      )}
    </header>
  );
}
