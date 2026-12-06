# Brief: three one-line client fixes, and the Watch List and Excluded options in every language
Asked by Krowi (maintainer), 2026-12-04, through the deep dive's work item 5 ([docs/backlog.md](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/backlog.md), "Three one-line client fixes"); row 58 added on 2026-12-06 by the rebuild-plan session. Source: rows [46](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md?plain=1#L703), [47](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md?plain=1#L704), [48](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md?plain=1#L705) and [58](https://github.com/TheKrowi/Krowi_AchievementFilter/blob/main/docs/codebase-analysis.md?plain=1#L715) of `docs/codebase-analysis.md`; the deep dive ([KAF deep dive: how it is built](https://claude.ai/artifact/FV26C1TdnAtb4xPpuGegKe)); row 58 from the code review of [docs/work/2026-12-05-ask-before-wiping](https://github.com/TheKrowi/Krowi_AchievementFilter/tree/main/docs/work/2026-12-05-ask-before-wiping).
Status: signed (Krowi, 2026-12-06)

## What you want and why

Four small faults, each one or a few lines, on the clients the `.toc` lists (`## Interface: 120107, 50504, 38002`: Retail, Mists Classic, Titan Reforged):

1. **Row 46, the meta row height.** KAF writes Blizzard's global `ACHIEVEMENTBUTTON_METAROWHEIGHT` on every client. On Mists and Titan it turns Blizzard's 14 into 28, so on **Blizzard's own Achievements tab** an expanded achievement with meta criteria or progress bars gets about twice the height it needs, the rest blank. On Retail it writes the value onto itself, which changes nothing a player sees but leaves a tainted global that Blizzard's layout reads.
2. **Row 47, the tab hooks.** On Titan, KAF's tab code runs on every tab switch of **any** window (Character, Friends, Talents, ...), not only the achievement window, so a tab switch elsewhere can resize the achievement window or mark the wrong tab as selected (inferred; there is no Titan client here). On Mists and Titan a second hook re-sorts KAF's tabs on every tab switch of any window: nothing a player sees, wasted work on each switch.
3. **Row 48, the Wowhead link.** On Mists the right-click menu's Wowhead entry opens the Retail page of the achievement instead of the Mists Classic one.
4. **Row 58, two buttons' texts.** Chinese (zhCN, zhTW) calls Include all 全部清除 ("Clear all") and describes it as clearing the hidden achievements, while the question it asks since 2026-12-05 is about unhiding them. Spanish (esES, esMX) and Italian have no Clear all or Include all, Portuguese (ptBR) no Clear all description and no Include all, and Korean (koKR, missed by the row) no Include all: those buttons show English above a translated question. By D3 B the rest of the Watch List and Excluded option groups is translated in those five languages too.

What a player sees once this is done:

| | Retail | Mists Classic | Titan Reforged (inferred, no client) |
|---|---|---|---|
| Row 46 | nothing changes | Blizzard's own Achievements tab: an expanded achievement with meta criteria or progress bars loses its extra blank space. KAF's own tabs look the same (they keep 28 px meta rows). | as Mists |
| Row 47 | nothing changes (the hooks do not run there) | nothing visible; a tab switch in another window no longer runs KAF's tab code | a tab switch in the Character or Friends window no longer resizes the achievement window or moves its selected tab |
| Row 48 | nothing changes | the Wowhead entry opens `wowhead.com/mop-classic/achievement=<id>` | nothing changes (stays `wotlk/`) |
| Row 58 | Chinese: Include all and its description read right. esES, esMX, itIT, ptBR, koKR: the Watch List and Excluded option groups read in the player's language, and so do the Excluded category's name and the filter menu's Excluded and Tabs | same | same |

## Done when

1. **Row 46: KAF writes no meta row height into Blizzard's global on any client**; its own meta rows keep 28 px from a local of its own. Shown by: the `ACHIEVEMENTBUTTON_METAROWHEIGHT` line gone from `.claude/tools/Check-Repo.globals` and the `globals` rule clean, so a write coming back fails the lint; a headless scenario that reads the global after the GUI loads (`Recorded`: 28 on Mists, `Target`: Blizzard's 14 on Mists and 28 on Retail, unchanged); in game on Mists, a screenshot of an expanded meta achievement on Blizzard's own tab before and after.
2. **Row 47: both hooks on `PanelTemplates_SetTab` return unless the frame is `AchievementFrame`** (`Gui/WindowFrames/AchievementFrameTabButtonFactory/AchievementFrameTabButtonFactory.lua:71-74`, `Gui/BlizzardOverrides.lua:191`). Shown by: headless scenarios on Mists (a tab switch of another frame runs no `ShowHideTabs`; `Recorded` it does) and on the Titan hook installed with the Wrath flag set for the scenario (another frame's tab 1 and tab 3 leave the window size and `addon.Gui.SelectedTab` alone; `Recorded` they change them); the achievement window's own tab switches still resize and mark as before (the `navigation` suite in game on Mists). Titan's proof is headless only.
3. **Row 48: on Mists the Wowhead link is `https://www.wowhead.com/mop-classic/achievement=<id>`** (with Add Locale on, `https://de.wowhead.com/mop-classic/...`, which Wowhead sends on to its German Mists page). Shown by: a `menu` suite scenario per client (`Recorded`: no prefix on Mists; Retail unchanged); in game on Mists, the link the menu's popup shows.
4. **Row 58: the 77 lines D3 B and D4 settle are in the locale files** (`Localization/zhCN.lua`, `zhTW.lua`, `esES.lua`, `esMX.lua`, `itIT.lua`, `ptBR.lua`, `koKR.lua`), below each file's `AUTOGENTOKEN` marker. Shown by: the diff; `Check-Repo.ps1` clean; after the merge, the CurseForge export prints "CurseForge now has every enUS phrase" and "has them all" (after the merge).
5. **The test set passes**: headless, the suites the scenarios land in (`navigation`, `menu`, and `options` for the texts); in game, `Run-GameTests.ps1 navigation, menu` on Retail and Mists with no FAIL, and no new or bumped `Read-GameErrors.ps1` row.
6. **Krowi has seen row 46 in the Mists client** (Blizzard's own tab, an expanded meta achievement) before the full runs. Row 46 is the only change a player sees in a window's layout, and only on Mists.
7. **`krowi:taint-reviewer` and `/code-review` have run** on the diff (hooks on a Blizzard function, a Blizzard global), findings fixed or listed in the PR.
8. **The docs follow**: the changelog's next entry (draft lines under Rollout), rows 46, 47, 48 and 58 marked done in `docs/codebase-analysis.md`, item 5 in `docs/backlog.md`.

## Root cause

**Row 46.** `Gui/WindowFrames/AchievementsObjectives/AchievementsObjectives.lua:7` runs `ACHIEVEMENTBUTTON_METAROWHEIGHT = addon.Util.IsClassicWithAchievements and 28 or ACHIEVEMENTBUTTON_METAROWHEIGHT` in `Load`, which `Gui/Gui.lua:100` calls from `LoadWithBlizzard_AchievementUI`, so after Blizzard's own file set the value. KAF's only reader is its own meta layout (`AchievementsObjectivesMixin.lua:398`, one 28 px row per row of metas), written in 2023 to match Retail's 28.
- Retail: Blizzard sets 28 (`wow-ui-source/live/Interface/AddOns/Blizzard_AchievementUI/Mainline/Blizzard_AchievementUI.lua:1098`) and reads it in its row height (`:1637`, `:2301`). KAF's self-assignment taints the global, so that code reads a tainted value.
- Mists: Blizzard loads `Cata/Blizzard_AchievementUI.lua` with `Classic/Blizzard_AchievementUI_Shared.lua` (`classic/.../Blizzard_AchievementUI_Mists.toc`), which sets 14 (`Classic/Blizzard_AchievementUI_Shared.lua:348`). Blizzard places metas with a literal 28 and counts **two** rows per pair (`Cata/Blizzard_AchievementUI.lua:1370-1378`), then sizes the objectives as `numRows * ACHIEVEMENTBUTTON_METAROWHEIGHT + 10` when there are metas or progress bars (`:1552`). With KAF's 28 that height doubles; a progress bar counts one row (`:1433`), so progress-bar achievements grow too. Read from code, not seen in game.
- Titan: `Classic/Blizzard_AchievementUI.lua:516` sets 14, the same two-rows-per-pair count (`:990`, `:997`) and the same height (`:1137`), in `wow-ui-source/classic_titan`. Which toc Titan loads (`tbc, wrath`, so the `Classic/` files) is inferred from Krowi_Util's flag (`IsWrathClassic` is `majorVersion == '3'`, `Libs/Krowi_Util/Krowi_Util.lua:20`) and the branch's tocs.
- The comment in `.claude/tools/Check-Repo.globals:34` says "set to 28 on Classic"; it is written on every client.

**Row 47.** Blizzard's `PanelTemplates_SetTab(frame, id)` (`classic/Interface/AddOns/Blizzard_SharedXML/Classic/SharedUIPanelTemplates.lua:313`, Titan `:315`) is shared by every tabbed window: 36 files call it on the Mists branch, 35 on Titan (Character, Friends, Talents, PvP, Mail, Auction House, ...).
- The tab factory hooks it on Titan only (`IsWrathClassic`), because Titan's `Classic/` achievement code has no `AchievementFrame_UpdateTabs` to hook (only Mists' `Cata/` file has it, `:113`). The hook ignores `frame` and calls `AchievementFrame_UpdateTabs(clickedTabId)` (`AchievementFrameTabButtonFactory.lua:71-74`, `:94-117`), which resizes the window to KAF's size when the id is one of KAF's tab ids (they follow Blizzard's two tabs, so 3 and up), resets it to Blizzard's size otherwise, and sets `addon.Gui.SelectedTab`.
- `Gui/BlizzardOverrides.lua:191` hooks it on Mists and Titan (`IsClassicWithAchievements`) with KAF's replacement `AchievementFrame_SetTabs` (`:85-87`, installed by `OverwriteFunctions` just before `HookFunctions`, `Krowi_AchievementFilter.lua:69-71`), which runs `addon.Gui:ShowHideTabs()` (`Gui/Gui.lua:241`): it walks the tab settings, builds a new table and shows or hides each KAF tab, on every tab switch of every window, the achievement window closed included.

**Row 48.** `Features/RightClickMenu/WowheadLink.lua:34-38` adds `wotlk/` for `IsWrathClassic` (Titan) and `cata/` for `IsCataClassic` (no client the `.toc` lists), and nothing for `IsMistsClassic`, so Mists gets the Retail path. Wowhead serves Mists Classic at `/mop-classic/`: `https://www.wowhead.com/mop-classic/achievement=6` is "Level 10 - Achievement - Mists of Pandaria Classic" (HTTP 200, fetched 2026-12-06); `https://de.wowhead.com/mop-classic/achievement=6` answers 301 to `https://www.wowhead.com/mop-classic/de/achievement=6`, the German Mists page (200). The Chinese path (`cn.`) could not be confirmed: the fetch looped on redirects, for which Retail's and Titan's `cn.` links are in the same position today. This file is the only Wowhead link builder outside `Libs/`.

**Row 58.** Found by the review of [#465](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/465) and checked against the files on `main` at f35c4534:
- `zhCN.lua:694-695` and `zhTW.lua:680-681`: `Include all` = 全部清除 (the same text as their `Clear all`), `Include all Desc` = 清除所有已隐藏成就 / 清除所有已隱藏成就 ("clears all hidden achievements"); their `Include all Question` (line 12) asks 要取消隐藏所有已隐藏的成就吗？ ("unhide all hidden achievements?"). Both files call Exclude 隐藏/隱藏 ("hide") and Include 显示/顯示 ("show").
- Missing lines: esES, esMX, itIT: `Clear all`, `Clear all Desc`, `Include all`, `Include all Desc`; ptBR: `Clear all Desc`, `Include all`, `Include all Desc` (it has `Clear all` = "Limpar tudo"); koKR: `Include all`, `Include all Desc`.
- The wider gap behind it: esES, esMX and itIT translate 540 of enUS's 1243 phrases, ptBR 884, koKR 694 (deDE, frFR, ruRU, zhCN 1243, zhTW 1212). On the Watch List and Excluded option groups alone (21 phrases), esES, esMX and itIT miss 16, ptBR 14, koKR 11 (counted again for D3's answer), so most of the page around these two buttons is English in those languages too.

## Decisions

**D1. Row 46: how does KAF keep its 28 px meta rows without Blizzard's global?** (shared GUI code and a Blizzard global, so a decision under both playbooks)
- **A (recommended): a local of KAF's own, 28 on every client**, read by `AchievementsObjectivesMixin.lua:398`; the global is never written. You notice: on Mists (and Titan) Blizzard's own Achievements tab loses the extra blank space below expanded meta and progress-bar achievements; KAF's tabs look the same everywhere. Cost: two lines and the `Check-Repo.globals` entry removed.
- **B: write the global on Classic only**, as the allowlist comment says. You notice nothing on Retail (the taint goes away there); on Mists and Titan Blizzard's tab keeps its doubled height. Cost: one line.
- Without a decision: Blizzard's tab on Mists keeps the doubled height and Retail keeps the tainted global.
- Recommendation A: KAF's own rows need 28 on every client and nothing else of KAF reads the global, so writing it only ever changes Blizzard's layout.
- **Answer:** A (Krowi, 2026-12-06).

**D2. Row 47: what do the two `PanelTemplates_SetTab` hooks do for windows other than the achievement window?** (hooks on a Blizzard function)
- **A (recommended): both return at once unless the frame is `AchievementFrame`.** You notice on Titan: tab switches in other windows no longer touch the achievement window (inferred); on Mists nothing visible, and no tab work on other windows' tab switches. Cost: one guard in each hook; the hook at `Gui/BlizzardOverrides.lua:191` becomes a small function instead of the bare `AchievementFrame_SetTabs`.
- **B: guard only the Titan factory hook**, the one a player can see, and leave line 191. You notice the same on Titan; Mists keeps running `ShowHideTabs` and building a table on every tab switch of every window. Cost: one guard.
- Without a decision: on Titan a Character or Friends tab switch can resize the achievement window or move its selected tab.
- Recommendation A: the same one-line guard on the same function, and line 191 is the kind of always-running work `CLAUDE.md` (*Background jobs*) asks to avoid.
- Asked by Krowi before answering: no report behind it. No GitHub issue about tabs describes it (searched 2026-12-06); the hook's `-- Issue #1: Broken` comment names no issue; CurseForge comments were not searched. On Titan it shows only while the achievement window is open beside another tabbed window: a tab click there shrinks the window to Blizzard's size under KAF's content, clears `addon.Gui.SelectedTab` and shifts the selected tab's label; with the window closed, its next opening most likely sets it right again.
- **Answer:** A (Krowi, 2026-12-06).

**D3. Row 58: which texts does this change translate?**
- **A (recommended): the row's texts and the gaps of the same two buttons**: zhCN and zhTW `Include all` and `Include all Desc`; esES, esMX, itIT `Clear all`, `Clear all Desc`, `Include all`, `Include all Desc`; ptBR `Clear all Desc`, `Include all`, `Include all Desc`; koKR `Include all`, `Include all Desc`. 21 lines. You notice: the two buttons and their tooltips read in the player's language beside the questions from 2026-12-05; the rest of those pages stays as it is (mostly English in esES, esMX, itIT, ptBR, koKR).
- **B: also the rest of the Watch List and Excluded option groups** in esES, esMX, itIT, ptBR and koKR, about 65 more lines (of the groups' 21 phrases they miss 18, 18, 18, 15 and 14, the two buttons' among them). You notice: those two groups read fully in those languages; the other pages stay as they are. Cost: more lines for you to judge here, and a page translated by the session beside pages translated by CurseForge's translators.
- **C: Chinese only**, the one mistranslation; the missing lines wait for a translation sweep. You notice: Include all reads right in Chinese; the English buttons stay in five languages.
- Without a decision: Chinese keeps calling Include all "Clear all".
- Recommendation A: it closes what row 58 found, on the two buttons the questions belong to, and the full sweep of esES, esMX, itIT (703 phrases each), ptBR (359) and koKR (549) is a work item of its own (Out of scope).
- **Answer:** B (Krowi, 2026-12-06), after first asking for every wrong and missing translation found; the full sweep stays a work item of its own (Out of scope). Counted again for the answer: the two groups use 21 phrases (their rows, the three questions, `Watch List`, `Excluded`, `Tabs` and `Still loading try again`); esES, esMX and itIT miss 16 each, ptBR 14, koKR 11, zhCN and zhTW none. With the two Chinese fixes that is **77 lines**, A's 21 among them; the 18, 15 and 14 above counted wrongly.

**D4. Row 58: the texts.** Drafted by the session from each file's own words (its Watch List, Include, Exclude and the question it already has); judge or correct each line. The first table holds D3 A's lines, the second the rest D3 B adds.

| Locale | `Clear all` | `Clear all Desc` | `Include all` | `Include all Desc` |
|---|---|---|---|---|
| zhCN | (keeps 全部清除) | (keeps 清除所有已关注成就。) | 全部显示 | 显示所有已隐藏的成就。 |
| zhTW | (keeps 全部清除) | (keeps 清除所有已關注成就) | 全部顯示 | 顯示所有已隱藏的成就 |
| esES | Quitar todos | Quita todos los logros de la lista de seguimiento. | Incluir todos | Incluye todos los logros excluidos. |
| esMX | Quitar todos | Quita todos los logros de la lista de seguimiento. | Incluir todos | Incluye todos los logros excluidos. |
| itIT | Togli tutte | Toglie tutte le imprese dalla lista di osservazione. | Includi tutte | Include tutte le imprese escluse. |
| ptBR | (keeps Limpar tudo) | Remove todas as conquistas da lista de observação. | Incluir todas | Inclui todas as conquistas excluídas. |
| koKR | (keeps 모두 삭제) | (keeps its line) | 모두 포함 | 제외된 모든 업적을 포함합니다. |

- **The Chinese button**, the one real choice: **全部显示 / 全部顯示 ("show all", recommended)** uses the word the file already has for Include (显示), so the button and the per-achievement Include entry agree; **全部取消隐藏 / 全部取消隱藏 ("unhide all")** repeats the question's wording word for word, at six characters instead of four. Either fits the question.
- Style kept per file: zhCN ends descriptions with 。, zhTW without; esES and esMX are identical, as their questions are; itIT buttons are imperatives, as its Include (Includi) and Exclude (Escludi); the descriptions start with a verb in the third person, as frFR's do.

D3 B's other lines (esMX the same as esES; "has it" where the file already translates the phrase; `¶` is a blank line inside the text, kept from enUS; the `{...}` names are filled in by the code and stay as they are):

| Phrase (enUS) | esES, esMX | itIT | ptBR | koKR |
|---|---|---|---|---|
| Show Sub Categories | Mostrar subcategorías | Mostra sottocategorie | Mostrar subcategorias | 하위 카테고리 표시 |
| Show Sub Categories Desc: "Show / hide sub categories. ¶ When checked, the achievements will be placed under their original sub categories instead of all together under the single {category} category." | Muestra u oculta las subcategorías. ¶ Si está marcado, los logros se colocan en sus subcategorías originales en lugar de todos juntos en la única categoría {category}. | Mostra o nasconde le sottocategorie. ¶ Se attivo, le imprese vengono messe nelle loro sottocategorie originali invece che tutte insieme nell'unica categoria {category}. | Mostra ou oculta as subcategorias. ¶ Quando marcado, as conquistas ficam nas subcategorias originais em vez de todas juntas na única categoria {category}. | 하위 카테고리를 표시하거나 숨깁니다. ¶ 체크하면 업적이 하나의 {category} 카테고리에 모두 모이지 않고 원래 하위 카테고리 아래에 놓입니다. |
| Ignore Filters | Ignorar filtros | Ignora filtri | has it (Ignorar filtros) | 필터 무시 |
| Ignore Filters Desc: "Ignore any filters and show all the achievements in the {category}." | Ignora todos los filtros y muestra todos los logros en {category}. | Ignora tutti i filtri e mostra tutte le imprese in {category}. | Ignora todos os filtros e mostra todas as conquistas em {category}. | 모든 필터를 무시하고 {category}의 모든 업적을 표시합니다. |
| Character Specific | Por personaje | Per personaggio | Por personagem | has it (특정 케릭터) |
| Character Specific Desc: "The {watchList} always has an account wide record tracking all watched achievements on all characters. When disabled, this account wide record is used. ¶ When enabling it for character specific use, all characters using the same profile will switch to this mode. ¶ When disabling it, the account wide {watchList} will be used again and the character specific {watchList} will be removed." | La {watchList} siempre tiene un registro de toda la cuenta con los logros seguidos en todos los personajes. Si está desactivado, se usa ese registro. ¶ Al activarlo por personaje, todos los personajes que usan el mismo perfil pasan a este modo. ¶ Al desactivarlo, se vuelve a usar la {watchList} de toda la cuenta y se elimina la {watchList} del personaje. | La {watchList} ha sempre un registro dell'intero account con le imprese osservate su tutti i personaggi. Se disattivato, viene usato questo registro. ¶ Attivandolo per personaggio, tutti i personaggi che usano lo stesso profilo passano a questa modalità. ¶ Disattivandolo, si torna alla {watchList} dell'account e la {watchList} del personaggio viene rimossa. | A {watchList} sempre tem um registro da conta inteira com as conquistas observadas em todos os personagens. Quando desativado, esse registro é usado. ¶ Ao ativar por personagem, todos os personagens que usam o mesmo perfil passam para esse modo. ¶ Ao desativar, a {watchList} da conta volta a ser usada e a {watchList} do personagem é removida. | has it |
| Copy Account Wide to Character | Copiar de la cuenta al personaje | Copia dall'account al personaggio | Copiar da conta para o personagem | 계정 공용을 캐릭터로 복사 |
| Copy Account Wide to Character Desc: "Copy the account wide {watchList} (any achievement watched by any character) to the current character specific {watchList}. From now on this character will have it's own {watchList}." | Copia la {watchList} de toda la cuenta (los logros seguidos por cualquier personaje) a la {watchList} de este personaje. A partir de ahora, este personaje tendrá su propia {watchList}. | Copia la {watchList} dell'account (le imprese osservate da qualsiasi personaggio) nella {watchList} di questo personaggio. Da ora in poi questo personaggio avrà la sua {watchList}. | Copia a {watchList} da conta (as conquistas observadas por qualquer personagem) para a {watchList} deste personagem. A partir de agora este personagem terá a própria {watchList}. | 계정 공용 {watchList}(어느 캐릭터든 추가한 업적)를 현재 캐릭터의 {watchList}로 복사합니다. 이제부터 이 캐릭터는 자신만의 {watchList}를 갖습니다. |
| Excluded | Excluidos | Escluse | Excluídas | 제외됨 |
| Show Excluded Category | Mostrar categoría de excluidos | Mostra categoria escluse | Mostrar categoria de excluídas | 제외 카테고리 표시 |
| Show Excluded Category Desc: "Show / hide {excluded} category. ¶ When checked, the category is only shown when there are actually excluded achievements and the set filters allow showing them. ¶ When not checked, the category is always hidden and the filters are hidden too." | Muestra u oculta la categoría {excluded}. ¶ Si está marcado, la categoría solo se muestra cuando hay logros excluidos y los filtros activos permiten mostrarlos. ¶ Si no está marcado, la categoría siempre está oculta, y los filtros también. | Mostra o nasconde la categoria {excluded}. ¶ Se attivo, la categoria compare solo quando ci sono imprese escluse e i filtri impostati permettono di mostrarle. ¶ Se non attivo, la categoria è sempre nascosta, e anche i filtri. | Mostra ou oculta a categoria {excluded}. ¶ Quando marcado, a categoria só aparece quando há conquistas excluídas e os filtros definidos permitem mostrá-las. ¶ Quando desmarcado, a categoria fica sempre oculta, e os filtros também. | {excluded} 카테고리를 표시하거나 숨깁니다. ¶ 체크하면 실제로 제외된 업적이 있고 설정된 필터가 표시를 허용할 때만 카테고리가 표시됩니다. ¶ 체크하지 않으면 카테고리가 항상 숨겨지며 필터도 숨겨집니다. |
| Tabs | Pestañas | Schede | Abas | has it (하단 탭) |

- **`Excluded` is more than an option text:** it is the Excluded category's name in the achievement window (`Data/SpecialCategories.lua:146`), the filter menu's checkbox (`FilterButtonMixin.lua:175`), the Help page's term and the chat line of an early include. In esES, esMX, itIT, ptBR and koKR all of those change from English to the word above; nothing saved holds the name. `Tabs` is also the filter menu's title and the Tabs options page's name.
- Words chosen: "seguidos" and "osservate" and "observadas" follow each file's Watch List (seguimiento, osservazione, observação); Korean keeps the file's own 워치리스트 inside `{watchList}` and uses 캐릭터, the spelling of its newer lines (older ones write 케릭터); the enUS typo "it's own" is not carried over.
- **Answer:** both tables as drafted, the Chinese button 全部显示 / 全部顯示 (Krowi, 2026-12-06).

**Decided by the session:**
- **Row 48 is not a decision for you:** the outcome is one URL and Wowhead's path is checked. `elseif addon.Util.IsMistsClassic then expansion = "mop-classic/"`. The `cata/` branch stays: it is right for a Cata client, Krowi_Util still defines the flag, and removing it changes nothing a player sees. Titan keeps `wotlk/`, Wowhead's Wrath Classic path; whether Wowhead has Titan's own changes is unknown and out of scope.
- **Where the scenarios go:** rows 46 and 47 in the `navigation` suite (the achievement window's tabs, `Tests/Navigation.lua`), row 48 in `menu` (`Tests/Menu.lua`), each with its model in `.claude/tools/headless/run-tests.lua`; no new suite, so `Tests/Files.xml` loads nothing new for players (row 57). Row 58's texts get no scenario: the locale files are their proof, and the `options` suite already reads the questions.
- **Titan is proven headlessly only, and without a Titan client model.** `client-env.lua:188` sets `IsWrathClassic = false` and the runner knows Retail and Mists only; a whole Wrath client (its data, its Blizzard frames) is far more than the guard needs. The Titan scenario installs the factory's hook with the Wrath flag set inside that scenario, on Mists' model, and calls the hooked `PanelTemplates_SetTab` with another frame. This edits `run-tests.lua`, a harness file; the signature covers it.
- **Removing the `Check-Repo.globals` line** (a harness file) is the permanent guard for row 46: the `globals` rule fails on any later write of that global from the file. The signature covers it.
- **No saved variable changes**, so no migration.

## Rollout

1. This branch and worktree (`fix/2026-12-06-client-fixes`, `.claude\worktrees\fix-2026-12-06-client-fixes`): the work folder, then `plan.md` after the signature.
2. **The before-run, once the clients are free** (an overnight batch holds them as this is written): `Send-GameInput.ps1 -State`, `Deploy.ps1 -WhatIf` then deploy, `Run-GameTests.ps1 navigation, menu` on Mists green before the change; a screenshot of an expanded meta achievement on Blizzard's own tab on Mists (the row 46 "before").
3. Scenarios first (`Recorded` today's behaviour, `Target` the wanted one), then the fixes: `AchievementsObjectives.lua`, `AchievementsObjectivesMixin.lua`, `AchievementFrameTabButtonFactory.lua`, `Gui/BlizzardOverrides.lua`, `WowheadLink.lua`, `.claude/tools/Check-Repo.globals`, the seven locale files, `Tests/Navigation.lua`, `Tests/Menu.lua`, `run-tests.lua`, `Tests/README.md`.
4. The checks: `Check-Repo.ps1`, the headless `navigation`, `menu` and `options` suites, `krowi:taint-reviewer`, `/code-review`.
5. **The look (Needs you):** deploy to Mists, the "after" screenshot beside the "before", on one Artifact page, and ask you.
6. `Run-GameTests.ps1 navigation, menu` on Retail and Mists; `Read-GameErrors.ps1` on both.
7. The changelog, rows 46, 47, 48 and 58, backlog item 5; the pull request, merged by the session.
8. The CurseForge export of the changed and new phrases (standing permission, `Sync-Localization.ps1 -Export`).

Draft changelog lines (`### Fixed`), for you to judge with the rest:
- The Wowhead link in the right-click menu opens the Mists of Pandaria Classic page on Mists.
- Achievements with meta criteria or progress bars on Blizzard's own Achievements tab no longer show extra empty space below them on Mists.
- Switching tabs in the Character or Friends window no longer resizes the achievement window on Titan Reforged.
- Include all is translated correctly in Chinese, and the Watch List and Excluded options are translated in Spanish, Italian, Portuguese and Korean.

## Undo

- Steps 1 to 7: revert the merge commit; nothing is stored in saved variables, so no player data needs undoing.
- Step 8: the export puts the new texts on CurseForge; a revert goes back up by the next export from `main`. The export replaces the zh `Include all` lines on CurseForge, which hold today the same wrong text as the repo; `krowi:localization` reports any CurseForge-only translation before it writes.

## Areas of concern

Global:
- **Data leaving the machine:** the CurseForge export of the phrases (standing permission, after the merge); the Wowhead fetches made while writing this brief sent nothing of Krowi's. Nothing else.
- **Money:** none.
- **Live devices:** the game clients, for the before-run, the look and the in-game runs, only once the overnight batch has freed them and `Send-GameInput.ps1 -State` allows it.
- **Anything irreversible:** none; the export can be overwritten by the next one.

Kit and repo:
- **Taint and secret values:** row 46 removes a write to a Blizzard global (less taint on Retail); row 47 narrows two `hooksecurefunc` hooks, adds none. `krowi:taint-reviewer` runs on the diff. No secret values involved.
- **Retail, Mists and Forever (every client the `.toc` lists):** Retail: rows 46 and 58 only, nothing visible but the texts. Mists: all four. Titan: rows 46, 47, 58, inferred from `wow-ui-source/classic_titan` and proven headlessly only. Forever: KAF does not load there (no 16001 in the `.toc`).
- **Blizzard API changes:** none; the Blizzard functions and globals involved are the same on the live, classic and classic_titan branches of 2026-12.
- **Plugins and skins on the frames involved:** `AchievementFrame_UpdateTabs` is public for skins (`AchievementFrameTabButtonFactory.lua:94`) and still runs for the achievement window's own tab switches; skins that hook `PanelTemplates_SetTab` themselves are unaffected, since KAF's hook only returns earlier.
- **Saved variables and migrations:** none.
- **Every locale:** seven locale files change (D3 B, D4: 77 lines); enUS, deDE, frFR, ruRU unchanged. `Excluded` also names the category in the window and the filter menu's checkbox, so those change in esES, esMX, itIT, ptBR and koKR too (D4). deDE's `Include all` reads "\"Filter: Erfolge ausgeblendet\" einbeziehen", awkward but not wrong; left alone (Out of scope).
- **Embedded libraries:** none.
- **Data snapshots and the headless pipeline:** no data changes; the snapshots stay.
- **Background jobs that allocate:** the hook at `Gui/BlizzardOverrides.lua:191` builds a table on every tab switch of every window, the achievement window closed included; D2 A ends that. The `background-jobs` rule does not see `hooksecurefunc` hooks (Out of scope).
- **Player-facing text:** the changelog lines above and the translations in D4.

### Rules nothing enforces
- Run only the suites the change can affect (repo playbook).
- The style of the translations and the changelog lines: judged by you in D4 and at review (`REVIEW.md`).
- Ask before a client start when there was input in the last 5 minutes (`Send-GameInput.ps1 -State` reports it; the asking is an instruction).
- The in-game before-run on GUI work (repo playbook).
- Krowi's look before a GUI merge (kit).

## Needs you

- **The signature,** with D1 to D4.
- **The look of row 46 on Mists** (step 5): the before and after of Blizzard's own tab on one Artifact page.
- **Anything the brief did not foresee**, such as the before-run failing or a scenario showing a Titan or Mists path that behaves differently from the root cause above.

The signature covers: this branch and its pushes; the files in Rollout step 3, harness files included (`run-tests.lua`, `Check-Repo.globals`, `Tests/README.md`); deploys to Retail and Mists and the in-game runs once the clients are free; the pull request and its merge; the CurseForge export.

## Out of scope

- **A translation sweep of esES, esMX, itIT (703 untranslated phrases each, 687 after this work), ptBR (359, 345 after) and koKR (549, 538 after), zhTW (31), and an audit of the translations already there for wrong ones** (only the Chinese Include all was found wrong, while checking row 58); a work item of its own (D3's answer), for CurseForge's translators or the session, on your call.
- **deDE's `Include all`** wording.
- **The `background-jobs` rule seeing `hooksecurefunc` hooks** (`.claude/tools/Check-Repo.jobs` lists OnUpdate, tickers, tooltip calls and event registrations only).
- **Wowhead's Chinese links** (`cn.`), unconfirmed for every client, and whether Wowhead has a Titan path.
- **The other rows of the deep dive.**

### Overlap with the open pull requests (checked 2026-12-06)
- [#467](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/467) (Required for, `fix/2026-12-05-required-for`), [#468](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/468) (filters suite, `feature/2026-12-05-filters-suite`) and [#469](https://github.com/TheKrowi/Krowi_AchievementFilter/pull/469) (profile switch, `fix/2026-12-05-profile-switch`) all edit `.claude/tools/headless/run-tests.lua`, `Tests/README.md`, `_Packaging/Changelog.md` and `docs/codebase-analysis.md`, which this work's build edits too; #468 and #469 also edit `docs/backlog.md`. Those are appends in separate places; whichever merges later rebases on `main` first.
- No code file is shared: #468 edits `Gui/Gui.lua` near line 458 (this work reads `ShowHideTabs` at `:241` and does not change it); #469 edits `Options/Layout.lua` (this work changes only the locale files the two buttons read). No open PR edits a locale file, `Gui/BlizzardOverrides.lua`, the tab factory, the objectives files or `WowheadLink.lua`.
- This brief's own commit touches only `docs/work/2026-12-06-client-fixes/`.