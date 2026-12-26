import { Navigate, Outlet } from 'react-router-dom';
import { Button } from '../ui/Button';
import { Card } from '../ui/Card';
import { useProfile } from '../../contexts';

export function CompleteProfileRoute() {
  const { profile, loading, error, reloadProfile } = useProfile();

  if (loading) {
    return (
      <div className="flex min-h-[50vh] items-center justify-center" role="status">
        <div className="h-8 w-8 animate-spin rounded-full border-4 border-brand-100 border-t-brand-600" />
        <span className="sr-only">Chargement du profil...</span>
      </div>
    );
  }

  if (error) {
    return (
      <section className="mx-auto max-w-2xl px-4 py-12">
        <Card>
          <h1 className="font-display text-xl font-bold text-ink">Profil indisponible</h1>
          <p className="mt-2 text-sm text-muted" role="alert">
            {error}
          </p>
          <p className="mt-2 text-sm text-muted">
            L’accès au profil doit être autorisé par la configuration Supabase avant de poursuivre.
          </p>
          <Button type="button" className="mt-4" onClick={() => void reloadProfile()}>
            Réessayer
          </Button>
        </Card>
      </section>
    );
  }

  if (!profile || !profile.school_level_id || !profile.school_year) {
    return <Navigate to="/profil" replace state={{ onboarding: true }} />;
  }

  return <Outlet />;
}
