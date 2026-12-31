-- Observe local completed purchases, never send an interaction or write currency.
local K={}
function K.new(path)
    local offset,fragment=nil,''
    local seen,queue={},{}
    local step,player,balance,cost=0,nil,nil,nil
    local receipts,drops={},{}
    local function readNew(reset)
        local f=path and io.open(path,'rb')
        if not f then offset=nil;fragment='';return false end
        local size=f:seek('end')
        if not size or reset or not offset or size<offset or size-offset>65536 then
            offset=size;fragment='';f:close();return true
        end
        if size==offset then f:close();return true end
        f:seek('set',offset);local data=fragment..(f:read(size-offset) or '');offset=f:seek();f:close()
        fragment=data:match('([^\n]*)$') or ''
        for line in data:gmatch('([^\n]+)\n') do
            local token,n=line:match('LOCAL RESULT HANDLE | token=([^ |]+) | status=OK | reason=COMPLETE | charged=(%d+)%s*$')
            if token and not seen[token] and tonumber(n)>0 then
                seen[token]=true;queue[#queue+1]=token
                if #queue>100 then seen[table.remove(queue,1)]=nil end
                receipts[#receipts+1]={n=tonumber(n),at=step}
            end
        end
        return true
    end
    return function(wallet,price,home,id)
        step=step+1
        if not home or type(wallet)~='number' or wallet<0 or not math.tointeger(wallet) or not id then
            balance=nil;cost=nil;player=nil;receipts={};drops={};return 0
        end
        local reset=player~=id or balance==nil
        if reset then receipts={};drops={} end
        local selector=readNew(reset)
        local delta=reset and 0 or balance-wallet
        local lastCost=cost;player=id;balance=wallet;cost=price
        if not selector then
            if delta>0 and delta==lastCost then return delta end
            return 0
        end
        if delta>0 then drops[#drops+1]={n=delta,at=step} end
        for _,list in ipairs({receipts,drops}) do
            while #list>0 and step-list[1].at>12 do table.remove(list,1) end
        end
        local sum=0
        for i=#drops,1,-1 do
            for j,r in ipairs(receipts) do
                if r.n==drops[i].n then
                    sum=sum+r.n;table.remove(drops,i);table.remove(receipts,j);break
                end
            end
        end
        return sum
    end
end
return K
