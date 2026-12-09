--[[ Sintonia RP - Loja de Natal | dump + auto compra
     1) Abra a Loja de Natal no mapa
     2) Execute este script com o console (F9) aberto
     3) Veja a lista de botoes e confirme o CONFIG.alvo
]]

local CONFIG = {
    alvo = "natalina",     -- trecho do texto/name do item (HK Natalina)
    modo = "mouse",        -- "mouse" = clique real | "remote" = dispara Click
    intervalo = 0.25,      -- pausa entre cliques
    maxTentativas = 100,
}

local Players = game:GetService("Players")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local alvoLower = CONFIG.alvo:lower()

local function acharLabel()
    for _, d in ipairs(PG:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible and d.Text:upper():find("LOJA DE NATAL") then
            return d
        end
    end
end

local function acharContainer()
    local lb = acharLabel()
    if not lb then return nil end
    local c = lb.Parent
    for _ = 1, 5 do
        if not c or c == PG then break end
        if c:FindFirstChildWhichIsA("TextButton", true) then return c end
        c = c.Parent
    end
    return nil
end

local function listarBotoes(c)
    print("=== BOTOES ENCONTRADOS ===")
    for _, b in ipairs(c:GetDescendants()) do
        if b:IsA("TextButton") and b.Visible then
            local extra = {}
            if b.Parent then
                for _, d in ipairs(b.Parent:GetDescendants()) do
                    if d:IsA("TextLabel") then table.insert(extra, d.Text) end
                end
            end
            print(("Path: %s | Text: %q | Perto: %s")
                :format(b:GetFullName(), b.Text, table.concat(extra, " / ")))
        end
    end
    print("=== fim ===")
end

local function textoDe(b)
    local t = { b.Name, b.Text }
    if b.Parent then
        for _, d in ipairs(b.Parent:GetDescendants()) do
            if d:IsA("TextLabel") then table.insert(t, d.Text) end
        end
    end
    return table.concat(t, " "):lower()
end

local function acharAlvo()
    local c = acharContainer()
    if not c then return nil end
    for _, b in ipairs(c:GetDescendants()) do
        if b:IsA("TextButton") and b.Visible and textoDe(b):find(alvoLower, 1, true) then
            return b
        end
    end
end

local function clicar(b)
    if CONFIG.modo == "remote" then
        local ok = pcall(function()
            for _, s in ipairs(getconnections(b.MouseButton1Click)) do
                if s.Fire then s:Fire() end
            end
        end)
        if ok then return end
    end
    local p = b.AbsolutePosition + (b.AbsoluteSize / 2)
    pcall(function()
        VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1)
    end)
end

-- 1) dump
task.spawn(function()
    task.wait(0.5)
    local c = acharContainer()
    if not c then
        warn("[X] Loja nao aberta. Abra a Loja de Natal e rode de novo.")
        return
    end
    listarBotoes(c)

    -- 2) loop de compra
    print(("[*] Procurando '%s'..."):format(CONFIG.alvo))
    local feitos = 0
    while feitos < CONFIG.maxTentativas do
        local b = acharAlvo()
        if b then
            feitos += 1
            print(("[%d] clicando: %s"):format(feitos, b.Name))
            clicar(b)
            task.wait(CONFIG.intervalo)
            if pcall(textoDe, b) and textoDe(b):find("comprada") then
                print("[!] Item marcado como COMPRADA. Parando.")
                break
            end
        else
            print("[.] item nao achado (a loja ainda esta aberta?)")
            task.wait(0.6)
        end
    end
    print("[*] Fim.")
end)
