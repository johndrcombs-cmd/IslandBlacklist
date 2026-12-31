return function(dir,path,receipt,Menu)
local B=dofile(dir..'core.lua');local L=dofile(dir..'loot.lua')(B)
local storage=dofile(dir..'storage.lua')(B,path);local observe=dofile(dir..'keys.lua').new(receipt)
Menu=Menu or dofile(dir..'menu.lua')(B)
local R={};local state,why=storage.load()
local function log(s) print('[IslandBlacklist] '..s..'\n') end
local function valid(o) return o and o:IsValid() end
if not state then log(why);return {toggle=function() log(why) end,close=function() end,tick=function() end} end
local function current()
    for _,p in ipairs(FindAllOf('CrabPC') or {}) do
        if valid(p) and p:IsLocalController() and valid(p.PlayerState) and valid(p.Pawn) then
            local lib=StaticFindObject('/Script/Engine.Default__GameplayStatics')
            local gs=valid(lib) and lib:GetGameState(p)
            if valid(gs) then return p,gs end
        end
    end
end
local function isHome(gs)
    return gs.CurrentIsland==0 and gs.CurrentIslandType==1 and (gs.MatchState==1 or gs.MatchState==0 or gs.MatchState==3 or gs.MatchState==4)
end
local function nearTotem(pc)
    local focus=pc.Pawn.BestInteractable
    if valid(focus) and focus:IsA('/Script/CrabChampions.CrabTotem') and focus.TotemType==3 and not focus.bIsExploded then return focus.Cost end
end
local ui,owner,request,closeRequested,frame=nil,nil,false,false,0
local stamp,locked,applied,previousError=nil,nil,nil,nil
local pending=0
local function exit(pc)
    local old=ui;ui=nil;closeRequested=false
    if old then Menu.close(old,pc and pc:GetAddress()==owner and pc or nil) end
    owner=nil
end
local function restore()
    if L.active() and not L.restore(L.scan()) then return false end
    applied=nil;return true
end
local function record(n)
    pending=pending+n
    if pending==0 then return end
    local s=B.copy(state)
    if not B.credit(s,pending) then pending=0;return end
    local saved,err=storage.save(s)
    if not saved then error(err) end
    log(('Totem +%d | total %d | permanent slots %d'):format(pending,s.spent,B.slots(s.spent)))
    state=s;pending=0
end
local function commit(draft)
    local pc,gs=current()
    if not pc or not pc:HasAuthority() or not isHome(gs) or pc:GetAddress()~=owner then return false,'Home Island host only' end
    local copy=B.copy(draft);copy.spent=state.spent
    local ok,reason=L.safe(copy,L.scan());if not ok then return false,reason end
    local success,msg=storage.save(copy);if not success then return false,msg end
    state=copy;log(('Saved set %d: %d blocked'):format(copy.active,B.count(copy.presets[copy.active])))
    return true
end
function R.toggle() if ui then closeRequested=true else request=true end end
function R.close() closeRequested=true;request=false end
local function scan()
    local want=request;request=false
    local pc,gs=current()
    if closeRequested then exit(pc);want=false end
    if not pc or not pc:HasAuthority() then
        exit(pc);observe(nil,nil,false,nil);restore();stamp=nil
        if want then log('Open on Home Island as solo player or host') end
        return
    end
    local island,kind,phase=gs.CurrentIsland,gs.CurrentIslandType,gs.MatchState
    local stampNow=table.concat({tostring(island),tostring(kind),tostring(phase)},'/')
    if stampNow~=stamp then stamp=stampNow;log('Island/type/phase '..stamp) end
    local home=isHome(gs);local ps=pc.PlayerState
    if not ui or frame%6==0 then
        local amount=observe(ps.Keys,home and nearTotem(pc) or nil,home,ps:GetAddress())
        record(amount)
    end
    if home then
        if not restore() then return end
        locked=nil
        if ui and owner~=pc:GetAddress() then exit(pc) end
        if want and not ui then
            if pc.bShowMouseCursor then log('Close any other menu first');return end
            local db,order=L.scan();if #order==0 then log('Waiting for loaded upgrades');return end
            owner=pc:GetAddress();ui=Menu.open(pc,state,db,order,commit,L.safe)
            log(('Catalog %d | set %d | slots %d | progress %d'):format(#order,state.active,B.slots(state.spent),state.spent))
        end
        if ui then Menu.tick(ui,ps.Keys,state.spent);if ui.done then exit(pc) end end
        return
    end
    exit(pc)
    if want then log('Locked outside Home Island: '..stamp) end
    if type(island)~='number' or island<1 or kind==1 or phase==6 then restore();return end
    if not locked then locked=B.copy(state) end
    local selected=locked.presets[locked.active]
    if not next(selected) then return end
    if applied~=island then
        local ok,info=L.apply(locked,L.scan())
        if ok then applied=island;log(('Island %s | verified %d zero weights'):format(island,info))
        else error(info) end
    end
    local focus=pc.Pawn.BestInteractable
    if valid(focus) and focus:IsA('/Script/CrabChampions.CrabInteractPickup') then
        local info=focus.PickupInfo;local da=info and info.PickupDA
        if valid(da) then
            local id=da:GetFName():ToString()
            if selected[id] and R.leak~=id then log('Blocked pickup observed: '..id);R.leak=id end
        end
    else R.leak=nil end
end
function R.tick()
    frame=frame+1
    if not ui and not request and not closeRequested and frame%6~=1 then return end
    local ok,err=pcall(scan)
    if not ok then
        local found,pc=pcall(current);pcall(exit,found and pc or nil);pcall(restore)
        if previousError~=tostring(err) then log('Paused: '..tostring(err)) end
    end
    previousError=not ok and tostring(err) or nil
end
log(('Ready: %d permanent slots | set %d'):format(B.slots(state.spent),state.active))
return R
end
