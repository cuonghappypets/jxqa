-- Engine APIs and coordinate rules; no quest or inventory writes.
JxQA = JxQA or {}
JxQA.Adapter = JxQA.Adapter or {}

function JxQA.Adapter.show_menu(title, options)
    CreateNewSayEx(title, options)
end
function JxQA.Adapter.message(message)
    Msg2Player(message)
end
function JxQA.Adapter.get_faction_id()
    if type(GetLastFactionNumber) == "function" then return GetLastFactionNumber() end
end
function JxQA.Adapter.current_faction()
    if type(GetFaction)=="function" then return GetFaction() end
end
function JxQA.Adapter.task(id)
    if type(GetTask) == "function" then return GetTask(id) end
end
function JxQA.Adapter.level()
    if type(GetLevel) == "function" then return GetLevel() end
end
function JxQA.Adapter.series()
    if type(GetSeries)=="function" then return GetSeries() end
end
function JxQA.Adapter.camp()
    if type(GetCamp)=="function" then return GetCamp() end
end
function JxQA.Adapter.cash()
    if type(GetCash)=="function" then return GetCash() end
end
function JxQA.Adapter.repute()
    if type(GetRepute)=="function" then return GetRepute() end
end
function JxQA.Adapter.timer()
    if type(GetTimerId)=="function" then return GetTimerId() end
end
function JxQA.Adapter.timer_seconds(id)
    if type(GetRestTime)~="function" or type(floor)~="function" then return nil end
    local frames=GetRestTime(id)
    if type(frames)~="number" or frames~=frames or frames<0 then return nil end
    return floor(frames/JxQA.Data.VillageFlow.frames_per_second)
end
function JxQA.Adapter.npc_event_conflict(npc_id)
    local e=JxQA.Data.VillageFlow.event_conflict
    npc_id=npc_id or e.npc_id
    local legacy=JxQA.Adapter.task(e.legacy_task)
    local state=JxQA.Adapter.task(e.state_task)
    if type(legacy)~="number" or type(state)~="number" then return 1 end
    if legacy==npc_id then
        local day
        if type(GetLocalDate)=="function" then day=tonumber(GetLocalDate("%w")) end
        if type(day)~="number" then return 1 end
        local i
        for i=1,getn(e.legacy_days) do
            if day==e.legacy_days[i] then return 1 end
        end
    end
    if state==npc_id then
        local level=JxQA.Adapter.level()
        if type(level)~="number" then return 1 end
        if level>=e.level then
            local until_time=JxQA.Adapter.task(e.until_task)
            local now
            if type(GetCurServerTime)=="function" then now=GetCurServerTime() end
            if type(now)~="number" or now<=0 or type(until_time)~="number" then return 1 end
            if until_time>now then return 1 end
        end
    end
    return nil
end
function JxQA.Adapter.shop_blocked(kind)
    -- The target preflight pins configall.lua. Do not Include it here:
    -- it has unrelated globals and includes. Respect a loaded override if visible.
    if kind=="medicine" then return TatNPCHieuThuocAllThanh==1 end
    if kind=="smith" then return TatNPCThoRenAllThanh==1 end
    if kind=="shop" then return TatNPCTapHoaAllThanh==1 end
    return nil
end
function JxQA.Adapter.item_count(id)
    if type(GetItemCount) == "function" then return GetItemCount(id) end
end
function JxQA.Adapter.common_item(id)
    if type(HaveCommonItem) == "function" then return HaveCommonItem(6,1,id) end
end
function JxQA.Adapter.event_item(id)
    if type(HaveItem) == "function" then return HaveItem(id) end
end
function JxQA.Adapter.task_value(id, byte)
    local value=JxQA.Adapter.task(id)
    if type(value)~="number" then return nil end
    if byte==0 then return value end
    if type(GetByte)=="function" then return GetByte(value,byte) end
end
function JxQA.Adapter.action_ready(step)
    if step.village_flow then
        return JxQA.Village.evaluate(step)=="ready"
    end
    local exact=JxQA.Data.FactionFlow.actions[step.source_line] or JxQA.Data.FactionFlow.extended[step.source_line]
    if exact then return JxQA.Faction.evaluate(step)=="ready" end
    local meta=JxQA.Data.VillageFlow.faction_cases[step.source_line]
    if meta then return JxQA.Village.evaluate_meta(meta)=="ready" end
    local rule=JxQA.Data.Flow.rules[step.source_line]
    if not rule then return 1 end
    local value=JxQA.Adapter.task_value(rule.task,rule.byte)
    local ok=nil
    local i
    for i=1,getn(rule.values) do
        if value==rule.values[i] then ok=1;break end
    end
    if not ok then return nil end
    if rule.min_level>0 then
        local level=JxQA.Adapter.level()
        if type(level)~="number" or level<rule.min_level then return nil end
    end
    for i=1,getn(rule.present) do
        if JxQA.Adapter.event_item(rule.present[i])~=1 then return nil end
    end
    for i=1,getn(rule.absent) do
        if JxQA.Adapter.event_item(rule.absent[i])~=0 then return nil end
    end
    return 1
end
function JxQA.Adapter.temp_task(id)
    if type(GetTaskTemp)=="function" then return GetTaskTemp(id) end
end
function JxQA.Adapter.value_bit(value,n)
    if type(value) == "number" and type(GetBit) == "function" then return GetBit(value,n) end
end
function JxQA.Adapter.bit(id,n)
    return JxQA.Adapter.value_bit(JxQA.Adapter.task(id),n)
end
function JxQA.Adapter.map_id()
    if type(GetWorldPos) == "function" then
        local id = GetWorldPos()
        return id
    end
end
function JxQA.Adapter.valid(step)
    if not step or not step.navigation_valid then return nil end
    if type(step.map_id) ~= "number" or not JxQA.Data.Maps[step.map_id] then return nil end
    if type(step.x) ~= "number" or type(step.y) ~= "number" or step.x <= 0 or step.y <= 0 then return nil end
    if step.x ~= step.x or step.y ~= step.y or step.x > 1000000 or step.y > 1000000 then return nil end
    if step.fight_state ~= 0 and step.fight_state ~= 1 then return nil end
    if step.move_type ~= 0 and step.move_type ~= 1 then return nil end
    return 1
end
function JxQA.Adapter.movement_allowed(step)
    local id=JxQA.Adapter.map_id()
    if type(id)~="number" or id<=0 or not JxQA.Data.Maps[id] then return nil,JxQA.Text.travel_unknown end
    if type(IsDisabledUseTownP)~="function" or type(GetTaskTemp)~="function" then
        return nil,JxQA.Text.travel_unknown
    end
    local disabled,temp=IsDisabledUseTownP(),GetTaskTemp(200)
    if (disabled~=0 and disabled~=1) or (temp~=0 and temp~=1) then return nil,JxQA.Text.travel_unknown end
    local blocked=JxQA.Data.VillageFlow.blocked_maps
    if disabled==1 or temp==1 or blocked[id] or blocked[step.map_id] then
        return nil,JxQA.Text.travel_restricted
    end
    if type(SubWorldIdx2ID)=="function" and SubWorld~=nil then
        local sub=SubWorldIdx2ID(SubWorld)
        if type(sub)~="number" or sub<=0 then return nil,JxQA.Text.travel_unknown end
        if blocked[sub] then return nil,JxQA.Text.travel_restricted end
    end
    return 1
end
function JxQA.Adapter.travel_ready(step)
    if not JxQA.Adapter.valid(step) then return nil,JxQA.Text.check_failed end
    if step.village_flow then
        local state,why=JxQA.Village.evaluate(step)
        if state~="ready" then return nil,why end
    else
        local faction_status,faction_why=JxQA.Faction.evaluate(step)
        if faction_status and faction_status~="ready" and faction_status~="reference" then return nil,faction_why end
        local meta=not step.extended_flow and JxQA.Data.VillageFlow.faction_cases[step.source_line]
        if meta then
            local state,why=JxQA.Village.evaluate_meta(meta)
            if state~="ready" then return nil,why end
        elseif not JxQA.Adapter.action_ready(step) then return nil,JxQA.Text.step_not_ready end
    end
    if step.local_only and JxQA.Adapter.map_id() ~= step.map_id then
        return nil,JxQA.Text.local_only
    end
    if type(NewWorld)~="function" or type(SetFightState)~="function" then
        return nil,JxQA.Text.check_failed
    end
    return JxQA.Adapter.movement_allowed(step)
end
function JxQA.Adapter.travel(step, mode)
    local ready,why=JxQA.Adapter.travel_ready(step)
    if not ready then
        Msg2Player(why or JxQA.Text.check_failed)
        return nil
    end
    local preserve=step.preserve_fight or (mode=="faction" and JxQA.Faction.evaluate(step)=="reference")
    local result
    if mode ~= "village" and step.move_type == 0 then
        result=NewWorld(step.map_id, step.x * 8, step.y * 16)
    else
        result=NewWorld(step.map_id, step.x, step.y)
    end
    -- Source station.lua distinguishes failure 0, local success 1 and transfer 2.
    if result~=1 then
        if result==2 then Msg2Player(JxQA.Text.move_transfer)
        else Msg2Player(JxQA.Text.move_failed) end
        return nil
    end
    if not preserve then SetFightState(step.fight_state) end
    return 1
end
function JxQA.Adapter.navigate_village(step)
    return JxQA.Adapter.travel(step, "village")
end
function JxQA.Adapter.navigate_faction(step, faction_name, category_name)
    if not JxQA.Adapter.travel(step, "faction") then return nil end
    Msg2Player(JxQA.Text.doing .. category_name .. " - " .. faction_name .. ": " .. JxQA.Faction.label(step))
    -- The detail menu shows the note without appending persistent character notes.
    return 1
end
