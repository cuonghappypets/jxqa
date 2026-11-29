-- Source-pinned classic faction entry and rejoin conditions.
-- A reference location is NOT a verified next quest action.
JxQA.Faction = {}

function JxQA.Faction.shared_dialogue(bit, cases, event)
    if event and JxQA.Adapter.npc_event_conflict(event) then return 1 end
    if bit then
        local t=JxQA.Adapter.task(39)
        if type(t)~="number" then return 1 end
        if t==10 and JxQA.Adapter.bit(40,bit)~=1 then return 1 end
    end
    local i
    for i=1,getn(cases or {}) do
        local c=cases[i]
        local value=JxQA.Adapter.task_value(c[1],c[2])
        if type(value)~="number" then return 1 end
        if c[3]=="eq" and value==c[4] then return 1 end
        if c[3]=="between" and value>c[4] and value<c[5] then return 1 end
        if value==c[4] and (c[3]=="item" or c[3]=="missing") then
            local have=JxQA.Adapter.event_item(c[5])
            if type(have)~="number" or (c[3]=="item" and have==1) or (c[3]=="missing" and have==0) then return 1 end
        end
    end
end

function JxQA.Faction.rejoin(row)
    local state=JxQA.Adapter.task(row.task)
    if type(state)~="number" then return "blocked",JxQA.Text.task_unavailable end
    if state==80*256 then return "blocked",JxQA.Text.faction_return_done end
    if state~=70*256 and state~=70*256+10 and state~=70*256+20 then
        return "blocked",JxQA.Text.faction_before_stage
    end
    local school=JxQA.Adapter.current_faction()
    local camp=JxQA.Adapter.camp()
    if type(school)~="string" or type(camp)~="number" then return "blocked",JxQA.Text.task_unavailable end
    if school==row.school or camp~=4 then return "blocked",JxQA.Text.faction_return_camp end
    if JxQA.Faction.shared_dialogue(row.priority_bit,row.shared,row.event) then return "manual",JxQA.Text.faction_shared_dialogue end
    if state==70*256 then
        local level=JxQA.Adapter.level()
        local series=JxQA.Adapter.series()
        local other=JxQA.Adapter.task(row.other_task)
        if type(level)~="number" or type(series)~="number" or type(other)~="number" then return "blocked",JxQA.Text.task_unavailable end
        if level<60 then return "blocked",JxQA.Text.village_need_level..60 end
        if series~=row.series then return "blocked",JxQA.Text.faction_wrong_series end
        if other>=5*256 and not (row.allow75 and other==75*256) then return "blocked",JxQA.Text.faction_return_other end
        -- The first conversation does not charge money; don't gate it on cash.
        return "ready",JxQA.Text.faction_return_start
    end
    local cash=JxQA.Adapter.cash()
    if type(cash)~="number" then return "blocked",JxQA.Text.task_unavailable end
    if cash<50000 then return "blocked",JxQA.Text.village_need_cash..50000 end
    return "ready",JxQA.Text.faction_return_pay
end

function JxQA.Faction.extended(row)
    local school=JxQA.Adapter.current_faction()
    if type(school)~="string" then return "blocked",JxQA.Text.task_unavailable end
    if row.category==6 then
        if school~=row.school then return "blocked",JxQA.Text.faction_wrong_school end
        if JxQA.Adapter.series()~=row.series then return "blocked",JxQA.Text.faction_wrong_series end
    elseif school==row.school then
        return "blocked",JxQA.Text.faction_current_blocked
    end
    local state,why=JxQA.Village.evaluate_meta(row)
    if state=="ready" and row.exclude_school and school==row.exclude_school then
        return "manual",JxQA.Text.faction_shared_dialogue
    end
    if state=="ready" and JxQA.Faction.shared_dialogue(row.priority_bit,row.priority_cases,row.event) then
        return "manual",JxQA.Text.faction_shared_dialogue
    end
    return state,why
end

function JxQA.Faction.evaluate(step)
    if not step then return nil end
    local data=JxQA.Data.FactionFlow
    local line=step.source_line
    local returning=data.rejoin[line]
    if returning then return JxQA.Faction.rejoin(returning) end
    local ext=data.extended[line]
    if ext then return JxQA.Faction.extended(ext) end
    local group=data.groups[data.row_group[line]]
    if not group then
        if not step.classic_faction then return nil end
        local inherited=JxQA.Data.VillageFlow.faction_cases[line]
        if inherited then return JxQA.Village.evaluate_meta(inherited) end
        if JxQA.Data.Flow.rules[line] and not JxQA.Adapter.action_ready(step) then
            return "blocked",JxQA.Text.step_not_ready
        end
        return "reference",JxQA.Text.faction_reference_other
    end
    local school=JxQA.Adapter.current_faction()
    local level=JxQA.Adapter.level()
    local state=JxQA.Adapter.task(group.task)
    if type(school)~="string" or type(level)~="number" or type(state)~="number" then return "blocked",JxQA.Text.task_unavailable end
    if school~=group.school then return "blocked",JxQA.Text.faction_wrong_school end
    if group.series~=nil then
        local series=JxQA.Adapter.series()
        if type(series)~="number" then return "blocked",JxQA.Text.task_unavailable end
        if series~=group.series then return "blocked",JxQA.Text.faction_wrong_series end
    end
    if level<group.level then return "blocked",JxQA.Text.village_need_level..group.level end
    if state<group.base then return "blocked",JxQA.Text.faction_before_stage end
    if state>=group.base+2560 then return "blocked",JxQA.Text.faction_after_stage end
    if state>=group.base+256 then return "manual",JxQA.Text.faction_unknown_stage end
    if state==group.base and line~=group.first then return "blocked",JxQA.Text.faction_start_first end
    if data.manual[line] then
        local meta=data.manual_cases[line]
        local status,why=JxQA.Village.evaluate_meta(meta)
        if status=="blocked" then return status,why end
        if meta.points then return "manual",JxQA.Text.faction_manual_static end
        return "manual",JxQA.Text.faction_manual_location
    end
    local first=data.names[group.first]
    if line==group.first or (first and first==data.names[line]) then
        if JxQA.Faction.shared_dialogue(group.start_bit,group.start_shared,group.start_event) then return "manual",JxQA.Text.faction_shared_dialogue end
    end
    local action=data.actions[line] or JxQA.Data.VillageFlow.faction_cases[line]
    if action then
        local status,why=JxQA.Village.evaluate_meta(action)
        if status=="ready" and JxQA.Faction.shared_dialogue(action.priority_bit,action.priority_cases,action.event) then
            return "manual",JxQA.Text.faction_shared_dialogue
        end
        return status,why
    end
    if state==group.base and line==group.first then return "ready" end
    -- Ordinary reference navigation is retained only in the active, known
    -- stage, explicitly labelled; never presented as the verified next action.
    return "reference",JxQA.Text.faction_reference_note
end

function JxQA.Faction.label(step)
    local action=JxQA.Data.FactionFlow.extended[step.source_line] or JxQA.Data.FactionFlow.actions[step.source_line]
    return (action and action.label) or step.label
end
function JxQA.Faction.detail(step)
    local data=JxQA.Data.FactionFlow
    local line=step.source_line
    local ext=data.extended[line]
    if ext then
        local status,why=JxQA.Faction.evaluate(step)
        local text="\n"..ext.note
        if ext.npc then text=text.."\n"..JxQA.Text.faction_npc..ext.npc end
        if status=="manual" and ext.points then
            local i
            text=text.."\n"..JxQA.Text.faction_static_points
            for i=1,getn(ext.points) do
                local p=ext.points[i]
                if i==1 then text=text..(JxQA.Data.Maps[p[1]] or tostring(p[1])) end
                text=text.." ("..p[2]..","..p[3]..")"
            end
            if ext.points_total>getn(ext.points) then text=text.."\n"..JxQA.Text.faction_static_more end
        end
        text=text.."\n"..JxQA.Text.current_task..ext.task.." = "..tostring(JxQA.Adapter.task_value(ext.task,ext.byte) or JxQA.Text.task_unavailable)
        if why then text=text.."\n"..why end
        return text,status,ext.manual_only or status=="manual"
    end
    local text=""
    local action=data.actions[line]
    local status,why=JxQA.Faction.evaluate(step)
    local conditional_manual=nil
    if status=="manual" and action then
        local i
        for i=1,getn(action.cases) do
            if action.cases[i].worlds or action.cases[i].not_worlds then conditional_manual=1;break end
        end
    end
    if data.names[line] and not conditional_manual then text="\n"..JxQA.Text.faction_npc..data.names[line] end
    if action then text=text.."\n"..action.note end
    if data.manual[line] then text=text.."\n"..data.manual[line] end
    local manual=data.manual_cases[line]
    if status=="manual" and manual and manual.points then
        local i
        text=text.."\n"..JxQA.Text.faction_static_points
        for i=1,getn(manual.points) do
            local p=manual.points[i]
            if i==1 then text=text..(JxQA.Data.Maps[p[1]] or tostring(p[1])) end
            text=text.." ("..p[2]..","..p[3]..")"
        end
        if manual.points_total>getn(manual.points) then text=text.."\n"..JxQA.Text.faction_static_more end
    end
    local group=data.groups[data.row_group[line]]
    local row=data.rejoin[line]
    local task
    if group then task=group.task elseif row then task=row.task end
    if task then text=text.."\n"..JxQA.Text.current_task..task.." = "..tostring(JxQA.Adapter.task(task) or JxQA.Text.task_unavailable) end
    if why then text=text.."\n"..why end
    return text,status,conditional_manual
end
