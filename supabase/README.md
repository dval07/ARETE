# Supabase migrations

The Supabase schema is staged here as SQL migrations. **It is not connected or applied yet.** The repository has no Supabase project and the app does not contain Supabase keys or call Supabase. ARETE stays local-first, and the Ascension data is stored on the device with `shared_preferences` under `arete.*` keys.

## Files

- `migrations/20270101000000_ascension.sql`: tables for ASCENSION: `strength_assessments`, `strength_assessment_lifts`, `strength_records`, and `rank_history`. Includes indexes, `updated_at` triggers, and Row Level Security policies for each table.

## What is not stored in the database

- Current rank and current strength score. They are derived from records and the app's `AscensionConfig` thresholds, so they are recalculated instead of stored.
- Estimated one-rep max is a generated column on the lift and record rows. The client does not write it.

## Apply later (Milestone 07)

1. Link the project: `supabase link --project-ref <project-ref>`.
2. Review the migration, then push it: `supabase db push`.
3. Add `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` from `.env.example` at build time.
4. Keep the service-role key out of the app. Row Level Security limits every row to `auth.uid() = user_id`.

The existing app does not depend on these tables. Local storage remains the source of truth until sync is built.
