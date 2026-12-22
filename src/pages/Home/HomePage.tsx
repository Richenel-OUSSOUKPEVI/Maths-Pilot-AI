import { Sparkles, WifiOff, Mic, ShieldCheck } from 'lucide-react';
import { LinkButton } from '../../components/ui/Button';
import { ConnectionBadge } from '../../components/common/ConnectionBadge';
import { APP_TAGLINE } from '../../config/env';

const pillars = [
  {
    icon: Sparkles,
    title: 'Un tuteur qui s’adapte',
    text: 'Des explications au rythme de chaque élève de 3e.',
  },
  { icon: Mic, title: 'Écrit et voix', text: 'Poser sa question à l’écrit, bientôt à l’oral.' },
  {
    icon: WifiOff,
    title: 'Pensé pour la faible connexion',
    text: 'Des pages légères, utilisables sur réseau limité.',
  },
  {
    icon: ShieldCheck,
    title: 'Un espace sûr',
    text: 'Comptes protégés et données d’élèves respectées.',
  },
];

export function HomePage() {
  return (
    <>
      <section className="mx-auto grid max-w-6xl items-center gap-12 px-4 py-16 md:grid-cols-2 md:py-24">
        <div>
          <ConnectionBadge />
          <h1 className="mt-6 font-display text-4xl font-extrabold leading-tight tracking-tight sm:text-5xl">
            Les maths de 3e, expliquées pas à pas.
          </h1>
          <p className="mt-5 max-w-prose text-lg leading-relaxed text-slate-700">
            {APP_TAGLINE}. MathsPilot AI accompagne chaque élève avec un tuteur patient, disponible
            à tout moment.
          </p>
          <div className="mt-8 flex flex-wrap gap-3">
            <LinkButton to="/tuteur">Découvrir le tuteur IA</LinkButton>
            <LinkButton to="/connexion" variant="secondary">
              Se connecter
            </LinkButton>
          </div>
        </div>
        <div className="rounded-3xl bg-ink p-8 text-white shadow-xl" aria-hidden="true">
          <p className="font-mono text-sm text-brand-100">Théorème de Pythagore</p>
          <p className="mt-4 font-display text-5xl font-bold">a² + b² = c²</p>
          <div className="mt-8 rounded-xl bg-white/10 p-4 text-sm leading-relaxed">
            Tuteur : Si les côtés de l’angle droit mesurent 3 et 4, que vaut c² ?
          </div>
        </div>
      </section>
      <section className="border-y border-slate-200 bg-white">
        <div className="mx-auto grid max-w-6xl gap-8 px-4 py-14 sm:grid-cols-2 lg:grid-cols-4">
          {pillars.map(({ icon: Icon, title, text }) => (
            <div key={title}>
              <Icon className="text-brand-600" size={26} />
              <h2 className="mt-3 font-display text-lg font-bold">{title}</h2>
              <p className="mt-1 text-slate-700">{text}</p>
            </div>
          ))}
        </div>
      </section>
    </>
  );
}
