const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
export const MIN_PASSWORD_LENGTH = 8;

export function validateEmail(email: string): string | null {
  const trimmed = email.trim();
  if (!trimmed) return "L'adresse e-mail est obligatoire.";
  if (!EMAIL_REGEX.test(trimmed)) return "L'adresse e-mail n'est pas valide.";
  return null;
}

export function validateFullName(fullName: string): string | null {
  const trimmed = fullName.trim();
  if (!trimmed) return 'Le nom complet est obligatoire.';
  if (trimmed.length < 2) return 'Le nom complet doit contenir au moins 2 caractères.';
  return null;
}

export function validatePassword(password: string): string | null {
  if (!password) return 'Le mot de passe est obligatoire.';
  if (password.length < MIN_PASSWORD_LENGTH) {
    return `Le mot de passe doit contenir au moins ${MIN_PASSWORD_LENGTH} caractères.`;
  }
  return null;
}

export function validatePasswordConfirmation(password: string, confirm: string): string | null {
  if (!confirm) return 'La confirmation du mot de passe est obligatoire.';
  if (password !== confirm) return 'Les deux mots de passe ne correspondent pas.';
  return null;
}
