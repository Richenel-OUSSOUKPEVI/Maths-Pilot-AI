import { ArrowRight, BookOpen, Home, MessageSquareText } from 'lucide-react';
import { LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { useProfile } from '../../contexts';

/** Tableau de bord élève avec les données réelles disponibles. */
export function DashboardPage() {
  const { profile } = useProfile();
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
            <p className="mt-2 font-display text-lg font-bold text-ink">Aucune donnée disponible</p>
            <p className="mt-1 text-sm text-muted">
              Les résultats apparaîtront après tes premières activités.
            </p>
          </div>
        </Card>

        <Card className="flex flex-col justify-between gap-4">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-muted">
              SÉRIE EN COURS
            </p>
            <p className="mt-2 font-display text-lg font-bold text-ink">Aucune série enregistrée</p>
            <p className="mt-1 text-sm text-muted">
              Ta série apparaîtra après tes premières séances.
            </p>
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

      {/* Activités et progression */}
      <div className="mt-8 grid gap-6 lg:grid-cols-3">
        <Card className="lg:col-span-2">
          <div className="flex items-center justify-between gap-2">
            <h2 className="font-display text-xl font-bold text-ink">Activités récentes</h2>
          </div>

          <p className="mt-5 py-8 text-center text-sm text-muted" role="status">
            Aucune activité récente. Tes leçons et exercices réalisés apparaîtront ici.
          </p>
        </Card>

        <div className="flex flex-col gap-6">
          <Card>
            <h2 className="font-display text-base font-bold text-ink">Progression par notion</h2>
            <p className="mt-3 text-sm leading-relaxed text-muted" role="status">
              Aucune progression par notion n&apos;est disponible pour le moment.
            </p>
          </Card>

          <Card variant="highlight">
            <p className="text-xs font-semibold uppercase tracking-wider text-brand-700">
              LEÇON RECOMMANDÉE
            </p>
            <h3 className="mt-2 font-display text-lg font-bold text-ink">
              Aucune recommandation pour le moment
            </h3>
            <p className="mt-1 text-sm text-muted">
              Explore les chapitres disponibles pour choisir la suite.
            </p>
            <LinkButton to="/apprendre" className="mt-4 w-full">
              Parcourir les chapitres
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
