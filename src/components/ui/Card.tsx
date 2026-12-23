import type { ReactNode } from 'react';

type CardVariant = 'default' | 'highlight' | 'subtle';

const variantStyles: Record<CardVariant, string> = {
  default: 'border border-slate-200 bg-white',
  highlight: 'border border-brand-200/80 bg-brand-50',
  subtle: 'border border-slate-200 bg-surface-soft',
};

interface CardProps {
  children: ReactNode;
  variant?: CardVariant;
  className?: string;
}

/** Conteneur carte réutilisable respectant la charte MathsPilot AI. */
export function Card({ children, variant = 'default', className = '' }: CardProps) {
  return <div className={`rounded-xl p-5 ${variantStyles[variant]} ${className}`}>{children}</div>;
}
