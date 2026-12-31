-- IslandBlacklist 0.1.0 alpha | johndrcombs-cmd & Hermes Agent (AI co-author)
local dir=assert(debug.getinfo(1,'S').source:match('^@(.*[/\\])[^/\\]+$'))
local path=assert(os.getenv('LOCALAPPDATA'))..'/CrabChampions/Saved/Config/IslandBlacklist'
local log=dir..'../../KeyTotemSelector/Scripts/KeyTotemSelector.log'
local runtime=dofile(dir..'runtime.lua')(dir,path,log)
RegisterKeyBind(Key.F3,{ModifierKey.CONTROL},runtime.toggle)
local esc=Key.ESCAPE or Key.ESC
if esc then pcall(RegisterKeyBind,esc,runtime.close) end
LoopInGameThreadWithDelay(30,runtime.tick)
print('[IslandBlacklist] 0.1.0 alpha | Ctrl+F3 Home Island | host only\n')
