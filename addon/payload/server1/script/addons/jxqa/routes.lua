-- Long Ngu and Gold Quest read-only lookup.
function JxQA.show_longngu(camp)
    local options = {}
    local title=JxQA.Text.longngu_intro
    if not camp or JxQA.letter_status(camp)==JxQA.Text.gold_need_letter then
        local i
        for i=1,getn(JxQA.Data.LongNgu) do
            local p=JxQA.Data.LongNgu[i]
            local ok,why=JxQA.Adapter.travel_ready(p)
            if ok then
                tinsert(options,{JxQA.Data.Maps[p.map_id] or tostring(p.map_id),JxQA.go_longngu,{i,camp}})
            elseif i==1 and why then title=title.."\n"..why end
        end
    end
    if camp then
        title=title.."\n"..JxQA.letter_status(camp)
        tinsert(options,{JxQA.Text.back,JxQA.show_gold_camp,{camp}})
    else tinsert(options,{JxQA.Text.back,JxQA.main}) end
    tinsert(options,{JxQA.Text.exit})
    JxQA.Adapter.show_menu(title,options)
end
function JxQA.go_longngu(index,camp)
    local p=JxQA.Data.LongNgu[index]
    if not p then return end
    if camp and JxQA.letter_status(camp)~=JxQA.Text.gold_need_letter then
        JxQA.Adapter.message(JxQA.letter_status(camp));return
    end
    JxQA.Adapter.travel(p,"village")
end

function JxQA.gold_entry_ready()
    local level=JxQA.Adapter.level()
    local faction=JxQA.Adapter.get_faction_id()
    if type(level)~="number" then return nil,JxQA.Text.letter_status_unknown end
    if level<20 then return nil,JxQA.Text.letter_level end
    if not JxQA.Profile.enabled_factions[faction] then return nil,JxQA.Text.letter_faction end
    return 1
end

function JxQA.longngu_reward_priority()
    local data=JxQA.Data.VillageFlow.gold_priority
    local values={}
    local i,priority
    for i=1,3 do
        values[i]=JxQA.Adapter.task(JxQA.Profile.camp_tasks[i])
        if type(values[i])~="number" then return nil,nil,nil end
        if not priority and values[i]==data.milestones[i] then priority=i end
    end
    if priority then
        for i=1,getn(data.earlier_zheng) do
            if values[1]==data.earlier_zheng[i] then return priority,1,1 end
        end
    end
    return priority,nil,1
end
function JxQA.longngu_reward_ready(camp)
    local priority,conflict,known=JxQA.longngu_reward_priority()
    if not known then return nil,JxQA.Text.letter_status_unknown end
    if conflict then return nil,JxQA.Text.gold_prize_conflict end
    if priority and priority~=camp then
        return nil,JxQA.Text.gold_longngu_priority..JxQA.Text["camp_"..priority]
    end
    return 1
end

function JxQA.letter_status(camp)
    local route=JxQA.Data.Flow.letters[camp]
    if not route then return JxQA.Text.letter_status_unknown end
    local ok,why=JxQA.gold_entry_ready()
    if not ok then return why end
    local task=JxQA.Adapter.task(route.task)
    local marker=JxQA.Adapter.task(route.marker)
    if type(task)~="number" or type(marker)~="number" then return JxQA.Text.letter_status_unknown end
    if task>=10 then return JxQA.Text.letter_ready end
    if marker==30 then return JxQA.Text.letter_inconsistent end
    if marker==20 then
        local count=JxQA.Adapter.common_item(route.item)
        if type(count)~="number" then return JxQA.Text.letter_status_unknown end
        if count>1 then return JxQA.Text.letter_duplicate end
        if count>0 then return JxQA.Text.letter_open..route.item end
        return JxQA.Text.letter_missing
    end
    local bag=JxQA.Adapter.common_item(131)
    if type(bag)~="number" then return JxQA.Text.letter_status_unknown end
    if bag>1 then return JxQA.Text.letter_duplicate end
    if bag>0 then
        local count=0
        local selected
        local i
        for i=1,3 do
            local m=JxQA.Adapter.task(JxQA.Data.Flow.letters[i].marker)
            if type(m)~="number" then return JxQA.Text.letter_status_unknown end
            if m==10 then count=count+1;selected=i end
        end
        if count~=1 or selected~=camp then return JxQA.Text.letter_conflict end
        return JxQA.Text.letter_bag
    end
    if marker==10 then return JxQA.Text.letter_missing end
    if marker~=0 then return JxQA.Text.letter_inconsistent end
    local i
    for i=1,3 do
        local other=JxQA.Data.Flow.letters[i]
        local m=JxQA.Adapter.task(other.marker)
        local n=JxQA.Adapter.common_item(other.item)
        if type(m)~="number" or type(n)~="number" then return JxQA.Text.letter_status_unknown end
        if i==camp and m==0 and n>0 then return JxQA.Text.letter_inconsistent end
        if m==10 or m==20 or (m==0 and n>0) then return JxQA.Text.letter_other_pending end
    end
    local ready,reason=JxQA.longngu_reward_ready(camp)
    if not ready then return reason end
    return JxQA.Text.gold_need_letter
end

function JxQA.gold_camp_ready(camp)
    local task_id=JxQA.Profile.camp_tasks[camp]
    local task=task_id and JxQA.Adapter.task(task_id)
    return JxQA.gold_entry_ready() and type(task)=="number" and task>=10
end

function JxQA.gold_side_ready()
    local tutorial=JxQA.Adapter.task(1000)
    return type(tutorial)=="number" and (tutorial==0 or tutorial==1000)
end

function JxQA.gold_eligible(step)
    if not step or not JxQA.gold_camp_ready(step.camp) then return nil end
    if step.mission==2 and not JxQA.gold_side_ready() then return nil end
    local level=JxQA.Adapter.level()
    -- Finished main route and unclaimed side rewards are state-based, not
    -- limited by the old guide's level range. NPC reward branch is before level checks.
    if not step.complete and not step.longngu_final and getn(step.reward)==0 and (type(level)~="number" or level<step.level_min or level>step.level_max) then return nil end
    local i,j
    for i=1,getn(step.tasks) do
        local check=step.tasks[i]
        local actual=JxQA.Adapter.task(check[1])
        local matched=nil
        for j=1,getn(check[2]) do
            if actual==check[2][j] then matched=1;break end
        end
        if not matched then return nil end
        local start=JxQA.Data.Flow.side_start[check[1]]
        if step.mission==2 and start and (actual==0 or actual==10) then
            local main=JxQA.Adapter.task(JxQA.Profile.camp_tasks[step.camp])
            if type(main)~="number" or main<start.main_min then return nil end
        end
    end
    for i=1,getn(step.items) do
        local check=step.items[i]
        local count=JxQA.Adapter.item_count(check[2])
        if type(count)~="number" then return nil end
        if check[1]==0 then
            if count>=check[3] then return nil end
        elseif check[1]==1 then
            if count<check[3] then return nil end
        else return nil end
    end
    if getn(step.reward)>0 then
        -- Source NPC uses GetBit(mask, 1..4), not a full-mask whitelist.
        if JxQA.Adapter.bit(step.reward[1],step.reward[2])~=0 then return nil end
    end
    return 1
end

function JxQA.find_gold_step(camp,mission)
    local i
    -- The original side NPC first checks unclaimed rewards in bit order.
    if mission==2 then
        local bit
        for bit=1,4 do
            for i=1,getn(JxQA.Data.Gold) do
                local p=JxQA.Data.Gold[i]
                if p.camp==camp and p.mission==mission and p.reward[2]==bit and JxQA.gold_eligible(p) then return i end
            end
        end
    end
    for i=1,getn(JxQA.Data.Gold) do
        local p=JxQA.Data.Gold[i]
        if p.camp==camp and p.mission==mission and JxQA.gold_eligible(p) then return i end
    end
end
function JxQA.gold_requirement_hint(camp,mission)
    local i,j,k
    local level=JxQA.Adapter.level()
    for i=1,getn(JxQA.Data.Gold) do
        local step=JxQA.Data.Gold[i]
        if step.camp==camp and step.mission==mission and not step.complete and getn(step.reward)==0 then
            local matched=1
            for j=1,getn(step.tasks) do
                local t=step.tasks[j]
                local actual=JxQA.Adapter.task(t[1])
                local found=nil
                for k=1,getn(t[2]) do if actual==t[2][k] then found=1 end end
                if not found then matched=nil;break end
            end
            if matched then
                if not step.longngu_final and type(level)=="number" and (level<step.level_min or level>step.level_max) then
                    return JxQA.Text.gold_require_level..step.level_min.." - "..step.level_max
                end
                for j=1,getn(step.items) do
                    local check=step.items[j]
                    local count=JxQA.Adapter.item_count(check[2])
                    if type(count)~="number" then return JxQA.Text.letter_status_unknown end
                    if (check[1]==0 and count>=check[3]) or (check[1]==1 and count<check[3]) then
                        local op="<"
                        if check[1]==1 then op=">=" end
                        return JxQA.Text.gold_require_item..JxQA.Village.item_name(check[2]).." "..op.." "..check[3].." ("..count..")"
                    end
                end
            end
        end
    end
end
function JxQA.show_gold()
    local options={}
    local camp
    for camp=1,3 do
        tinsert(options,{JxQA.Text["camp_"..camp],JxQA.show_gold_camp,{camp}})
    end
    tinsert(options,{JxQA.Text.back,JxQA.main})
    tinsert(options,{JxQA.Text.exit})
    JxQA.Adapter.show_menu(JxQA.Text.gold_title,options)
end
function JxQA.show_gold_camp(camp)
    if not JxQA.Profile.camp_tasks[camp] then return end
    local options={}
    if JxQA.gold_camp_ready(camp) then
        tinsert(options,{JxQA.Text.main_quest,JxQA.show_gold_route,{camp,1}})
        tinsert(options,{JxQA.Text.side_quest,JxQA.show_gold_route,{camp,2}})
    elseif JxQA.letter_status(camp)==JxQA.Text.gold_need_letter then
        tinsert(options,{JxQA.Text.longngu_title,JxQA.show_longngu,{camp}})
    end
    tinsert(options,{JxQA.Text.back,JxQA.show_gold})
    tinsert(options,{JxQA.Text.exit})
    local title=JxQA.Text["camp_"..camp]
    title=title.."\n"..JxQA.letter_status(camp)
    if JxQA.letter_status(camp)==JxQA.Text.letter_bag and JxQA.Adapter.task(1000)==440 then
        title=title.."\n"..JxQA.Text.letter_tutorial440
    end
    if JxQA.gold_camp_ready(camp) and not JxQA.gold_side_ready() then title=title.."\n"..JxQA.Text.gold_tutorial end
    JxQA.Adapter.show_menu(title,options)
end
function JxQA.show_gold_route(camp,mission)
    local options={}
    local title=JxQA.Text.gold_no_match
    if not JxQA.gold_camp_ready(camp) then
        JxQA.show_gold_camp(camp);return
    end
    local i=JxQA.find_gold_step(camp,mission)
    if mission==2 and not JxQA.gold_side_ready() then
        title=JxQA.Text.gold_tutorial
    elseif i then
            local step=JxQA.Data.Gold[i]
            title=step.stage.."\n"..step.label
            if step.complete then title=title.."\n"..JxQA.Text.gold_done end
            if getn(step.reward)>0 then title=title.."\n"..JxQA.Text.gold_reward_pending end
            if JxQA.Adapter.valid(step) then
                title=title.."\n"..JxQA.Text.map..JxQA.Data.Maps[step.map_id].." ("..step.x..","..step.y..")"
                local allowed,why=JxQA.Adapter.travel_ready(step)
                if allowed and step.longngu_final then allowed,why=JxQA.longngu_reward_ready(step.camp) end
                if allowed then tinsert(options,{JxQA.Text.navigate,JxQA.go_gold,{i}})
                elseif why then title=title.."\n"..why end
            end
    elseif mission==2 then
        local level=JxQA.Adapter.level()
        local main=JxQA.Adapter.task(JxQA.Profile.camp_tasks[camp])
        local task
        for task=1050,1061 do
            local start=JxQA.Data.Flow.side_start[task]
            local state=JxQA.Adapter.task(task)
            if start and start.camp==camp and type(level)=="number" and type(main)=="number" and level>=start.level and level<start.level+10 and (state==0 or state==10) and main<start.main_min then
                title=JxQA.Text.gold_progress_required..start.main_min.."\n"..JxQA.Text.current_task..main
                break
            end
        end
    end
    if title==JxQA.Text.gold_no_match then
        local why=JxQA.gold_requirement_hint(camp,mission)
        if why then title=title.."\n"..why end
    end
    tinsert(options,{JxQA.Text.back,JxQA.show_gold_camp,{camp}})
    tinsert(options,{JxQA.Text.exit})
    JxQA.Adapter.show_menu(title,options)
end
function JxQA.go_gold(index)
    local p=JxQA.Data.Gold[index]
    -- State may change while the menu is open. Never trust a stale callback.
    if not JxQA.gold_eligible(p) or JxQA.find_gold_step(p.camp,p.mission)~=index then
        JxQA.Adapter.message(JxQA.Text.gold_no_match);return
    end
    if p.complete then JxQA.Adapter.message(JxQA.Text.gold_done);return end
    if p.longngu_final then
        local ok,why=JxQA.longngu_reward_ready(p.camp)
        if not ok then JxQA.Adapter.message(why);return end
    end
    if JxQA.Adapter.travel(p,"village") then
        JxQA.Adapter.message(p.label)
    end
end
