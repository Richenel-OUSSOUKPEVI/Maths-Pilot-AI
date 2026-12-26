Future Edge Functions (AI tutor, voice) live here. Secrets are read with Deno.env.get, never in the frontend.

La fonction `tutor-chat` utilise Google Gemini. Configurer dans Supabase :

`npx supabase secrets set GEMINI_API_KEY=... GEMINI_MODEL=gemini-3.5-flash-lite`

`gemini-3.5-flash-lite` est disponible sur l’offre gratuite Gemini Developer API selon la documentation Google officielle.

Déployer uniquement après validation :

`npx supabase functions deploy tutor-chat`
