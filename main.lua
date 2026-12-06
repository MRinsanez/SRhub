-- language: Lua, file: main.lua
local url = "https://raw.githubusercontent.com/MRinsanez/SRhub/refs/heads/main/ui.lua"
local url2 = "https://raw.githubusercontent.com/MRinsanez/SRhub/refs/heads/main/logic.lua"

local s1, c1 = pcall(function() return game:HttpGet(url) end)
if s1 and c1 then loadstring(c1)() end

local s2, c2 = pcall(function() return game:HttpGet(url2) end)
if s2 and c2 then loadstring(c2)() end
