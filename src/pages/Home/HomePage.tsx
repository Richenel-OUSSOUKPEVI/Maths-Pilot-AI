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
    <div className="home-page">
      <div className="home-math-background" aria-hidden="true">
        <svg
          className="home-math-background__motif home-math-background__solids home-math-background__float"
          viewBox="0 0 360 290"
          focusable="false"
        >
          <g fill="none" stroke="#438f80" strokeWidth="4" strokeLinejoin="round">
            <path d="M42 72 91 43l51 29v60l-51 30-49-30Z" fill="#d6eee8" fillOpacity=".55" />
            <path d="m42 72 50 29 50-29M92 101v61" />
            <path
              d="M219 43a52 52 0 1 0 0 104 52 52 0 0 0 0-104Z"
              fill="#fff0c9"
              fillOpacity=".55"
              stroke="#d7a94d"
            />
            <ellipse cx="219" cy="95" rx="52" ry="20" stroke="#d7a94d" />
            <ellipse cx="219" cy="95" rx="24" ry="52" stroke="#d7a94d" />
            <path d="m51 222 36-54 37 54-37 31Z" fill="#e5e9fa" fillOpacity=".6" stroke="#7089c2" />
            <path d="m87 168 38 54M124 222l-37 31" stroke="#7089c2" />
            <path
              d="M200 185h60v60h-60zM200 185c0-14 13-25 30-25s30 11 30 25M200 245c0 14 13 25 30 25s30-11 30-25"
              fill="#e5e9fa"
              fillOpacity=".4"
              stroke="#7089c2"
            />
          </g>
          <g
            fill="#547e76"
            fontFamily="sans-serif"
            fontSize="13"
            fontWeight="700"
            textAnchor="middle"
          >
            <text x="91" y="184">
              CUBE
            </text>
            <text x="219" y="164">
              SPHÈRE
            </text>
            <text x="87" y="277">
              PRISME
            </text>
            <text x="230" y="286">
              CYLINDRE
            </text>
          </g>
        </svg>

        <svg
          className="home-math-background__motif home-math-background__pythagoras home-math-background__float home-math-background__float--slow"
          viewBox="0 0 480 350"
          focusable="false"
        >
          <rect x="14" y="12" width="452" height="326" rx="28" fill="#fff" fillOpacity=".55" />
          <text
            x="240"
            y="48"
            textAnchor="middle"
            fill="#397f73"
            fontFamily="sans-serif"
            fontSize="29"
            fontWeight="700"
          >
            a² + b² = c²
          </text>
          <path
            d="M150 230h120V140Z"
            fill="#d8eee8"
            fillOpacity=".8"
            stroke="#438f80"
            strokeWidth="4"
            strokeLinejoin="round"
          />
          <path
            d="M150 230h120v120H150Z"
            fill="#9bd6c8"
            fillOpacity=".24"
            stroke="#438f80"
            strokeWidth="3"
          />
          <path
            d="M270 140h90v90h-90Z"
            fill="#f4d98e"
            fillOpacity=".28"
            stroke="#d7a94d"
            strokeWidth="3"
          />
          <path
            d="m150 230 120-90 90 120-120 90Z"
            fill="#a9b9e4"
            fillOpacity=".2"
            stroke="#7089c2"
            strokeWidth="3"
          />
          <path d="M250 210v20h20" fill="none" stroke="#438f80" strokeWidth="3" />
          <text
            x="210"
            y="260"
            textAnchor="middle"
            fill="#397f73"
            fontFamily="sans-serif"
            fontSize="20"
            fontWeight="700"
          >
            a
          </text>
          <text
            x="305"
            y="192"
            textAnchor="middle"
            fill="#9c762e"
            fontFamily="sans-serif"
            fontSize="20"
            fontWeight="700"
          >
            b
          </text>
          <text
            x="205"
            y="168"
            textAnchor="middle"
            fill="#5474bd"
            fontFamily="sans-serif"
            fontSize="20"
            fontWeight="700"
            transform="rotate(-37 205 168)"
          >
            c
          </text>
        </svg>

        <span className="home-math-background__symbol home-math-background__symbol--one">π</span>
        <span className="home-math-background__symbol home-math-background__symbol--two">x²</span>
        <span className="home-math-background__symbol home-math-background__symbol--three">△</span>
      </div>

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

      {/* Tout pour progresser */}
      <section className="border-t border-slate-200 bg-white/55 py-14 backdrop-blur-[2px]">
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
      <section className="bg-brand-600/90 py-12 text-white backdrop-blur-[2px]">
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
