import { useEffect, useState, type FormEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Button } from '../../components/ui/Button';
import { updateStudentPassword } from '../../features/authentication/authService';
import {
  validatePassword,
  validatePasswordConfirmation,
} from '../../features/authentication/validation';
import { useAuth } from '../../contexts';
import { AuthShell } from './AuthShell';

export function ResetPasswordPage() {
  const { loading, isPasswordRecovery, session } = useAuth();
  const navigate = useNavigate();
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [canReset, setCanReset] = useState(false);

  useEffect(() => {
    if (!loading) {
      setCanReset(isPasswordRecovery || Boolean(session));
    }
  }, [loading, isPasswordRecovery, session]);

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setError(null);
    setSuccess(false);

    const fieldError =
      validatePassword(password) ?? validatePasswordConfirmation(password, confirmation);
    if (fieldError) {
      setError(fieldError);
      return;
    }

    setSubmitting(true);
    const result = await updateStudentPassword(password);
    setSubmitting(false);

    if (!result.ok) {
      setError(result.error ?? 'Impossible de modifier le mot de passe.');
      return;
    }

    setSuccess(true);
  };

  if (loading) {
    return (
      <div className="flex min-h-[50vh] items-center justify-center" role="status">
        <div className="h-8 w-8 animate-spin rounded-full border-4 border-brand-100 border-t-brand-600" />
        <span className="sr-only">Vérification du lien...</span>
      </div>
    );
  }

  if (!canReset) {
    return (
      <AuthShell
        title="Lien invalide ou expiré"
        description="Demande un nouveau lien de réinitialisation pour modifier ton mot de passe."
      >
        <Link
          to="/mot-de-passe-oublie"
          className="font-semibold text-brand-700 hover:text-brand-600"
        >
          Demander un nouveau lien
        </Link>
      </AuthShell>
    );
  }

  return (
    <AuthShell
      title="Nouveau mot de passe"
      description="Choisis un nouveau mot de passe sécurisé pour ton compte."
    >
      <form onSubmit={handleSubmit} className="space-y-4" noValidate>
        <div>
          <label htmlFor="reset-password" className="mb-1.5 block text-sm font-semibold text-ink">
            Nouveau mot de passe
          </label>
          <input
            id="reset-password"
            type="password"
            autoComplete="new-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
            className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
          />
          <p className="mt-1 text-xs text-muted">Au moins 8 caractères.</p>
        </div>
        <div>
          <label
            htmlFor="reset-confirmation"
            className="mb-1.5 block text-sm font-semibold text-ink"
          >
            Confirmer le mot de passe
          </label>
          <input
            id="reset-confirmation"
            type="password"
            autoComplete="new-password"
            value={confirmation}
            onChange={(event) => setConfirmation(event.target.value)}
            className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
          />
        </div>

        {error && (
          <p
            className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-sm text-red-700"
            role="alert"
          >
            {error}
          </p>
        )}
        {success && (
          <p
            className="rounded-lg border border-green-200 bg-green-50 px-3 py-2 text-sm text-green-700"
            role="status"
          >
            Ton mot de passe a été modifié.
          </p>
        )}

        <Button type="submit" className="w-full" disabled={submitting || success}>
          {submitting ? 'Modification...' : 'Modifier le mot de passe'}
        </Button>
        {success && (
          <Button
            type="button"
            variant="outline"
            className="w-full"
            onClick={() => navigate('/tableau-de-bord')}
          >
            Aller au tableau de bord
          </Button>
        )}
      </form>
    </AuthShell>
  );
}
