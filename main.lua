-- language: Lua, file: main.lua
local base_url = "https://raw.githubusercontent.com/MRinsanez/SRhub/refs/heads/main/"
local scripts = {"ui.lua", "logic.lua"}

for _, script_name in ipairs(scripts) do
    local success, code = pcall(function() return game:HttpGet(base_url .. script_name) end)
    if success and code and #code > 50 then
        local func, err = loadstring(code)
        if func then func() else warn("[SRhub] Erro em " .. script_name .. ": " .. tostring(err)) end
    else
        warn("[SRhub] Falha ao baixar " .. script_name)
    end
end
