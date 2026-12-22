# MathsPilot AI

Intelligent Mathematics Learning Assistant pour les élèves de 3e. Sprint 1 : fondations techniques.

## Stack
React 18, TypeScript (strict), Vite, Tailwind CSS 3, React Router, Lucide, Supabase (Auth, PostgreSQL, Edge Functions), ESLint, Prettier.

## Installation
```
npm install
cp .env.example .env
npm run dev
```
Renseignez dans `.env` : `VITE_SUPABASE_URL` et `VITE_SUPABASE_ANON_KEY` (clé publique anon uniquement). Sans ces variables, l'application fonctionne et affiche l'état « Supabase non configuré ».

## Scripts
- `npm run dev` : serveur local (http://localhost:5173)
- `npm run build` : vérification TypeScript + build
- `npm run lint` : ESLint
- `npm run format` : Prettier

## Structure
- `src/components` : `common`, `layout`, `ui`
- `src/pages` : `Home`, `Dashboard`, `Learning`, `Tutor`, `Placeholder`
- `src/features` : `authentication`, `learning`, `exercises`, `voice-tutor`, `progress` (modules futurs)
- `src/services` : `supabase` (client centralisé, test de connexion), `api`
- `src/hooks`, `src/contexts`, `src/types`, `src/utils`, `src/config`
- `supabase/migrations`, `supabase/functions`

## GitHub
```
git init && git add . && git commit -m "Sprint 1: fondations"
git remote add origin <url> && git push -u origin main
```

## Sécurité
Seule la clé anon publique est utilisée côté frontend. Ne jamais y placer la clé `service_role`.