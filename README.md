# 🎓 Maths-Pilot-AI

### Faire des maths, c'est s'amuser !

**Maths-Pilot-AI** est une plateforme éducative qui utilise l'intelligence artificielle pour rendre les mathématiques plus accessibles, compréhensibles et interactives aux élèves du secondaire.

Notre ambition est simple : permettre à chaque apprenant de comprendre les mathématiques à son rythme, grâce à un accompagnement intelligent, personnalisé et sans jugement.

---

## 🌟 1. Présentation du projet

Les mathématiques occupent une place essentielle dans notre quotidien et dans de nombreux domaines scientifiques et professionnels. Pourtant, beaucoup d'élèves rencontrent des difficultés à comprendre les notions fondamentales, à mémoriser les formules et à résoudre des exercices.

Maths-Pilot-AI apporte une réponse à ce problème en proposant un environnement d'apprentissage assisté par l'intelligence artificielle.

La plateforme met à disposition un tuteur intelligent qui accompagne l'apprenant, répond à ses questions et l'aide à progresser dans sa compréhension des mathématiques.

Le projet cible actuellement les élèves de **classe de troisième au Bénin**.

---

## 🎯 2. Objectifs

- Vulgariser les mathématiques auprès des élèves du secondaire.
- Faciliter la compréhension des notions mathématiques.
- Proposer un accompagnement personnalisé grâce à l'IA.
- Encourager l'apprentissage autonome.
- Aider les élèves à développer leur capacité de raisonnement.
- Rendre l'apprentissage des mathématiques plus agréable et interactif.

---

## 🚀 3. Fonctionnalités disponibles

### 👤 Gestion des utilisateurs
- Inscription et connexion.
- Authentification avec Supabase.
- Gestion des profils utilisateurs.
- Protection des pages réservées aux utilisateurs connectés.

### 📚 Espace d'apprentissage
- Organisation des contenus par niveau et matière.
- Programme de mathématiques de troisième.
- Accès aux chapitres et aux leçons.
- Exercices et corrigés pédagogiques.
- Affichage des expressions et formules mathématiques avec KaTeX.

### 🤖 Tuteur intelligent IA
- Conversation avec un assistant pédagogique alimenté par Google Gemini.
- Questions et réponses en langage naturel.
- Accompagnement dans la compréhension des notions.
- Aide à la résolution des exercices.
- Conservation de l'historique des conversations.
- Possibilité de reprendre une conversation précédente.

### 📊 Suivi de l'apprentissage
- Infrastructure de suivi de progression.
- Enregistrement des activités et tentatives d'exercices.
- Préparation à un suivi individualisé des apprenants.

---

## 📖 4. Programme pédagogique

La première version de Maths-Pilot-AI couvre 16 chapitres du programme de mathématiques de troisième :

1. Propriété de Thalès
2. Triangle rectangle trigonométrique
3. Vecteurs
4. Coordonnées d'un vecteur
5. Équations de droite
6. Angles inscrits
7. Symétries et translation
8. Rotation et homothétie
9. Pyramides et cônes
10. Calcul littéral
11. Racines carrées
12. Calcul numérique
13. Équations et inéquations dans ℝ
14. Équations et inéquations dans ℝ × ℝ
15. Applications affines
16. Statistiques

La première base pédagogique intégrée comprend :
- 16 chapitres ;
- 49 notions ;
- 32 exercices ;
- 32 corrigés.

---

## 🛠️ 5. Technologies utilisées

### Frontend
- React 18
- TypeScript
- Vite
- Tailwind CSS
- React Router
- KaTeX

### Backend et base de données
- Supabase
- PostgreSQL
- Supabase Auth
- Supabase Edge Functions
- Deno

### Intelligence artificielle
- Google Gemini API

---

## 🏗️ 6. Architecture générale

L'application repose sur une architecture frontend/backend connectée aux services Supabase.

```text
                 APPRENANT
                     |
                     v
          APPLICATION WEB REACT
             TypeScript + Vite
                     |
          +----------+----------+
          |                     |
          v                     v
    SUPABASE AUTH          SUPABASE DATABASE
          |                     |
          |               PostgreSQL
          |                     |
          +----------+----------+
                     |
                     v
             SUPABASE EDGE
               FUNCTIONS
                     |
                     v
               GOOGLE GEMINI
                     |
                     v
              RÉPONSE DU TUTEUR
                     |
                     v
              INTERFACE DE CHAT
```

Les échanges avec Gemini passent par une fonction backend afin de protéger les clés API et de centraliser le traitement des conversations.

---

## ⚙️ 7. Installation et configuration

### Prérequis

- Node.js
- npm
- Un projet Supabase
- Une clé API Google AI Studio

### Cloner le projet

```bash
git clone https://github.com/Richenel-OUSSOUKPEVI/Maths-Pilot-AI.git

cd Maths-Pilot-AI
```

### Installer les dépendances

```bash
npm install
```

### Configurer les variables d'environnement

Créer un fichier `.env` à la racine du projet :

```env
VITE_SUPABASE_URL=YOUR_SUPABASE_URL
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

Les secrets du tuteur IA doivent être configurés côté Supabase Edge Functions :

```env
GEMINI_API_KEY=YOUR_GEMINI_API_KEY
GEMINI_MODEL=YOUR_CONFIGURED_GEMINI_MODEL
```

**Important :** ne jamais exposer la clé Gemini dans le frontend ou dans un dépôt Git public.

### Démarrer l'application

```bash
npm run dev
```

L'application sera accessible à l'adresse locale indiquée par Vite, généralement :

```text
http://localhost:5173
```

### Vérifier le projet

```bash
npm run lint
npm run type-check
npm run build
```

---

## 🔐 8. Sécurité

La sécurité constitue un élément important de l'architecture.

Le projet utilise notamment :
- L'authentification Supabase.
- Les politiques de sécurité au niveau des lignes (RLS).
- Des fonctions backend pour certaines opérations sensibles.
- La protection des corrigés des exercices.
- La vérification des droits d'accès aux conversations.
- La conservation privée de l'historique des échanges.

Les clés API et les informations confidentielles ne doivent jamais être publiées dans le dépôt.

---

## 🗺️ 9. Feuille de route

Les prochaines évolutions envisagées sont :

- [ ] Finalisation de l'expérience utilisateur.
- [ ] Tests fonctionnels complets avec des comptes élèves.
- [ ] Interaction vocale avec le tuteur IA.
- [ ] Amélioration des exercices interactifs.
- [ ] Personnalisation avancée de l'apprentissage.
- [ ] Tableau de bord avec statistiques réelles.
- [ ] Optimisation des performances.
- [ ] Déploiement et mise en production.

---

## 📌 10. État actuel du projet

Maths-Pilot-AI est actuellement au stade de **MVP en développement**.

Les fonctionnalités principales d'authentification, de consultation des contenus pédagogiques, de gestion des conversations et d'intégration du tuteur IA sont implémentées.

Le tuteur Gemini est opérationnel dans le chat écrit.

Le projet poursuit actuellement sa phase de finalisation, de tests fonctionnels et d'amélioration de l'expérience utilisateur.

---

## 💡 11. Vision

Nous croyons que chaque élève peut progresser en mathématiques lorsqu'il bénéficie d'un accompagnement adapté à ses besoins et à son rythme.

Maths-Pilot-AI ambitionne de devenir un véritable compagnon d'apprentissage pour les élèves du secondaire, en mettant l'intelligence artificielle au service de l'éducation.

**Maths-Pilot-AI : Faire des maths, c'est s'amuser !**

---

## 👨‍💻 Auteur

**Richenel Delcaves OUSSOUKPEVI**

Étudiant ingénieur en Génie Mathématique et Modélisation.

Passionné par l'intelligence artificielle, la modélisation mathématique et les technologies éducatives.

- GitHub : [Richenel-OUSSOUKPEVI](https://github.com/Richenel-OUSSOUKPEVI)

---

*Développé avec passion pour rendre les mathématiques accessibles à tous.*