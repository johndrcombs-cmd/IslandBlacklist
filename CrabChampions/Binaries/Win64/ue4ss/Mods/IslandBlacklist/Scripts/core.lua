local B={limit=490}
function B.fresh() return {active=1,spent=0,presets={{},{},{}}} end
function B.count(list) local n=0;for _ in pairs(list) do n=n+1 end;return n end
function B.slots(total)
    for slot=11,40 do
        local cost=slot<=15 and 3 or slot<=20 and 5 or slot<=25 and 10 or slot<=30 and 20 or 30
        if total<cost then return slot-1,total,cost end
        total=total-cost
    end
    return 40,0,0
end
function B.copy(state)
    local s=B.fresh();s.active=state.active;s.spent=state.spent
    for i,list in ipairs(state.presets) do for id in pairs(list) do s.presets[i][id]=true end end
    return s
end
function B.credit(s,n)
    if type(n)~='number' or not math.tointeger(n) or n<=0 or s.spent>=B.limit then return false end
    s.spent=s.spent+math.min(B.limit-s.spent,n);return true
end
function B.toggle(s,db,id)
    local list=s.presets[s.active]
    if list[id] then list[id]=nil;return true,'Allowed again' end
    if not db[id] then return false,'Item unavailable' end
    if B.count(list)>=B.slots(s.spent) then return false,'All slots used. Unblock an item first.' end
    list[id]=true;return true,'Blocked'
end
function B.filter(order,s,family,rarity,query,blocked)
    local out={};local q=query:lower()
    for _,r in ipairs(order) do
        if (not family or family==r.family) and (not rarity or rarity==r.rarity) and
            (not blocked or s.presets[s.active][r.id]) and r.name:lower():find(q,1,true) then out[#out+1]=r end
    end
    return out
end
return B
