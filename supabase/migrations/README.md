# Migrations SQL Supabase

Les migrations SQL versionnées sont placées dans ce dossier par ordre chronologique (`0000_...sql`, `0001_...sql`, etc.).

La migration `0003_profiles_auth_trigger.sql` prépare la création idempotente des profils à la création d’un compte Supabase Auth, complète uniquement les profils manquants déjà présents et interdit aux clients de modifier `profiles.role`. Elle ne rétablit aucun privilège et ne crée aucune politique RLS. Elle doit être examinée puis appliquée par un administrateur avant d’activer l’inscription avec profils.

Le script manuel `supabase/scripts/step5_minimal_profile_access.sql` accorde uniquement les colonnes nécessaires aux utilisateurs authentifiés et crée des politiques limitées à leur propre profil et aux niveaux actifs. Il doit être approuvé et exécuté séparément, après la migration 0003; il n’est pas appliqué par `supabase db push`.

Les tables `profiles` et `school_levels` restent actuellement inaccessibles aux rôles `anon` et `authenticated` à cause des révocations de l’étape 3. Le script d’accès minimal est à valider séparément et n’a pas été appliqué.

La migration `0004_seed_grade_3_math_chapters.sql` insère les 16 chapitres de 3e – Mathématiques, non publiés et non archivés, sans créer de leçons ni d’exercices. Elle exige une unique association active 3e–Mathématiques et doit être appliquée séparément après validation.

Pour appliquer les migrations sur un projet Supabase lié :
```bash
npx supabase db push
```
