import { useMemo, useState } from 'react';
import { Search, X } from 'lucide-react';
import { Badge, type BadgeVariant } from '../../components/ui/Badge';
import { Button, LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { ProgressBar } from '../../components/ui/ProgressBar';
import { MathIconBadge } from '../../components/common/MathIconBadge';
import {
  CHAPTER_CATEGORIES,
  demoChapters,
  normalizeSearchText,
  type ChapterCategory,
  type ChapterItem,
  type DifficultyLevel,
} from '../../features/learning';

type FilterCategory = 'Tous' | ChapterCategory;

const difficultyVariant: Record<DifficultyLevel, BadgeVariant> = {
  Facile: 'easy',
  Moyen: 'medium',
  Difficile: 'hard',
};

/** Espace apprentissage avec recherche et filtrage par catégorie fonctionnels. */
export function LearningPage() {
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<FilterCategory>('Tous');
  const [selectedLesson, setSelectedLesson] = useState<ChapterItem | null>(null);

  const filteredChapters = useMemo(() => {
    const normalizedQuery = normalizeSearchText(searchQuery);
    return demoChapters.filter((chapter) => {
      const matchesCategory = selectedCategory === 'Tous' || chapter.category === selectedCategory;
      if (!matchesCategory) return false;
      if (!normalizedQuery) return true;

      const haystack = normalizeSearchText(
        `${chapter.title} ${chapter.category} ${chapter.summary} ${chapter.difficulty}`,
      );
      return haystack.includes(normalizedQuery);
    });
  }, [searchQuery, selectedCategory]);

  const categoriesToDisplay = useMemo(() => {
    const base = selectedCategory === 'Tous' ? CHAPTER_CATEGORIES : [selectedCategory];
    return base.filter((cat) => filteredChapters.some((ch) => ch.category === cat));
  }, [selectedCategory, filteredChapters]);

  const resetFilters = () => {
    setSearchQuery('');
    setSelectedCategory('Tous');
  };

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:py-10">
      <div>
        <h1 className="font-display text-3xl font-bold tracking-tight text-ink sm:text-4xl">
          Espace apprentissage
        </h1>
        <p className="mt-1 text-sm text-muted sm:text-base">
          Explore les 12 chapitres du programme de 3e, filtre par domaine et lance tes exercices.
        </p>
      </div>

      {/* Barre de recherche */}
      <form
        onSubmit={(e) => e.preventDefault()}
        className="mt-6 flex flex-col gap-3 sm:flex-row"
        role="search"
      >
        <div className="relative flex-1">
          <Search
            size={18}
            className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-muted"
            aria-hidden="true"
          />
          <input
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Rechercher un chapitre (ex. Thalès, équations, fractions)…"
            aria-label="Rechercher un chapitre"
            className="h-11 w-full rounded-lg border border-slate-200 bg-white pl-10 pr-4 text-sm text-ink placeholder:text-slate-400 focus:border-brand-600 focus:outline-none focus:ring-2 focus:ring-brand-600/20"
          />
        </div>
        {(searchQuery || selectedCategory !== 'Tous') && (
          <Button type="button" variant="outline" onClick={resetFilters}>
            <X size={16} /> Réinitialiser
          </Button>
        )}
      </form>

      {/* Filtres par catégorie */}
      <div className="mt-4 flex flex-wrap gap-2" role="group" aria-label="Filtrer par domaine">
        {(['Tous', ...CHAPTER_CATEGORIES] as const).map((category) => {
          const active = selectedCategory === category;
          return (
            <button
              key={category}
              type="button"
              onClick={() => setSelectedCategory(category)}
              aria-pressed={active}
              className={`rounded-full px-3.5 py-1.5 text-xs font-semibold transition sm:text-sm ${
                active
                  ? 'bg-brand-600 text-white shadow-sm'
                  : 'border border-slate-200 bg-white text-muted hover:bg-surface-subtle hover:text-ink'
              }`}
            >
              {category}
            </button>
          );
        })}
      </div>

      {/* Aperçu rapide de leçon sélectionnée */}
      {selectedLesson && (
        <Card
          variant="highlight"
          className="mt-6 flex flex-col justify-between gap-4 sm:flex-row sm:items-center"
        >
          <div className="flex items-start gap-3">
            <MathIconBadge symbol={selectedLesson.symbol} />
            <div>
              <p className="text-xs font-semibold uppercase tracking-wider text-brand-700">
                Aperçu de la leçon · {selectedLesson.category}
              </p>
              <h2 className="mt-0.5 font-display text-lg font-bold text-ink">
                {selectedLesson.title}
              </h2>
              <p className="mt-1 text-sm text-muted">{selectedLesson.summary}</p>
            </div>
          </div>
          <div className="flex shrink-0 items-center gap-2">
            <LinkButton
              to="/tuteur"
              state={{ initialPrompt: `Explique-moi le chapitre : ${selectedLesson.title}` }}
            >
              Demander au tuteur
            </LinkButton>
            <Button
              type="button"
              variant="outline"
              aria-label="Fermer l'aperçu de la leçon"
              onClick={() => setSelectedLesson(null)}
            >
              <X size={16} />
            </Button>
          </div>
        </Card>
      )}

      {/* Liste des chapitres groupés par catégorie */}
      {categoriesToDisplay.length === 0 ? (
        <Card className="mt-8 py-12 text-center">
          <p className="font-display text-lg font-bold text-ink">Aucun chapitre trouvé</p>
          <p className="mt-1 text-sm text-muted">
            Essaie un autre mot-clé ou réinitialise les filtres pour afficher les 12 chapitres.
          </p>
          <Button type="button" variant="soft" onClick={resetFilters} className="mt-4">
            Afficher tous les chapitres
          </Button>
        </Card>
      ) : (
        <div className="mt-8 space-y-10">
          {categoriesToDisplay.map((category) => {
            const chapters = filteredChapters.filter((ch) => ch.category === category);
            return (
              <section key={category}>
                <div className="flex items-center justify-between gap-2">
                  <h2 className="font-display text-xl font-bold text-ink sm:text-2xl">
                    {category}
                  </h2>
                  <span className="text-xs font-semibold text-muted">
                    {chapters.length} chapitre{chapters.length > 1 ? 's' : ''}
                  </span>
                </div>

                <div className="mt-4 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
                  {chapters.map((chapter) => (
                    <Card key={chapter.id} className="flex flex-col justify-between gap-4">
                      <div>
                        <div className="flex items-start justify-between gap-3">
                          <MathIconBadge symbol={chapter.symbol} />
                          <Badge variant={difficultyVariant[chapter.difficulty]}>
                            {chapter.difficulty}
                          </Badge>
                        </div>
                        <h3 className="mt-4 font-display text-base font-bold text-ink">
                          {chapter.title}
                        </h3>
                        <p className="mt-1 text-xs leading-relaxed text-muted">{chapter.summary}</p>
                      </div>

                      <div className="space-y-4">
                        {chapter.progress !== null ? (
                          <ProgressBar value={chapter.progress} label="Maîtrise" />
                        ) : (
                          <p className="text-xs font-semibold text-muted">Non commencé</p>
                        )}

                        <div className="grid grid-cols-2 gap-2">
                          <Button
                            type="button"
                            variant="soft"
                            onClick={() => setSelectedLesson(chapter)}
                          >
                            Leçon
                          </Button>
                          <LinkButton
                            to="/tuteur"
                            variant="outline"
                            state={{
                              initialPrompt: `Je veux m'entraîner sur : ${chapter.title}`,
                            }}
                          >
                            Exercices
                          </LinkButton>
                        </div>
                      </div>
                    </Card>
                  ))}
                </div>
              </section>
            );
          })}
        </div>
      )}
    </div>
  );
}
