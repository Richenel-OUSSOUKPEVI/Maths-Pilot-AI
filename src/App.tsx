import { BrowserRouter, Route, Routes } from 'react-router-dom';
import { AppLayout } from './components/layout/AppLayout';
import { HomePage } from './pages/Home/HomePage';
import { DashboardPage } from './pages/Dashboard';
import { LearningPage } from './pages/Learning';
import { TutorPage } from './pages/Tutor';
import { PlaceholderPage } from './pages/Placeholder/PlaceholderPage';

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<AppLayout />}>
          <Route index element={<HomePage />} />
          <Route path="apprendre" element={<LearningPage />} />
          <Route path="tuteur" element={<TutorPage />} />
          <Route path="tableau-de-bord" element={<DashboardPage />} />
          <Route
            path="connexion"
            element={
              <PlaceholderPage
                title="Connexion"
                description="L’authentification Supabase sera ajoutée dans un prochain sprint."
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
