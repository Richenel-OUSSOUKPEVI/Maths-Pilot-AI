# Migrations SQL Supabase

Les migrations SQL versionnées sont placées dans ce dossier par ordre chronologique (`0000_...sql`, `0001_...sql`, etc.).

La migration `0003_profiles_auth_trigger.sql` prépare la création idempotente des profils à la création d’un compte Supabase Auth, complète uniquement les profils manquants déjà présents et interdit aux clients de modifier `profiles.role`. Elle ne rétablit aucun privilège et ne crée aucune politique RLS. Elle doit être examinée puis appliquée par un administrateur avant d’activer l’inscription avec profils.

Le script manuel `supabase/scripts/step5_minimal_profile_access.sql` accorde uniquement les colonnes nécessaires aux utilisateurs authentifiés et crée des politiques limitées à leur propre profil et aux niveaux actifs. Il doit être approuvé et exécuté séparément, après la migration 0003; il n’est pas appliqué par `supabase db push`.

Les tables `profiles` et `school_levels` restent actuellement inaccessibles aux rôles `anon` et `authenticated` à cause des révocations de l’étape 3. Le script d’accès minimal est à valider séparément et n’a pas été appliqué.

La migration `0004_seed_grade_3_math_chapters.sql` insère les 16 chapitres de 3e – Mathématiques, non publiés et non archivés, sans créer de leçons ni d’exercices. Elle exige une unique association active 3e–Mathématiques et doit être appliquée séparément après validation.

La migration corrective `20261226120000_grant_curriculum_select.sql` accorde `SELECT` à `authenticated` sur `chapters`, `lessons` et `exercises`, ainsi que les seules colonnes de profil et de référentiel nécessaires aux politiques RLS. Elle vérifie que RLS est déjà active et rétablit la politique de lecture du profil personnel ainsi que les politiques du programme `step6_chapters_select_curriculum`, `step7_lessons_select_published_or_staff` et `step7_exercises_select_published_or_staff` : les élèves ne voient que les chapitres et contenus publiés et non archivés, tandis que les enseignants et administrateurs peuvent prévisualiser les éléments non archivés. Elle s’arrête avec une erreur si une autre politique permissive applicable à ces lectures est détectée, afin qu’elle soit examinée plutôt que supprimée. Elle n’accorde aucun accès à `anon` ni à `exercise_solutions`, dont la consultation reste limitée à la RPC sécurisée. Elle reste à exécuter manuellement dans le SQL Editor après validation ; elle n’a pas été appliquée.

La migration `20261226121500_tutor_conversation_history.sql` prépare l’historique privé du tuteur. Elle accorde à `authenticated` les seules colonnes nécessaires pour lister/créer ses conversations et lire leurs messages ; les politiques RLS limitent ces opérations aux conversations du profil `student` connecté. Les messages sont ajoutés par la RPC `append_tutor_student_message`, qui vérifie le profil et le propriétaire, sérialise l’attribution des numéros de séquence et met à jour la dernière activité. Aucun droit direct d’écriture sur les messages ni aucun accès à `anon` n’est accordé. Cette migration est locale et doit être validée puis exécutée manuellement ; elle n’a pas été appliquée à Supabase.

La migration `20261226130000_ai_tutor_response.sql` prépare l’enregistrement sécurisé des réponses du tuteur. Elle ajoute uniquement la RPC `append_tutor_assistant_message`, exécutables par `service_role`, pour vérifier le propriétaire et éviter les doublons lors d’une nouvelle tentative réseau. Elle ne donne aucun privilège d’écriture directe aux utilisateurs authentifiés et ne contacte aucun fournisseur IA.

La migration additive `20261226140000_tutor_gemini_provider.sql` remplace uniquement l’implémentation de la RPC existante afin d’identifier les nouvelles réponses comme provenant de Gemini. Elle conserve les contrôles du propriétaire, le rôle élève, la séquence atomique et les privilèges `service_role`; elle ne modifie aucun contenu ni aucune politique pédagogique.

La migration `20261226150000_tutor_service_role_read_access.sql` accorde à `service_role` uniquement les colonnes lues par l’Edge Function `tutor-chat` dans les conversations, profils, messages et ressources pédagogiques. Elle ne modifie ni RLS, ni les privilèges des rôles `anon`/`authenticated`, ni les droits d’écriture. Elle doit être examinée puis appliquée manuellement au projet Supabase concerné ; elle n’a pas été exécutée.

Pour appliquer les migrations sur un projet Supabase lié :

```bash
npx supabase db push
```
