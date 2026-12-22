-- Sprint 1: Initialisation de la structure des migrations SQL pour MathsPilot AI.
-- Les tables applicatives (profils élèves, parcours, sessions tuteur IA, progression)
-- seront ajoutées à partir du Sprint 2 avec Row Level Security (RLS) activée.

create extension if not exists "pgcrypto";
