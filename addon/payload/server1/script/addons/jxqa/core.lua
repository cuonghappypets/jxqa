-- JxQA core. Keep this file Lua 5.0/5.1 compatible.
-- Quest progression is read-only: this module never writes task variables.

JxQA = JxQA or {}

function JxQA.main()
    local options = {}
    tinsert(options, {JxQA.Text.village_title, JxQA.show_villages})
    tinsert(options, {JxQA.Text.faction_title, JxQA.show_factions})
    tinsert(options, {JxQA.Text.longngu_title, JxQA.show_longngu})
    tinsert(options, {JxQA.Text.gold_title, JxQA.show_gold})
    tinsert(options, {JxQA.Text.exit})
    JxQA.Adapter.show_menu(JxQA.Text.main_title .. "\n" .. JxQA.Text.data_warning, options)
end

function JxQA.show_villages()
    local options = {}
    local id
    for id = 1, 8 do
        local town = JxQA.Data.Villages[id]
        if town then
            tinsert(options, {town.name, JxQA.show_village_quests, {id}})
        end
    end
    tinsert(options, {JxQA.Text.back, JxQA.main})
    tinsert(options, {JxQA.Text.exit})
    JxQA.Adapter.show_menu(JxQA.Text.village_title, options)
end

function JxQA.show_village_quests(town_id)
    local town = JxQA.Data.Villages[town_id]
    if not town then
        JxQA.Adapter.message(JxQA.Text.no_steps)
        return
    end
    local options = {}
    local quest_id
    for quest_id = 1, 3 do
        local quest = town.quests[quest_id]
        if quest then
            local name=JxQA.Data.VillageFlow.titles[town_id*100+quest_id] or (JxQA.Text.quest_label.." "..quest_id)
            tinsert(options, {name, JxQA.show_village_steps, {town_id, quest_id}})
        end
    end
    tinsert(options, {JxQA.Text.back, JxQA.show_villages})
    tinsert(options, {JxQA.Text.exit})
    JxQA.Adapter.show_menu(town.name, options)
end

function JxQA.village_status(town_id,quest_id)
    return JxQA.Village.status(town_id,quest_id)
end

function JxQA.show_village_steps(town_id, quest_id, from_town, from_quest)
    local town = JxQA.Data.Villages[town_id]
    local quest = town and town.quests[quest_id]
    if not quest then
        JxQA.Adapter.message(JxQA.Text.no_steps)
        return
    end
    local options = {}
    local index,pass
    local groups={ready={},manual={},blocked={}}
    for index=1,getn(quest.steps) do
        local step=quest.steps[index]
        local state=JxQA.Village.evaluate(step)
        if state=="ready" and not JxQA.Adapter.travel_ready(step) then state="manual" end
        tinsert(groups[state],index)
    end
    local states={"ready","manual","blocked"}
    local prefixes={ready=JxQA.Text.village_next,manual=JxQA.Text.village_manual,blocked=JxQA.Text.village_wait}
    for pass=1,3 do
        local state=states[pass]
        local i
        for i=1,getn(groups[state]) do
            index=groups[state][i]
            local step=quest.steps[index]
            local meta=JxQA.Village.meta(step)
            local prefix=prefixes[state]
            if state=="manual" and meta and meta.optional then prefix=JxQA.Text.village_optional end
            tinsert(options,{prefix..JxQA.Village.label(step),JxQA.show_village_detail,{town_id,quest_id,index,from_town,from_quest}})
        end
    end
    if from_town and from_quest then
        tinsert(options,{JxQA.Text.village_link_back,JxQA.show_village_steps,{from_town,from_quest}})
    end
    tinsert(options, {JxQA.Text.back, JxQA.show_village_quests, {town_id}})
    tinsert(options, {JxQA.Text.exit})
    local title=(JxQA.Data.VillageFlow.titles[town_id*100+quest_id] or town.name).."\n"..JxQA.village_status(town_id,quest_id)
    if getn(groups.ready)==0 and getn(groups.manual)==0 and not JxQA.Village.is_done(town_id,quest_id) then title=title.."\n"..JxQA.Text.village_no_next end
    JxQA.Adapter.show_menu(title, options)
end

function JxQA.step_detail(step, mode)
    local title=step.label or JxQA.Text.no_steps
    if mode=="faction" then title=JxQA.Faction.label(step) or title end
    if step.guidance and step.guidance~="" then title=title.."\n"..step.guidance end
    if not step.extended_flow and step.note and type(step.note)=="string" and step.note~="" then title=title.."\n"..step.note end
    local meta=not step.extended_flow and JxQA.Data.VillageFlow.faction_cases[step.source_line]
    if meta then title=title.."\n"..meta.note end
    local faction_status,conditional_manual
    if mode=="faction" then
        local detail
        detail,faction_status,conditional_manual=JxQA.Faction.detail(step)
        title=title..detail
    end
    local ready=JxQA.Adapter.valid(step)
    -- A conditional destination can be a different NPC/object once inside a
    -- quest map. Never print the outside-gate coordinates as the manual target.
    if ready and not step.manual_location and not conditional_manual then
        local x,y=step.x,step.y
        if mode~="village" and step.move_type==0 then x=x*8;y=y*16 end
        title=title.."\n"..JxQA.Text.map..JxQA.Data.Maps[step.map_id].." ("..x..","..y..")"
    end
    if meta then
        local state=JxQA.Adapter.task_value(meta.task,meta.byte or 0)
        title=title.."\n"..JxQA.Text.current_task..tostring(state or JxQA.Text.task_unavailable)
    end
    local rule=not step.extended_flow and not meta and not step.village_flow and JxQA.Data.Flow.rules[step.source_line]
    if rule then
        local state=JxQA.Adapter.task_value(rule.task,rule.byte)
        title=title.."\n"..JxQA.Text.step_condition..rule.why.."\n"..JxQA.Text.current_task..tostring(state or JxQA.Text.task_unavailable)
        if not JxQA.Adapter.action_ready(step) then
            ready=nil
            title=title.."\n"..JxQA.Text.step_not_ready
        end
    end
    if step.local_only and JxQA.Adapter.map_id()~=step.map_id then
        ready=nil;title=title.."\n"..JxQA.Text.local_only
    end
    local allowed,why=JxQA.Adapter.travel_ready(step)
    if not allowed and ready and why then title=title.."\n"..why end
    return title,ready and allowed
end

function JxQA.show_village_detail(town_id,quest_id,step_index,from_town,from_quest)
    local town=JxQA.Data.Villages[town_id]
    local quest=town and town.quests[quest_id]
    local step=quest and quest.steps[step_index]
    if not step then return end
    local meta=JxQA.Village.meta(step)
    local title=JxQA.Village.label(step)
    if meta then title=title.."\n"..JxQA.Village.detail_note(step) end
    if JxQA.Adapter.valid(step) then
        title=title.."\n"..JxQA.Text.map..JxQA.Data.Maps[step.map_id].." ("..step.x..","..step.y..")"
    end
    local ready,why=JxQA.Adapter.travel_ready(step)
    if not ready and why then title=title.."\n"..why end
    title=title.."\n"..JxQA.village_status(town_id,quest_id)
    local options={}
    if ready then tinsert(options,{JxQA.Text.navigate,JxQA.navigate_village_step,{town_id,quest_id,step_index}}) end
    if meta and meta.link then
        tinsert(options,{JxQA.Text.village_link,JxQA.show_village_steps,{meta.link[1],meta.link[2],town_id,quest_id}})
    end
    tinsert(options,{JxQA.Text.back,JxQA.show_village_steps,{town_id,quest_id,from_town,from_quest}})
    tinsert(options,{JxQA.Text.exit})
    JxQA.Adapter.show_menu(title,options)
end

function JxQA.show_blocked_village_step(town_id, quest_id, step_index)
    local town = JxQA.Data.Villages[town_id]
    local quest = town and town.quests[quest_id]
    local step = quest and quest.steps[step_index]
    if not step then
        JxQA.Adapter.message(JxQA.Text.no_steps)
        return
    end
    local message = JxQA.Text.blocked_missing .. " " .. JxQA.Text.source_line .. step.source_line
    JxQA.Adapter.message(message)
end

function JxQA.navigate_village_step(town_id, quest_id, step_index)
    local town = JxQA.Data.Villages[town_id]
    local quest = town and town.quests[quest_id]
    local step = quest and quest.steps[step_index]
    if not step or not step.navigation_valid then
        JxQA.show_blocked_village_step(town_id, quest_id, step_index)
        return
    end
    JxQA.Adapter.navigate_village(step)
end

function JxQA.show_factions()
    local faction_id = JxQA.Adapter.get_faction_id()
    local options = {}
    if faction_id and JxQA.Profile.enabled_factions[faction_id] and JxQA.Data.Factions[faction_id] then
        tinsert(options,{JxQA.Data.Factions[faction_id].name,JxQA.show_faction_categories,{faction_id}})
    end
    local id
    for id=0,10 do
        if id ~= faction_id and JxQA.Profile.enabled_factions[id] and JxQA.Data.Factions[id] then
            tinsert(options,{JxQA.Data.Factions[id].name,JxQA.show_faction_categories,{id}})
        end
    end
    tinsert(options,{JxQA.Text.back,JxQA.main})
    tinsert(options,{JxQA.Text.exit})
    JxQA.Adapter.show_menu(JxQA.Text.choose_faction.."\n"..JxQA.Text.faction_scope,options)
end

function JxQA.show_faction_categories(faction_id)
    local faction = JxQA.Data.Factions[faction_id]
    if not faction or not JxQA.Profile.enabled_factions[faction_id] then
        JxQA.Adapter.message(JxQA.Text.no_faction_data .. " (" .. faction_id .. ")")
        return
    end
    local options = {}
    local category_id
    for category_id = 1, 10 do
        local category = faction.categories[category_id]
        if category then
            local label = JxQA.Text["category_" .. category_id] or category.name
            tinsert(options, {label, JxQA.show_faction_steps, {faction_id, category_id, 1}})
        end
    end
    tinsert(options, {JxQA.Text.back, JxQA.show_factions})
    tinsert(options, {JxQA.Text.exit})
    JxQA.Adapter.show_menu(JxQA.Text.faction_title .. " - " .. faction.name, options)
end

function JxQA.show_faction_steps(faction_id, category_id, page_start)
    if not JxQA.Profile.enabled_factions[faction_id] then return end
    local faction = JxQA.Data.Factions[faction_id]
    local category = faction and faction.categories[category_id]
    if not category then
        JxQA.Adapter.message(JxQA.Text.no_steps)
        return
    end
    local total = getn(category.steps)
    local title=category.description or category.name
    title=JxQA.Text.faction_legacy_description.."\n"..title
    local hint=JxQA.Data.Flow.hints[faction_id*100+category_id]
    if hint then
        title=title.."\n"..hint.text.."\n"..JxQA.Text.current_task..tostring(JxQA.Adapter.task_value(hint.task,hint.byte) or JxQA.Text.task_unavailable)
    end
    local options = {}
    if total == 0 then
        tinsert(options, {JxQA.Text.back, JxQA.show_faction_categories,{faction_id}})
        tinsert(options, {JxQA.Text.exit})
        JxQA.Adapter.show_menu(title .. "\n" .. JxQA.Text.no_steps, options)
        return
    else
        if type(page_start) ~= "number" or page_start < 1 or page_start > total then page_start=1 end
        local page_end = page_start + 9
        if page_end > total then
            page_end = total
        end
        local index
        for index = page_start, page_end do
            local actual=index
            local order=JxQA.Data.Flow.order[faction_id*100+category_id]
            if order then
                local j
                for j=1,total do
                    if category.steps[j].source_line==order[index] then actual=j;break end
                end
            end
            local step = category.steps[actual]
            local label = JxQA.Faction.label(step) or JxQA.Text.no_steps
            if not step.navigation_valid then
                if step.verified_override then
                    label = JxQA.Text.manual_prefix .. label
                elseif step.duplicate_source_key then
                    label = JxQA.Text.blocked_duplicate_prefix .. label
                else
                    label = JxQA.Text.blocked_prefix .. label
                end
                if step.verified_override then
                    tinsert(options, {label, JxQA.show_faction_detail, {faction_id, category_id, actual, page_start}})
                else
                    tinsert(options, {label, JxQA.show_blocked_faction_step, {faction_id, category_id, actual}})
                end
            else
                local status=JxQA.Faction.evaluate(step)
                local meta=JxQA.Data.VillageFlow.faction_cases[step.source_line]
                if not status and meta then status=JxQA.Village.evaluate_meta(meta) end
                if status then
                    if status=="ready" and JxQA.Adapter.travel_ready(step) then label=JxQA.Text.village_next..label
                    elseif status=="reference" then label=JxQA.Text.faction_reference_prefix..label
                    elseif status=="blocked" then label=JxQA.Text.village_wait..label
                    else label=JxQA.Text.village_manual..label end
                end
                tinsert(options, {label, JxQA.show_faction_detail, {faction_id, category_id, actual, page_start}})
            end
        end
        if page_start > 1 then
            tinsert(options, {JxQA.Text.previous_page, JxQA.show_faction_steps, {faction_id, category_id, page_start - 10}})
        end
        if page_end < total then
            tinsert(options, {JxQA.Text.next_page, JxQA.show_faction_steps, {faction_id, category_id, page_end + 1}})
        end
        tinsert(options, {JxQA.Text.back, JxQA.show_faction_categories,{faction_id}})
        tinsert(options, {JxQA.Text.exit})
        JxQA.Adapter.show_menu(title, options)
    end
end

function JxQA.show_blocked_faction_step(faction_id, category_id, step_index)
    if not JxQA.Profile.enabled_factions[faction_id] then return end
    local faction = JxQA.Data.Factions[faction_id]
    local category = faction and faction.categories[category_id]
    local step = category and category.steps[step_index]
    if not step then
        JxQA.Adapter.message(JxQA.Text.no_steps)
        return
    end
    local message
    if step.guidance and step.guidance ~= "" then
        message = step.guidance
    elseif step.duplicate_source_key then
        message = JxQA.Text.blocked_duplicate
    else
        message = JxQA.Text.blocked_missing
    end
    message = message .. " " .. JxQA.Text.source_line .. step.source_line
    message = message .. " / " .. JxQA.Text.source_key .. step.source_key
    message = message .. " / " .. JxQA.Text.field_count .. step.field_count
    JxQA.Adapter.message(message)
end

function JxQA.show_faction_detail(faction_id,category_id,step_index,page_start)
    if not JxQA.Profile.enabled_factions[faction_id] then return end
    local faction=JxQA.Data.Factions[faction_id]
    local category=faction and faction.categories[category_id]
    local step=category and category.steps[step_index]
    if not step then return end
    local title,ready=JxQA.step_detail(step,"faction")
    local options={}
    local status=JxQA.Faction.evaluate(step)
    if ready then
        local label=JxQA.Text.navigate
        if status=="reference" then label=JxQA.Text.faction_reference_go end
        tinsert(options,{label,JxQA.navigate_faction_step,{faction_id,category_id,step_index,status}})
    end
    tinsert(options,{JxQA.Text.back,JxQA.show_faction_steps,{faction_id,category_id,page_start}})
    tinsert(options,{JxQA.Text.exit})
    JxQA.Adapter.show_menu(title,options)
end

function JxQA.navigate_faction_step(faction_id, category_id, step_index, expected_status)
    if not JxQA.Profile.enabled_factions[faction_id] then return end
    local faction = JxQA.Data.Factions[faction_id]
    local category = faction and faction.categories[category_id]
    local step = category and category.steps[step_index]
    if not step or not step.navigation_valid then
        JxQA.show_blocked_faction_step(faction_id, category_id, step_index)
        return
    end
    if expected_status and JxQA.Faction.evaluate(step)~=expected_status then
        JxQA.Adapter.message(JxQA.Text.step_not_ready);return
    end
    JxQA.Adapter.navigate_faction(step, faction.name, category.name)
end
