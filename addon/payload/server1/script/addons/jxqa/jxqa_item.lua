-- JxQA item entrypoint for JxV5.2.
-- Register this as a separate item only after selecting an unused item tuple.
IncludeLib("SETTING")
Include("\\script\\dailogsys\\dailogsay.lua")
Include("\\script\\addons\\jxqa\\data\\metadata.lua")
Include("\\script\\addons\\jxqa\\data\\text.lua")
Include("\\script\\addons\\jxqa\\data\\villages.lua")
Include("\\script\\addons\\jxqa\\data\\factions.lua")
Include("\\script\\addons\\jxqa\\data\\maps.lua")
Include("\\script\\addons\\jxqa\\data\\gold.lua")
Include("\\script\\addons\\jxqa\\data\\longngu.lua")
Include("\\script\\addons\\jxqa\\data\\flow.lua")
Include("\\script\\addons\\jxqa\\data\\village_flow.lua")
Include("\\script\\addons\\jxqa\\data\\faction_flow.lua")
Include("\\script\\addons\\jxqa\\profile.lua")
Include("\\script\\addons\\jxqa\\adapters\\jxv5.lua")
Include("\\script\\addons\\jxqa\\village.lua")
Include("\\script\\addons\\jxqa\\faction.lua")
Include("\\script\\addons\\jxqa\\core.lua")
Include("\\script\\addons\\jxqa\\routes.lua")

function main()
    JxQA.main()
    return 1
end

function GetDesc(nItemIdx)
    local szDesc = JxQA.Text.main_title .. "\n"
    szDesc = szDesc .. JxQA.Text.village_title .. " / " .. JxQA.Text.faction_title
    szDesc = szDesc .. "\n" .. JxQA.Text.longngu_title .. " / " .. JxQA.Text.gold_title
    return szDesc
end
