import { Construction } from 'lucide-react';
import { LinkButton } from '../../components/ui/Button';

interface PlaceholderPageProps {
  title: string;
  description: string;
}

export function PlaceholderPage({ title, description }: PlaceholderPageProps) {
  return (
    <section className="mx-auto max-w-2xl px-4 py-24 text-center">
      <Construction className="mx-auto text-brand-600" size={36} />
      <h1 className="mt-4 font-display text-3xl font-extrabold">{title}</h1>
      <p className="mt-3 text-lg text-slate-700">{description}</p>
      <div className="mt-8">
        <LinkButton to="/" variant="secondary">
          Retour à l’accueil
        </LinkButton>
      </div>
    </section>
  );
}
