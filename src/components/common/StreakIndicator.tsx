const DAYS = ['L', 'M', 'M', 'J', 'V', 'S', 'D'] as const;

interface StreakIndicatorProps {
  activeDays: number;
}

/** Indicateur visuel de série hebdomadaire sur 7 jours. */
export function StreakIndicator({ activeDays }: StreakIndicatorProps) {
  const clamped = Math.max(0, Math.min(7, activeDays));

  return (
    <div className="flex items-center gap-1.5" aria-label={`${clamped} jours actifs sur 7`}>
      {DAYS.map((day, index) => {
        const active = index < clamped;
        return (
          <div key={`${day}-${index}`} className="flex flex-col items-center gap-1">
            <span
              className={`h-5 w-2.5 rounded-full transition-colors ${
                active ? 'bg-brand-600' : 'bg-brand-200/70'
              }`}
            />
            <span className="text-[11px] font-medium text-muted">{day}</span>
          </div>
        );
      })}
    </div>
  );
}
