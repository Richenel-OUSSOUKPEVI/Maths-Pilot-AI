# Sprint 3 (Étape 2) — Analyse des tables et Modèle Conceptuel de Données (MCD)

> **Version révisée (14 tables)** : intègre la prise en charge multi-niveaux (`school_levels`, `level_subjects`) ainsi que les 8 corrections d'intégrité, de sécurité et de préservation de l'historique avant validation de l'Étape 2.

---

## 1. Analyse critique des 14 tables retenues

| Domaine | Table | Rôle dans le modèle révisé |
| :--- | :--- | :--- |
| **Référentiel** | `school_levels` | Référentiel des 7 niveaux (`6e`, `5e`, `4e`, `3e`, `Seconde`, `Première`, `Terminale`). Seule `3e` a `is_active = true` au lancement. |
| **Référentiel** | `level_subjects` | Table associative `N:M` entre `school_levels` et `subjects` avec `is_active` propre et `curriculum_label`. |
| **Référentiel** | `subjects` | Référentiel transversal des disciplines (sans `grade_level`), prêt pour *Mathématiques* puis d'autres matières. |
| **Utilisateurs** | `profiles` | Profil `1:1` avec `auth.users`. `school_level_id` et `school_year` sont temporairement `NULL` à l'inscription jusqu'à finalisation du profil. |
| **Contenu** | `chapters` | Rattaché à `level_subject_id`. `domain` libre non vide (évolutif multi-matières). Archivage logique via `archived_at`. |
| **Contenu** | `lessons` | Fiches Markdown/LaTeX rattachées à `chapters`. Clé unique composite `(id, chapter_id)` et archivage logique via `archived_at`. |
| **Contenu** | `exercises` | Énoncés QCM/libres/numériques/hybrides. Contrainte composite `(lesson_id, chapter_id)` garantissant la cohérence leçon-chapitre. Archivage logique via `archived_at`. |
| **Contenu** | `exercise_options` | Choix QCM visibles par l'élève (sans `is_correct`). Clé unique composite `(id, exercise_id)`. |
| **Contenu** | `exercise_solutions` | Corrections officielles (`1 : 0..1` avec `exercises`), isolées par RLS. Contrainte composite `(correct_option_id, exercise_id)`. |
| **Suivi** | `lesson_progress` | Avancement par élève et par leçon (`UNIQUE (student_id, lesson_id)`), protégé contre la suppression accidentelle des leçons. |
| **Suivi** | `exercise_attempts` | Historique numéroté des tentatives. Contrainte composite `(selected_option_id, exercise_id)` pour les QCM. |
| **Suivi** | `learning_sessions` | Sessions chronométrées pour l'objectif quotidien et les séries. |
| **Tuteur IA** | `tutor_conversations` | Fils de discussion contextualisés (`chapter_id`, `lesson_id`, `exercise_id`) avec `context_summary` (`JSONB`). |
| **Tuteur IA** | `tutor_messages` | Messages multimodaux (`text`, `voice`, `image`, `hybrid`) avec chemins privés Supabase Storage (`audio_url`, `attachment_url`). |

---

## 2. Décisions de conception et règles métier documentées

### 2.1 Cohérence structurelle par contraintes composites
- **Cohérence `exercises` ↔ `lessons` ↔ `chapters`** : `lessons` expose `UNIQUE (id, chapter_id)`. `exercises` porte une clé étrangère composite `(lesson_id, chapter_id) REFERENCES lessons(id, chapter_id)` (`MATCH SIMPLE`), garantissant que tout `lesson_id` non nul appartient au même `chapter_id` que l'exercice.
- **Cohérence des options QCM** : `exercise_options` expose `UNIQUE (id, exercise_id)`. `exercise_attempts` (`selected_option_id, exercise_id`) et `exercise_solutions` (`correct_option_id, exercise_id`) référencent cette clé composite, interdisant toute option issue d'un autre exercice.

### 2.2 Gestion du niveau scolaire à l'inscription (`profiles`)
- `profiles.school_level_id` (et `school_year`) sont **`NULL` par défaut** lors de la création initiale du compte `auth.users`.
- **Règles d'onboarding (à implémenter aux étapes suivantes)** :
  1. Aucun niveau scolaire n'est attribué automatiquement à l'inscription.
  2. L'élève doit sélectionner sa classe parmi les seuls niveaux actifs (`school_levels.is_active = true`, soit `3e` au lancement) lors de la finalisation de son profil.
  3. L'accès aux fonctionnalités pédagogiques (chapitres, exercices, tuteur IA) est bloqué tant que `profiles.school_level_id IS NULL`.

### 2.3 Sécurité des rôles (`profiles.role`)
- Les rôles `student`, `teacher` et `admin` sont conservés.
- **Contrôle serveur obligatoire** : la valeur par défaut est `'student'`. L'attribution ou la modification vers `teacher` ou `admin` doit être strictement bloquée côté client (via politiques RLS sur `UPDATE`/`INSERT` et/ou trigger PostgreSQL + Edge Function utilisant `service_role`). Un utilisateur ne peut jamais s'auto-attribuer un rôle privilégié.

### 2.4 Corrections officielles (`exercises` ↔ `exercise_solutions`) et RLS
- **Cardinalité réelle `1 : 0..1`** : un exercice peut être créé en brouillon sans correction immédiate.
- **Règle de publication** : un exercice nécessitant une correction (`mcq`, `numeric`, `free_text` auto-corrigé) ne peut pas passer à `is_published = true` tant qu'aucune ligne correspondante n'existe dans `exercise_solutions` (contrôle via trigger ou fonction serveur avant publication).
- **Protection RLS future** : les options (`exercise_options`) sont lisibles par les élèves sans indicateur de vérité ; la table `exercise_solutions` est **totalement interdite en `SELECT` au rôle `student`** par défaut. La correction et le feedback sont calculés côté serveur (Edge Function) ou révélés selon la règle pédagogique retenue.

### 2.5 Préservation de l'historique et suppression logique
- Pour éviter toute perte d'historique pédagogique (`lesson_progress`, `exercise_attempts`), les tables de contenu (`chapters`, `lessons`, `exercises`) intègrent un champ **`archived_at timestamptz NULL`** (suppression logique) en plus de `is_published`.
- Les relations entre contenus et suivi (`chapters → lessons`, `chapters → exercises`, `lessons → lesson_progress`, `exercises → exercise_attempts`) passent de `ON DELETE CASCADE` à **`ON DELETE RESTRICT`** : la base interdit physiquement la suppression d'un contenu dès qu'un élève possède une progression ou une tentative, imposant l'archivage (`archived_at = now()`, `is_published = false`).

### 2.6 Flexibilité pédagogique (`chapters.domain`)
- Suppression de la contrainte `CHECK` figée aux 4 domaines mathématiques. `chapters.domain` devient un `text NOT NULL` contraint uniquement à être non vide (`char_length(trim(domain)) > 0`), permettant d'accueillir librement de futures disciplines (*Physique-Chimie*, *SVT*, *Français*, etc.).

### 2.7 Stockage privé des fichiers (`tutor_messages`)
- `audio_url` (mode vocal) et `attachment_url` (mode hybride photo) stockent des **chemins d'objets Supabase Storage** dans des **buckets privés** (ex. `tutor-audio/{student_id}/{message_id}.webm`, `tutor-attachments/{student_id}/{message_id}.jpg`), jamais des URL publiques permanentes. L'accès se fait via Storage RLS et URL signées à durée de vie limitée.

---

## 3. Points métier restant à trancher avant l'Étape 3

1. **Révélation des solutions (`exercise_solutions`)** : après combien de tentatives échouées (ou uniquement après réussite) la correction détaillée (`solution_steps_markdown`) doit-elle être retournée à l'élève par le serveur ?
2. **Année scolaire (`profiles.school_year`)** : doit-elle être saisie par l'élève lors de l'onboarding ou pré-proposée par le serveur selon la date courante (tout en laissant le choix de `school_level_id` explicite) ?
3. **Suppression de compte élève (RGPD)** : en cas de suppression d'un utilisateur `auth.users`, conserver `ON DELETE CASCADE` sur `profiles` (suppression complète des données personnelles) ou anonymiser les statistiques ?
