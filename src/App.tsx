import { BrowserRouter, Route, Routes } from 'react-router-dom';
import { AppLayout } from './components/layout/AppLayout';
import { HomePage } from './pages/Home/HomePage';
import { PlaceholderPage } from './pages/Placeholder/PlaceholderPage';

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<AppLayout />}>
          <Route index element={<HomePage />} />
          <Route
            path="apprendre"
            element={
              <PlaceholderPage
                title="Apprendre"
                description="Les parcours d’apprentissage arrivent au Sprint 2."
              />
            }
          />
          <Route
            path="tuteur"
            element={
              <PlaceholderPage
                title="Tuteur IA"
                description="Le tuteur écrit et vocal sera intégré dans un prochain sprint."
              />
            }
          />
          <Route
            path="tableau-de-bord"
            element={
              <PlaceholderPage
                title="Tableau de bord"
                description="Le suivi de progression arrivera prochainement."
              />
            }
          />
          <Route
            path="connexion"
            element={
              <PlaceholderPage
                title="Connexion"
                description="L’authentification Supabase sera ajoutée au Sprint 2."
              />
            }
          />
          <Route
            path="*"
            element={
              <PlaceholderPage title="Page introuvable" description="Cette page n’existe pas." />
            }
          />
        </Route>
      </Routes>
    </BrowserRouter>
  );
}
