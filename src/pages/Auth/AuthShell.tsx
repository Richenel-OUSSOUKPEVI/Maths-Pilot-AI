import type { ReactNode } from 'react';
import { Card } from '../../components/ui/Card';

export function AuthShell({
  title,
  description,
  children,
}: {
  title: string;
  description: string;
  children: ReactNode;
}) {
  return (
    <section className="mx-auto flex min-h-[calc(100vh-12rem)] max-w-lg items-center px-4 py-10">
      <Card className="w-full p-6 sm:p-8">
        <h1 className="font-display text-2xl font-bold text-ink sm:text-3xl">{title}</h1>
        <p className="mt-2 text-sm leading-relaxed text-muted">{description}</p>
        <div className="mt-6">{children}</div>
      </Card>
    </section>
  );
}
