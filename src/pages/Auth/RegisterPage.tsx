import { useState, type FormEvent } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Button } from '../../components/ui/Button';
import { signUpStudent } from '../../features/authentication/authService';
import {
  validateEmail,
  validateFullName,
  validatePassword,
  validatePasswordConfirmation,
} from '../../features/authentication/validation';
import { AuthShell } from './AuthShell';

export function RegisterPage() {
  const navigate = useNavigate();
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setError(null);
    setSuccess(null);

    const fieldError =
      validateFullName(fullName) ??
      validateEmail(email) ??
      validatePassword(password) ??
      validatePasswordConfirmation(password, confirmation);
    if (fieldError) {
      setError(fieldError);
      return;
    }

    setSubmitting(true);
    const result = await signUpStudent({ fullName, email, password });
    setSubmitting(false);

    if (!result.ok) {
      setError(result.error ?? 'Impossible de créer le compte.');
      return;
    }

    if (result.needsEmailConfirmation) {
      setSuccess(
        'Compte créé. Consulte ta boîte e-mail pour confirmer ton adresse avant de te connecter.',
      );
    } else {
      navigate('/tableau-de-bord', { replace: true });
    }
  };

  return (
    <AuthShell
      title="Créer un compte"
      description="Inscris-toi pour accéder à ton tableau de bord, aux chapitres et au tuteur."
    >
      <form onSubmit={handleSubmit} className="space-y-4" noValidate>
        <div>
          <label htmlFor="register-name" className="mb-1.5 block text-sm font-semibold text-ink">
            Nom complet
          </label>
          <input
            id="register-name"
            type="text"
            autoComplete="name"
            value={fullName}
            onChange={(event) => setFullName(event.target.value)}
            className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
          />
        </div>
        <div>
          <label htmlFor="register-email" className="mb-1.5 block text-sm font-semibold text-ink">
            Adresse e-mail
          </label>
          <input
            id="register-email"
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
          />
        </div>
        <div>
          <label
            htmlFor="register-password"
            className="mb-1.5 block text-sm font-semibold text-ink"
          >
            Mot de passe
          </label>
          <input
            id="register-password"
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
            htmlFor="register-confirmation"
            className="mb-1.5 block text-sm font-semibold text-ink"
          >
            Confirmer le mot de passe
          </label>
          <input
            id="register-confirmation"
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
            {success}
          </p>
        )}

        <Button type="submit" className="w-full" disabled={submitting}>
          {submitting ? 'Création...' : 'Créer mon compte'}
        </Button>
      </form>

      <p className="mt-5 text-center text-sm text-muted">
        Déjà inscrit ?{' '}
        <Link to="/connexion" className="font-semibold text-brand-700 hover:text-brand-600">
          Se connecter
        </Link>
      </p>
    </AuthShell>
  );
}
