import { supabase } from '../../services/supabase/client';
import type { AuthActionResult } from './types';

function mapAuthError(rawMessage: string): string {
  const msg = rawMessage.toLowerCase();

  if (msg.includes('invalid login credentials')) {
    return 'Adresse e-mail ou mot de passe incorrect.';
  }
  if (msg.includes('email not confirmed')) {
    return "Votre adresse e-mail n'est pas encore confirmée. Vérifiez votre boîte de réception.";
  }
  if (msg.includes('user already registered')) {
    return 'Un compte existe déjà avec cette adresse e-mail.';
  }
  if (msg.includes('password should be at least')) {
    return 'Le mot de passe doit contenir au moins 8 caractères.';
  }
  if (msg.includes('rate limit') || msg.includes('too many requests')) {
    return 'Trop de tentatives. Veuillez patienter quelques instants avant de réessayer.';
  }
  if (msg.includes('network') || msg.includes('fetch')) {
    return 'Erreur réseau. Vérifiez votre connexion Internet et réessayez.';
  }
  if (msg.includes('invalid or expired') || msg.includes('expired') || msg.includes('otp')) {
    return 'Le lien de réinitialisation est invalide ou a expiré.';
  }
  return rawMessage;
}

function getMissingClientResult(): AuthActionResult {
  return {
    ok: false,
    error: 'Service Supabase non configuré. Vérifiez les variables d’environnement.',
  };
}

/** Inscrit un nouvel élève via Supabase Auth sans attribuer de rôle privilégié. */
export async function signUpStudent(params: {
  fullName: string;
  email: string;
  password: string;
}): Promise<AuthActionResult> {
  if (!supabase) return getMissingClientResult();

  try {
    const { data, error } = await supabase.auth.signUp({
      email: params.email.trim(),
      password: params.password,
      options: {
        data: {
          full_name: params.fullName.trim(),
        },
        emailRedirectTo: `${window.location.origin}/connexion`,
      },
    });

    if (error) {
      return { ok: false, error: mapAuthError(error.message) };
    }

    return {
      ok: true,
      needsEmailConfirmation: data.session === null,
    };
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'Erreur inconnue.';
    return { ok: false, error: mapAuthError(msg) };
  }
}

/** Connecte un élève existant avec e-mail et mot de passe. */
export async function signInStudent(params: {
  email: string;
  password: string;
}): Promise<AuthActionResult> {
  if (!supabase) return getMissingClientResult();

  try {
    const { error } = await supabase.auth.signInWithPassword({
      email: params.email.trim(),
      password: params.password,
    });

    if (error) {
      return { ok: false, error: mapAuthError(error.message) };
    }

    return { ok: true };
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'Erreur inconnue.';
    return { ok: false, error: mapAuthError(msg) };
  }
}

/** Déconnecte la session courante. */
export async function signOutStudent(): Promise<AuthActionResult> {
  if (!supabase) return getMissingClientResult();

  try {
    const { error } = await supabase.auth.signOut();
    if (error) return { ok: false, error: mapAuthError(error.message) };
    return { ok: true };
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'Erreur inconnue.';
    return { ok: false, error: mapAuthError(msg) };
  }
}

/** Envoie un e-mail de réinitialisation de mot de passe. */
export async function requestPasswordReset(email: string): Promise<AuthActionResult> {
  if (!supabase) return getMissingClientResult();

  try {
    const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
      redirectTo: `${window.location.origin}/reinitialiser-mot-de-passe`,
    });

    if (error) return { ok: false, error: mapAuthError(error.message) };
    return { ok: true };
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'Erreur inconnue.';
    return { ok: false, error: mapAuthError(msg) };
  }
}

/** Met à jour le mot de passe après ouverture du lien de réinitialisation. */
export async function updateStudentPassword(newPassword: string): Promise<AuthActionResult> {
  if (!supabase) return getMissingClientResult();

  try {
    const { error } = await supabase.auth.updateUser({ password: newPassword });
    if (error) return { ok: false, error: mapAuthError(error.message) };
    return { ok: true };
  } catch (e) {
    const msg = e instanceof Error ? e.message : 'Erreur inconnue.';
    return { ok: false, error: mapAuthError(msg) };
  }
}
