-- Home Island only. A click edits a private draft; Apply commits it.
return function(B)
local M={}
local function color(r,g,b,a) return {R=r,G=g,B=b,A=a or 1} end
local navy=color(.009,.019,.034,.98);local panel=color(.025,.052,.081)
local tile=color(.035,.075,.115);local hover=color(.07,.17,.22);local selected=color(.035,.26,.23)
local coral=color(1,.4,.22);local red=color(.27,.056,.046);local gold=color(1,.76,.26)
local white=color(.94,.97,1);local subtle=color(.54,.72,.81);local mint=color(.29,1,.75)
local shades={white,color(.78,.48,1),gold,coral};local rarity={'Common','Epic','Legendary','Greed'}
local groups={'All','WeaponMod','AbilityMod','MeleeMod','Perk','Relic'}
local friendly={'All','Weapon','Ability','Melee','Perks','Relics'}
local function cls(n) return StaticFindObject('/Script/UMG.'..n) end
local function lib() return cls('Default__WidgetBlueprintLibrary') end
local function valid(o) return o and o:IsValid() end
local function value(t) if type(t)=='string' then return t end;return t:ToString() end
local function tint(w,c) w:SetColorAndOpacity({ColorUseRule=0,SpecifiedColor=c}) end
local function put(w,s) w:SetText(FText(s)) end
local function create(u,kind,parent)
    local w=StaticConstructObject(cls(kind),parent or u.tree);assert(valid(w),'missing '..kind)
    u.refs[#u.refs+1]=w;return w
end
local function place(u,w,x,y,width,height)
    local slot=u.root:AddChildToCanvas(w)
    slot:SetAnchors({Minimum={X=x/1280,Y=y/720},Maximum={X=(x+width)/1280,Y=(y+height)/720}})
    slot:SetOffsets({Left=0,Top=0,Right=0,Bottom=0});return w
end
local function box(u,c,x,y,w,h)
    local o=place(u,create(u,'Border'),x,y,w,h);o:SetBrushColor(c);o:SetVisibility(3);return o
end
local function label(u,str,x,y,w,h,size,c)
    local o=place(u,create(u,'TextBlock'),x,y,w,h);o:SetVisibility(3);o:SetClipping(1)
    pcall(function() local f=o.Font;f.Size=size;o:SetFont(f) end)
    tint(o,c or white);put(o,str);return o
end
local function button(u,k,str,x,y,w,h,action,active)
    local e={back=box(u,tile,x,y,w,h),click=action,active=active}
    e.button=place(u,create(u,'Button'),x,y,w,h);e.button:SetBackgroundColor(color(0,0,0,0))
    if str then e.title=label(u,str,x+2,y+7,w-4,h-7,12);e.title:SetJustification(1) end
    u.buttons[k]=e;return e
end
local function message(u,msg) put(u.message,msg or '') end
local function detail(u,r)
    if r==u.inspect then return end;u.inspect=r
    put(u.name,r and r.name or 'No matches');tint(u.name,r and shades[r.rarity] or white)
    put(u.category,r and (rarity[r.rarity]..'   /   '..r.family) or 'Try a different filter')
    put(u.desc,r and r.desc or '')
end
local function refresh(u)
    local s=u.draft;local list=s.presets[s.active]
    local matches=B.filter(u.order,s,u.kind,u.rarity,u.query,u.blocked)
    u.pages=math.max(1,math.ceil(#matches/16));u.page=math.min(u.pages,math.max(1,u.page))
    put(u.pageText,('%d matches     /     %d of %d'):format(#matches,u.page,u.pages))
    for i,e in ipairs(u.rows) do
        local r=matches[(u.page-1)*16+i];e.item=r;e.paint=nil
        e.button:SetVisibility(r and 0 or 1);e.back:SetVisibility(r and 3 or 1);e.text:SetVisibility(r and 3 or 1)
        e.marker:SetVisibility(r and 3 or 1);e.icon:SetVisibility(1)
        if r then
            put(e.text,r.name);tint(e.text,shades[r.rarity]);put(e.marker,list[r.id] and 'BLOCK' or '+')
            pcall(function()
                if valid(r.da) and valid(r.da.Icon) then
                    e.icon:SetBrushFromTexture(r.da.Icon,false);e.icon:SetBrushSize({X=32,Y=32});e.icon:SetVisibility(3)
                end
            end)
        end
    end
    detail(u,u.rows[1].item);u.dirty=false;u.counterKey=nil
end
local function build(u,pc)
    u.widget=lib():Create(pc,cls('UserWidget'),pc);assert(valid(u.widget),'menu unavailable')
    u.tree=u.widget.WidgetTree
    if not valid(u.tree) then u.tree=create(u,'WidgetTree',u.widget);u.widget.WidgetTree=u.tree end
    u.root=create(u,'CanvasPanel');u.tree.RootWidget=u.root
    box(u,color(0,0,0,.55),0,0,1280,720);box(u,navy,66,40,1148,640);box(u,mint,66,40,5,640)
    label(u,'ISLAND BLACKLIST',96,60,400,46,23,white)
    u.counter=label(u,'',515,68,660,38,14,gold);u.counter:SetJustification(2)
    for i,k in ipairs(groups) do
        button(u,'family'..i,friendly[i],96+(i-1)*98,112,93,34,function()
            u.kind=i~=1 and k or nil;u.page=1
        end,function() return u.kind==(i~=1 and k or nil) end)
    end
    local rar=button(u,'rarity','All rarities',690,112,133,34,function()
        u.rarity=((u.rarity or 0)+1)%5;if u.rarity==0 then u.rarity=nil end
        put(u.buttons.rarity.title,rarity[u.rarity] or 'All rarities');u.page=1
    end,function() return u.rarity~=nil end)
    button(u,'blocked','Blocked only',829,112,128,34,function() u.blocked=not u.blocked;u.page=1 end,function() return u.blocked end)
    for i=1,3 do
        button(u,'preset'..i,'Set '..i,965+(i-1)*74,112,69,34,function() u.draft.active=i;u.page=1 end,function() return u.draft.active==i end)
    end
    box(u,panel,96,158,730,39);label(u,'FIND',109,168,56,25,11,mint)
    u.search=create(u,'EditableText');u.search:SetHintText(FText('Search item names'))
    local holder=place(u,create(u,'SizeBox'),169,160,643,35);local sl=holder:SetContent(u.search)
    sl:SetVerticalAlignment(2);sl:SetHorizontalAlignment(0)
    box(u,panel,846,158,335,389)
    u.name=label(u,'',867,182,295,66,18,white);u.name:SetAutoWrapText(true)
    u.category=label(u,'',867,248,295,33,12,subtle)
    u.desc=label(u,'',867,290,290,140,13,white);u.desc:SetAutoWrapText(true)
    u.progress=label(u,'',867,446,295,38,13,gold)
    local explain=label(u,'Spend keys at the Home Island totem. Keep the loot. No extra charge.',867,484,295,60,11,subtle);explain:SetAutoWrapText(true)
    for i=1,16 do
        local x=96+((i-1)%2)*368;local y=209+math.floor((i-1)/2)*45
        local e=button(u,'item'..i,nil,x,y,362,41,function()
            local row=u.rows[i].item;if not row then return end
            local changed,why=B.toggle(u.draft,u.db,row.id)
            if changed and u.safe and u.draft.presets[u.draft.active][row.id] then
                local ok,reason=u.safe(u.draft,u.db)
                if not ok then B.toggle(u.draft,u.db,row.id);why=reason end
            end
            message(u,why..'  /  '..row.name)
        end)
        e.icon=place(u,create(u,'Image'),x+7,y+5,31,31);e.icon:SetVisibility(3)
        e.text=label(u,'',x+45,y+11,253,26,12);e.marker=label(u,'',x+299,y+12,56,23,10,coral)
        e.marker:SetJustification(1);u.rows[i]=e
    end
    button(u,'prev','Previous',96,580,105,34,function() u.page=u.page-1 end)
    button(u,'next','Next',207,580,100,34,function() u.page=u.page+1 end)
    u.pageText=label(u,'',328,587,285,28,12,subtle)
    button(u,'clear','Clear set',643,580,181,34,function()
        if u.confirm then u.draft.presets[u.draft.active]={};message(u,'Set cleared. Apply to save.');u.confirm=false
        else u.confirm=true;message(u,'Click Clear set again to confirm.') end
    end)
    button(u,'cancel','Cancel',846,580,146,39,function() u.done=true end)
    button(u,'apply','Apply & close',1002,580,179,39,function()
        local ok,why=u.save(u.draft);if ok then u.done=true else message(u,why) end
    end,function() return true end)
    u.message=label(u,'Click an item to toggle. Apply saves all three sets. Only the selected set runs.',96,636,1085,33,12,subtle)
    refresh(u);u.widget:AddToViewport(9400);u.input=true;pc.bShowMouseCursor=true
    lib():SetInputMode_UIOnlyEx(pc,u.search,0)
end
function M.close(u,pc)
    if not u then return end
    pcall(function() if valid(u.widget) then u.widget:RemoveFromParent() end end)
    if u.input and pc then
        pcall(function() lib():SetInputMode_GameOnly(pc) end)
        pcall(function() pc.bShowMouseCursor=u.cursor end)
    end
    u.input=false
end
function M.open(pc,s,db,list,save,safe)
    local u={draft=B.copy(s),save=save,safe=safe,db=db,order=list,buttons={},rows={},refs={},page=1,query='',cursor=pc.bShowMouseCursor}
    local ok,err=pcall(build,u,pc);if not ok then M.close(u,pc);error(err) end
    return u
end
function M.tick(u,wallet,spent)
    if u.done or not valid(u.widget) or not u.widget:IsInViewport() then u.done=true;return end
    u.draft.spent=spent
    local q=value(u.search:GetText())
    if q~=u.query then u.query=q;u.page=1;u.confirm=false;u.dirty=true end
    if u.dirty then refresh(u) end
    for k,e in pairs(u.buttons) do
        local down=e.button:IsPressed();local over=e.button:IsHovered()
        if over and e.item then detail(u,e.item) end
        local marked=e.item and u.draft.presets[u.draft.active][e.item.id]
        local c=marked and red or (e.active and e.active()) and selected or over and hover or tile
        if c~=e.paint then e.back:SetBrushColor(c);e.paint=c end
        if down and not e.down then
            e.down=true;if k~='clear' then u.confirm=false end
            e.click();u.dirty=true;break
        end
        e.down=down
    end
    if u.dirty and not u.done then refresh(u) end
    local key=tostring(wallet)..':'..spent
    if key~=u.counterKey then
        local limit,partial,price=B.slots(spent)
        put(u.counter,('Set %d     /     %d of %d blocked     /     %s keys'):format(u.draft.active,B.count(u.draft.presets[u.draft.active]),limit,tostring(wallet or '?')))
        put(u.progress,price==0 and 'All 40 slots unlocked' or ('Next slot:  %d / %d keys spent'):format(partial,price));u.counterKey=key
    end
end
return M
end
