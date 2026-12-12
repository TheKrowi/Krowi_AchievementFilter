local _, addon = ...

-- What a report holds and the two ways out of the game (docs/work/2026-12-12-obtainability-report): a link that opens
-- the repository's issue form (.github/ISSUE_TEMPLATE/obtainability.yml) with every field filled, and a text to paste
-- as a CurseForge comment. Plain functions of the achievement and the player's answers, so the menu suite calls them as
-- the window does. Nothing personal goes in: no character, realm or account name.
addon.Gui.ObtainabilityReport = {}
local report = {}
addon.Gui.ObtainabilityReport.Report = report

report.GitHubIssue = "https://github.com/TheKrowi/Krowi_AchievementFilter/issues/new"
report.IssueForm = "obtainability.yml"
report.CurseForgeComments = "https://www.curseforge.com/wow/addons/krowi-achievement-filter/comments"

-- The answers to "Can it still be earned?", each number written once; the window shows the translated text, the report
-- the English one, which is also the issue form's dropdown option it selects
report.Answers = {Yes = 1, No = 2, Event = 3, NotSure = 4}
report.AnswerKeys = {
    [report.Answers.Yes] = "Report Yes",
    [report.Answers.No] = "Report No",
    [report.Answers.Event] = "Report Only During",
    [report.Answers.NotSure] = "Report Not Sure"
}
local answerTexts = {
    [report.Answers.Yes] = "Yes",
    [report.Answers.No] = "No",
    [report.Answers.Event] = "Only during an event or season",
    [report.Answers.NotSure] = "Not sure"
}

local stateTexts = {
    Past = "No longer obtainable",
    Current = "Obtainable for a limited time",
    Future = "Not obtainable yet"
}

local function StripColors(text)
    return (tostring(text):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

local function ClientName()
    if addon.Util.IsMainline then
        return "Retail"
    end
    if addon.Util.IsMistsClassic then
        return "Mists of Pandaria Classic"
    end
    return "Classic"
end

-- What the addon says about the achievement, in English: its state, the last record's own text (as the tooltip shows
-- it, in the player's language) and the marker
local function AddonSays(achievement)
    local state = achievement.GetObtainableState and achievement:GetObtainableState()
    local text = stateTexts[state] or "Obtainable"
    if achievement.TemporaryObtainable then
        local records = addon.Data.TemporaryObtainable:GetNotObtainableTexts(achievement)
        local last = records[#records]
        if last and last.Text then
            -- The record's text is a sentence: its full stop would end up inside the brackets
            text = text .. " (" .. StripColors(last.Text):gsub("%.%s*$", "") .. ")"
        end
    end
    if achievement.IsUnconfirmed then
        text = text .. ", not confirmed"
    end
    return text
end

-- The facts the game gives: Achievement ("Name (id)"), Client ("Retail 12.1.7.71401"), AddonVersion, AddonSays
function report.Facts(achievement)
    local _, name = addon.GetAchievementInfo(achievement.Id)
    local version, build = GetBuildInfo()
    return {
        Achievement = ("%s (%d)"):format(name or "?", achievement.Id),
        Client = ("%s %s.%s"):format(ClientName(), tostring(version), tostring(build)),
        AddonVersion = tostring(addon.Metadata.Version),
        AddonSays = AddonSays(achievement)
    }
end

-- Percent-encodes every byte but the unreserved ones (RFC 3986), so any language's text survives in a link
function report.Encode(text)
    return (tostring(text or ""):gsub("[^%w%-%._~]", function(char)
        return ("%%%02X"):format(char:byte())
    end))
end

-- answers: {StillEarnable = one of report.Answers, When = text, How = text}
local function Fields(facts, answers)
    return {
        {"achievement", facts.Achievement},
        {"client", facts.Client},
        {"addon-version", facts.AddonVersion},
        {"addon-says", facts.AddonSays},
        {"still-earnable", answerTexts[answers.StillEarnable] or ""},
        {"when", answers.When or ""},
        {"how", answers.How or ""}
    }
end

function report.GitHubLink(facts, answers)
    local parts = {
        report.GitHubIssue,
        "?template=", report.IssueForm,
        "&title=", report.Encode("Obtainability: " .. facts.Achievement)
    }
    for _, field in ipairs(Fields(facts, answers)) do
        tinsert(parts, "&" .. field[1] .. "=" .. report.Encode(field[2]))
    end
    return table.concat(parts)
end

function report.CurseForgeText(facts, answers)
    return table.concat({
        "Obtainability report: " .. facts.Achievement,
        "Client: " .. facts.Client .. ", addon " .. facts.AddonVersion,
        "The addon says: " .. facts.AddonSays,
        "Can it still be earned? " .. (answerTexts[answers.StillEarnable] or ""),
        "Since or until when? " .. (answers.When or ""),
        "How I know: " .. (answers.How or "")
    }, "\n")
end