# PortfolioOS — AI Guide

AI is designed to keep the app lightweight: **no on-device models**. All heavy
inference runs behind an API (a Supabase Edge Function proxying an LLM), so the
mobile/web client only sends requests and renders streamed responses.

## Architecture (ready to implement)
```
UI (chat / actions)
  → AiController (Riverpod, streaming state)
    → AiRepository (domain interface)
      → AiRemoteDataSource (DioClient → Edge Function `/ai`)
        → LLM provider (key held server-side, NEVER in the app)
```
- Define `AiRepository` in `features/<ai>/domain` returning `Stream<String>`
  for token streaming and `Result<T>` for one-shot actions.
- The Edge Function holds the provider API key and enforces per-workspace rate
  limits + usage logging (`activity_logs`, `analytics`).

## Planned features (all server-proxied)
Portfolio analysis, resume review, project/bio/headline generation, SEO/GEO
suggestions, skill & career recommendations, interview prep, achievement
rewrites, grammar correction, blog generation, recruiter-readiness &
portfolio-health scores.

## Chat module
- Glass chat UI with streaming, Markdown, code blocks, tables.
- Conversations persisted per workspace; pinned/searchable/exportable.
- Tables: `ai_conversations`, `ai_messages` (add via an additive migration when
  built) — workspace-scoped, RLS-protected like everything else.

## Cost & safety
- Stream responses to keep the UI responsive; cancel on navigation.
- Never send Vault plaintext to the AI unless the user explicitly opts in.
- Log token usage for billing; respect plan limits.

> Status: this is the architecture and integration contract. The chat UI and
> Edge Function are implemented in a dedicated follow-up; nothing here bundles a
> provider key.
