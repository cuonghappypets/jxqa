-- Read-only village progression. Cases are generated from the audited JxV5.2 scripts.
JxQA.Village = {}

function JxQA.Village.meta(step)
    if step and step.village_flow then return JxQA.Data.VillageFlow.steps[step.source_line] end
end

function JxQA.Village.item_name(id)
    return (JxQA.Data.VillageFlow.items[id] or JxQA.Data.FactionFlow.items[id] or tostring(id)).." ("..id..")"
end

function JxQA.Village.check_case(meta,c)
    local i,actual
    if c.min_repute and c.min_repute>0 then
        actual=JxQA.Adapter.repute()
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual<c.min_repute then return nil,JxQA.Text.extended_repute..c.min_repute end
    end
    if c.camp_gate then
        actual=JxQA.Adapter.camp()
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual==0 then
            local progress=JxQA.Adapter.task(75)
            if type(progress)~="number" or progress<255 then return nil,JxQA.Text.extended_camp end
        end
    end
    if c.not_faction then
        actual=JxQA.Adapter.current_faction()
        if type(actual)~="string" then return nil,JxQA.Text.village_unknown end
        if actual==c.not_faction then return nil,JxQA.Text.faction_current_blocked end
    end
    if c.level>0 then
        actual=JxQA.Adapter.level()
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual<c.level then return nil,JxQA.Text.village_need_level..c.level end
    end
    if c.worlds or c.not_worlds then
        actual=JxQA.Adapter.map_id()
        if type(actual)~="number" or not JxQA.Data.Maps[actual] then return nil,JxQA.Text.travel_unknown end
        local matched=nil
        local allowed=c.worlds or c.not_worlds
        for i=1,getn(allowed) do
            if actual==allowed[i] then matched=1;break end
        end
        if (c.worlds and not matched) or (c.not_worlds and matched) then
            return nil,JxQA.Text.faction_wrong_map
        end
    end
    for i=1,getn(c.other) do
        local check=c.other[i]
        actual=JxQA.Adapter.task(check[1])
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if (check[2]=="eq" and actual~=check[3]) or (check[2]=="ne" and actual==check[3]) or (check[2]=="ge" and actual<check[3]) then
            return nil,JxQA.Text.village_other_task..check[1]
        end
    end
    for i=1,getn(c.present) do
        actual=JxQA.Adapter.event_item(c.present[i])
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual~=1 then return nil,JxQA.Text.village_need_item..JxQA.Village.item_name(c.present[i]) end
    end
    for i=1,getn(c.absent) do
        actual=JxQA.Adapter.event_item(c.absent[i])
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual~=0 then return nil,JxQA.Text.village_have_item..JxQA.Village.item_name(c.absent[i]) end
    end
    for i=1,getn(c.counts) do
        local check=c.counts[i]
        actual=JxQA.Adapter.item_count(check[1])
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if check[2]=="ge" and actual<check[3] then
            return nil,JxQA.Text.village_need_count..JxQA.Village.item_name(check[1]).." "..actual.."/"..check[3]
        elseif check[2]=="lt" and actual>=check[3] then
            return nil,JxQA.Text.village_have_item..JxQA.Village.item_name(check[1]).." "..actual.."/"..check[3]
        end
    end
    for i=1,getn(c.temp or {}) do
        local check=c.temp[i]
        actual=JxQA.Adapter.temp_task(check[1])
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if check[2]=="bit0" then
            actual=JxQA.Adapter.value_bit(actual,check[3])
            if actual~=0 then return nil,JxQA.Text.faction_temp..check[1] end
        elseif check[2]=="eq" and actual~=check[3] then return nil,JxQA.Text.faction_temp..check[1] end
    end
    for i=1,getn(c.bytes or {}) do
        local check=c.bytes[i]
        actual=JxQA.Adapter.task_value(check[1],check[2])
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if check[3]=="eq" and actual~=check[4] then return nil,JxQA.Text.faction_byte..check[1] end
    end
    for i=1,getn(c.task_bits or {}) do
        local check=c.task_bits[i]
        actual=JxQA.Adapter.bit(check[1],check[2])
        if actual~=check[3] then return nil,JxQA.Text.faction_bit..check[1] end
    end
    for i=1,getn(c.distinct or {}) do
        local check=c.distinct[i]
        local j,count=2,0
        for j=2,getn(check) do
            actual=JxQA.Adapter.event_item(check[j])
            if actual~=0 and actual~=1 then return nil,JxQA.Text.village_unknown end
            count=count+actual
        end
        if (check[1]=="ge3" and count<3) or (check[1]=="lt3" and count>=3) then
            return nil,JxQA.Text.faction_distinct..count.."/3"
        end
    end
    if c.cash>0 then
        actual=JxQA.Adapter.cash()
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual<c.cash then return nil,JxQA.Text.village_need_cash..c.cash end
    end
    if c.timer_ids then
        actual=JxQA.Adapter.timer()
        if type(actual)~="number" then return nil,JxQA.Text.village_timer_unknown end
        local found=nil
        for i=1,getn(c.timer_ids) do
            if actual==c.timer_ids[i] then found=1 end
        end
        if not found then return nil,JxQA.Text.village_timer_busy end
    end
    if c.remaining then
        local check=c.remaining
        actual=JxQA.Adapter.timer_seconds(check[1])
        if type(actual)~="number" then return nil,JxQA.Text.village_timer_unknown end
        if check[2]=="eq" and actual~=check[3] then
            return nil,JxQA.Text.village_timer_wait..actual..JxQA.Text.village_timer_seconds
        elseif check[2]=="gt" and actual<=check[3] then
            return nil,JxQA.Text.village_timer_unresolved
        end
    end
    if c.timer==0 then
        actual=JxQA.Adapter.timer()
        if type(actual)~="number" then return nil,JxQA.Text.village_unknown end
        if actual~=0 then return nil,JxQA.Text.village_timer_busy end
    end
    return 1
end

-- Returns ready, manual or blocked. Manual permits reading the source-backed
-- location and instructions, but never calls the movement API.
function JxQA.Village.evaluate(step)
    local meta=JxQA.Village.meta(step)
    local state,reason=JxQA.Village.evaluate_meta(meta)
    if state=="ready" and step.source_line==198 and JxQA.Adapter.npc_event_conflict() then
        return "manual",JxQA.Text.village_event_priority
    end
    return state,reason
end
function JxQA.Village.evaluate_meta(meta)
    if not meta then return "blocked",JxQA.Text.village_unknown end
    local state=JxQA.Adapter.task_value(meta.task,meta.byte or 0)
    if type(state)~="number" then return "blocked",JxQA.Text.village_unknown end
    if JxQA.Adapter.shop_blocked(meta.shop) then
        return "blocked",JxQA.Text.village_shop_blocked
    end
    local i,j,reason,manual,manual_note
    for i=1,getn(meta.cases) do
        local c=meta.cases[i]
        local matches=nil
        for j=1,getn(c.states) do
            if state==c.states[j] then matches=1;break end
        end
        if matches then
            local ok,why=JxQA.Village.check_case(meta,c)
            if ok then
                if meta.status=="inference" or c.manual then
                    manual=1
                    if not manual_note then manual_note=c.manual_note end
                else return "ready" end
            elseif not reason then reason=why end
        end
    end
    if manual then
        if manual_note then return "manual",manual_note end
        if meta.optional then return "manual",JxQA.Text.village_optional_reason end
        if meta.status=="inference" then return "manual",JxQA.Text.village_object_manual end
        if meta.task==19 and state==4 then
            local timer=JxQA.Adapter.timer()
            local seconds=JxQA.Adapter.timer_seconds(7)
            if timer==7 and type(seconds)=="number" and seconds>0 then
                return "manual",JxQA.Text.village_timer_wait..seconds..JxQA.Text.village_timer_seconds
            end
            return "manual",JxQA.Text.village_timer_unresolved
        end
        return "manual",JxQA.Text.village_manual_reason
    end
    return "blocked",reason or JxQA.Text.village_state_mismatch
end

function JxQA.Village.detail_note(step)
    local meta=JxQA.Village.meta(step)
    if not meta then return "" end
    local note=meta.note
    if step.source_line==156 and JxQA.Adapter.task(66)==3 then
        local seconds=JxQA.Adapter.timer_seconds(6)
        local timer=JxQA.Adapter.timer()
        if type(seconds)=="number" and (timer==6 or timer==0) then
            if seconds==0 then note=note.."\n"..JxQA.Text.village_timer_collect
            elseif timer==6 then
                note=note.."\n"..JxQA.Text.village_timer_wait..seconds..JxQA.Text.village_timer_seconds
                local cash=JxQA.Adapter.cash()
                if type(cash)=="number" and cash>=750 then note=note.."\n"..JxQA.Text.village_timer_buy end
            else note=note.."\n"..JxQA.Text.village_timer_unknown end
        else note=note.."\n"..JxQA.Text.village_timer_unknown end
    end
    return note
end

function JxQA.Village.label(step)
    local m=JxQA.Village.meta(step)
    return (m and m.label) or step.label
end

function JxQA.Village.is_done(town,quest)
    local hint=JxQA.Data.Flow.village_hints[town*100+quest]
    if not hint then return nil end
    local state=JxQA.Adapter.task(hint.task)
    local i
    for i=1,getn(hint.done) do
        if state==hint.done[i] then return 1 end
    end
    return nil
end
function JxQA.Village.status(town,quest)
    local hint=JxQA.Data.Flow.village_hints[town*100+quest]
    if not hint then return JxQA.Text.task_unavailable end
    local state=JxQA.Adapter.task(hint.task)
    if type(state)~="number" then return JxQA.Text.task_unavailable end
    local text=JxQA.Text.village_active
    if state==0 then text=JxQA.Text.village_new end
    if JxQA.Village.is_done(town,quest) then text=JxQA.Text.village_done
    elseif state~=0 then
        local group=JxQA.Data.Villages[town]
        local q=group and group.quests[quest]
        local known=nil
        local i,j,k
        if q then
            for i=1,getn(q.steps) do
                local m=JxQA.Village.meta(q.steps[i])
                if m then
                    for j=1,getn(m.cases) do
                        for k=1,getn(m.cases[j].states) do
                            if state==m.cases[j].states[k] then known=1 end
                        end
                    end
                end
            end
        end
        if not known then text=JxQA.Text.village_unknown_state end
    end
    if hint.task==65 and state==10 then text=JxQA.Text.village_legacy65 end
    return JxQA.Text.current_task..hint.task.." = "..state.."\n"..text
end
