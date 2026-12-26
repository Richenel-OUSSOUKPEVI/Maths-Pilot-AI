import { BrowserRouter, Route, Routes } from 'react-router-dom';
import { AppLayout } from './components/layout/AppLayout';
import { HomePage } from './pages/Home/HomePage';
import { DashboardPage } from './pages/Dashboard';
import { ChapterDetailPage, LearningPage } from './pages/Learning';
import { TutorPage } from './pages/Tutor';
import { PlaceholderPage } from './pages/Placeholder/PlaceholderPage';
import { ProtectedRoute } from './components/auth/ProtectedRoute';
import { CompleteProfileRoute } from './components/auth/CompleteProfileRoute';
import { LoginPage } from './pages/Auth/LoginPage';
import { RegisterPage } from './pages/Auth/RegisterPage';
import { ForgotPasswordPage } from './pages/Auth/ForgotPasswordPage';
import { ResetPasswordPage } from './pages/Auth/ResetPasswordPage';
import { ProfilePage } from './pages/Profile';

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route element={<AppLayout />}>
          <Route index element={<HomePage />} />
          <Route element={<ProtectedRoute />}>
            <Route path="profil" element={<ProfilePage />} />
            <Route element={<CompleteProfileRoute />}>
              <Route path="apprendre" element={<LearningPage />} />
              <Route path="apprendre/:slug" element={<ChapterDetailPage />} />
              <Route path="tuteur" element={<TutorPage />} />
              <Route path="tableau-de-bord" element={<DashboardPage />} />
            </Route>
          </Route>
          <Route path="connexion" element={<LoginPage />} />
          <Route path="inscription" element={<RegisterPage />} />
          <Route path="mot-de-passe-oublie" element={<ForgotPasswordPage />} />
          <Route path="reinitialiser-mot-de-passe" element={<ResetPasswordPage />} />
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
