import type { ButtonHTMLAttributes } from 'react';
import { Link } from 'react-router-dom';
import type { ReactNode } from 'react';

type Variant = 'primary' | 'secondary';

const styles: Record<Variant, string> = {
  primary: 'bg-brand-600 text-white hover:bg-brand-700 shadow-sm',
  secondary:
    'bg-white text-ink border border-slate-300 hover:border-brand-600 hover:text-brand-700',
};

const base =
  'inline-flex min-h-[44px] items-center justify-center gap-2 rounded-xl px-5 text-base font-semibold transition focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-600 focus-visible:ring-offset-2';

interface LinkButtonProps {
  to: string;
  variant?: Variant;
  children: ReactNode;
  onClick?: () => void;
}

export function LinkButton({ to, variant = 'primary', children, onClick }: LinkButtonProps) {
  return (
    <Link to={to} onClick={onClick} className={`${base} ${styles[variant]}`}>
      {children}
    </Link>
  );
}

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
}

export function Button({ variant = 'primary', className = '', ...props }: ButtonProps) {
  return <button className={`${base} ${styles[variant]} ${className}`} {...props} />;
}
