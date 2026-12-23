interface MathIconBadgeProps {
  symbol: string;
  size?: 'sm' | 'md';
}

/** Vignette carrée affichant un symbole mathématique dans un fond bleu doux. */
export function MathIconBadge({ symbol, size = 'md' }: MathIconBadgeProps) {
  const dimensions = size === 'sm' ? 'h-9 w-9 text-xs' : 'h-11 w-11 text-sm';

  return (
    <span
      className={`inline-flex shrink-0 items-center justify-center rounded-xl bg-brand-100 font-display font-bold text-brand-600 ${dimensions}`}
      aria-hidden="true"
    >
      {symbol}
    </span>
  );
}
