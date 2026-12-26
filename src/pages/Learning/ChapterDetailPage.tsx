import { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowLeft,
  BookOpen,
  CheckCircle2,
  Eye,
  Lightbulb,
  PenTool,
} from 'lucide-react';
import { Badge } from '../../components/ui/Badge';
import { Button, LinkButton } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { MathText } from '../../components/common/MathText';
import {
  getGradeThreeChapterBySlug,
  getLessonsByChapterId,
  type LearningChapter,
  type LearningLesson,
} from '../../features/learning';
import {
  getExerciseDifficultyLabel,
  getExercisesByChapterId,
  getExerciseSolution,
  type ExerciseSolution,
  type LearningExercise,
} from '../../features/exercises';

type ActiveTab = 'cours' | 'exercices';

function getLoadErrorMessage(cause: unknown, fallback: string): string {
  return cause instanceof Error ? cause.message : fallback;
}

export function ChapterDetailPage() {
  const { slug } = useParams<{ slug: string }>();
  const [chapter, setChapter] = useState<LearningChapter | null>(null);
  const [lessons, setLessons] = useState<LearningLesson[]>([]);
  const [exercises, setExercises] = useState<LearningExercise[]>([]);
  const [lessonsError, setLessonsError] = useState<string | null>(null);
  const [exercisesError, setExercisesError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [activeTab, setActiveTab] = useState<ActiveTab>('cours');

  const [solutions, setSolutions] = useState<Record<string, ExerciseSolution>>({});
  const [solutionErrors, setSolutionErrors] = useState<Record<string, string>>({});
  const [loadingSolutionId, setLoadingSolutionId] = useState<string | null>(null);

  useEffect(() => {
    if (!slug) {
      setError('Chapitre introuvable.');
      setLoading(false);
      return;
    }

    let active = true;
    setLoading(true);
    setError(null);
    setLessons([]);
    setExercises([]);
    setLessonsError(null);
    setExercisesError(null);
    setSolutions({});
    setSolutionErrors({});

    getGradeThreeChapterBySlug(slug)
      .then(async (found) => {
        if (!active) return;
        if (!found) {
          setChapter(null);
          return;
        }
        setChapter(found);

        const [lessonsResult, exercisesResult] = await Promise.allSettled([
          getLessonsByChapterId(found.id),
          getExercisesByChapterId(found.id),
        ]);

        if (!active) return;
        if (lessonsResult.status === 'fulfilled') {
          setLessons(lessonsResult.value);
        } else {
          setLessonsError(
            getLoadErrorMessage(
              lessonsResult.reason,
              'Impossible de charger les notions de ce chapitre.',
            ),
          );
        }
        if (exercisesResult.status === 'fulfilled') {
          setExercises(exercisesResult.value);
        } else {
          setExercisesError(
            getLoadErrorMessage(
              exercisesResult.reason,
              'Impossible de charger les exercices de ce chapitre.',
            ),
          );
        }
      })
      .catch((cause: unknown) => {
        if (active) {
          setError(getLoadErrorMessage(cause, 'Impossible de charger les données de ce chapitre.'));
        }
      })
      .finally(() => {
        if (active) setLoading(false);
      });

    return () => {
      active = false;
    };
  }, [slug, reloadKey]);

  const handleToggleSolution = async (exerciseId: string) => {
    if (solutions[exerciseId]) {
      setSolutions((prev) => {
        const next = { ...prev };
        delete next[exerciseId];
        return next;
      });
      return;
    }

    setLoadingSolutionId(exerciseId);
    setSolutionErrors((prev) => {
      const next = { ...prev };
      delete next[exerciseId];
      return next;
    });

    try {
      const solution = await getExerciseSolution(exerciseId);
      setSolutions((prev) => ({ ...prev, [exerciseId]: solution }));
    } catch (cause) {
      setSolutionErrors((prev) => ({
        ...prev,
        [exerciseId]:
          cause instanceof Error ? cause.message : 'Impossible de consulter le corrigé.',
      }));
    } finally {
      setLoadingSolutionId(null);
    }
  };

  if (loading) {
    return (
      <div className="mx-auto max-w-5xl px-4 py-10" role="status">
        <Card className="flex min-h-48 items-center justify-center gap-3">
          <div className="h-7 w-7 animate-spin rounded-full border-4 border-brand-100 border-t-brand-600" />
          <span className="text-sm text-muted">Chargement du chapitre...</span>
        </Card>
      </div>
    );
  }

  if (error || !chapter) {
    return (
      <div className="mx-auto max-w-3xl px-4 py-10">
        <Card className="space-y-4">
          <h1 className="font-display text-2xl font-bold text-ink">
            {error ? 'Erreur de chargement' : 'Chapitre introuvable'}
          </h1>
          <p className="text-sm text-muted">
            {error ?? 'Ce chapitre ne figure pas dans le référentiel de 3e.'}
          </p>
          <LinkButton to="/apprendre" variant="outline">
            <ArrowLeft size={16} /> Retour aux chapitres
          </LinkButton>
        </Card>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 sm:py-10">
      <LinkButton to="/apprendre" variant="outline" className="mb-6">
        <ArrowLeft size={16} /> Retour à l&apos;apprentissage
      </LinkButton>

      {/* En-tête du chapitre */}
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <Badge variant="soft">Chapitre {chapter.order_index}</Badge>
            <Badge variant="neutral">{chapter.domain}</Badge>
            <Badge variant={chapter.is_published ? 'success' : 'neutral'}>
              {chapter.is_published ? 'Publié' : 'Non publié'}
            </Badge>
          </div>
          <h1 className="mt-3 font-display text-3xl font-bold tracking-tight text-ink sm:text-4xl">
            {chapter.title}
          </h1>
        </div>
      </div>

      {/* Onglets Cours / Exercices */}
      <div className="mt-6 flex gap-2 border-b border-slate-200 pb-3" role="tablist">
        <button
          type="button"
          role="tab"
          aria-selected={activeTab === 'cours'}
          onClick={() => setActiveTab('cours')}
          className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold transition ${
            activeTab === 'cours'
              ? 'bg-brand-600 text-white'
              : 'bg-surface-subtle text-muted hover:text-ink'
          }`}
        >
          <BookOpen size={16} /> Cours &amp; Notions ({lessons.length})
        </button>
        <button
          type="button"
          role="tab"
          aria-selected={activeTab === 'exercices'}
          onClick={() => setActiveTab('exercices')}
          className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold transition ${
            activeTab === 'exercices'
              ? 'bg-brand-600 text-white'
              : 'bg-surface-subtle text-muted hover:text-ink'
          }`}
        >
          <PenTool size={16} /> Exercices ({exercises.length})
        </button>
      </div>

      {/* Contenu de l'onglet Cours */}
      {activeTab === 'cours' && (
        <div className="mt-6 space-y-6">
          {lessonsError ? (
            <div role="alert">
              <Card className="space-y-3">
                <h2 className="font-display text-lg font-bold text-ink">
                  Impossible de charger les notions
                </h2>
                <p className="text-sm text-red-700">{lessonsError}</p>
                <Button type="button" onClick={() => setReloadKey((current) => current + 1)}>
                  Réessayer
                </Button>
              </Card>
            </div>
          ) : lessons.length === 0 ? (
            <Card className="py-10 text-center">
              <h2 className="font-display text-lg font-bold text-ink">Aucune notion accessible</h2>
              <p className="mt-2 text-sm text-muted">
                Aucune notion accessible n’est disponible pour ce chapitre.
              </p>
            </Card>
          ) : (
            lessons.map((lesson) => {
              const detail = lesson.key_formulas[0];
              return (
                <Card key={lesson.id} className="space-y-4">
                  <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-100 pb-3">
                    <h2 className="font-display text-xl font-bold text-ink">
                      {lesson.order_index}. {lesson.title}
                    </h2>
                    {!lesson.is_published && <Badge variant="neutral">Prévisualisation</Badge>}
                  </div>

                  {detail ? (
                    <div className="space-y-4 text-sm leading-relaxed text-ink">
                      <div>
                        <p className="text-xs font-semibold uppercase tracking-wider text-muted">
                          Définition / Explication
                        </p>
                        <p className="mt-1">
                          <MathText text={detail.explanation} />
                        </p>
                      </div>

                      <div className="rounded-xl border border-brand-200 bg-brand-50 p-4">
                        <p className="text-xs font-semibold uppercase tracking-wider text-brand-700">
                          Propriété / Formule
                        </p>
                        <p className="mt-1.5 font-medium text-ink">
                          <MathText text={detail.formula} />
                        </p>
                      </div>

                      <div className="grid gap-4 md:grid-cols-2">
                        <div className="rounded-xl border border-slate-200 bg-surface-soft p-4">
                          <p className="flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wider text-muted">
                            <Lightbulb size={14} className="text-brand-600" /> Intuition
                          </p>
                          <p className="mt-1.5">
                            <MathText text={detail.intuition} />
                          </p>
                        </div>

                        <div className="rounded-xl border border-emerald-200/80 bg-emerald-50/60 p-4">
                          <p className="flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wider text-emerald-800">
                            <CheckCircle2 size={14} /> Exemple résolu
                          </p>
                          <p className="mt-1.5">
                            <MathText text={detail.worked_example} />
                          </p>
                        </div>
                      </div>

                      <div className="rounded-xl border border-rose-200/80 bg-rose-50/60 p-4">
                        <p className="flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wider text-rose-800">
                          <AlertTriangle size={14} /> Erreur fréquente à éviter
                        </p>
                        <p className="mt-1.5 text-rose-950">
                          <MathText text={detail.common_error} />
                        </p>
                      </div>
                    </div>
                  ) : (
                    <div className="whitespace-pre-line text-sm leading-relaxed text-ink">
                      <MathText text={lesson.content_markdown} />
                    </div>
                  )}
                </Card>
              );
            })
          )}
        </div>
      )}

      {/* Contenu de l'onglet Exercices */}
      {activeTab === 'exercices' && (
        <div className="mt-6 space-y-6">
          {exercisesError ? (
            <div role="alert">
              <Card className="space-y-3">
                <h2 className="font-display text-lg font-bold text-ink">
                  Impossible de charger les exercices
                </h2>
                <p className="text-sm text-red-700">{exercisesError}</p>
                <Button type="button" onClick={() => setReloadKey((current) => current + 1)}>
                  Réessayer
                </Button>
              </Card>
            </div>
          ) : exercises.length === 0 ? (
            <Card className="py-10 text-center">
              <h2 className="font-display text-lg font-bold text-ink">Aucun exercice accessible</h2>
              <p className="mt-2 text-sm text-muted">
                Aucun exercice accessible n’est disponible pour ce chapitre.
              </p>
            </Card>
          ) : (
            exercises.map((exercise) => {
              const solution = solutions[exercise.id];
              const solError = solutionErrors[exercise.id];
              const isLoadingSol = loadingSolutionId === exercise.id;

              return (
                <Card key={exercise.id} className="space-y-4">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div className="flex flex-wrap items-center gap-2">
                      <Badge variant="soft">Exercice {exercise.order_index}</Badge>
                      <Badge variant={exercise.difficulty === 'easy' ? 'easy' : 'medium'}>
                        {getExerciseDifficultyLabel(exercise.difficulty)}
                      </Badge>
                    </div>
                    {!exercise.is_published && <Badge variant="neutral">Prévisualisation</Badge>}
                  </div>

                  <div>
                    <h2 className="font-display text-lg font-bold text-ink">{exercise.title}</h2>
                    <p className="mt-2 text-sm leading-relaxed text-ink">
                      <MathText text={exercise.prompt_markdown} />
                    </p>
                  </div>

                  <div className="pt-2">
                    <Button
                      type="button"
                      variant={solution ? 'outline' : 'soft'}
                      disabled={isLoadingSol}
                      onClick={() => handleToggleSolution(exercise.id)}
                    >
                      <Eye size={16} />
                      {isLoadingSol
                        ? 'Chargement du corrigé…'
                        : solution
                          ? 'Masquer le corrigé'
                          : 'Consulter le corrigé'}
                    </Button>
                  </div>

                  {solError && (
                    <div
                      role="alert"
                      className="rounded-lg border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-800"
                    >
                      {solError}
                    </div>
                  )}

                  {solution && (
                    <div className="space-y-3 rounded-xl border border-brand-200 bg-brand-50/70 p-4 text-sm text-ink">
                      <p className="text-xs font-semibold uppercase tracking-wider text-brand-700">
                        Corrigé-type
                      </p>

                      {solution.grading_rubric.useful_data && (
                        <p>
                          <strong>Données utiles :</strong>{' '}
                          <MathText text={solution.grading_rubric.useful_data} />
                        </p>
                      )}

                      {solution.grading_rubric.method && (
                        <p>
                          <strong>Méthode :</strong>{' '}
                          <MathText text={solution.grading_rubric.method} />
                        </p>
                      )}

                      {solution.grading_rubric.steps && solution.grading_rubric.steps.length > 0 ? (
                        <ol className="list-decimal space-y-1.5 pl-5">
                          {solution.grading_rubric.steps.map((step, idx) => (
                            <li key={idx}>
                              <MathText text={step} />
                            </li>
                          ))}
                        </ol>
                      ) : (
                        <div className="whitespace-pre-line">
                          <MathText text={solution.solution_steps_markdown} />
                        </div>
                      )}

                      {solution.expected_answer && (
                        <div className="rounded-lg bg-white px-3.5 py-2.5 font-semibold text-ink">
                          Réponse finale : <MathText text={solution.expected_answer} />
                        </div>
                      )}
                    </div>
                  )}
                </Card>
              );
            })
          )}
        </div>
      )}
    </div>
  );
}
