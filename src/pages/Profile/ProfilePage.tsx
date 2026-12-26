import { useEffect, useState, type FormEvent } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { Button } from '../../components/ui/Button';
import { Card } from '../../components/ui/Card';
import { getActiveSchoolLevels } from '../../features/profiles/profileService';
import type {
  ActiveSchoolLevel,
  StudentProfileUpdate,
  TutorMode,
} from '../../features/profiles/types';
import { useProfile } from '../../contexts';

interface ProfileForm {
  fullName: string;
  schoolLevelId: string;
  schoolYear: string;
  country: string;
  schoolName: string;
  preferredLanguage: string;
  tutorMode: TutorMode;
  dailyGoalMinutes: string;
}

const emptyForm: ProfileForm = {
  fullName: '',
  schoolLevelId: '',
  schoolYear: '',
  country: '',
  schoolName: '',
  preferredLanguage: 'fr',
  tutorMode: 'text',
  dailyGoalMinutes: '15',
};

function getProfileName(firstName: string, lastName: string | null, displayName: string | null) {
  const name = displayName?.trim() || [firstName, lastName].filter(Boolean).join(' ');
  return name.toLocaleLowerCase('fr') === 'à renseigner' ? '' : name;
}

function isTutorMode(value: string): value is TutorMode {
  return value === 'text' || value === 'voice' || value === 'hybrid';
}

export function ProfilePage() {
  const { profile, loading, error: profileError, reloadProfile, saveProfile } = useProfile();
  const location = useLocation();
  const navigate = useNavigate();
  const [levels, setLevels] = useState<ActiveSchoolLevel[]>([]);
  const [levelsError, setLevelsError] = useState<string | null>(null);
  const [form, setForm] = useState<ProfileForm>(emptyForm);
  const [formError, setFormError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [loadingLevels, setLoadingLevels] = useState(true);
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    let active = true;
    getActiveSchoolLevels()
      .then((activeLevels) => {
        if (active) setLevels(activeLevels);
      })
      .catch((cause: unknown) => {
        if (active) {
          setLevelsError(
            cause instanceof Error
              ? cause.message
              : 'Erreur inconnue lors du chargement des niveaux.',
          );
        }
      })
      .finally(() => {
        if (active) setLoadingLevels(false);
      });
    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    if (!profile) return;
    setForm({
      fullName: getProfileName(profile.first_name, profile.last_name, profile.display_name),
      schoolLevelId: profile.school_level_id ?? '',
      schoolYear: profile.school_year ?? '',
      country: profile.country,
      schoolName: profile.school_name ?? '',
      preferredLanguage: profile.preferred_language,
      tutorMode: profile.preferred_tutor_mode,
      dailyGoalMinutes: String(profile.daily_goal_minutes),
    });
  }, [profile]);

  const updateForm = <K extends keyof ProfileForm>(key: K, value: ProfileForm[K]) => {
    setForm((current) => ({ ...current, [key]: value }));
  };

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setFormError(null);
    setSuccess(null);

    const fullName = form.fullName.trim().replace(/\s+/g, ' ');
    if (fullName.length < 2) {
      setFormError('Le nom complet doit contenir au moins 2 caractères.');
      return;
    }
    if (!levels.some((level) => level.id === form.schoolLevelId)) {
      setFormError('Sélectionne un niveau scolaire actif.');
      return;
    }
    if (!/^\d{4}-\d{4}$/.test(form.schoolYear.trim())) {
      setFormError('L’année scolaire doit respecter le format AAAA-AAAA.');
      return;
    }
    if (!form.country.trim()) {
      setFormError('Le pays est obligatoire.');
      return;
    }

    const dailyGoalMinutes = Number(form.dailyGoalMinutes);
    if (!Number.isInteger(dailyGoalMinutes) || dailyGoalMinutes < 5 || dailyGoalMinutes > 180) {
      setFormError('L’objectif quotidien doit être compris entre 5 et 180 minutes.');
      return;
    }

    const [firstName, ...lastNameParts] = fullName.split(' ');
    const updates: StudentProfileUpdate = {
      first_name: firstName,
      last_name: lastNameParts.length > 0 ? lastNameParts.join(' ') : null,
      display_name: fullName,
      school_level_id: form.schoolLevelId,
      school_year: form.schoolYear.trim(),
      country: form.country.trim(),
      school_name: form.schoolName.trim() || null,
      preferred_language: form.preferredLanguage.trim() || 'fr',
      preferred_tutor_mode: form.tutorMode,
      daily_goal_minutes: dailyGoalMinutes,
    };

    setSubmitting(true);
    try {
      await saveProfile(updates);
      setSuccess('Ton profil a été enregistré.');
      if ((location.state as { onboarding?: boolean } | null)?.onboarding) {
        navigate('/tableau-de-bord', { replace: true });
      }
    } catch (cause) {
      setFormError(
        cause instanceof Error ? cause.message : 'Erreur inconnue lors de l’enregistrement.',
      );
    } finally {
      setSubmitting(false);
    }
  };

  if (loading || loadingLevels) {
    return (
      <div className="flex min-h-[50vh] items-center justify-center" role="status">
        <div className="h-8 w-8 animate-spin rounded-full border-4 border-brand-100 border-t-brand-600" />
        <span className="sr-only">Chargement du profil...</span>
      </div>
    );
  }

  if (profileError || levelsError) {
    return (
      <section className="mx-auto max-w-2xl px-4 py-12">
        <Card>
          <h1 className="font-display text-xl font-bold text-ink">Profil indisponible</h1>
          <p className="mt-2 text-sm text-red-700" role="alert">
            {profileError ?? levelsError}
          </p>
          <p className="mt-2 text-sm text-muted">
            Vérifie les droits d’accès de Supabase pour les tables `profiles` et `school_levels`.
          </p>
          {profileError && (
            <Button type="button" className="mt-4" onClick={() => void reloadProfile()}>
              Réessayer
            </Button>
          )}
        </Card>
      </section>
    );
  }

  if (!profile) {
    return (
      <section className="mx-auto max-w-2xl px-4 py-12">
        <Card>
          <h1 className="font-display text-xl font-bold text-ink">Profil non créé</h1>
          <p className="mt-2 text-sm text-muted" role="alert">
            Aucun profil associé à ce compte n’a été trouvé. La migration de création automatique
            des profils doit être appliquée avant de continuer.
          </p>
          <Button type="button" className="mt-4" onClick={() => void reloadProfile()}>
            Vérifier à nouveau
          </Button>
        </Card>
      </section>
    );
  }

  return (
    <section className="mx-auto max-w-3xl px-4 py-8 sm:py-10">
      <Card className="p-6 sm:p-8">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h1 className="font-display text-3xl font-bold tracking-tight text-ink">
              {(location.state as { onboarding?: boolean } | null)?.onboarding
                ? 'Configure ton profil'
                : 'Mon profil'}
            </h1>
            <p className="mt-2 text-sm text-muted">
              Renseigne tes informations scolaires et tes préférences. Seuls les champs prévus dans
              ton profil seront enregistrés.
            </p>
          </div>
          {profile.school_level_id && profile.school_year && (
            <Link to="/tableau-de-bord" className="text-sm font-semibold text-brand-700">
              Retour au tableau de bord
            </Link>
          )}
        </div>

        {levels.length === 0 && (
          <p
            className="mt-5 rounded-lg border border-amber-200 bg-amber-50 px-3 py-2 text-sm text-amber-800"
            role="status"
          >
            Aucun niveau actif n’est disponible pour le moment.
          </p>
        )}

        <form onSubmit={handleSubmit} className="mt-6 grid gap-4 sm:grid-cols-2" noValidate>
          <div className="sm:col-span-2">
            <label
              htmlFor="profile-full-name"
              className="mb-1.5 block text-sm font-semibold text-ink"
            >
              Nom complet
            </label>
            <input
              id="profile-full-name"
              type="text"
              autoComplete="name"
              value={form.fullName}
              onChange={(event) => updateForm('fullName', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
            />
          </div>

          <div>
            <label htmlFor="profile-level" className="mb-1.5 block text-sm font-semibold text-ink">
              Niveau scolaire
            </label>
            <select
              id="profile-level"
              value={form.schoolLevelId}
              onChange={(event) => updateForm('schoolLevelId', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 bg-white px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
              required
            >
              <option value="">Sélectionner un niveau actif</option>
              {levels.map((level) => (
                <option key={level.id} value={level.id}>
                  {level.name}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label
              htmlFor="profile-school-year"
              className="mb-1.5 block text-sm font-semibold text-ink"
            >
              Année scolaire
            </label>
            <input
              id="profile-school-year"
              type="text"
              inputMode="numeric"
              placeholder="AAAA-AAAA"
              value={form.schoolYear}
              onChange={(event) => updateForm('schoolYear', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
              required
            />
          </div>

          <div>
            <label
              htmlFor="profile-country"
              className="mb-1.5 block text-sm font-semibold text-ink"
            >
              Pays
            </label>
            <input
              id="profile-country"
              type="text"
              value={form.country}
              onChange={(event) => updateForm('country', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
              required
            />
          </div>

          <div>
            <label htmlFor="profile-school" className="mb-1.5 block text-sm font-semibold text-ink">
              Établissement (facultatif)
            </label>
            <input
              id="profile-school"
              type="text"
              value={form.schoolName}
              onChange={(event) => updateForm('schoolName', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
            />
          </div>

          <div>
            <label
              htmlFor="profile-language"
              className="mb-1.5 block text-sm font-semibold text-ink"
            >
              Langue préférée
            </label>
            <input
              id="profile-language"
              type="text"
              value={form.preferredLanguage}
              onChange={(event) => updateForm('preferredLanguage', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
              required
            />
          </div>

          <div>
            <label
              htmlFor="profile-tutor-mode"
              className="mb-1.5 block text-sm font-semibold text-ink"
            >
              Mode du tuteur
            </label>
            <select
              id="profile-tutor-mode"
              value={form.tutorMode}
              onChange={(event) => {
                if (isTutorMode(event.target.value)) updateForm('tutorMode', event.target.value);
              }}
              className="h-11 w-full rounded-lg border border-slate-200 bg-white px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
            >
              <option value="text">Texte</option>
              <option value="voice">Vocal</option>
              <option value="hybrid">Hybride</option>
            </select>
          </div>

          <div>
            <label
              htmlFor="profile-daily-goal"
              className="mb-1.5 block text-sm font-semibold text-ink"
            >
              Objectif quotidien (minutes)
            </label>
            <input
              id="profile-daily-goal"
              type="number"
              min="5"
              max="180"
              value={form.dailyGoalMinutes}
              onChange={(event) => updateForm('dailyGoalMinutes', event.target.value)}
              className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
            />
          </div>

          {formError && (
            <p
              className="sm:col-span-2 rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-700"
              role="alert"
            >
              {formError}
            </p>
          )}
          {success && (
            <p
              className="sm:col-span-2 rounded-lg border border-green-200 bg-green-50 px-3 py-2 text-sm text-green-700"
              role="status"
            >
              {success}
            </p>
          )}

          <div className="sm:col-span-2">
            <Button
              type="submit"
              disabled={submitting || levels.length === 0}
              className="w-full sm:w-auto"
            >
              {submitting ? 'Enregistrement...' : 'Enregistrer mon profil'}
            </Button>
          </div>
        </form>
      </Card>
    </section>
  );
}
