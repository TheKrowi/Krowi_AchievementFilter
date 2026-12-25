# Plan: One place that counts
Brief: [brief.md](brief.md). Status: accepted

## Files that change
- `Data/Counts.lua` (new): the counting out of `Objects/Category.lua` and `Globals.lua`, and the revisions. `AllChanged()`, `FiltersChanged(filterTable)`, `CategoryChanged(category)`, `IsCurrent(category)`, `Refresh(category)`.
- `Objects/Category.lua`, `Globals.lua`: without the counting. `category:MarkCountsDirty()` stays and passes the top-level category on.
- `Filters.lua`: `GetFilters` answers from the category's tab; the recount marks go; `RefreshFilters` redraws the open window.
- The places that marked: `Data/AchievementCache.lua`, `Data/Data.lua`, `Data/SpecialCategories.lua`, `Data/SpecialCategoryAchievements.lua`, `Features/WorldMapButton/ButtonMixin.lua`, `Gui/WindowFrames/Search/PreviewContainer/PreviewContainerMixin.lua`, `Gui/Gui.lua`, `Gui/WindowFrames/FilterButton/FilterButtonMixin.lua`, `Options/Layout.lua`.
- The places that read them: `Gui/WindowFrames/CategoriesFrame/CategoriesFrameMixin.lua`, `Gui/Collections/AchievementFrame/AchievementFrameMixin.lua`, `Api/API.lua`.
- The tab button without `Filters`: its factory, `Gui/Gui.lua`, `Gui/WindowFrames/AchievementsFrame/AchievementsFrameMixin.lua`.
- Tests: `Tests/Filters.lua`, `Tests/Merged.lua`, `Tests/Window.lua`, `Tests/Earned.lua`, the headless models.

## Order of work
1. The results file and its numbers from the old build (`b3d2d8e2`).
2. The tests' helpers ask for the outcome, not the mark.
3. The counting file and the revisions.
4. The filter profile switch, its own commit.
5. The lint names, the documents.
6. The in-game times of the old build, then the new build: suites and times on Retail and Mists.

## Expected differences
Written before the first run of the new build.
- **raw** (20 sections): all change. With no tab and with another tab selected, a tab's tree is the one its *drawn* section holds.
- **stale:** the eight sections that name old numbers become `none`: `filter-merge`, `filter-current-zone`, `merge-threshold`, and both `profile-switch`, on each client where they are not `none` today (ten sections).
- **drawn, sequences:** `filter-merge`, `filter-current-zone`, `merge-threshold` and both `profile-switch` differ in the lines that held an old number, and only there.
- **everything else** is equal.
- **reads:** `filter-own-tab` less, since the special lists have filters of their own; `filter-other-tab` and `filter-current-zone` far less, since the open tab is not recounted; `profile-switch` from 0 to one tab; the rest not higher.

## Risks
- **A change nobody reports leaves an old number.** Until now `Update(true)` after every filter click hid such a case on the open tab. Each source of change in the plan of the whole has a sequence, and every sequence ends with the comparison against a full recount.
- **A test that counts nothing passes as "not higher".** The suites swap `addon.GetAchievementNumbers` and `category.GetAchievementNumbers`; the count calls both by those names. The numbers must stay of the old size.

## Proof
To be filled in.

## Follow-ups
None yet.

## Review findings

| Finding | Fixed in | Lesson |
|---|---|---|