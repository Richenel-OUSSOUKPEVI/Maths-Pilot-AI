import type { ReactNode } from 'react';

export type BadgeVariant = 'brand' | 'soft' | 'neutral' | 'easy' | 'medium' | 'hard' | 'success';

const badgeStyles: Record<BadgeVariant, string> = {
  brand: 'bg-brand-600 text-white',
  soft: 'bg-brand-100 text-brand-700',
  neutral: 'bg-surface-subtle text-muted',
  easy: 'bg-emerald-50 text-emerald-700 border border-emerald-200/70',
  medium: 'bg-slate-100 text-slate-700 border border-slate-200',
  hard: 'bg-rose-50 text-rose-700 border border-rose-200/70',
  success: 'bg-emerald-50 text-emerald-700',
};

interface BadgeProps {
  children: ReactNode;
  variant?: BadgeVariant;
  className?: string;
}

/** Pastille d'état ou de niveau réutilisable. */
export function Badge({ children, variant = 'neutral', className = '' }: BadgeProps) {
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${badgeStyles[variant]} ${className}`}
    >
      {children}
    </span>
  );
}
