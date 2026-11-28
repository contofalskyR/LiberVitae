# Vitapedia

*Vita* is Latin for "life."

An encyclopedia where everyone gets an article. People fill in plain boxes (where they're from, schools, work, family, accomplishments) and the site lays it out as a third-person encyclopedia article with an infobox, opening paragraph, contents and sections.

Static site for GitHub Pages; articles and sign-ins are stored in a free [Supabase](https://supabase.com) project.

## Setup (about 3 minutes)

1. **Create a Supabase project** at supabase.com (free plan is fine).
2. **Create the tables:** SQL Editor → New query → paste all of `schema.sql` → Run.
3. **Turn off email confirmation** (so sign-ups work instantly and you don't hit Supabase's built-in email limit): Authentication → Sign In / Providers → Email → switch off "Confirm email" → Save.
4. **Copy your keys:** Project Settings → API (or "Data API") → copy the Project URL and the `anon` `public` key into `config.js`. The anon key is designed to be public; the security rules in `schema.sql` protect the data.
5. **Optional, become a moderator:** create your own account on the site, then run the `insert into public.admins …` line at the bottom of `schema.sql` with your email. You'll get a "Remove article" button on every article.

## How it's protected

- Everyone can read articles.
- Each account can create, edit and delete only its own single article.
- Moderators listed in `admins` can remove any article.
- All article text is escaped before display, so no one can inject code into the page.
