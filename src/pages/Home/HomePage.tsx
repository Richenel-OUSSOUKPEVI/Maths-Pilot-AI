import { BookOpen, LineChart, MessageSquareText, ArrowRight } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Badge } from '../../components/ui/Badge';
import { LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { ChatBubble } from '../../components/common/ChatBubble';
import { ConnectionBadge } from '../../components/common/ConnectionBadge';
import { MathIconBadge } from '../../components/common/MathIconBadge';

const pillars = [
  {
    icon: MessageSquareText,
    title: 'Un tuteur qui guide',
    text: 'Au lieu de donner la réponse brute, le tuteur pose les bonnes étapes et aide à corriger chaque erreur.',
  },
  {
    icon: BookOpen,
    title: 'Des chapitres organisés',
    text: 'Tout le programme de 3e classé par domaine, avec fiches de cours et exercices ciblés.',
  },
  {
    icon: LineChart,
    title: 'Un suivi visible',
    text: 'Progression par notion, série quotidienne et objectifs simples pour rester régulier.',
  },
];

const popularChapters = [
  {
    symbol: 'x = ?',
    title: 'Équations du premier degré',
    domain: 'Algèbre',
    level: 'Facile' as const,
    levelVariant: 'easy' as const,
  },
  {
    symbol: '△',
    title: 'Théorème de Thalès',
    domain: 'Géométrie',
    level: 'Moyen' as const,
    levelVariant: 'medium' as const,
  },
  {
    symbol: 'f(x)',
    title: 'Fonctions affines',
    domain: 'Fonctions',
    level: 'Moyen' as const,
    levelVariant: 'medium' as const,
  },
];

const steps = [
  {
    number: '1',
    title: 'Tu explores un chapitre',
    text: 'Choisis une notion du programme de 3e et révise les bases.',
  },
  {
    number: '2',
    title: 'Tu dialogues avec le tuteur',
    text: 'Pose ta question ou envoie ton calcul pour être guidé pas à pas.',
  },
  {
    number: '3',
    title: 'Tu vois ta progression',
    text: 'Suis tes résultats et garde ta série active chaque semaine.',
  },
];

const previewPrompts = ['Résoudre 2x + 5 = 13', 'Le théorème de Thalès', 'Une fonction affine'];

/** Page d'accueil MathsPilot AI alignée sur le prototype Momen Sprint 2. */
export function HomePage() {
  return (
    <div className="bg-white">
      {/* Hero */}
      <section className="mx-auto max-w-4xl px-4 pb-12 pt-12 text-center sm:pt-16">
        <div className="flex flex-wrap items-center justify-center gap-2">
          <Badge variant="soft">Mathématiques · Classe de 3e · Programme du Bénin</Badge>
          <ConnectionBadge />
        </div>

        <h1 className="mt-6 font-display text-3xl font-extrabold leading-tight tracking-tight text-ink sm:text-5xl">
          Comprendre les mathématiques, pas seulement les réciter.
        </h1>

        <p className="mx-auto mt-5 max-w-2xl text-base leading-relaxed text-muted sm:text-lg">
          MathsPilot AI t&apos;accompagne pas à pas : le tuteur te guide, repère tes erreurs et
          adapte ses explications à ton niveau, pour réussir ton année de troisième.
        </p>

        <div className="mt-8 flex flex-col items-center justify-center gap-3 sm:flex-row">
          <LinkButton to="/tableau-de-bord" className="w-full sm:w-auto">
            Découvrir mon tableau de bord
          </LinkButton>
          <LinkButton to="/apprendre" variant="outline" className="w-full sm:w-auto">
            Voir les chapitres
          </LinkButton>
        </div>

        <p className="mt-5 text-xs font-medium tracking-wide text-muted sm:text-sm">
          Algèbre · Fonctions · Géométrie · Probabilités
        </p>
      </section>

      {/* Aperçu du tuteur IA */}
      <section className="mx-auto max-w-3xl px-4 pb-16">
        <Card variant="highlight" className="p-5 sm:p-7">
          <div className="mb-4 flex flex-wrap items-center justify-between gap-2 border-b border-brand-200/70 pb-3">
            <div>
              <p className="font-display text-base font-bold text-ink">Ton tuteur MathsPilot</p>
              <p className="text-xs text-muted">Guidage étape par étape · Aperçu</p>
            </div>
            <Badge variant="soft">Prototype Sprint 2</Badge>
          </div>

          <div className="space-y-3">
            <ChatBubble sender="user" text="Je n'arrive pas à résoudre : 2x + 5 = 13" />
            <ChatBubble
              sender="tutor"
              text="Pas de souci ! Commence par isoler le terme en x en soustrayant 5 des deux côtés de l'égalité :"
              formula="2x + 5 = 13  →  2x = 13 − 5 = 8  →  x = 4"
            />
          </div>

          <div className="mt-5 flex flex-wrap items-center gap-2 border-t border-brand-200/70 pt-4">
            <span className="text-xs font-semibold text-muted">Essayer :</span>
            {previewPrompts.map((prompt) => (
              <Link
                key={prompt}
                to="/tuteur"
                state={{ initialPrompt: prompt }}
                className="rounded-full border border-brand-200 bg-white px-3 py-1.5 text-xs font-semibold text-brand-700 transition hover:bg-brand-100"
              >
                {prompt}
              </Link>
            ))}
          </div>
        </Card>
      </section>

      {/* Tout pour progresser */}
      <section className="border-t border-slate-200 bg-paper py-14">
        <div className="mx-auto max-w-6xl px-4">
          <h2 className="text-center font-display text-2xl font-bold text-ink sm:text-3xl">
            Tout pour progresser, au même endroit
          </h2>
          <div className="mt-8 grid gap-5 md:grid-cols-3">
            {pillars.map(({ icon: Icon, title, text }) => (
              <Card key={title}>
                <span className="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-brand-100 text-brand-600">
                  <Icon size={20} />
                </span>
                <h3 className="mt-4 font-display text-lg font-bold text-ink">{title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-muted">{text}</p>
              </Card>
            ))}
          </div>
        </div>
      </section>

      {/* Chapitres populaires en 3e */}
      <section className="py-14">
        <div className="mx-auto max-w-6xl px-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h2 className="font-display text-2xl font-bold text-ink sm:text-3xl">
              Chapitres populaires en 3e
            </h2>
            <Link
              to="/apprendre"
              className="inline-flex items-center gap-1 text-sm font-semibold text-brand-600 hover:text-brand-700"
            >
              Tous les chapitres <ArrowRight size={16} />
            </Link>
          </div>
          <div className="mt-6 grid gap-5 md:grid-cols-3">
            {popularChapters.map((chapter) => (
              <Card key={chapter.title} className="flex flex-col justify-between gap-4">
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-center gap-3">
                    <MathIconBadge symbol={chapter.symbol} />
                    <div>
                      <h3 className="font-display text-base font-bold text-ink">{chapter.title}</h3>
                      <p className="text-xs text-muted">{chapter.domain}</p>
                    </div>
                  </div>
                  <Badge variant={chapter.levelVariant}>{chapter.level}</Badge>
                </div>
                <LinkButton to="/apprendre" variant="outline" className="w-full">
                  Ouvrir le chapitre
                </LinkButton>
              </Card>
            ))}
          </div>
        </div>
      </section>

      {/* Comment ça marche ? */}
      <section className="mx-auto max-w-6xl px-4 pb-14">
        <Card variant="highlight" className="p-6 sm:p-8">
          <h2 className="text-center font-display text-2xl font-bold text-ink">
            Comment ça marche ?
          </h2>
          <div className="mt-8 grid gap-6 md:grid-cols-3">
            {steps.map((step) => (
              <div key={step.number} className="flex items-start gap-3.5">
                <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-brand-600 font-display text-sm font-bold text-white">
                  {step.number}
                </span>
                <div>
                  <h3 className="font-display text-base font-bold text-ink">{step.title}</h3>
                  <p className="mt-1 text-sm text-muted">{step.text}</p>
                </div>
              </div>
            ))}
          </div>
        </Card>
      </section>

      {/* CTA final */}
      <section className="bg-brand-600 py-12 text-white">
        <div className="mx-auto flex max-w-4xl flex-col items-center justify-between gap-6 px-4 text-center md:flex-row md:text-left">
          <div>
            <h2 className="font-display text-2xl font-bold">
              Prêt à mieux comprendre les mathématiques ?
            </h2>
            <p className="mt-1 text-sm text-brand-100">
              Accède à ton tableau de bord et commence un chapitre adapté à ton niveau.
            </p>
          </div>
          <LinkButton
            to="/tableau-de-bord"
            variant="outline"
            className="shrink-0 border-white bg-white text-brand-700 hover:bg-brand-50"
          >
            Ouvrir mon tableau de bord
          </LinkButton>
        </div>
      </section>
    </div>
  );
}
