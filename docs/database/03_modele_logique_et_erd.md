# Sprint 3 (Étape 2) — Modèle Logique Relationnel (MLD) et Diagramme ERD (14 tables)

## 1. Relations, cardinalités et règles d'intégrité

| Relation | Cardinalité | Clé étrangère | `ON DELETE` | `ON UPDATE` | Justification |
| :--- | :---: | :--- | :--- | :--- | :--- |
| `auth.users` → `profiles` | `1 : 1` | `profiles.id` | `CASCADE` | `CASCADE` | Supprime le profil si le compte Auth est supprimé. |
| `school_levels` → `profiles` | `1 : N` | `profiles.school_level_id` *(nullable à l'inscription)* | `RESTRICT` | `CASCADE` | Empêche de supprimer un niveau rattaché à des élèves. |
| `school_levels` → `level_subjects` | `1 : N` | `level_subjects.school_level_id` | `RESTRICT` | `CASCADE` | Décompose la relation `N:M` niveau ↔ matière. |
| `subjects` → `level_subjects` | `1 : N` | `level_subjects.subject_id` | `RESTRICT` | `CASCADE` | Décompose la relation `N:M` niveau ↔ matière. |
| `level_subjects` → `chapters` | `1 : N` | `chapters.level_subject_id` | `RESTRICT` | `CASCADE` | Rattache chaque chapitre à une matière dans une classe précise. |
| `chapters` → `lessons` | `1 : N` | `lessons.chapter_id` | `RESTRICT` | `CASCADE` | Préserve l'intégrité et impose l'archivage (`archived_at`). |
| `chapters` → `exercises` | `1 : N` | `exercises.chapter_id` | `RESTRICT` | `CASCADE` | Préserve l'intégrité et impose l'archivage (`archived_at`). |
| `lessons` → `exercises` | `1 : N` (opt.) | `(lesson_id, chapter_id)` → `lessons(id, chapter_id)` | `SET NULL (lesson_id)` | `CASCADE` | Garantit que la leçon appartient au même chapitre. |
| `exercises` → `exercise_options` | `1 : N` | `exercise_options.exercise_id` | `RESTRICT` | `CASCADE` | Empêche de supprimer un exercice ayant des options référencées. |
| `exercises` → `exercise_solutions` | `1 : 0..1` | `exercise_solutions.exercise_id` | `RESTRICT` | `CASCADE` | Un exercice brouillon peut exister sans correction ; isolée par RLS. |
| `exercise_options` → `exercise_solutions` | `1 : N` (opt.) | `(correct_option_id, exercise_id)` → `exercise_options(id, exercise_id)` | `RESTRICT` | `CASCADE` | Garantit que la bonne option appartient au même exercice. |
| `profiles` → `lesson_progress` | `1 : N` | `lesson_progress.student_id` | `CASCADE` | `CASCADE` | Suivi personnel de l'élève. |
| `lessons` → `lesson_progress` | `1 : N` | `lesson_progress.lesson_id` | `RESTRICT` | `CASCADE` | **Préserve l'historique** : interdit la suppression d'une leçon suivie. |
| `profiles` → `exercise_attempts` | `1 : N` | `exercise_attempts.student_id` | `CASCADE` | `CASCADE` | Historique des tentatives de l'élève. |
| `exercises` → `exercise_attempts` | `1 : N` | `exercise_attempts.exercise_id` | `RESTRICT` | `CASCADE` | **Préserve l'historique** : interdit la suppression d'un exercice tenté. |
| `learning_sessions` → `exercise_attempts` | `1 : N` (opt.) | `exercise_attempts.session_id` | `SET NULL` | `CASCADE` | Conserve la tentative même si la session est purgée. |
| `exercise_options` → `exercise_attempts` | `1 : N` (opt.) | `(selected_option_id, exercise_id)` → `exercise_options(id, exercise_id)` | `RESTRICT` | `CASCADE` | Garantit que l'option choisie appartient au même exercice. |
| `profiles` → `learning_sessions` | `1 : N` | `learning_sessions.student_id` | `CASCADE` | `CASCADE` | Sessions d'apprentissage de l'élève. |
| `chapters` → `learning_sessions` | `1 : N` (opt.) | `learning_sessions.chapter_id` | `SET NULL` | `CASCADE` | Chapitre travaillé pendant la session. |
| `profiles` → `tutor_conversations` | `1 : N` | `tutor_conversations.student_id` | `CASCADE` | `CASCADE` | Conversations propres à l'élève. |
| `chapters` / `lessons` / `exercises` → `tutor_conversations` | `1 : N` (opt.) | `chapter_id`, `lesson_id`, `exercise_id` | `SET NULL` | `CASCADE` | Préserve la conversation si le contenu est réorganisé. |
| `tutor_conversations` → `tutor_messages` | `1 : N` | `tutor_messages.conversation_id` | `CASCADE` | `CASCADE` | Messages ordonnés d'une conversation (`audio_url` / `attachment_url` privés). |

---

## 2. Diagramme Entité-Association (ERD)

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : "1:1 (id)"
    SCHOOL_LEVELS ||--o{ PROFILES : "scolarise (opt. inscription)"
    SCHOOL_LEVELS ||--|{ LEVEL_SUBJECTS : "propose"
    SUBJECTS ||--|{ LEVEL_SUBJECTS : "enseignée dans"
    LEVEL_SUBJECTS ||--|{ CHAPTERS : "structure"

    CHAPTERS ||--|{ LESSONS : "contient (archivage)"
    CHAPTERS ||--|{ EXERCISES : "contient (archivage)"
    LESSONS ||--o{ EXERCISES : "cible même chapitre"
    EXERCISES ||--o{ EXERCISE_OPTIONS : "propose (QCM)"
    EXERCISES ||--o| EXERCISE_SOLUTIONS : "1:0..1 (isolée RLS)"
    EXERCISE_OPTIONS ||--o{ EXERCISE_SOLUTIONS : "bonne option même exo"

    PROFILES ||--o{ LESSON_PROGRESS : "suit"
    LESSONS ||--o{ LESSON_PROGRESS : "historique protégé"

    PROFILES ||--o{ LEARNING_SESSIONS : "effectue"
    CHAPTERS ||--o{ LEARNING_SESSIONS : "contexte (opt.)"

    PROFILES ||--o{ EXERCISE_ATTEMPTS : "soumet"
    EXERCISES ||--o{ EXERCISE_ATTEMPTS : "historique protégé"
    LEARNING_SESSIONS ||--o{ EXERCISE_ATTEMPTS : "regroupe (opt.)"
    EXERCISE_OPTIONS ||--o{ EXERCISE_ATTEMPTS : "option même exo"

    PROFILES ||--o{ TUTOR_CONVERSATIONS : "initie"
    CHAPTERS ||--o{ TUTOR_CONVERSATIONS : "contexte (opt.)"
    LESSONS ||--o{ TUTOR_CONVERSATIONS : "contexte (opt.)"
    EXERCISES ||--o{ TUTOR_CONVERSATIONS : "contexte (opt.)"
    TUTOR_CONVERSATIONS ||--|{ TUTOR_MESSAGES : "contient"
```
