import { useState, type FormEvent } from 'react';
import { Link } from 'react-router-dom';
import { Button } from '../../components/ui/Button';
import { requestPasswordReset } from '../../features/authentication/authService';
import { validateEmail } from '../../features/authentication/validation';
import { AuthShell } from './AuthShell';

export function ForgotPasswordPage() {
  const [email, setEmail] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState(false);
  const [submitting, setSubmitting] = useState(false);

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setError(null);
    setSuccess(false);

    const emailError = validateEmail(email);
    if (emailError) {
      setError(emailError);
      return;
    }

    setSubmitting(true);
    const result = await requestPasswordReset(email);
    setSubmitting(false);

    if (!result.ok) {
      setError(result.error ?? "Impossible d'envoyer le lien.");
      return;
    }
    setSuccess(true);
  };

  return (
    <AuthShell
      title="Mot de passe oublié"
      description="Saisis ton adresse e-mail. Si elle est associée à un compte, tu recevras un lien de réinitialisation."
    >
      <form onSubmit={handleSubmit} className="space-y-4" noValidate>
        <div>
          <label htmlFor="forgot-email" className="mb-1.5 block text-sm font-semibold text-ink">
            Adresse e-mail
          </label>
          <input
            id="forgot-email"
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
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
            Si le compte existe, un lien de réinitialisation a été envoyé. Vérifie ta boîte e-mail.
          </p>
        )}

        <Button type="submit" className="w-full" disabled={submitting}>
          {submitting ? 'Envoi...' : 'Envoyer le lien'}
        </Button>
      </form>

      <p className="mt-5 text-center text-sm text-muted">
        <Link to="/connexion" className="font-semibold text-brand-700 hover:text-brand-600">
          Retour à la connexion
        </Link>
      </p>
    </AuthShell>
  );
}
