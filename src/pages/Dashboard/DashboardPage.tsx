import { ArrowRight, BookOpen, Home, MessageSquareText } from 'lucide-react';
import { Badge } from '../../components/ui/Badge';
import { LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { ProgressBar } from '../../components/ui/ProgressBar';
import { MathIconBadge } from '../../components/common/MathIconBadge';
import { StreakIndicator } from '../../components/common/StreakIndicator';
import { demoDashboardData } from '../../features/progress';
import { useProfile } from '../../contexts';

/** Tableau de bord élève Sprint 2 (données de démonstration). */
export function DashboardPage() {
  const { profile } = useProfile();
  const { overallProgress, streakDays, recentActivities, topicProgress, recommendedLesson } =
    demoDashboardData;
  const profileName = profile?.display_name?.trim();
  const fullName = [profile?.first_name, profile?.last_name].filter(Boolean).join(' ').trim();
  const nameCandidate = profileName || fullName;
  const displayName = nameCandidate.toLocaleLowerCase('fr') === 'à renseigner' ? '' : nameCandidate;

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:py-10">
      {/* En-tête */}
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <h1 className="font-display text-3xl font-bold tracking-tight text-ink sm:text-4xl">
            {displayName
              ? `Bonjour, ${displayName} ! Ravi de vous retrouver.`
              : 'Bonjour ! Ravi de vous retrouver.'}
          </h1>
          <p className="mt-1 text-sm text-muted sm:text-base">
            {profile?.school_level?.name && profile.school_year
              ? `${profile.school_level.name} · Année scolaire ${profile.school_year}`
              : 'Voici ton espace personnel MathsPilot AI.'}
            {profile?.school_name ? ` · ${profile.school_name}` : ''}
          </p>
        </div>
        <div className="flex shrink-0 flex-col gap-2 sm:flex-row">
          <LinkButton to="/profil" variant="outline" className="w-full sm:w-auto">
            Modifier mon profil
          </LinkButton>
          <LinkButton to="/tuteur" className="w-full sm:w-auto">
            Poser une question au tuteur
          </LinkButton>
        </div>
      </div>

      {/* KPIs */}
      <div className="mt-8 grid gap-5 md:grid-cols-3">
        <Card className="flex flex-col justify-between gap-4">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-muted">
              PROGRESSION GÉNÉRALE
            </p>
            <p className="mt-2 font-display text-3xl font-bold text-ink">{overallProgress} %</p>
          </div>
          <ProgressBar value={overallProgress} showValue={false} />
        </Card>

        <Card className="flex flex-col justify-between gap-4">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-muted">
              SÉRIE EN COURS
            </p>
            <p className="mt-2 font-display text-3xl font-bold text-ink">7 jours</p>
          </div>
          <div className="space-y-2">
            <StreakIndicator activeDays={streakDays} />
            <p className="text-xs text-muted">Plus qu&apos;un jour pour garder ta série !</p>
          </div>
        </Card>

        <Card className="flex flex-col justify-between gap-4">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-muted">
              OBJECTIF DU JOUR
            </p>
            <p className="mt-2 font-display text-3xl font-bold text-ink">
              {profile ? `${profile.daily_goal_minutes} min` : '—'}
            </p>
            <p className="mt-1 text-sm text-muted">Temps quotidien choisi pour tes révisions.</p>
          </div>
          <LinkButton to="/apprendre" variant="soft" className="w-full sm:w-fit">
            Continuer <ArrowRight size={15} />
          </LinkButton>
        </Card>
      </div>

      {/* Grille principale 2 colonnes */}
      <div className="mt-8 grid gap-6 lg:grid-cols-3">
        {/* Colonne gauche (2/3) */}
        <Card className="lg:col-span-2">
          <div className="flex items-center justify-between gap-2">
            <h2 className="font-display text-xl font-bold text-ink">Activités récentes</h2>
            <Badge variant="soft">Cette semaine</Badge>
          </div>

          <ul className="mt-5 divide-y divide-slate-100">
            {recentActivities.map((activity) => (
              <li
                key={activity.id}
                className="flex flex-wrap items-center justify-between gap-3 py-3.5 first:pt-0 last:pb-0"
              >
                <div className="flex items-center gap-3">
                  <MathIconBadge symbol={activity.symbol} size="sm" />
                  <div>
                    <p className="text-sm font-semibold text-ink">{activity.title}</p>
                    <p className="text-xs text-muted">{activity.dateLabel}</p>
                  </div>
                </div>
                <Badge variant={activity.completed ? 'success' : 'neutral'}>
                  {activity.result}
                </Badge>
              </li>
            ))}
          </ul>
        </Card>

        {/* Colonne droite (1/3) */}
        <div className="flex flex-col gap-6">
          <Card>
            <h2 className="font-display text-base font-bold text-ink">Progression par notion</h2>
            <div className="mt-4 space-y-4">
              {topicProgress.map((topic) => (
                <ProgressBar key={topic.id} label={topic.label} value={topic.percent} />
              ))}
            </div>
          </Card>

          <Card variant="highlight">
            <p className="text-xs font-semibold uppercase tracking-wider text-brand-700">
              PROCHAINE LEÇON RECOMMANDÉE
            </p>
            <h3 className="mt-2 font-display text-lg font-bold text-ink">
              {recommendedLesson.title}
            </h3>
            <p className="mt-1 text-xs text-muted">
              {recommendedLesson.domain} · {recommendedLesson.duration}
            </p>
            <LinkButton to="/apprendre" className="mt-4 w-full">
              Reprendre la leçon
            </LinkButton>
          </Card>

          <Card>
            <h2 className="font-display text-base font-bold text-ink">Accès rapide</h2>
            <div className="mt-3 flex flex-col gap-2">
              <LinkButton to="/apprendre" variant="outline" className="w-full justify-start">
                <BookOpen size={16} /> Aller à l&apos;apprentissage
              </LinkButton>
              <LinkButton to="/tuteur" variant="outline" className="w-full justify-start">
                <MessageSquareText size={16} /> Ouvrir le tuteur IA
              </LinkButton>
              <LinkButton to="/" variant="outline" className="w-full justify-start">
                <Home size={16} /> Retour à l&apos;accueil
              </LinkButton>
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
}
