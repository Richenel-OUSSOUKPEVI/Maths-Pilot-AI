import { BookOpen, LineChart, MessageSquareText, ArrowRight } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Badge } from '../../components/ui/Badge';
import { LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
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

/** Page d'accueil du MVP Maths-Pilot-AI. */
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
          Les maths, c'est plus facile quand on apprend en s'amusant !
        </h1>

        <p className="mx-auto mt-5 max-w-2xl text-base leading-relaxed text-muted sm:text-lg">
          Avec Maths-Pilot-AI, découvre les mathématiques autrement. Apprends à ton rythme, pose tes
          questions et progresse avec ton tuteur intelligent. Ici, tu as le droit de te tromper :
          chaque erreur est une occasion d'apprendre !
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

      {/* Illustration mathématique animée */}
      <section className="mx-auto max-w-5xl px-4 pb-16" aria-hidden="true">
        <div className="home-math-scene h-56 overflow-hidden rounded-3xl border border-brand-100 shadow-sm sm:h-72">
          <svg
            viewBox="0 0 1200 420"
            className="h-full w-full"
            preserveAspectRatio="xMidYMid slice"
            focusable="false"
          >
            <defs>
              <linearGradient id="home-scene-background" x1="0" y1="0" x2="1" y2="1">
                <stop offset="0%" stopColor="#effcf8" />
                <stop offset="55%" stopColor="#f5f9ff" />
                <stop offset="100%" stopColor="#fff8e8" />
              </linearGradient>
              <linearGradient id="home-scene-page" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stopColor="#ffffff" />
                <stop offset="100%" stopColor="#e6f5f1" />
              </linearGradient>
              <radialGradient id="home-scene-glow">
                <stop offset="0%" stopColor="#b8eee0" stopOpacity=".65" />
                <stop offset="100%" stopColor="#b8eee0" stopOpacity="0" />
              </radialGradient>
            </defs>

            <rect width="1200" height="420" fill="url(#home-scene-background)" />
            <circle cx="220" cy="85" r="190" fill="url(#home-scene-glow)" />
            <circle cx="1010" cy="345" r="230" fill="url(#home-scene-glow)" />
            <path
              d="M0 330C170 280 250 385 435 340s275-74 430-25 218 31 335-9v114H0Z"
              fill="#dff4ed"
              opacity=".58"
            />
            <path
              d="M0 365c180-42 305 34 480 0s307-43 454-7 190 19 266-5v67H0Z"
              fill="#d4eee9"
              opacity=".56"
            />

            <g className="home-math-scene__float home-math-scene__float--slow">
              <rect x="128" y="92" width="148" height="66" rx="20" fill="#fff" opacity=".88" />
              <text x="202" y="135" textAnchor="middle" fill="#287d70" fontSize="29" fontWeight="700">
                x + y
              </text>
            </g>
            <g className="home-math-scene__float home-math-scene__float--quick">
              <circle cx="1020" cy="115" r="43" fill="#fff" opacity=".86" />
              <text x="1020" y="126" textAnchor="middle" fill="#e39b35" fontSize="35" fontWeight="700">
                π
              </text>
            </g>
            <g className="home-math-scene__float home-math-scene__float--slow">
              <rect x="890" y="255" width="156" height="62" rx="19" fill="#fff" opacity=".88" />
              <text x="968" y="295" textAnchor="middle" fill="#5474bd" fontSize="25" fontWeight="700">
                a² + b²
              </text>
            </g>
            <g className="home-math-scene__float home-math-scene__float--quick">
              <path d="m338 91 28 49h-56Z" fill="#f4c76e" opacity=".9" />
              <path d="m338 106 15 26h-30Z" fill="#fff8e8" />
            </g>

            <g className="home-math-scene__float">
              <path
                d="M404 184c55-25 109-25 164 0v142c-55-25-109-25-164 0Z"
                fill="url(#home-scene-page)"
                stroke="#9bcfc3"
                strokeWidth="4"
                strokeLinejoin="round"
              />
              <path
                d="M568 184c55-25 109-25 164 0v142c-55-25-109-25-164 0Z"
                fill="#fff"
                stroke="#9bcfc3"
                strokeWidth="4"
                strokeLinejoin="round"
              />
              <path d="M568 187v138" stroke="#83bdb0" strokeWidth="4" />
              <path d="M433 218c35-12 69-12 101 0M433 244c35-12 69-12 101 0M433 270c35-12 69-12 101 0" fill="none" stroke="#b4dbd2" strokeWidth="5" strokeLinecap="round" />
              <path d="M601 218c35-12 69-12 101 0M601 244c35-12 69-12 101 0M601 270c35-12 69-12 101 0" fill="none" stroke="#b4dbd2" strokeWidth="5" strokeLinecap="round" />
            </g>

            <g className="home-math-scene__float home-math-scene__float--quick">
              <circle cx="790" cy="111" r="29" fill="#fff" opacity=".8" />
              <path d="m790 91 17 31h-34Z" fill="none" stroke="#e39b35" strokeWidth="4" strokeLinejoin="round" />
            </g>
            <path
              className="home-math-scene__graph"
              d="m774 280 44-35 43 16 48-66"
              fill="none"
              stroke="#5c8acb"
              strokeWidth="5"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <g className="home-math-scene__spark" fill="#e7ad4b">
              <path d="m300 244 7 19 19 7-19 7-7 19-7-19-19-7 19-7Z" />
              <path d="m840 91 5 13 13 5-13 5-5 13-5-13-13-5 13-5Z" />
            </g>
            <circle cx="362" cy="315" r="6" fill="#69b6a5" />
            <circle cx="817" cy="339" r="5" fill="#e7ad4b" />
            <circle cx="1101" cy="211" r="7" fill="#86a7dc" />
          </svg>
        </div>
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
