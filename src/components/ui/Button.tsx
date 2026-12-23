import type { ButtonHTMLAttributes, ReactNode } from 'react';
import { Link, type LinkProps } from 'react-router-dom';

type Variant = 'primary' | 'secondary' | 'soft' | 'outline';

const styles: Record<Variant, string> = {
  primary: 'bg-brand-600 text-white hover:bg-brand-700 shadow-sm',
  secondary:
    'bg-white text-ink border border-slate-300 hover:border-brand-600 hover:text-brand-700',
  soft: 'bg-brand-100 text-brand-700 hover:bg-brand-200/70',
  outline: 'bg-white text-ink border border-slate-200 hover:bg-surface-subtle',
};

const base =
  'inline-flex min-h-[42px] items-center justify-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold transition focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-600 focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50';

interface LinkButtonProps {
  to: string;
  variant?: Variant;
  children: ReactNode;
  className?: string;
  state?: LinkProps['state'];
  onClick?: () => void;
}

/** Lien stylisé comme un bouton réutilisable. */
export function LinkButton({
  to,
  variant = 'primary',
  children,
  className = '',
  state,
  onClick,
}: LinkButtonProps) {
  return (
    <Link
      to={to}
      state={state}
      onClick={onClick}
      className={`${base} ${styles[variant]} ${className}`}
    >
      {children}
    </Link>
  );
}

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
}

/** Bouton d'action réutilisable avec variantes visuelles cohérentes. */
export function Button({ variant = 'primary', className = '', ...props }: ButtonProps) {
  return <button className={`${base} ${styles[variant]} ${className}`} {...props} />;
}
