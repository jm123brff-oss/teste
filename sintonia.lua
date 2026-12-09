local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Caminho exato do Salário VIP descoberto
local caminhoSalario = game:GetService("ReplicatedStorage").InGameRemotes.SalarioVip

print("Auto-Farm INICIADO no Remote:", caminhoSalario:GetFullName())

task.spawn(function()
    while task.wait(0.5) do  -- Tenta a cada meio segundo
        pcall(function()
            -- Tenta pegar salário sem argumento
            caminhoSalario:FireServer() 
        end)
    end
end)

task.spawn(function()
    while task.wait(5) do
        local stats = LocalPlayer:FindFirstChild("leaderstats")
        if stats then
            for _, s in pairs(stats:GetChildren()) do
                local n = string.lower(s.Name)
                if string.find(n, "money") or string.find(n, "cash")
                   or string.find(n, "dinheiro") or string.find(n, "dinh") then
                    print("Dinheiro Atual:", s.Value)
                end
            end
        end
    end
end)
