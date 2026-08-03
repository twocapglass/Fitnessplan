# Privacy Policy — DRAFT

> **Status note (2026-08-03):** This is a first-pass draft for Product Roadmap item 0.4, not
> yet reviewed or published. Before this can be linked from the app or shown to anyone outside
> the household, fill in every `{{PLACEHOLDER}}` and have it read by someone who can confirm it's
> legally accurate for your situation — this is a reasonable starting draft, not legal advice.
>
> Placeholders that need your input: `{{OPERATOR_NAME}}` (who is legally responsible for this
> app — you personally, or an entity you've formed), `{{CONTACT_EMAIL}}`, `{{JURISDICTION}}`
> (which country/state's law governs this — relevant since Supabase project data lives in
> `eu-west-1`/Ireland, which has GDPR implications regardless of where you're based).

**Last updated:** {{DATE}}

This Privacy Policy describes how {{OPERATOR_NAME}} ("we", "us") collects, uses, and protects
information when you use the Chris & Martina Training Plan application (the "App").

## 1. Who this app is for

The App is a household fitness and nutrition tracker. It is currently operated for private use
by a small number of invited households, not offered as a public commercial product.

## 2. What we collect

- **Account data:** email address, and a password hash if you sign in with a password (magic-link
  sign-in doesn't require a password). Handled entirely by Supabase Auth — we never see or store
  your password in plain text.
- **Household data:** which household you belong to, and your membership approval status.
- **Health and fitness data you enter:** workout completion, body weight/measurements, meal
  entries, and any notes you add. This is the core data the App exists to store.
- **AI coach conversations:** messages you send to the in-app Coach feature, and the responses
  it returns.
- **Technical data:** standard web server logs from GitHub Pages (which hosts the static app)
  and Supabase (which hosts the database and auth).

We do not collect location data, contacts, or device identifiers beyond what's needed for login
sessions.

## 3. How we use it

Solely to provide the App's features to you: rendering your training plan, storing your logged
data, computing progress, and generating Coach responses. We do not sell data, and we do not use
your health data for advertising.

## 4. Where your data is stored

- **Application data** (household info, workout/meal logs) is stored in a Supabase Postgres
  database hosted in the `eu-west-1` (Ireland) AWS region.
- **Authentication** is handled by Supabase Auth, in the same project/region.
- **AI Coach requests** are proxied through a Supabase Edge Function to Anthropic's Claude API.
  Anthropic's handling of that data is described in §6 below.
- **The app itself** (the HTML/JS you load in your browser) is served as a static file from
  GitHub Pages.

## 5. Who can see your data

Row-level security policies in the database restrict access so that only members of your own
household — specifically, members with **approved** status — can read or write that household's
data. New members joining a household are held in a **pending** state until an existing approved
member of that household approves them.

We (the people who operate this app) can access the underlying database directly, since we
administer the Supabase project. We do not do so except to fix bugs or respond to a request from
you.

## 6. Third-party processors

| Service | What it's used for | Where |
|---|---|---|
| Supabase | Database, authentication, edge functions | `eu-west-1` (Ireland) |
| Anthropic (Claude API) | Powers the in-app AI Coach feature | See below |
| GitHub Pages | Hosts the static app files | — |

**On Anthropic specifically:** Coach requests go through a server-side Supabase Edge Function
that calls the Anthropic API directly (not the consumer Claude.ai product). Under Anthropic's
standard commercial API terms, API inputs and outputs are **not used to train Anthropic's
models** by default, and are retained for a limited period (Anthropic's standard policy is up to
30 days) for abuse-monitoring purposes, unless the account has a Zero Data Retention (ZDR)
agreement in place. {{OPERATOR_NAME}} has {{ZDR_STATUS — e.g. "not requested a ZDR agreement, so
the standard 30-day retention policy applies" or "confirmed a ZDR agreement is in place with
Anthropic"}}. Confirming or requesting a ZDR agreement requires contacting Anthropic directly
(via the Anthropic Console or Anthropic sales) — this is an account-level setting, not something
verifiable from application code alone.

## 7. Your rights

You can ask us to export your data or delete your account and its data at any time by contacting
{{CONTACT_EMAIL}}. If you are in the EU/EEA, you have rights under GDPR (access, rectification,
erasure, portability) regardless of where {{OPERATOR_NAME}} is based, because your data is
processed in the EU.

## 8. Changes to this policy

We'll update the "Last updated" date above if this policy changes materially, and — while the
app remains small/private — tell affected households directly rather than relying solely on this
page being re-read.

## 9. Contact

{{CONTACT_EMAIL}}
