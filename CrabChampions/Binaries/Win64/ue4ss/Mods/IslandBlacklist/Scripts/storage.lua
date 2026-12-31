-- Two alternating, independently validated files outside the deployment tree.
-- Data only: never evaluate a config or touch the game's own saves.
return function(B,base)
local D={}
local function checksum(txt)
    local h=0;for i=1,#txt do h=(h*131+txt:byte(i))%2147483647 end;return tostring(h)
end
local function encode(s,gen)
    if not math.tointeger(s.active) or s.active<1 or s.active>3 or not math.tointeger(s.spent) or s.spent<0 or s.spent>B.limit then return end
    local lines={('IB1 %d %d %d'):format(gen,s.spent,s.active)}
    for i=1,3 do
        local ids={};for id in pairs(s.presets[i]) do
            if not id:match('^DA_%w+_[%w_]+$') or #id>128 then return end
            ids[#ids+1]=id
        end
        if #ids>B.slots(s.spent) then return end
        table.sort(ids);for _,id in ipairs(ids) do lines[#lines+1]=i..' '..id end
    end
    local body=table.concat(lines,'\n')..'\n';return body..'#'..checksum(body)..'\n'
end
local function read(suffix)
    local f,err,code=io.open(base..suffix,'rb');if not f then return nil,code==2 and 0 or -1 end
    local raw=f:read(32769) or '';f:close()
    local gen,total,selected=raw:match('^IB1 (%d+) (%d+) (%d+)\n')
    gen=tonumber(gen);if not gen or gen<1 or gen>1000000000 then return nil,-1 end
    local s=B.fresh();s.spent=tonumber(total);s.active=tonumber(selected)
    for p,id in raw:gmatch('\n([123]) (DA_[%w_]+)') do s.presets[tonumber(p)][id]=true end
    if raw~=encode(s,gen) then return nil,-1 end
    return s,gen
end
function D.load()
    local x,a=read('.a');local y,b=read('.b')
    if x and a>=b then return x,a,'.b' end
    if y then return y,b,'.a' end
    if a==0 and b==0 then return B.fresh(),0,'.a' end
    return nil,'State files unreadable; restore a backup'
end
function D.save(s)
    local previous,n,target=D.load();if not previous then return false,n end
    if s.spent<previous.spent then return false,'Old balance; reopen menu' end
    local bytes=encode(s,n+1);if not bytes then return false,'Invalid block list' end
    local f=io.open(base..target,'wb');if not f then return false,'State directory not writable' end
    local ok=f:write(bytes);local closed=f:close();local check,gen=read(target)
    if not (ok and closed and check and gen==n+1 and encode(check,gen)==bytes) then return false,'Save verification failed' end
    return true
end
return D
end
