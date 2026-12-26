import { useEffect, useState, type FormEvent } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { Button } from '../../components/ui/Button';
import { signInStudent } from '../../features/authentication/authService';
import { validateEmail, validatePassword } from '../../features/authentication/validation';
import { useAuth } from '../../contexts';
import { AuthShell } from './AuthShell';

export function LoginPage() {
  const { user } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (user) navigate('/tableau-de-bord', { replace: true });
  }, [navigate, user]);

  const handleSubmit = async (event: FormEvent) => {
    event.preventDefault();
    setError(null);

    const emailError = validateEmail(email);
    const passwordError = validatePassword(password);
    if (emailError || passwordError) {
      setError(emailError ?? passwordError);
      return;
    }

    setSubmitting(true);
    const result = await signInStudent({ email, password });
    setSubmitting(false);

    if (!result.ok) {
      setError(result.error ?? 'Impossible de vous connecter.');
      return;
    }

    const state = location.state as { from?: string } | null;
    navigate(state?.from && state.from.startsWith('/') ? state.from : '/tableau-de-bord', {
      replace: true,
    });
  };

  return (
    <AuthShell
      title="Connexion"
      description="Retrouve ton espace de travail et continue ta progression en mathématiques."
    >
      <form onSubmit={handleSubmit} className="space-y-4" noValidate>
        <div>
          <label htmlFor="login-email" className="mb-1.5 block text-sm font-semibold text-ink">
            Adresse e-mail
          </label>
          <input
            id="login-email"
            type="email"
            autoComplete="email"
            value={email}
            onChange={(event) => setEmail(event.target.value)}
            className="h-11 w-full rounded-lg border border-slate-200 px-3.5 text-sm outline-none focus:border-brand-600 focus:ring-2 focus:ring-brand-600/20"
          />
        </div>
        <div>
          <div className="mb-1.5 flex items-center justify-between">
            <label htmlFor="login-password" className="text-sm font-semibold text-ink">
              Mot de passe
            </label>
            <Link
              to="/mot-de-passe-oublie"
              className="text-xs font-semibold text-brand-700 hover:text-brand-600"
            >
              Mot de passe oublié ?
            </Link>
          </div>
          <input
            id="login-password"
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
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

        <Button type="submit" className="w-full" disabled={submitting}>
          {submitting ? 'Connexion...' : 'Se connecter'}
        </Button>
      </form>

      <p className="mt-5 text-center text-sm text-muted">
        Pas encore de compte ?{' '}
        <Link to="/inscription" className="font-semibold text-brand-700 hover:text-brand-600">
          Créer un compte
        </Link>
      </p>
    </AuthShell>
  );
}
