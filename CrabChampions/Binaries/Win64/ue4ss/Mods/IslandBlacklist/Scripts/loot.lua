-- Session-only weighting. No edits to spawned pickups or game files.
return function(B)
local L={};local originals={}
local function valid(o) return o and o:IsValid() end
local function text(v)
    if type(v)=='string' then return v end
    local ok,t=pcall(function() return v:ToString() end);return ok and t or ''
end
local function describe(o,family)
    if not valid(o) then return end
    local id=o:GetFName():ToString()
    if not id:match('^DA_'..family..'_[%w_]+$') then return end
    local pool,rarity,weight=o.LootPool,o.Rarity,o.SpawnWeight
    if type(pool)~='number' or type(rarity)~='number' or rarity<1 or rarity>4 or type(weight)~='number' then return end
    local old=originals[id];local addr=o:GetAddress()
    if old and old.addr==addr and weight==0 then weight=old.weight end
    if not (weight>0 and weight<100000) then return end
    local title=text(o.Name);if title=='' then title=id:match('^DA_%w+_(.+)') end
    return {id=id,family=family,pool=pool,rarity=rarity,weight=weight,da=o,addr=addr,
        name=title,desc=text(o.Description),free=o.bRequiresUnlock==false}
end
function L.scan()
    local db,order,dupes={},{},{}
    for _,family in ipairs({'WeaponMod','AbilityMod','MeleeMod','Perk','Relic'}) do
        for _,o in ipairs(FindAllOf('Crab'..family..'DA') or {}) do
            local ok,r=pcall(describe,o,family)
            if ok and r then
                if db[r.id] and db[r.id].addr~=r.addr then dupes[r.id]=true end
                db[r.id]=r
            end
        end
    end
    for id in pairs(dupes) do db[id]=nil end
    for _,row in pairs(db) do order[#order+1]=row end
    table.sort(order,function(a,b) if a.name==b.name then return a.id<b.id end;return a.name:lower()<b.name:lower() end)
    return db,order
end
local function bucket(r) return r.pool..':'..r.rarity end
function L.safe(s,db)
    local blocked=s.presets[s.active];local total,remaining={},{}
    if B.count(blocked)>B.slots(s.spent) then return false,'Too many blocks' end
    for id in pairs(blocked) do if not db[id] then return false,'Missing item. Clear or change preset.' end end
    for id,r in pairs(db) do
        local k=bucket(r);total[k]=(total[k] or 0)+1
        if not blocked[id] and r.free then remaining[k]=(remaining[k] or 0)+1 end
    end
    for id in pairs(blocked) do
        local r=db[id];local k=bucket(r)
        if (remaining[k] or 0)<math.min(3,total[k]) then return false,'Keep 3 base items in this reward pool.' end
    end
    return true
end
function L.restore(db)
    local clean=true
    for id,old in pairs(originals) do
        local r=db[id]
        if not r then clean=false
        elseif old.addr~=r.addr then originals[id]=nil
        else
            local ok,done=pcall(function()
                if not valid(r.da) then return false end
                if r.da.SpawnWeight~=0 then return true end
                r.da.SpawnWeight=old.weight;return r.da.SpawnWeight==old.weight
            end)
            if ok and done then originals[id]=nil else clean=false end
        end
    end
    return clean
end
function L.active() return next(originals)~=nil end
function L.apply(s,db)
    local safe,reason=L.safe(s,db);if not safe then L.restore(db);return false,reason end
    local selected=s.presets[s.active]
    for id in pairs(originals) do
        if not selected[id] then if not L.restore(db) then return false,'Restoration pending' end;break end
    end
    for id in pairs(selected) do
        local r=db[id];local ok,done=pcall(function()
            if not valid(r.da) then return false end
            local old=originals[id]
            if old and old.addr==r.addr then return r.da.SpawnWeight==0 end
            if r.da.SpawnWeight~=r.weight then return false end
            originals[id]={addr=r.addr,weight=r.weight}
            r.da.SpawnWeight=0;return r.da.SpawnWeight==0
        end)
        if not ok or not done then L.restore(db);return false,'Could not verify weight for '..r.name end
    end
    return true,B.count(selected)
end
return L
end
