local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function acharRemotes()
    local achados = {}
    for _, obj in pairs(game:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local nome = string.lower(obj.Name)
            if string.find(nome, "pay") or string.find(nome, "money")
               or string.find(nome, "cash") or string.find(nome, "job")
               or string.find(nome, "pagar") or string.find(nome, "dinheiro")
               or string.find(nome, "salario") or string.find(nome, "work") then
                table.insert(achados, obj)
            end
        end
    end
    return achados
end

local remotes = acharRemotes()
print("Remotes encontrados:")
for _, r in pairs(remotes) do
    print(r.Name, "caminho:", r:GetFullName())
end

spawn(function()
    while task.wait(3) do
        pcall(function()
            for _, r in pairs(remotes) do
                pcall(function() r:FireServer() end)
                pcall(function() r:FireServer("salary") end)
            end
        end)
    end
end)

spawn(function()
    while task.wait(30) do
        local stats = LocalPlayer:FindFirstChild("leaderstats")
        if stats then
            for _, s in pairs(stats:GetChildren()) do
                local n = string.lower(s.Name)
                if string.find(n, "money") or string.find(n, "cash")
                   or string.find(n, "dinheiro") or string.find(n, "dinh") then
                    print("Seu dinheiro:", s.Value)
                end
            end
        end
    end
end)
