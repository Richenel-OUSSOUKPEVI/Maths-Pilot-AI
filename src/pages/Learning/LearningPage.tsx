import { useEffect, useMemo, useState } from 'react';
import { ArrowRight, Search, X } from 'lucide-react';
import { Badge } from '../../components/ui/Badge';
import { Button, LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { getGradeThreeMathChapters } from '../../features/learning';
import type { LearningChapter } from '../../features/learning';
import { CHAPTER_CATEGORIES, normalizeSearchText } from '../../features/learning/data';

const ALL_CATEGORIES = 'Tous';

export function LearningPage() {
  const [chapters, setChapters] = useState<LearningChapter[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState(ALL_CATEGORIES);

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError(null);

    getGradeThreeMathChapters()
      .then((result) => {
        if (active) setChapters(result);
      })
      .catch((cause: unknown) => {
        if (active) {
          setError(
            cause instanceof Error
              ? cause.message
              : 'Erreur inconnue lors du chargement des chapitres.',
          );
        }
      })
      .finally(() => {
        if (active) setLoading(false);
      });

    return () => {
      active = false;
    };
  }, [reloadKey]);

  const categoryOptions = useMemo(() => {
    const knownCategories = CHAPTER_CATEGORIES.filter((category) =>
      chapters.some((chapter) => chapter.domain === category),
    );
    const otherCategories = [...new Set(chapters.map((chapter) => chapter.domain))]
      .filter((category) => !CHAPTER_CATEGORIES.some((knownCategory) => knownCategory === category))
      .sort((left, right) => left.localeCompare(right, 'fr'));

    return [...knownCategories, ...otherCategories];
  }, [chapters]);

  const filteredChapters = useMemo(() => {
    const normalizedQuery = normalizeSearchText(searchQuery);
    return chapters.filter((chapter) => {
      if (selectedCategory !== ALL_CATEGORIES && chapter.domain !== selectedCategory) {
        return false;
      }

      return normalizeSearchText(`${chapter.title} ${chapter.domain}`).includes(normalizedQuery);
    });
  }, [chapters, searchQuery, selectedCategory]);

  const categoriesToDisplay = categoryOptions.filter(
    (category) =>
      (selectedCategory === ALL_CATEGORIES || selectedCategory === category) &&
      filteredChapters.some((chapter) => chapter.domain === category),
  );

  const resetFilters = () => {
    setSearchQuery('');
    setSelectedCategory(ALL_CATEGORIES);
  };

  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:py-10">
      <div>
        <h1 className="font-display text-3xl font-bold tracking-tight text-ink sm:text-4xl">
          Espace apprentissage
        </h1>
        <p className="mt-1 text-sm text-muted sm:text-base">
          Consulte les chapitres du programme officiel de 3e. Les contenus pédagogiques seront
          ajoutés ultérieurement.
        </p>
      </div>

      <form
        onSubmit={(event) => event.preventDefault()}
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
            id="chapter-search"
            name="chapter-search"
            type="search"
            value={searchQuery}
            onChange={(event) => setSearchQuery(event.target.value)}
            placeholder="Rechercher un chapitre"
            aria-label="Rechercher un chapitre"
            disabled={loading || Boolean(error) || chapters.length === 0}
            className="h-11 w-full rounded-lg border border-slate-200 bg-white pl-10 pr-4 text-sm text-ink placeholder:text-slate-400 focus:border-brand-600 focus:outline-none focus:ring-2 focus:ring-brand-600/20 disabled:cursor-not-allowed disabled:bg-slate-50"
          />
        </div>
        {(searchQuery || selectedCategory !== ALL_CATEGORIES) && (
          <Button type="button" variant="outline" onClick={resetFilters}>
            <X size={16} /> Réinitialiser
          </Button>
        )}
      </form>

      {!loading && !error && chapters.length > 0 && (
        <div className="mt-4 flex flex-wrap gap-2" role="group" aria-label="Filtrer par domaine">
          {[ALL_CATEGORIES, ...categoryOptions].map((category) => {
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
      )}

      {loading ? (
        <div className="mt-8" role="status">
          <Card className="flex min-h-40 items-center justify-center gap-3">
            <div className="h-7 w-7 animate-spin rounded-full border-4 border-brand-100 border-t-brand-600" />
            <span className="text-sm text-muted">Chargement du programme...</span>
          </Card>
        </div>
      ) : error ? (
        <div className="mt-8" role="alert">
          <Card>
            <h2 className="font-display text-lg font-bold text-ink">
              Le programme est indisponible
            </h2>
            <p className="mt-2 text-sm text-red-700">{error}</p>
            <Button
              type="button"
              className="mt-4"
              onClick={() => setReloadKey((current) => current + 1)}
            >
              Réessayer
            </Button>
          </Card>
        </div>
      ) : chapters.length === 0 ? (
        <Card className="mt-8 py-12 text-center">
          <h2 className="font-display text-lg font-bold text-ink">Aucun chapitre disponible</h2>
          <p className="mt-1 text-sm text-muted">
            Le programme de 3e ne contient encore aucun chapitre publié dans le référentiel.
          </p>
        </Card>
      ) : categoriesToDisplay.length === 0 ? (
        <Card className="mt-8 py-12 text-center">
          <h2 className="font-display text-lg font-bold text-ink">Aucun chapitre trouvé</h2>
          <p className="mt-1 text-sm text-muted">
            Essaie un autre mot-clé ou réinitialise les filtres.
          </p>
          <Button type="button" variant="soft" onClick={resetFilters} className="mt-4">
            Afficher tous les chapitres
          </Button>
        </Card>
      ) : (
        <div className="mt-8 space-y-10">
          {categoriesToDisplay.map((category) => {
            const categoryChapters = filteredChapters.filter(
              (chapter) => chapter.domain === category,
            );

            return (
              <section key={category}>
                <div className="flex items-center justify-between gap-2">
                  <h2 className="font-display text-xl font-bold text-ink sm:text-2xl">
                    {category}
                  </h2>
                  <span className="text-xs font-semibold text-muted">
                    {categoryChapters.length} chapitre
                    {categoryChapters.length > 1 ? 's' : ''}
                  </span>
                </div>

                <div className="mt-4 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
                  {categoryChapters.map((chapter) => (
                    <Card key={chapter.id} className="flex flex-col justify-between gap-4">
                      <div className="space-y-4">
                        <div className="flex items-start justify-between gap-3">
                          <span className="text-xs font-semibold text-muted">
                            Chapitre {chapter.order_index}
                          </span>
                          <Badge variant={chapter.is_published ? 'success' : 'neutral'}>
                            {chapter.is_published ? 'Publié' : 'À venir'}
                          </Badge>
                        </div>
                        <div>
                          <h3 className="font-display text-base font-bold text-ink">
                            {chapter.title}
                          </h3>
                          <p className="mt-2 text-sm leading-relaxed text-muted">
                            {chapter.is_published
                              ? 'Cours, notions essentielles et exercices disponibles.'
                              : 'Contenu en attente de publication (prévisualisation réservée à l’équipe pédagogique).'}
                          </p>
                        </div>
                      </div>
                      <LinkButton
                        to={`/apprendre/${chapter.slug}`}
                        variant={chapter.is_published ? 'primary' : 'outline'}
                        className="w-full"
                      >
                        {chapter.is_published ? 'Ouvrir le chapitre' : 'Voir la fiche'}{' '}
                        <ArrowRight size={15} />
                      </LinkButton>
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
