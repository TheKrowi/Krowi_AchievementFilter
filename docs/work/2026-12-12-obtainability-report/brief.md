# Brief: Players report whether an achievement can still be earned
Asked by Krowi (maintainer), 2026-12-12: "maybe we should add an potentialy obtainable flag for unclear achievements where we guess. this might trigger people to give feedback on them", then "can we make a link that goes to github and prefills stuff? so the player can just press submit? same for curseforge comment. then we act on it", with a sketch of the window. Source: idea, from the [obtainability audit](https://claude.ai/artifact/82vryyddkSCHM6k21cd1fr).
Status: signed (Krowi, 2026-12-12: "sign"; in-game runs only after 13:00 and scheduled with the other sessions' runs)

## What you want and why

The obtainability data is hand-curated, and the audit of 2026-12-11 found about 50 achievements nobody could settle from a source: Legacy achievements whose mechanic may or may not still work, BlizzCon rewards that may or may not have had codes, promotions without an end date. Players often know. The outcome:
- An achievement whose state is a guess says so in its tooltip.
- Any achievement's right-click menu opens a small window where the player says what they know and gets a link that opens a prefilled GitHub issue, so they only press Submit; or, for CurseForge, the comments page and a text to paste.
- The reports arrive as labelled GitHub issues (or comments), which go through the usual triage and data work.

The window as sketched: [mock](https://claude.ai/artifact/RF51jnsbNNnXxQ2oL3JoZx) (Krowi's sketch, 2026-12-12: the choice of GitHub or CurseForge, the player's own fields first, then the link and copy boxes).

## Done when

1. **The marker.** A data line can carry `:Unconfirmed()`; it changes no state, filter, colour or Time Limited list, and the tooltip shows one line saying the state is not confirmed, under the obtainability lines. Evidence: a scenario in the `obtainable` suite (headless model and `Tests/Obtainable.lua`); the snapshot shows `unconfirmed` on the marked lines and nothing else changes.
2. **The first marked achievements:** Old Faithful (5285), Prince of Tides (5286), Honorable Medallion (10561), I Ain't Even Cold (10679), Squad Goals (16441), Murkalot (8793) and Murkidan (10322) carry the marker (D4). Evidence: the snapshot diff.
3. **The window.** "Report Obtainability" in the right-click menu of every achievement (D2) opens a window laid out as the mock: the facts from the game (achievement name and id, client and version, addon version, what the addon says now), three fields for the player (can it still be earned, since or until when, how do you know), the choice of GitHub or CurseForge, and the boxes to copy. Evidence: a scenario in the `menu` suite that opens it, fills the fields and reads the boxes; Krowi's look in Retail first (below).
4. **The GitHub link opens a filled form.** The link names a new issue form, `.github/ISSUE_TEMPLATE/obtainability.yml`, with a label of its own, and fills every field from the window; opened in a browser it shows the issue ready to submit. Evidence: the link built by the headless scenario, opened in the browser pane on the real repository after the form is on `main`.
5. **CurseForge:** the window gives the comments page link and a text holding the same facts and answers. Evidence: the `menu` scenario reads both boxes.
6. **Nothing personal leaves the game:** no character, realm or account name in the link or text. Evidence: the scenario checks the boxes for the test character's name and realm.
7. **Every language:** every new text in all 11 locale files (`feature-texts` rule). Evidence: the lint.
8. **Both clients:** Retail and Mists. Evidence: the in-game runs of the suites above on both, the `/kaftest matrix` run (a new feature), the memory after login with the feature on and off, 0 KAF errors in `Read-GameErrors.ps1`.
9. **The changelog** has a line under 108.0's Added.

## Decisions

### D1. The marker is separate from the state
- **A (recommended): a marker next to the record.** `:Unconfirmed()` on the data line, with or without a guessed record. Filters, colours, Time Limited, skins and the Event Timeline read the state as today; only the tooltip adds a line. Small.
- **B: a fourth state, "Unconfirmed".** About 20 places read the state (filters, Time Limited, progress bars, row buttons, ElvUI and GW2_UI, the timeline): each would need to handle it, and players gain little over A.

Answer: A (Krowi, 2026-12-12: "D1A").

### D2. Which achievements get "Report Obtainability"
- **A (recommended): every achievement.** Players can also correct a window that is wrong, as with the Lil' Frostwing report; the menu gets one more entry on every row.
- **B: only marked ones.** A shorter menu, but a wrong record nobody suspected can never be reported this way.

Answer: A (Krowi, 2026-12-12: "D2A").

### D3. It is a feature with a switch
- **A (recommended): a feature, "Obtainability Report",** in `Features/ObtainabilityReport/`, on by default, with its menu entry through the menu slot and its window. The tooltip line of D1 stays in the core and says only that the state is not confirmed, since the core never names a feature.
- **B: core code,** always on. No switch for players who do not want the entry.

Answer: A (Krowi, 2026-12-12: "D3A").

### D4. Which achievements get the marker now
- **A (recommended): the seven of Done when 2,** the ones the audit could not settle. The 34 promotions not yet looked at get it, or a record, in their own data work.
- **B: also mark every achievement the audit listed as "not confirmed"** (about 80: legendaries, rare mounts, Winter Veil gifts). Most are known to be earnable; the line would be noise.

Answer: A first (Krowi, 2026-12-12: "D4A first, we analyze B later"). Analysing B is a follow-up in `docs/backlog.md`.

### D5. The texts
The window title, the three field labels, the tooltip line and the menu entry, in English, as the mock shows them: "Report Obtainability"; "Can it still be earned?" (Yes / No / Only during an event or season / Not sure); "Since or until when?"; "How do you know?"; the tooltip line "Not confirmed whether this can still be earned". Krowi's wording wins; every text is then translated into the other 10 languages in the same change.

Answer: the texts as written (Krowi, 2026-12-12: "D5 ok").

### D6. How the GitHub link fills the issue
Krowi tried the mock's first link on 2026-12-12: it named an issue form that does not exist yet, so GitHub opened a blank issue with the title only.
- **A (recommended): an issue form,** `.github/ISSUE_TEMPLATE/obtainability.yml`, filled field by field from the link. GitHub applies the form's own label to every report, so they are easy to find; the fields come out tidy. The link works only once the form is on `main`.
- **B: the whole report as the text of a blank issue** (`?title=...&body=...`), as the mock now does. Works today with no form; but the label cannot be set from a link by a player without rights on the repository, so reports are found by their title "Obtainability: ..." only.

Answer: A (Krowi, 2026-12-12: "D6A").

Decided by the session:
- **The window is the addon's own frame,** not `Krowi_PopupDialog` (it shows one link only): a frame built in Lua with the client's own panel template, closed by Escape; no Blizzard frame is touched. `krowi:taint-reviewer` reviews it.
- **With D6 A, the link fills the form by field id** (GitHub's issue forms take `?template=...&<field id>=...`), and the label is created with `gh label create` (standing permission, `CLAUDE.md`).
- **The texts are percent-encoded in Lua** (UTF-8 bytes, so every language's achievement names survive); the link stays far under browsers' length limits for three short fields.
- **What the addon says** is written as the tooltip says it: the record's own text, or "Obtainable" when there is none, plus "not confirmed" with the marker.

## Rollout

1. Branch `feature/2026-12-12-obtainability-report` in its worktree.
2. The marker (builder, achievement object, tooltip line, snapshot field) with its scenario first; then the seven marked lines.
3. The feature: menu entry, window, link and text building, options switch and help page, all texts in 11 languages; the issue form and label.
4. **Look first:** deploy to Retail, open the window on one achievement, and Krowi checks the look (gated). Then the suites on Retail and Mists, the matrix, the memory check.
5. Reviews (`/code-review`, `krowi:taint-reviewer`), changelog, PR, merge. The issue form works once it is on `main`; then the link is opened on the real repository (Done when 4). No release (108.0 held).

## Undo

Revert the merge commit; the issue form and label go with it (`gh label delete`). The feature also switches off per profile.

## Areas of concern

- Data leaving the machine: only what the player copies and submits themselves, and nothing personal (Done when 6). The addon sends nothing.
- Money, live devices, anything irreversible: none.
- Taint and secret values: an addon-owned window and edit boxes; no Blizzard frame, hook or protected API. Escape closing goes through the addon's own handling, not `UISpecialFrames`, unless the review allows it.
- Retail, Mists and Forever: both clients with achievements; KAF does not load on Forever.
- Plugins and skins: ElvUI and GW2_UI skin the right-click menu already; the window gets a skin part only if Krowi asks after the look.
- Saved variables and migrations: one new setting, the feature's switch, declared in the store; no migration.
- Every locale: all new texts in 11 languages.
- Data snapshots and the headless pipeline: the snapshot gains the marker on seven lines.
- Background jobs: none; the window builds its text when shown.

### Rules nothing enforces
- Run only the suites the change can affect: `obtainable`, `menu`, `features`, `tooltips`.
- The look is judged by Krowi in the real client before the full runs.
- The style of the new texts (`REVIEW.md`, Texts).

## Needs you

D1 to D6, then the signature. Then once more: the look in Retail (step 4). The signature covers the branch and worktree, the files named above, the issue form and label on GitHub, deploys to Retail and Mists, client starts under the workspace rule, the scripts above, pushing the branch, the PR and its merge.

## Out of scope

- Marking the audit's "not confirmed" list (D4 B): analysed later, `docs/backlog.md`.

- The 34 promotions not yet looked at (their own data work).
- Reading reports back into the addon, or any network call: the addon cannot make one.
- A skin of the window for ElvUI or GW2_UI, unless Krowi asks.