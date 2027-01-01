# The Flowery Staff Stash Journal

Staff journal for products sampled, with a shared team feed. Version 1.4.2.

Live: https://mandown420.github.io/flowery-journal/

Backend: Supabase (tables `entries`, `feed`, `profiles`, bucket `photos`; see setup.sql).


Suggestion list: catalog.js (brands, strains with leaning, known products, naming patterns). Edit it to add or fix names.

Upgrade for v0.9: run stores.sql once.

Upgrade for v1.0: run moderation.sql once (roles, reports, hidden posts, activity log, staff list). Put your own email on its last line first.

Upgrade for v1.4: run log-reporters.sql once.
