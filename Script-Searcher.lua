-- Script Searcher
--[[
    THIS SCRIPT WAS MADE BY JLua In Scriptblox, Removing This Tab Will Get Your Script Site In Any ScriptHub Site Removed Immediately

    If Your A Staff Or Paid Reviewer In Any Of The ScriptHub Site Please Look For The Code ,If The Info Tab Is Removed Don't Accept The Script!
    (The tab is the "Credits" tab - search this file for "Credits tab")
]]
-- Search ScriptBlox / RScripts / RoScripts / RobloxScripts / GitHub (Lua repos), or paste a link.
-- Browse details, view code, copy raw links, Execute or Copy.
-- Code viewer: syntax colours + line numbers, paged so whole files open (GitHub Lua files, links, saved files). Link tab opens any language
-- (Lua, HTML, CSS, Java, JS, JSON, Python, C-family ... ) and Save keeps the right file extension.
-- Extras: safety scan before running, favorites, search history, saved files, sort filters, Run box, resizable window.

if getgenv and getgenv().ScriptSearcher and getgenv().ScriptSearcher.Unload then
    pcall(getgenv().ScriptSearcher.Unload)
end
if not game:IsLoaded() then game.Loaded:Wait() end

local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")

local requestFn = (syn and syn.request) or request or http_request or (http and http.request)

-- optional API keys (only raise rate limits). Set getgenv().ScriptSearcherKeys = { roscripts = "...", github = "..." }
-- or use the gear button; keys are saved in workspace/ScriptSearcher/keys.json
local KEYS = { roscripts = "", github = "" }
do
    local pre = getgenv and getgenv().ScriptSearcherKeys
    if type(pre) == "table" then for k, v in pairs(pre) do KEYS[k] = tostring(v) end end
    pcall(function()
        if isfile and readfile and isfile("ScriptSearcher/keys.json") then
            local t = HttpService:JSONDecode(readfile("ScriptSearcher/keys.json"))
            for k, v in pairs(t) do if KEYS[k] == nil or KEYS[k] == "" then KEYS[k] = tostring(v) end end
        end
    end)
end
local function saveKeys()
    pcall(function()
        if writefile then
            if makefolder and not (isfolder and isfolder("ScriptSearcher")) then makefolder("ScriptSearcher") end
            writefile("ScriptSearcher/keys.json", HttpService:JSONEncode(KEYS))
        end
    end)
end

-- ===== theme =====
-- ===== saved data: favorites, search history, preferences (workspace/ScriptSearcher/data.json) =====
local DATA = { favs = {}, history = {}, safety = true }
local DATA_FILE = "ScriptSearcher/data.json"
local SAVE_DIR = "ScriptSearcher/saved"
local function ensureFolder(p)
    pcall(function() if makefolder and not (isfolder and isfolder(p)) then makefolder(p) end end)
end
pcall(function()
    if isfile and readfile and isfile(DATA_FILE) then
        local t = HttpService:JSONDecode(readfile(DATA_FILE))
        if type(t) == "table" then
            if type(t.favs) == "table" then DATA.favs = t.favs end
            if type(t.history) == "table" then DATA.history = t.history end
            if t.safety ~= nil then DATA.safety = t.safety ~= false end
        end
    end
end)
local function saveData()
    pcall(function()
        if writefile then ensureFolder("ScriptSearcher") writefile(DATA_FILE, HttpService:JSONEncode(DATA)) end
    end)
end
local SLIM = { "src", "id", "title", "game", "views", "forks", "key", "verified", "raw", "image", "desc", "blurb", "features",
    "page", "created", "branch", "license", "likes", "dislikes", "patched" }
local function slim(d)
    local t = {}
    for _, k in ipairs(SLIM) do if d[k] ~= nil then t[k] = d[k] end end
    return t
end
local function favKey(d) return tostring(d.src) .. "|" .. tostring(d.id) end
local function favIndex(d)
    for i, f in ipairs(DATA.favs) do if favKey(f) == favKey(d) then return i end end
    return nil
end
local function isFav(d) return favIndex(d) ~= nil end
local function toggleFav(d)
    local i = favIndex(d)
    if i then table.remove(DATA.favs, i) else table.insert(DATA.favs, 1, slim(d)) end
    saveData()
    return i == nil
end
local function addHistory(src, q)
    if not q or q == "" then return end
    for i = #DATA.history, 1, -1 do
        local h = DATA.history[i]
        if h.src == src and h.q == q then table.remove(DATA.history, i) end
    end
    table.insert(DATA.history, 1, { src = src, q = q })
    while #DATA.history > 12 do table.remove(DATA.history) end
    saveData()
end

local C = {
    bg = Color3.fromRGB(12, 28, 19), panel = Color3.fromRGB(19, 38, 27), raised = Color3.fromRGB(28, 50, 37),
    line = Color3.fromRGB(33, 64, 46), accent = Color3.fromRGB(255, 59, 82), text = Color3.fromRGB(255, 247, 240),
    dim = Color3.fromRGB(128, 158, 140), good = Color3.fromRGB(47, 210, 122), warn = Color3.fromRGB(255, 184, 77),
    blue = Color3.fromRGB(96, 165, 250),
}
local FONT = Font.fromEnum(Enum.Font.Code)
local TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled or (getgenv and getgenv().ScriptSearcherMobile == true)
local camVp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(800, 600)
local SHORT = camVp.Y < 480        -- phone held sideways: shrink things so everything fits
local BH = TOUCH and (SHORT and 38 or 44) or 32   -- button height (38-44px = comfortable touch target)
local CH = TOUCH and (SHORT and 32 or 38) or 26   -- chip height
local HH = TOUCH and (SHORT and 38 or 46) or 36   -- header height
local TS = TOUCH and 14 or 12      -- button text size
local IS = TOUCH and 20 or 16      -- icon size

-- ===== ui helpers =====
local function new(class, props, parent)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function label(parent, text, size, color, props)
    local p = {
        BackgroundTransparency = 1, Text = text, TextSize = size or 12, TextColor3 = color or C.text, FontFace = FONT,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
    }
    for k, v in pairs(props or {}) do p[k] = v end
    return new("TextLabel", p, parent)
end
local function stroke(o, color)
    return new("UIStroke", { Color = color or C.line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function pad(o, l, t, r, b)
    return new("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }, o)
end
local function vlist(o, gap)
    return new("UIListLayout", { Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder }, o)
end
local function wrap(o, gap)
    return new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, gap or 5), SortOrder = Enum.SortOrder.LayoutOrder }, o)
end
local isPressInput
-- ===== Lucide icons =====
local Lucide, lucideReady, iconQueue = nil, false, {}
local function applyIcon(img, name)
    if not Lucide then return end
    local ok, a = pcall(function() return Lucide.GetAsset(name) end)
    if ok and type(a) == "table" and a.Url then
        img.Image = a.Url
        img.ImageRectSize = a.ImageRectSize
        img.ImageRectOffset = a.ImageRectOffset
    end
end
local function icon(parent, name, size, color, props)
    local img = new("ImageLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(size or IS, size or IS),
        ImageColor3 = color or C.text, ScaleType = Enum.ScaleType.Fit,
    }, parent)
    for k, v in pairs(props or {}) do img[k] = v end
    if lucideReady then applyIcon(img, name) else iconQueue[#iconQueue + 1] = { img, name } end
    return img
end
task.spawn(function()
    if not (getgenv and getgenv().ScriptSearcherNoLucide) then
        local ok, lib = pcall(function()
            return loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"))()
        end)
        if ok and type(lib) == "table" and lib.GetAsset then Lucide = lib end
    end
    lucideReady = true
    for _, e in ipairs(iconQueue) do if e[1].Parent then applyIcon(e[1], e[2]) end end
    iconQueue = {}
end)

-- button with optional Lucide icon (props.icon). Text may be "" for icon-only buttons.
local btnIcon = setmetatable({}, { __mode = "k" })   -- Instances cannot hold custom fields
local function setBtnColor(b, color)
    b.TextColor3 = color
    if btnIcon[b] then btnIcon[b].ImageColor3 = color end
end
local function button(parent, text, props)
    props = props or {}
    local accent = props.accent
    local fg = accent and C.bg or C.text
    local b = new("TextButton", {
        AutoButtonColor = false, Text = text, FontFace = FONT, TextSize = props.textSize or TS,
        TextColor3 = fg, BackgroundColor3 = accent and C.accent or C.raised,
        Size = props.size or UDim2.fromOffset(TOUCH and 104 or 84, BH), LayoutOrder = props.order or 0,
    }, parent)
    stroke(b, accent and C.accent or C.line)
    if props.icon then
        if text == "" then
            btnIcon[b] = icon(b, props.icon, props.iconSize or IS, fg, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
        else
            local gap = 6
            pad(b, (props.iconSize or IS) + gap + 6, 0, 6, 0)
            btnIcon[b] = icon(b, props.icon, props.iconSize or IS, fg, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -((props.iconSize or IS) + gap), 0.5, 0) })
        end
    end
    -- press feedback (touch has no hover)
    b:SetAttribute("baseT", 0)
    b.InputBegan:Connect(function(i) if isPressInput and isPressInput(i) then b.BackgroundTransparency = 0.3 end end)
    b.InputEnded:Connect(function() b.BackgroundTransparency = b:GetAttribute("baseT") or 0 end)
    return b
end
local function badge(parent, text, color, order)
    local f = new("Frame", { BackgroundColor3 = color, BackgroundTransparency = 0.85, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), LayoutOrder = order or 0 }, parent)
    stroke(f, color)
    pad(f, 6, 0, 6, 0)
    label(f, text, 10, color, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18) })
    return f
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
isPressInput = isPress
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

-- ===== gui root =====
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local gui = new("ScreenGui", { Name = "ScriptSearcher", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999, IgnoreGuiInset = true })
if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
gui.Parent = parentGui

local api = { Unload = function() pcall(function() gui:Destroy() end) end }
if getgenv then getgenv().ScriptSearcher = api end

local function notify(msg)
    local t = label(gui, tostring(msg), TS, C.text, {
        BackgroundTransparency = 0, BackgroundColor3 = C.panel, AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -20), Size = UDim2.fromOffset(0, TOUCH and 38 or 28), AutomaticSize = Enum.AutomaticSize.X,
        ZIndex = 500, TextXAlignment = Enum.TextXAlignment.Center,
    })
    stroke(t, C.accent) pad(t, 10, 0, 10, 0)
    task.delay(2.5, function() t:Destroy() end)
end

-- ===== http =====
local function httpGet(url, headers)
    if requestFn then
        local ok, res = pcall(requestFn, { Url = url, Method = "GET", Headers = headers or { Accept = "application/json" } })
        if ok and type(res) == "table" then
            local code = res.StatusCode or 0
            if code >= 200 and code < 300 then return res.Body or "", code end
            return nil, code
        end
    end
    local ok2, body = pcall(function() return game:HttpGet(url) end)
    if ok2 and type(body) == "string" then return body, 200 end
    return nil, 0
end
local function jget(url, headers)
    local body, code = httpGet(url, headers)
    if not body then return nil, "HTTP " .. tostring(code) end
    local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(d) ~= "table" then return nil, "blocked or invalid response" end
    return d
end
local function enc(s) return HttpService:UrlEncode(tostring(s)) end

-- ===== script sources =====
local SRC_NAME = { all = "All sources", sb = "ScriptBlox", rs = "RScripts", rx = "RoScripts", rb = "RobloxScripts", gh = "GitHub", lk = "Link", fav = "Favorites", files = "Saved files", run = "Run box", file = "Saved file", cr = "Credits" }
local SRC_ORDER = { "all", "sb", "rs", "rx", "rb", "gh", "lk", "fav", "files", "run", "cr" }

local function sortResults(list, mode)
    if mode == "views" then table.sort(list, function(a, b) return (a.views or 0) > (b.views or 0) end)
    elseif mode == "new" then table.sort(list, function(a, b) return tostring(a.created or "") > tostring(b.created or "") end) end
end

local function absUrl(base, u)
    if type(u) ~= "string" or u == "" then return nil end
    if u:find("^https?://") then return u end
    if u:sub(1, 1) ~= "/" then u = "/" .. u end
    return base .. u
end

local function mapSB(s)
    return {
        src = "sb", id = tostring(s.slug or s._id or ""), title = tostring(s.title or "Untitled"),
        game = (type(s.game) == "table" and s.game.name) or (s.isUniversal and "Universal") or "Unknown",
        views = tonumber(s.views) or 0, key = s.key == true, verified = s.verified == true,
        code = (type(s.script) == "string" and s.script ~= "") and s.script or nil,
        image = absUrl("https://scriptblox.com", (type(s.game) == "table" and s.game.imageUrl) or s.image),
        desc = type(s.description) == "string" and s.description or nil,
        features = type(s.features) == "string" and s.features or nil,
        patched = s.isPatched == true, likes = tonumber(s.likeCount), dislikes = tonumber(s.dislikeCount),
        created = type(s.createdAt) == "string" and s.createdAt:sub(1, 10) or nil,
    }
end
local function mapRS(s)
    local raw = type(s.rawScript) == "string" and s.rawScript ~= "" and s.rawScript or nil
    return {
        src = "rs", id = tostring(s._id or ""), title = tostring(s.title or "Untitled"),
        game = (type(s.game) == "table" and s.game.title) or "Unknown", views = tonumber(s.views) or 0,
        key = s.keySystem == true, verified = type(s.user) == "table" and s.user.verified == true, raw = raw,
        image = absUrl("https://rscripts.net", s.image or s.thumbnail),
        desc = type(s.description) == "string" and s.description or nil,
        features = type(s.features) == "string" and s.features or nil,
        likes = tonumber(s.likes), created = type(s.createdAt) == "string" and s.createdAt:sub(1, 10) or nil,
    }
end

local function sbQuery(q, page, f)
    local params = "page=" .. page .. "&max=20&mode=free"
    if f.sortBy == "views" then params = params .. "&sortBy=views&order=desc" elseif f.sortBy == "new" then params = params .. "&sortBy=createdAt&order=desc" end
    if f.key ~= nil then params = params .. "&key=" .. (f.key and 1 or 0) end
    if f.verified then params = params .. "&verified=1" end
    local url
    if q ~= "" then url = "https://scriptblox.com/api/script/search?q=" .. enc(q) .. "&" .. params
    else url = "https://scriptblox.com/api/script/fetch?" .. params end
    local d, err = jget(url)
    if not d then return nil, err end
    local res = d.result or d
    local list = type(res.scripts) == "table" and res.scripts or {}
    local out = {}
    for _, s in ipairs(list) do if type(s) == "table" and not (f.hidePatched ~= false and s.isPatched) then out[#out + 1] = mapSB(s) end end
    sortResults(out, f.sortBy)
    return out, #list >= 20
end

local RS_BASES = { "https://rscripts.net/api/v2/scripts", "https://api.rscripts.net/v1/scripts" }
local function rsQuery(q, page, f)
    local params = "page=" .. page .. "&orderBy=date&sort=desc&notPaid=true" .. (f.hidePatched ~= false and "&unpatched=true" or "")
    if q ~= "" then params = params .. "&q=" .. enc(q) end
    if f.key == false then params = params .. "&noKeySystem=true" end
    if f.verified then params = params .. "&verifiedOnly=true" end
    local d, err
    for _, base in ipairs(RS_BASES) do
        d, err = jget(base .. "?" .. params)
        if d then break end
    end
    if not d then return nil, "RScripts unavailable (" .. tostring(err) .. ")" end
    local list = d.scripts or d.data or d.result
    if type(list) ~= "table" then list = {} end
    local out = {}
    for _, s in ipairs(list) do
        if type(s) == "table" then
            local m = mapRS(s)
            if not (f.key == true and not m.key) then out[#out + 1] = m end
        end
    end
    local more = type(d.info) == "table" and tonumber(d.info.maxPages) ~= nil and page < tonumber(d.info.maxPages)
    sortResults(out, f.sortBy)
    return out, more
end

-- RoScripts (api.roscripts.io) - open API, every script has a ready loadstring URL
local function mapRX(s)
    local g = type(s.game) == "table" and s.game or {}
    local slug = tostring(s.slug or s.id or "")
    return {
        src = "rx", id = slug, title = tostring(s.title or "Untitled"),
        game = g.name or "Unknown", views = tonumber(s.views) or 0, key = s.key == true, verified = s.verified == true,
        raw = type(s.loadstring) == "string" and s.loadstring ~= "" and s.loadstring or nil,
        image = absUrl("https://roscripts.io", g.image), created = type(s.updatedAt) == "string" and s.updatedAt:sub(1, 10) or nil,
        page = slug ~= "" and ("https://roscripts.io/s/" .. slug) or nil, detailed = true,
    }
end
local function rxHeaders()
    local h = { Accept = "application/json" }
    if KEYS.roscripts ~= "" then h.Authorization = "Bearer " .. KEYS.roscripts end
    return h
end
local function rxQuery(q, page, f)
    local maxN = KEYS.roscripts ~= "" and 50 or 20
    local url
    if f.trending then
        url = "https://api.roscripts.io/v1/scripts/trending?max=" .. maxN .. (f.placeId and ("&placeId=" .. f.placeId) or "")
    else
        url = "https://api.roscripts.io/v1/scripts?max=" .. maxN .. "&page=" .. page
        if q ~= "" then url = url .. "&q=" .. enc(q) else url = url .. "&sortBy=updatedAt&order=desc" end
        if f.placeId then url = url .. "&placeId=" .. f.placeId end
        if f.key ~= nil then url = url .. "&key=" .. (f.key and 1 or 0) end
        if f.verified then url = url .. "&verified=1" end
    end
    local d, err = jget(url, rxHeaders())
    if not d then return nil, "RoScripts unavailable (" .. tostring(err) .. ")" end
    local res = type(d.result) == "table" and d.result or d
    local list = type(res.scripts) == "table" and res.scripts or {}
    local out = {}
    for _, sc in ipairs(list) do
        if type(sc) == "table" then
            local m = mapRX(sc)
            local skip = (f.key == true and not m.key) or (f.key == false and m.key) or (f.verified and not m.verified)
            if not skip then out[#out + 1] = m end
        end
    end
    sortResults(out, f.sortBy)
    if f.trending then return out, false end
    local more = (res.nextPage ~= nil and res.nextPage ~= false) or (tonumber(res.totalPages) ~= nil and page < tonumber(res.totalPages))
    return out, more == true
end

-- RobloxScripts.com (robloxscripts.com/api/v1) - open API, no key, ~60 requests/min
local function mapRB(s)
    local g = type(s.game) == "table" and s.game or {}
    local slug = tostring(s.slug or s.id or "")
    local raw = type(s.rawScriptUrl) == "string" and s.rawScriptUrl ~= "" and s.rawScriptUrl or ("https://robloxscripts.com/raw/" .. slug .. "?src=api")
    return {
        src = "rb", id = slug, title = tostring(s.title or "Untitled"), game = g.name or "Unknown", views = tonumber(s.views) or 0,
        key = s.keySystem == true or s.access == "key", verified = s.verified == true,
        raw = raw, image = absUrl("https://robloxscripts.com", s.image or g.iconUrl),
        desc = type(s.excerpt) == "string" and s.excerpt or (type(s.description) == "string" and s.description or nil),
        created = type(s.createdAt) == "string" and s.createdAt:sub(1, 10) or nil, detailed = true,
    }
end
local function rbQuery(q, page, f)
    local params = "limit=20&page=" .. page
    if q ~= "" then params = params .. "&q=" .. enc(q) end
    local d, err = jget("https://robloxscripts.com/api/v1/scripts?" .. params)
    if not d then return nil, "RobloxScripts unavailable (" .. tostring(err) .. ")" end
    local list = d.data or d.scripts or d.result
    if type(list) ~= "table" then list = {} end
    local out = {}
    for _, s in ipairs(list) do
        if type(s) == "table" then
            local m = mapRB(s)
            local skip = (f.key == true and not m.key) or (f.key == false and m.key) or (f.verified and not m.verified)
            if not skip then out[#out + 1] = m end
        end
    end
    local meta = type(d.meta) == "table" and d.meta or {}
    local more = #list >= 20
    if tonumber(meta.totalPages) then more = page < tonumber(meta.totalPages) end
    sortResults(out, f.sortBy)
    return out, more
end
-- GitHub: repositories whose language is Lua (api.github.com/search/repositories)
local function ghHeaders(raw)
    local h = { Accept = raw and "application/vnd.github.raw+json" or "application/vnd.github+json", ["X-GitHub-Api-Version"] = "2022-11-28" }
    if KEYS.github ~= "" then h.Authorization = "Bearer " .. KEYS.github end
    return h
end
local function ghRaw(d, path)
    local ep = path:gsub("[^%w%-%._~/]", function(c) return string.format("%%%02X", c:byte()) end)
    return "https://raw.githubusercontent.com/" .. d.id .. "/" .. d.branch .. "/" .. ep
end
local function mapGH(r)
    local o = type(r.owner) == "table" and r.owner or {}
    local topics = type(r.topics) == "table" and r.topics or {}
    local blurb = type(r.description) == "string" and r.description or ""
    local lic = type(r.license) == "table" and r.license.spdx_id or nil
    return {
        src = "gh", id = tostring(r.full_name or ""), title = tostring(r.name or r.full_name or "repo"), game = tostring(o.login or ""),
        views = tonumber(r.stargazers_count) or 0, forks = tonumber(r.forks_count) or 0, key = false, verified = false,
        blurb = blurb, desc = blurb .. (#topics > 0 and ("\n\nTopics: " .. table.concat(topics, ", ")) or ""),
        image = o.avatar_url, created = type(r.pushed_at) == "string" and r.pushed_at:sub(1, 10) or nil,
        branch = tostring(r.default_branch or "main"), page = r.html_url, license = (lic ~= "NOASSERTION") and lic or nil,
        detailed = false,
    }
end
local function ghQuery(q, page, f)
    local term = q ~= "" and (q .. " ") or ""
    local sort = f.sort == "updated" and "updated" or "stars"
    local url = "https://api.github.com/search/repositories?q=" .. enc(term .. "language:Lua") .. "&sort=" .. sort ..
        "&order=desc&per_page=20&page=" .. page
    local d, err = jget(url, ghHeaders())
    if not d then
        local e = tostring(err)
        if e:find("403") or e:find("429") then return nil, "GitHub rate limit reached - wait a minute or add a token (gear button)" end
        return nil, "GitHub unavailable (" .. e .. ")"
    end
    local out = {}
    for _, r in ipairs(type(d.items) == "table" and d.items or {}) do
        if type(r) == "table" and r.full_name then out[#out + 1] = mapGH(r) end
    end
    local total = math.min(tonumber(d.total_count) or 0, 1000)   -- GitHub only returns the first 1000 results
    return out, page * 20 < total
end

-- ===== Languages: detection + syntax colours (used by the code viewer, the Link tab and Save) =====
-- Fully coloured: Lua, HTML, CSS, Java. Also coloured: JavaScript, TypeScript, JSON, C, C++, C#, Go, Rust, PHP, Python, Ruby, shell, YAML, SQL, XML, Markdown.
api.Lang = (function()
    local M = {}
    local COM, STR, NUM, KWC, FUN, TYP, ATT, PUN, DOC = "#6f8f7b", "#f5c26b", "#79c0ff", "#ff7b8c", "#56d4a0", "#d2a8ff", "#56d4a0", "#8aa597", "#8aa597"

    local function esc(s)
        return (s:gsub("[&<>\"']", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }))
    end
    local function set(s) local t = {} for w in s:gmatch("[%w_]+") do t[w] = true end return t end
    local function plus(base, s) local t = {} for k in pairs(base) do t[k] = true end for w in s:gmatch("[%w_]+") do t[w] = true end return t end

    -- cm = how a "saved from" header comment is written for that language (nil = no header, e.g. HTML must start with its doctype)
    local INFO = {
        lua  = { name = "Lua",        ext = "lua",  fam = "lua", run = true, cm = { "-- ", "" } },
        html = { name = "HTML",       ext = "html", fam = "markup" },
        css  = { name = "CSS",        ext = "css",  fam = "css", cm = { "/* ", " */" } },
        java = { name = "Java",       ext = "java", fam = "c", cm = { "// ", "" } },
        js   = { name = "JavaScript", ext = "js",   fam = "c", cm = { "// ", "" } },
        ts   = { name = "TypeScript", ext = "ts",   fam = "c", cm = { "// ", "" } },
        json = { name = "JSON",       ext = "json", fam = "c" },
        c    = { name = "C",          ext = "c",    fam = "c", cm = { "// ", "" } },
        cpp  = { name = "C++",        ext = "cpp",  fam = "c", cm = { "// ", "" } },
        cs   = { name = "C#",         ext = "cs",   fam = "c", cm = { "// ", "" } },
        go   = { name = "Go",         ext = "go",   fam = "c", cm = { "// ", "" } },
        rs   = { name = "Rust",       ext = "rs",   fam = "c", cm = { "// ", "" } },
        php  = { name = "PHP",        ext = "php",  fam = "c" },
        py   = { name = "Python",     ext = "py",   fam = "c", cm = { "# ", "" } },
        rb   = { name = "Ruby",       ext = "rb",   fam = "c", cm = { "# ", "" } },
        sh   = { name = "Shell",      ext = "sh",   fam = "c" },
        yaml = { name = "YAML",       ext = "yml",  fam = "c", cm = { "# ", "" } },
        sql  = { name = "SQL",        ext = "sql",  fam = "c", cm = { "-- ", "" } },
        xml  = { name = "XML",        ext = "xml",  fam = "markup" },
        md   = { name = "Markdown",   ext = "md",   fam = "md" },
        text = { name = "Text",       ext = "txt",  fam = "plain", run = true },
    }
    M.info = INFO
    local EXT = {
        lua = "lua", luau = "lua", html = "html", htm = "html", xhtml = "html", css = "css", scss = "css", java = "java",
        js = "js", mjs = "js", jsx = "js", ts = "ts", tsx = "ts", json = "json", c = "c", h = "c", cpp = "cpp", cc = "cpp", hpp = "cpp",
        cs = "cs", go = "go", rs = "rs", php = "php", py = "py", rb = "rb", sh = "sh", bash = "sh", yml = "yaml", yaml = "yaml",
        sql = "sql", xml = "xml", svg = "xml", md = "md", txt = "text",
    }

    local KW = {}
    KW.java = set("abstract assert boolean break byte case catch char class const continue default do double else enum extends final finally float for goto if implements import instanceof int interface long native new package private protected public return short static strictfp super switch synchronized this throw throws transient try void volatile while var record true false null")
    KW.js = set("async await break case catch class const continue debugger default delete do else export extends finally for function if import in instanceof let new of return static super switch this throw try typeof var void while with yield true false null undefined")
    KW.ts = plus(KW.js, "interface type enum implements namespace declare readonly private public protected abstract as is keyof string number boolean any unknown never")
    KW.json = set("true false null")
    KW.c = set("auto break case char const continue default do double else enum extern float for goto if inline int long register return short signed sizeof static struct switch typedef union unsigned void volatile while NULL true false")
    KW.cpp = plus(KW.c, "class namespace template typename public private protected virtual new delete this using try catch throw nullptr bool operator friend")
    KW.cs = set("abstract as base bool break byte case catch char checked class const continue decimal default delegate do double else enum event explicit extern false finally fixed float for foreach goto if implicit in int interface internal is lock long namespace new null object operator out override params private protected public readonly ref return sbyte sealed short sizeof static string struct switch this throw true try typeof uint ulong unchecked unsafe ushort using var virtual void volatile while async await")
    KW.go = set("break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var true false nil")
    KW.rs = set("as async await break const continue crate dyn else enum extern false fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait true type unsafe use where while")
    KW.php = set("abstract and array as break case catch class clone const continue declare default do echo else elseif empty extends final finally for foreach function global if implements include instanceof interface isset namespace new null or print private protected public require return static switch this throw trait try unset use var while true false")
    KW.py = set("and as assert async await break class continue def del elif else except finally for from global if import in is lambda None nonlocal not or pass raise return try while with yield True False self")
    KW.rb = set("alias and begin break case class def defined do else elsif end ensure false for if in module next nil not or redo rescue retry return self super then true undef unless until when while yield")
    KW.sh = set("if then else elif fi for while do done case esac function in echo export local return exit cd")
    KW.yaml = set("true false null yes no")
    KW.sql = set("select from where insert into values update set delete create table drop alter add join left right inner outer on group by order having limit offset and or not null as distinct union all primary key foreign references index view like in between is exists case when then else end count sum avg min max")

    -- settings for the generic (C-like / hash-comment) colouring
    local CFG = {
        java = { kw = KW.java, lc = { "//" }, bc = true, q = "\"'", tq = '"""', ann = true, types = true },
        js   = { kw = KW.js,   lc = { "//" }, bc = true, q = "\"'`", types = true },
        ts   = { kw = KW.ts,   lc = { "//" }, bc = true, q = "\"'`", types = true },
        json = { kw = KW.json, lc = {}, bc = false, q = "\"", keys = true },
        c    = { kw = KW.c,    lc = { "//" }, bc = true, q = "\"'", pp = true },
        cpp  = { kw = KW.cpp,  lc = { "//" }, bc = true, q = "\"'", pp = true },
        cs   = { kw = KW.cs,   lc = { "//" }, bc = true, q = "\"'", pp = true, types = true },
        go   = { kw = KW.go,   lc = { "//" }, bc = true, q = "\"'`" },
        rs   = { kw = KW.rs,   lc = { "//" }, bc = true, q = "\"", types = true },
        php  = { kw = KW.php,  lc = { "//", "#" }, bc = true, q = "\"'" },
        py   = { kw = KW.py,   lc = { "#" }, bc = false, q = "\"'", tq = '"""' },
        rb   = { kw = KW.rb,   lc = { "#" }, bc = false, q = "\"'" },
        sh   = { kw = KW.sh,   lc = { "#" }, bc = false, q = "\"'" },
        yaml = { kw = KW.yaml, lc = { "#" }, bc = false, q = "\"'" },
        sql  = { kw = KW.sql,  lc = { "--" }, bc = true, q = "'\"", ci = true },
    }

    local LKW = set("and break do else elseif end for function goto if in local not or repeat return then until while continue")
    local LCONST = set("true false nil")
    local LBI = set("print warn error assert pcall xpcall select type typeof tostring tonumber pairs ipairs next require loadstring tick time wait spawn delay game workspace script shared math string table os task coroutine debug utf8 bit32 Instance Vector2 Vector3 CFrame Color3 UDim UDim2 Enum Ray Random TweenInfo BrickColor getgenv getrenv getfenv setfenv setmetatable getmetatable rawget rawset rawequal rawlen unpack self Players")

    -- output builder for one line: plain text is buffered, coloured pieces become <font> tags (RichText)
    local function newOut()
        local o, plain = {}, {}
        local function flush()
            if #plain > 0 then o[#o + 1] = esc(table.concat(plain)) plain = {} end
        end
        return {
            add = function(s) plain[#plain + 1] = s end,
            col = function(c, s) flush() o[#o + 1] = '<font color="' .. c .. '">' .. esc(s) .. "</font>" end,
            raw = function(s) flush() o[#o + 1] = s end,
            done = function() flush() return table.concat(o) end,
        }
    end

    local function isLc(line, i, lc)
        for _, p in ipairs(lc) do
            if line:sub(i, i + #p - 1) == p then return true end
        end
        return false
    end

    -- ---- Lua / Luau ----
    local function hlLua(line, S)
        local o = newOut()
        local i, n = 1, #line
        if S.long then
            local close = "]" .. string.rep("=", S.long.level) .. "]"
            local e = line:find(close, 1, true)
            if not e then o.col(S.long.col, line) return o.done() end
            o.col(S.long.col, line:sub(1, e + #close - 1))
            i = e + #close
            S.long = nil
        end
        while i <= n do
            local c = line:sub(i, i)
            if c == "-" and line:sub(i, i + 1) == "--" then
                local lvl = line:match("^%-%-%[(=*)%[", i)
                if lvl then
                    local close = "]" .. lvl .. "]"
                    local e = line:find(close, i + 4 + #lvl, true)
                    if e then o.col(COM, line:sub(i, e + #close - 1)) i = e + #close
                    else o.col(COM, line:sub(i)) S.long = { level = #lvl, col = COM } i = n + 1 end
                else
                    o.col(COM, line:sub(i)) i = n + 1
                end
            elseif c == '"' or c == "'" or c == "`" then
                local j = i + 1
                while j <= n do
                    local d = line:sub(j, j)
                    if d == "\\" then j = j + 2 elseif d == c then break else j = j + 1 end
                end
                o.col(STR, line:sub(i, math.min(j, n)))
                i = j + 1
            elseif c == "[" and line:match("^%[=*%[", i) then
                local lvl = line:match("^%[(=*)%[", i)
                local close = "]" .. lvl .. "]"
                local e = line:find(close, i + 2 + #lvl, true)
                if e then o.col(STR, line:sub(i, e + #close - 1)) i = e + #close
                else o.col(STR, line:sub(i)) S.long = { level = #lvl, col = STR } i = n + 1 end
            elseif c:match("%d") or (c == "." and line:sub(i + 1, i + 1):match("%d")) then
                local s = line:match("^0[xX][%x_]+", i) or line:match("^0[bB][01_]+", i)
                    or line:match("^%d[%d_]*%.?[%d_]*[eE][%+%-]?%d+", i) or line:match("^%d[%d_]*%.?[%d_]*", i)
                    or line:match("^%.%d+", i) or c
                o.col(NUM, s) i = i + #s
            elseif c:match("[%a_]") then
                local w = line:match("^[%a_][%w_]*", i)
                local nxt = line:match("^%s*(.)", i + #w)
                if LKW[w] then o.col(KWC, w)
                elseif LCONST[w] then o.col(NUM, w)
                elseif LBI[w] then o.col(TYP, w)
                elseif nxt == "(" or nxt == '"' or nxt == "'" then o.col(FUN, w)
                else o.add(w) end
                i = i + #w
            else
                o.add(c) i = i + 1
            end
        end
        return o.done()
    end

    -- ---- generic C-like / hash-comment languages (Java, JS, TS, JSON, C, C++, C#, Go, Rust, PHP, Python, Ruby, shell, YAML, SQL) ----
    local function hlGeneric(line, cfg, S)
        local o = newOut()
        local i, n = 1, #line
        while i <= n do
            if S.bc then
                local e = line:find("*/", i, true)
                if not e then o.col(COM, line:sub(i)) i = n + 1
                else o.col(COM, line:sub(i, e + 1)) i = e + 2 S.bc = false end
            elseif S.tq then
                local e = line:find(S.tq, i, true)
                if not e then o.col(STR, line:sub(i)) i = n + 1
                else o.col(STR, line:sub(i, e + 2)) i = e + 3 S.tq = nil end
            else
                local c = line:sub(i, i)
                if cfg.bc and c == "/" and line:sub(i + 1, i + 1) == "*" then
                    local e = line:find("*/", i + 2, true)
                    if e then o.col(COM, line:sub(i, e + 1)) i = e + 2
                    else o.col(COM, line:sub(i)) S.bc = true i = n + 1 end
                elseif isLc(line, i, cfg.lc) then
                    o.col(COM, line:sub(i)) i = n + 1
                elseif cfg.tq and line:sub(i, i + 2) == cfg.tq then
                    local e = line:find(cfg.tq, i + 3, true)
                    if e then o.col(STR, line:sub(i, e + 2)) i = e + 3
                    else o.col(STR, line:sub(i)) S.tq = cfg.tq i = n + 1 end
                elseif cfg.q:find(c, 1, true) then
                    local j = i + 1
                    while j <= n do
                        local d = line:sub(j, j)
                        if d == "\\" then j = j + 2 elseif d == c then break else j = j + 1 end
                    end
                    local s = line:sub(i, math.min(j, n))
                    if cfg.keys and line:match("^%s*:", j + 1) then o.col(ATT, s) else o.col(STR, s) end
                    i = j + 1
                elseif cfg.pp and c == "#" and line:sub(1, i - 1):match("^%s*$") then
                    local d = line:match("^#%s*[%a_]+", i) or "#"
                    o.col(KWC, d) i = i + #d
                elseif cfg.ann and c == "@" and line:match("^@[%a_]", i) then
                    local w = line:match("^@[%a_][%w_%.]*", i)
                    o.col(TYP, w) i = i + #w
                elseif c:match("%d") then
                    local s = line:match("^0[xX][%x_]+[%a]*", i) or line:match("^%d[%w_]*%.?%d*[%w_]*", i)
                    o.col(NUM, s) i = i + #s
                elseif c:match("[%a_$]") then
                    local w = line:match("^[%a_$][%w_$]*", i)
                    local key = cfg.ci and w:lower() or w
                    local nxt = line:match("^%s*(.)", i + #w)
                    if cfg.kw[key] then o.col(KWC, w)
                    elseif nxt == "(" then o.col(FUN, w)
                    elseif cfg.types and w:match("^%u") then o.col(TYP, w)
                    else o.add(w) end
                    i = i + #w
                else
                    o.add(c) i = i + 1
                end
            end
        end
        return o.done()
    end

    -- ---- CSS ----
    local function hlCss(line, S)
        local o = newOut()
        local i, n = 1, #line
        S.depth = S.depth or 0
        if S.prop == nil then S.prop = true end
        while i <= n do
            if S.bc then
                local e = line:find("*/", i, true)
                if not e then o.col(COM, line:sub(i)) i = n + 1
                else o.col(COM, line:sub(i, e + 1)) i = e + 2 S.bc = false end
            else
                local c = line:sub(i, i)
                if c == "/" and line:sub(i + 1, i + 1) == "*" then
                    local e = line:find("*/", i + 2, true)
                    if e then o.col(COM, line:sub(i, e + 1)) i = e + 2
                    else o.col(COM, line:sub(i)) S.bc = true i = n + 1 end
                elseif c == '"' or c == "'" then
                    local j = i + 1
                    while j <= n do
                        local d = line:sub(j, j)
                        if d == "\\" then j = j + 2 elseif d == c then break else j = j + 1 end
                    end
                    o.col(STR, line:sub(i, math.min(j, n)))
                    i = j + 1
                elseif c == "{" then S.depth = S.depth + 1 S.prop = true o.add(c) i = i + 1
                elseif c == "}" then S.depth = math.max(0, S.depth - 1) S.prop = true o.add(c) i = i + 1
                elseif c == ";" then S.prop = true o.add(c) i = i + 1
                elseif c == "@" then
                    local w = line:match("^@[%w%-]+", i) or "@"
                    o.col(KWC, w) i = i + #w
                elseif S.depth == 0 then
                    local s = line:match("^[^{},/\"'@]+", i)
                    if s then o.col(TYP, s) i = i + #s else o.add(c) i = i + 1 end
                else
                    if c:match("[%d%.%-]") and line:match("^%-?%d*%.?%d+", i) then
                        local num = line:match("^%-?%d*%.?%d+[%a%%]*", i)
                        o.col(NUM, num) i = i + #num
                    elseif c == "#" and line:match("^#%x+", i) then
                        local hx = line:match("^#%x+", i)
                        o.col(NUM, hx) i = i + #hx
                    elseif c == "!" and line:match("^!%s*important", i) then
                        local im = line:match("^!%s*important", i)
                        o.col(KWC, im) i = i + #im
                    elseif c:match("[%a_%-]") then
                        local w = line:match("^[%a_%-][%w_%-]*", i)
                        if S.prop and line:match("^%s*:", i + #w) then o.col(ATT, w) S.prop = false
                        elseif line:sub(i + #w, i + #w) == "(" then o.col(FUN, w)
                        else o.add(w) end
                        i = i + #w
                    else
                        o.add(c) i = i + 1
                    end
                end
            end
        end
        return o.done()
    end

    -- ---- HTML / XML (<style> and <script> contents are coloured as CSS / JavaScript) ----
    local function hlMarkup(line, S)
        local o = newOut()
        local low = line:lower()
        local i, n = 1, #line
        while i <= n do
            if S.com then
                local e = line:find("-->", i, true)
                if not e then o.col(COM, line:sub(i)) i = n + 1
                else o.col(COM, line:sub(i, e + 2)) i = e + 3 S.com = false end
            elseif S.raw then
                local e = low:find("</" .. S.raw, i, true)
                local chunk = line:sub(i, (e or n + 1) - 1)
                if chunk ~= "" then
                    if S.raw == "style" then o.raw(hlCss(chunk, S.sub)) else o.raw(hlGeneric(chunk, CFG.js, S.sub)) end
                end
                if e then S.raw, S.sub = nil, nil i = e else i = n + 1 end
            elseif S.tag then
                if S.q then
                    local e = line:find(S.q, i, true)
                    if not e then o.col(STR, line:sub(i)) i = n + 1
                    else o.col(STR, line:sub(i, e)) i = e + 1 S.q = nil end
                else
                    local c = line:sub(i, i)
                    if c == ">" or line:sub(i, i + 1) == "/>" then
                        local len = (c == ">") and 1 or 2
                        o.col(PUN, line:sub(i, i + len - 1))
                        if len == 1 and not S.closing and (S.tag == "script" or S.tag == "style") then S.raw = S.tag S.sub = {} end
                        S.tag = nil
                        i = i + len
                    elseif c == '"' or c == "'" then
                        local e = line:find(c, i + 1, true)
                        if e then o.col(STR, line:sub(i, e)) i = e + 1
                        else o.col(STR, line:sub(i)) S.q = c i = n + 1 end
                    elseif c:match("[%w_:@%.%-%%]") then
                        local w = line:match("^[%w_:@%.%-%%]+", i)
                        o.col(ATT, w) i = i + #w
                    else
                        o.add(c) i = i + 1
                    end
                end
            else
                local lt = line:find("<", i, true)
                if not lt then
                    o.add(line:sub(i)) i = n + 1
                else
                    if lt > i then o.add(line:sub(i, lt - 1)) end
                    if line:sub(lt, lt + 3) == "<!--" then
                        local e = line:find("-->", lt + 4, true)
                        if e then o.col(COM, line:sub(lt, e + 2)) i = e + 3
                        else o.col(COM, line:sub(lt)) S.com = true i = n + 1 end
                    elseif line:sub(lt, lt + 1) == "<!" or line:sub(lt, lt + 1) == "<?" then
                        local e = line:find(">", lt, true)
                        if e then o.col(DOC, line:sub(lt, e)) i = e + 1
                        else o.col(DOC, line:sub(lt)) i = n + 1 end
                    else
                        local slash, name = line:match("^<(/?)([%a][%w:%-]*)", lt)
                        if name then
                            o.col(PUN, "<" .. slash)
                            o.col(KWC, name)
                            S.tag, S.closing = name:lower(), slash == "/"
                            i = lt + 1 + #slash + #name
                        else
                            o.add("<") i = lt + 1
                        end
                    end
                end
            end
        end
        return o.done()
    end

    -- ---- Markdown (headings, bullets, code fences) ----
    local function hlMd(line, S)
        local o = newOut()
        if line:match("^%s*```") then S.fence = not S.fence o.col(COM, line) return o.done() end
        if S.fence then o.col(STR, line) return o.done() end
        if line:match("^#+%s") then o.col(KWC, line) return o.done() end
        local b, rest = line:match("^(%s*[%-%*%+]%s)(.*)$")
        if b then o.col(NUM, b) o.add(rest) return o.done() end
        o.add(line)
        return o.done()
    end

    -- ---- public API ----
    function M.byName(name)
        local s = tostring(name or ""):lower():gsub("[%?#].*$", "")
        local ext = s:match("%.([%w]+)$")
        return ext and EXT[ext] or nil
    end

    -- guess the language from the text itself (used when the link / file name has no useful extension)
    function M.sniff(code)
        local head = code:sub(1, 4000)
        local lo = head:lower()
        if lo:find("^%s*<!doctype html") or lo:find("<html", 1, true) then return "html" end
        if lo:find("^%s*<%?xml") then return "xml" end
        local score = (head:find("%f[%w]local%s+[%w_]+") and 1 or 0) + (head:find("game:GetService", 1, true) and 2 or 0)
            + (head:find("%f[%w]loadstring") and 2 or 0) + (head:find("%f[%w]then%f[%W]") and 1 or 0) + (head:find("%f[%w]end%f[%W]") and 1 or 0)
        if score >= 2 then return "lua" end
        if head:find("public%s+class%s") or head:find("^%s*package%s+[%w%.]+;") or head:find("import%s+java%.") or head:find("System%.out%.print") then return "java" end
        if head:find("%f[%w]const%s+[%w_]+%s*=") or head:find("%f[%w]function%s+[%w_]+%s*%(.-%)%s*{") then return "js" end
        if head:find("^%s*[%[{]") and head:find('"[^"\n]*"%s*:') then return "json" end
        if head:find("[%w%.#%-][%w%-%.#:, >]*%s*{%s*[%w%-]+%s*:[^;{}]+;") then return "css" end
        if head:find("^def [%w_]+%(.-%):") or head:find("\ndef [%w_]+%(.-%):") then return "py" end
        return nil
    end

    function M.detect(name, code)
        local k = M.byName(name)
        if (k == nil or k == "text") and type(code) == "string" then
            local s = M.sniff(code)
            if s then return s end
        end
        return k or "lua"
    end

    -- language of a result item: links, saved files and GitHub files are detected; script-site results are always Lua
    function M.of(d, code)
        if d and (d.src == "lk" or d.src == "file" or d.src == "gh") then
            return M.detect(d.title or d.id, code)
        end
        return "lua"
    end

    -- can this item be run? (decided from its name only, so it works before the code is downloaded)
    function M.canRun(d)
        local k = (d.src == "lk" or d.src == "file") and M.byName(d.title) or nil
        return k == nil or INFO[k].run == true
    end

    -- label for the small badge on cards
    function M.tag(d)
        if d.src == "file" then return "SAVED" end
        local k = d.src == "lk" and M.byName(d.title) or nil
        return k and INFO[k].name:upper() or "LINK"
    end

    -- returns a function(line) -> rich-text string; it remembers multi-line comments / strings between calls
    function M.newHighlighter(key)
        local info = INFO[key] or INFO.text
        local fam, S = info.fam, {}
        local run
        if fam == "lua" then run = hlLua
        elseif fam == "markup" then run = hlMarkup
        elseif fam == "css" then run = hlCss
        elseif fam == "md" then run = hlMd
        elseif CFG[key] then
            local cfg = CFG[key]
            run = function(l, st) return hlGeneric(l, cfg, st) end
        end
        return function(line)
            if not run then return esc(line) end
            local ok, s = pcall(run, line, S)
            if ok and type(s) == "string" then return s end
            return esc(line)
        end
    end

    return M
end)()

-- Link: paste Pastebin / GitHub / GitLab / Codeberg / Gist / any raw URL (any language)
local function normalizeLink(u)
    u = (u:gsub("^%s+", ""):gsub("%s+$", ""))
    u = (u:gsub("#.*$", ""))
    local pb = u:match("^https?://pastebin%.com/(%w+)$")
    if pb then return "https://pastebin.com/raw/" .. pb end
    local gu, gr, gb, gp = u:match("^https?://github%.com/([^/]+)/([^/]+)/blob/([^/]+)/(.+)$")
    if not gu then gu, gr, gb, gp = u:match("^https?://github%.com/([^/]+)/([^/]+)/raw/([^/]+)/(.+)$") end
    if gu then
        gp = (gp:gsub("%?.*$", ""))
        return "https://raw.githubusercontent.com/" .. gu .. "/" .. gr .. "/" .. gb .. "/" .. gp
    end
    local su, sid = u:match("^https?://gist%.github%.com/([^/]+)/(%w+)$")
    if su then return "https://gist.githubusercontent.com/" .. su .. "/" .. sid .. "/raw" end
    local lp, lb, lf = u:match("^https?://gitlab%.com/(.-)/%-/blob/([^/]+)/(.+)$")
    if lp then return "https://gitlab.com/" .. lp .. "/-/raw/" .. lb .. "/" .. (lf:gsub("%?.*$", "")) end
    local cu, cr, cb, cp = u:match("^https?://codeberg%.org/([^/]+)/([^/]+)/src/branch/([^/]+)/(.+)$")
    if cu then return "https://codeberg.org/" .. cu .. "/" .. cr .. "/raw/branch/" .. cb .. "/" .. (cp:gsub("%?.*$", "")) end
    local bu, br, bb, bp = u:match("^https?://bitbucket%.org/([^/]+)/([^/]+)/src/([^/]+)/(.+)$")
    if bu then return "https://bitbucket.org/" .. bu .. "/" .. br .. "/raw/" .. bb .. "/" .. (bp:gsub("%?.*$", "")) end
    return u
end
local function lkQuery(q)
    if q == "" then return nil, "Paste a link to a script or code file (Lua, HTML, CSS, Java and more - Pastebin, GitHub / GitLab / Codeberg file, Gist or any raw URL) in the box, then press search" end
    if not q:find("^https?://") and q:find("^[%w%-%.]+%.%a%a+/") then q = "https://" .. q end
    if not q:find("^https?://") then return nil, "That doesn't look like a link (it must start with http:// or https://)" end
    if q:find("^https?://github%.com/[^/]+/[^/]+/?$") or q:find("^https?://github%.com/[^/]+/[^/]+/tree/") then
        return nil, "That is a repo page - search it in the GitHub tab, or paste a link to a single file (.../blob/...)"
    end
    local raw = normalizeLink(q)
    local title = (raw:match("([^/]+)$") or raw):gsub("%?.*$", "")
    local k = api.Lang.byName(title)
    return { {
        src = "lk", id = raw, title = title, game = raw:match("^https?://([^/]+)") or "link", views = 0, key = false, verified = false,
        raw = raw, desc = "Loaded from a link (" .. (k and api.Lang.info[k].name or "any language") .. "):\n" .. raw .. "\n\nView it with syntax colours, then Copy or Save it to a file.", page = q, detailed = true,
    } }, false
end

local QUERY = { sb = sbQuery, rs = rsQuery, rx = rxQuery, rb = rbQuery, gh = ghQuery, lk = lkQuery }

-- All sources at once: ScriptBlox + RScripts + RoScripts + RobloxScripts, results interleaved
local ALL_SOURCES = { "sb", "rs", "rx", "rb" }
QUERY.all = function(q, page, f)
    local results, failed, anyMore, pending = {}, {}, false, #ALL_SOURCES
    for i, key in ipairs(ALL_SOURCES) do
        task.spawn(function()
            local ok, out, m = pcall(QUERY[key], q, page, { key = f.key, verified = f.verified, placeId = f.placeId, sortBy = f.sortBy, hidePatched = f.hidePatched })
            if ok and type(out) == "table" then
                results[i] = out
                if m == true then anyMore = true end
            else
                failed[#failed + 1] = SRC_NAME[key]
            end
            pending = pending - 1
        end)
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 25 do task.wait(0.1) end
    local out, idx, progressed = {}, 1, true
    while progressed do
        progressed = false
        for i = 1, #ALL_SOURCES do
            local r = results[i]
            if r and r[idx] then out[#out + 1] = r[idx] progressed = true end
        end
        idx = idx + 1
    end
    if f.sortBy then sortResults(out, f.sortBy) end
    if #out == 0 and #failed > 0 then return nil, "No source responded (" .. table.concat(failed, ", ") .. ")" end
    return out, anyMore
end

local function copyTable(t) local c = {} for k, v in pairs(t) do c[k] = v end return c end
QUERY.fav = function(q)
    local out, ql = {}, (q or ""):lower()
    for _, f in ipairs(DATA.favs) do
        if type(f) == "table" and f.title and (ql == "" or tostring(f.title):lower():find(ql, 1, true) or tostring(f.game or ""):lower():find(ql, 1, true)) then
            out[#out + 1] = copyTable(f)
        end
    end
    if #out == 0 then return nil, (q == "" or q == nil) and "No favorites yet - tap the star on a script to keep it here" or "No favorites match that" end
    return out, false
end
QUERY.files = function(q)
    if not listfiles then return nil, "Your executor has no listfiles, so saved files can't be listed" end
    local ok, paths = pcall(listfiles, SAVE_DIR)
    if not ok or type(paths) ~= "table" then return nil, "No saved scripts yet - use Save file on a script" end
    local out, ql = {}, (q or ""):lower()
    table.sort(paths)
    for _, path in ipairs(paths) do
        local name = tostring(path):match("([^/\\]+)$") or tostring(path)
        local ln = name:lower()
        if api.Lang.byName(name) and (ql == "" or ln:find(ql, 1, true)) then
            out[#out + 1] = { src = "file", id = tostring(path), title = name, game = "Saved on this device", views = 0, key = false, verified = false,
                desc = "Saved file:\n" .. tostring(path), detailed = true }
        end
    end
    if #out == 0 then return nil, "No saved scripts yet - use Save file on a script" end
    return out, false
end

local function getCode(d)
    if d.code and d.code ~= "" then return d.code end
    if d.src == "file" then
        local ok, c = pcall(readfile, d.id)
        if ok and type(c) == "string" then d.code = c return c end
        return nil, "could not read the saved file"
    end
    if d.src == "sb" then
        local j = jget("https://scriptblox.com/api/script/" .. enc(d.id))
        local s = j and (j.script or (j.result and j.result.script))
        if type(s) == "table" and type(s.script) == "string" and s.script ~= "" then d.code = s.script return d.code end
        local body = httpGet("https://scriptblox.com/raw/" .. d.id, {})
        if body and body ~= "" then d.code = body return body end
        return nil, "could not load script"
    end
    if d.src == "rx" or d.src == "rb" or d.src == "lk" then
        if d.raw then
            local body, code = httpGet(d.raw, {})
            if body and body ~= "" then d.code = body return body end
            if code == 402 then return nil, "paid script - source not available" end
            if code == 403 then return nil, "key-system script - get the key on its page" end
            return nil, "could not load script (HTTP " .. tostring(code) .. ")"
        end
        return nil, "could not load script"
    end
    if d.src == "gh" then return nil, "open the repo and pick a Lua file" end
    local raw = d.raw
    if not raw then
        local j = jget("https://rscripts.net/api/v2/script?id=" .. enc(d.id))
        local s = j and (j.script or j.result or j)
        if type(s) == "table" and s._id == nil and type(s[1]) == "table" then s = s[1] end
        if type(s) == "table" and type(s.rawScript) == "string" then raw = s.rawScript end
    end
    if raw and not raw:find("^https?://") then d.code = raw return raw end
    if raw then
        local body = httpGet(raw, {})
        if body and body ~= "" then d.code = body return body end
    end
    return nil, "could not load script"
end
local function copyText(d)
    if (d.src == "rs" or d.src == "rx" or d.src == "rb" or d.src == "lk") and d.raw and d.raw:find("^https?://") then
        if d.src == "lk" and not api.Lang.canRun(d) then return getCode(d) end
        return 'loadstring(game:HttpGet("' .. d.raw .. '"))()'
    end
    return getCode(d)
end
-- ===== Deobfuscator (STATIC ONLY: reads text, never runs the script) =====
api.Deobf = (function()
    local M = {}
    local KW = {}
    for w in ("and break do else elseif end false for function goto if in local nil not or repeat return then true until while"):gmatch("%a+") do KW[w] = true end
    local SYM3 = { ["..."] = true, ["..="] = true, ["//="] = true }
    local SYM2 = { ["=="] = true, ["~="] = true, ["<="] = true, [">="] = true, [".."] = true, ["::"] = true, ["//"] = true, ["->"] = true,
        ["+="] = true, ["-="] = true, ["*="] = true, ["/="] = true, ["%="] = true, ["^="] = true }

    -- ---- lexer: turns text into tokens, joining all tokens gives the exact original text ----
    local function lex(src)
        local toks, n, i, len = {}, 0, 1, #src
        local function push(t, s) n = n + 1 toks[n] = { t = t, s = s } end
        while i <= len do
            local c = src:sub(i, i)
            local a, b = src:find("^[ \t\r\n]+", i)
            if a then push("ws", src:sub(a, b)) i = b + 1
            elseif c == "-" and src:sub(i + 1, i + 1) == "-" then
                local eq = src:match("^%-%-%[(=*)%[", i)
                if eq then
                    local close = "]" .. string.rep("=", #eq) .. "]"
                    local _, e = src:find(close, i, true)
                    e = e or len
                    push("cmt", src:sub(i, e)) i = e + 1
                else
                    local e = src:find("\n", i, true)
                    e = e and e - 1 or len
                    if e > i and src:sub(e, e) == "\r" then e = e - 1 end
                    push("cmt", src:sub(i, e)) i = e + 1
                end
            elseif c == "[" and src:match("^%[=*%[", i) then
                local eq = src:match("^%[(=*)%[", i)
                local close = "]" .. string.rep("=", #eq) .. "]"
                local _, e = src:find(close, i, true)
                e = e or len
                push("lstr", src:sub(i, e)) i = e + 1
            elseif c == '"' or c == "'" then
                local j = i + 1
                while j <= len do
                    local d = src:sub(j, j)
                    if d == "\\" then
                        local e1 = src:sub(j + 1, j + 1)
                        if e1 == "z" then local _, e2 = src:find("^%s*", j + 2) j = e2 + 1
                        elseif e1 == "\r" and src:sub(j + 2, j + 2) == "\n" then j = j + 3
                        else j = j + 2 end
                    elseif d == c then break
                    elseif d == "\n" then j = j - 1 break
                    else j = j + 1 end
                end
                if j > len then j = len end
                push("str", src:sub(i, j)) i = j + 1
            elseif c == "`" then
                local e = src:find("`", i + 1, true) or len
                push("bstr", src:sub(i, e)) i = e + 1
            elseif c:match("%d") or (c == "." and src:sub(i + 1, i + 1):match("%d")) then
                local s = src:match("^0[xXbB][%x_]+", i)
                if not s then
                    s = src:match("^%d[%d_]*", i) or ""
                    local j = i + #s
                    if src:sub(j, j) == "." and src:sub(j + 1, j + 1) ~= "." then
                        s = s .. "." .. (src:match("^[%d_]*", j + 1) or "")
                        j = i + #s
                    elseif s == "" then
                        s = "." .. (src:match("^%.([%d_]*)", i) or "")
                    end
                    local ex = src:match("^[eE][%+%-]?%d+", i + #s)
                    if ex then s = s .. ex end
                end
                push("num", s) i = i + #s
            elseif c:match("[%a_]") then
                local s = src:match("^[%w_]+", i)
                push(KW[s] and "kw" or "id", s) i = i + #s
            else
                local s3, s2 = src:sub(i, i + 2), src:sub(i, i + 1)
                if SYM3[s3] then push("sym", s3) i = i + 3
                elseif SYM2[s2] then push("sym", s2) i = i + 2
                else push("sym", c) i = i + 1 end
            end
        end
        return toks
    end
    local function join(toks)
        local out = {}
        for k = 1, #toks do out[k] = toks[k].s end
        return table.concat(out)
    end

    -- ---- string literal helpers ----
    local ESC = { a = "\a", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", v = "\v", ["\\"] = "\\", ['"'] = '"', ["'"] = "'" }
    local function decodeLit(raw)
        local body = raw:sub(2, -2)
        if raw:sub(-1) ~= raw:sub(1, 1) or #raw < 2 then return nil end
        local out, i, len = {}, 1, #body
        while i <= len do
            local c = body:sub(i, i)
            if c ~= "\\" then
                local j = body:find("\\", i, true) or (len + 1)
                out[#out + 1] = body:sub(i, j - 1) i = j
            else
                local d = body:sub(i + 1, i + 1)
                if ESC[d] then out[#out + 1] = ESC[d] i = i + 2
                elseif d == "\r" and body:sub(i + 2, i + 2) == "\n" then out[#out + 1] = "\n" i = i + 3
                elseif d == "\n" or d == "\r" then out[#out + 1] = "\n" i = i + 2
                elseif d == "x" then
                    local h = body:match("^%x%x", i + 2)
                    if not h then return nil end
                    out[#out + 1] = string.char(tonumber(h, 16)) i = i + 4
                elseif d == "z" then
                    local _, e = body:find("^%s*", i + 2)
                    i = e + 1
                elseif d:match("%d") then
                    local num = body:match("^%d%d?%d?", i + 1)
                    local v = tonumber(num)
                    if v > 255 then return nil end
                    out[#out + 1] = string.char(v) i = i + 1 + #num
                elseif d == "u" then
                    local h = body:match("^{(%x+)}", i + 2)
                    if not h then return nil end
                    local okc, ch = pcall(utf8.char, tonumber(h, 16))
                    if not okc then return nil end
                    out[#out + 1] = ch i = i + 4 + #h
                elseif d == "" then return nil
                else out[#out + 1] = d i = i + 2 end
            end
        end
        return table.concat(out)
    end
    local function encodeLit(value, quote)
        quote = quote or '"'
        local utf = utf8.len(value) ~= nil
        local out = {}
        for k = 1, #value do
            local b = value:byte(k)
            local ch = string.char(b)
            if b == 92 then out[k] = "\\\\"
            elseif ch == quote then out[k] = "\\" .. quote
            elseif b == 10 then out[k] = "\\n"
            elseif b == 13 then out[k] = "\\r"
            elseif b == 9 then out[k] = "\\t"
            elseif b < 32 or b == 127 or (b >= 128 and not utf) then out[k] = string.format("\\%03d", b)
            else out[k] = ch end
        end
        return quote .. table.concat(out) .. quote
    end

    -- indexes of non-whitespace, non-comment tokens
    local function sigList(toks)
        local sig = {}
        for k = 1, #toks do
            local t = toks[k].t
            if t ~= "ws" and t ~= "cmt" then sig[#sig + 1] = k end
        end
        return sig
    end

    -- ---- passes ----
    local function passEscapes(toks, stats)
        for k = 1, #toks do
            local tk = toks[k]
            if tk.t == "str" and tk.s:find("\\", 1, true) then
                local v = decodeLit(tk.s)
                if v then
                    local s = encodeLit(v, tk.s:sub(1, 1))
                    if s ~= tk.s then tk.s = s stats.escapes = stats.escapes + 1 end
                end
            end
        end
    end
    local function passHex(toks, stats)
        for k = 1, #toks do
            local tk = toks[k]
            if tk.t == "num" and tk.s:match("^0[xX]%x+$") and #tk.s <= 15 then
                local v = tonumber(tk.s)
                if v and v == math.floor(v) then tk.s = string.format("%d", v) stats.hex = stats.hex + 1 end
            end
        end
    end
    local function kill(toks, a, b) for k = a, b do toks[k].s = "" toks[k].t = "ws" end end
    local function passFold(toks, stats)
        local sig = sigList(toks)
        local k = 1
        while k <= #sig do
            local t1 = toks[sig[k]]
            -- string.char(65, 66, ...)
            if t1.t == "id" and t1.s == "string" and sig[k + 4] and toks[sig[k + 1]].s == "." and toks[sig[k + 2]].s == "char" and toks[sig[k + 3]].s == "(" then
                local j, chars, okf = k + 4, {}, true
                while true do
                    local a = toks[sig[j]]
                    if not a then okf = false break end
                    if a.t == "num" then
                        local v = tonumber((a.s:gsub("_", "")))
                        if not v or v < 0 or v > 255 or v ~= math.floor(v) then okf = false break end
                        chars[#chars + 1] = string.char(v)
                        local nx = toks[sig[j + 1]]
                        if nx and nx.s == "," then j = j + 2
                        elseif nx and nx.s == ")" then j = j + 1 break
                        else okf = false break end
                    elseif a.s == ")" and #chars == 0 then break
                    else okf = false break end
                end
                if okf and #chars > 0 then
                    toks[sig[k]].s = encodeLit(table.concat(chars)) toks[sig[k]].t = "str"
                    kill(toks, sig[k] + 1, sig[j])
                    stats.fold = stats.fold + 1
                    k = j + 1
                else k = k + 1 end
            -- ("text"):reverse()
            elseif t1.s == "(" and sig[k + 6] and toks[sig[k + 1]].t == "str" and toks[sig[k + 2]].s == ")" and toks[sig[k + 3]].s == ":"
                and toks[sig[k + 4]].s == "reverse" and toks[sig[k + 5]].s == "(" and toks[sig[k + 6]].s == ")" then
                local v = decodeLit(toks[sig[k + 1]].s)
                if v then
                    toks[sig[k]].s = encodeLit(v:reverse()) toks[sig[k]].t = "str"
                    kill(toks, sig[k] + 1, sig[k + 6])
                    stats.fold = stats.fold + 1
                end
                k = k + 7
            else k = k + 1 end
        end
    end
    local NOMERGE_BEFORE = { ["#"] = 1, ["-"] = 1, ["~"] = 1, ["+"] = 1, ["*"] = 1, ["/"] = 1, ["%"] = 1, ["^"] = 1, ["//"] = 1 }
    local function passConcat(toks, stats)
        local changed = true
        local rounds = 0
        while changed and rounds < 12 do
            changed, rounds = false, rounds + 1
            local sig = sigList(toks)
            local k = 1
            while k + 2 <= #sig do
                local a, op, b = toks[sig[k]], toks[sig[k + 1]], toks[sig[k + 2]]
                if a.t == "str" and op.s == ".." and b.t == "str" then
                    local prev = toks[sig[k - 1] or 0]
                    local nxt = toks[sig[k + 3] or 0]
                    local va, vb = decodeLit(a.s), decodeLit(b.s)
                    if va and vb and not (prev and NOMERGE_BEFORE[prev.s]) and not (nxt and nxt.s == "^") then
                        a.s = encodeLit(va .. vb, a.s:sub(1, 1))
                        kill(toks, sig[k] + 1, sig[k + 2])
                        stats.concat = stats.concat + 1
                        changed = true
                        sig = sigList(toks)
                    else k = k + 1 end
                else k = k + 1 end
            end
        end
    end

    -- ---- base64 (text only) ----
    local B64 = {}
    do
        local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for k = 1, #chars do B64[chars:sub(k, k)] = k - 1 end
    end
    local function b64decode(s)
        s = s:gsub("=+$", "")
        local out, bits, nb = {}, 0, 0
        for k = 1, #s do
            local v = B64[s:sub(k, k)]
            if not v then return nil end
            bits, nb = bits * 64 + v, nb + 6
            if nb >= 8 then
                nb = nb - 8
                local byte = math.floor(bits / 2 ^ nb)
                bits = bits - byte * 2 ^ nb
                out[#out + 1] = string.char(byte)
            end
        end
        return table.concat(out)
    end
    local function looksText(s)
        if #s < 12 then return false end
        local good = 0
        for k = 1, #s do
            local b = s:byte(k)
            if (b >= 32 and b < 127) or b == 10 or b == 9 or b == 13 then good = good + 1 end
        end
        return good / #s >= 0.92
    end
    local function looksLua(s)
        return s:find("local ", 1, true) or s:find("function", 1, true) or s:find("game", 1, true) or s:find("print(", 1, true) or s:find("loadstring", 1, true) or s:find("http", 1, true)
    end

    -- ---- encoded text blobs: base64 / hex / binary / URL-escaped / ASCII-code lists ----
    -- (each one is only accepted when the result reads like text; these are plain, public encodings)
    local function decodeBlob(v)
        if #v >= 60 and #v % 4 == 0 and v:match("^[A-Za-z0-9%+/]+=*$") then
            local d = b64decode(v)
            if d and looksText(d) then return d, "base64 text" end
        end
        local h = v:gsub("%s+", "")
        if #h >= 40 and #h % 2 == 0 and h:match("^%x+$") then
            local d = h:gsub("%x%x", function(x) return string.char(tonumber(x, 16)) end)
            if looksText(d) and looksLua(d) then return d, "hex text" end
        end
        local bits = v:gsub("%s+", "")
        if #bits >= 64 and #bits % 8 == 0 and bits:match("^[01]+$") then
            local d = bits:gsub("[01][01][01][01][01][01][01][01]", function(x) return string.char(tonumber(x, 2)) end)
            if looksText(d) and looksLua(d) then return d, "binary text" end
        end
        if select(2, v:gsub("%%%x%x", "")) >= 8 then
            local d = v:gsub("%%(%x%x)", function(x) return string.char(tonumber(x, 16)) end)
            if looksText(d) and looksLua(d) then return d, "URL-encoded text" end
        end
        if v:match("^[%d%s,;]+$") then
            local out, cnt = {}, 0
            for num in v:gmatch("%d+") do
                local n = tonumber(num)
                if n > 255 then return nil end
                cnt = cnt + 1 out[cnt] = string.char(n)
            end
            if cnt >= 20 then
                local d = table.concat(out)
                if looksText(d) and looksLua(d) then return d, "ASCII codes" end
            end
        end
        return nil
    end

    -- ---- findings gathered from the cleaned code ----
    local function collect(toks, depth)
        local payloads, notes = {}, {}
        local sig = sigList(toks)
        for k = 1, #sig do
            local tk = toks[sig[k]]
            if tk.t == "id" and (tk.s == "loadstring" or tk.s == "load") and toks[sig[k + 1]] and toks[sig[k + 1]].s == "(" then
                local a, c = toks[sig[k + 2]], toks[sig[k + 3]]
                if a and a.t == "str" and c and c.s == ")" then
                    local v = decodeLit(a.s)
                    if v and #v > 20 and looksText(v) and looksLua(v) then payloads[#payloads + 1] = { text = v, how = "loadstring" } end
                elseif a and a.t == "lstr" and c and c.s == ")" then
                    local eq = a.s:match("^%[(=*)%[")
                    local v = a.s:sub(#eq + 3, -(#eq + 3))
                    if #v > 20 and looksText(v) and looksLua(v) then payloads[#payloads + 1] = { text = v, how = "loadstring" } end
                end
            end
            if tk.t == "str" then
                local v = decodeLit(tk.s)
                if v and #v >= 40 then
                    local dec, how = decodeBlob(v)
                    if dec then payloads[#payloads + 1] = { text = dec, how = how } end
                end
            end
        end
        return payloads, notes
    end

    local function urlsOf(text)
        local out, seen = {}, {}
        for u in text:gmatch("https?://[^%s\"'%)%]%[<>\\]+") do
            u = u:gsub("[%.,;]+$", "")
            if not seen[u] and #u > 10 then seen[u] = true out[#out + 1] = u end
            if #out >= 12 then break end
        end
        return out
    end

    -- ---- which obfuscator made it ----
    local function detect(code)
        local lower = code:lower()
        local function has(x) return lower:find(x, 1, true) ~= nil end
        local function count(p) return select(2, code:gsub(p, "")) end
        if has("luraph") or code:find("LPH[%~%!%$%_]") then return "Luraph", true end
        if has("moonsec") then return "MoonSec", true end
        if has("wearedevs.net/obfuscator") then return "WeAreDevs obfuscator", true end
        if has("synapse xen") then return "Synapse Xen", true end
        if has("ironbrew") or (count("Stk%[") > 8 and count("Inst%[") > 8) then return "IronBrew-style VM", true end
        if has("prometheus") and has("obfuscat") then return "Prometheus", false end
        if count("\\%d%d?%d?") > 120 then return "String-escape obfuscation (no VM found)", false end
        local lines = count("\n") + 1
        if #code > 3000 and lines <= 4 then return "Minified (not necessarily obfuscated)", false end
        return nil, false
    end

    -- ---- beautifier ----
    local function isValue(t)
        if not t then return false end
        local ty = t.t
        if ty == "id" or ty == "num" or ty == "str" or ty == "lstr" or ty == "bstr" then return true end
        if ty == "kw" then return t.s == "end" or t.s == "nil" or t.s == "true" or t.s == "false" end
        if ty == "sym" then return t.s == ")" or t.s == "]" or t.s == "}" or t.s == "..." end
        return false
    end
    local STMT_KW = { ["local"] = 1, ["return"] = 1, ["if"] = 1, ["while"] = 1, ["for"] = 1, ["repeat"] = 1, ["function"] = 1, ["break"] = 1, ["goto"] = 1 }
    local function startsStmt(t, p)
        if not t then return false end
        if t.t == "id" then
            if t.s == "type" and p and p.t == "id" then return false end
            return not (p and p.s == "export")
        end
        return t.t == "kw" and STMT_KW[t.s] == 1
    end
    local NOSP_BEFORE = { [")"] = 1, ["]"] = 1, [","] = 1, [";"] = 1, ["."] = 1, [":"] = 1, ["}"] = 1 }
    local NOSP_AFTER = { ["("] = 1, ["["] = 1, ["."] = 1, [":"] = 1, ["{"] = 1, ["#"] = 1, ["::"] = 1 }
    local function beautify(src)
        local toks = {}
        for _, tk in ipairs(lex(src)) do if tk.t ~= "ws" then toks[#toks + 1] = tk end end
        local out, line = {}, {}
        local indent, curIndent, prev, unary, wrapped = 0, 0, nil, false, false
        local st = {}                       -- open contexts: "b" = table braces, "f" = a code block
        local function top() return st[#st] end
        local function push(x) st[#st + 1] = x end
        local function pop() st[#st] = nil end
        local function flush()
            if #line > 0 then
                out[#out + 1] = string.rep("    ", math.max(curIndent, 0)) .. table.concat(line)
                line = {}
            end
        end
        local function breakLine() flush() prev, unary = nil, false end
        local function emit(tk)
            local s = tk.s
            if #line == 0 then curIndent = indent + (wrapped and 1 or 0) wrapped = false end
            if #line > 0 and prev then
                local space = true
                if NOSP_BEFORE[s] and tk.t == "sym" then space = false end
                if NOSP_AFTER[prev.s] and prev.t == "sym" then space = false end
                if unary then space = false end
                if tk.t == "sym" and s == "(" and (prev.t == "id" or prev.s == ")" or prev.s == "]" or prev.s == "}" or prev.t == "str" or prev.s == "function") then space = false end
                if tk.t == "sym" and s == "[" and isValue(prev) then space = false end
                if space then line[#line + 1] = " " end
            end
            line[#line + 1] = s
            unary = (tk.t == "sym" and (s == "-" or s == "~") and not isValue(prev)) or (tk.t == "sym" and s == "#")
            prev = tk
        end
        local k, n = 1, #toks
        while k <= n do
            local tk = toks[k]
            local nx = toks[k + 1]
            local s, ty = tk.s, tk.t
            if ty == "cmt" then
                if #line > 0 then line[#line + 1] = " " elseif #line == 0 then curIndent = indent end
                line[#line + 1] = s
                if s:sub(1, 2) == "--" and not s:find("^%-%-%[=*%[") then breakLine() else prev = tk end
            elseif ty == "kw" and (s == "end" or s == "until") then
                breakLine() indent = indent - 1 if top() == "f" then pop() end
                emit(tk)
                if s == "end" and startsStmt(nx, tk) and top() ~= "b" then breakLine() end
            elseif ty == "kw" and s == "else" then
                breakLine() indent = indent - 1 emit(tk) indent = indent + 1 breakLine()
            elseif ty == "kw" and s == "elseif" then
                breakLine() indent = indent - 1 if top() == "f" then pop() end emit(tk)
            elseif ty == "kw" and (s == "then" or s == "do" or s == "repeat") then
                emit(tk) indent = indent + 1 push("f") breakLine()
            elseif ty == "kw" and s == "function" then
                if isValue(prev) and top() ~= "b" then breakLine() end
                emit(tk) indent = indent + 1 push("f")
            elseif ty == "sym" and s == ";" and top() ~= "b" then
                if nx and nx.s == "(" then emit(tk) end
                breakLine()
            elseif ty == "sym" and s == "{" then
                emit(tk) push("b")
            elseif ty == "sym" and s == "}" then
                if top() == "b" then pop() end
                emit(tk)
                if startsStmt(nx, tk) and top() ~= "b" then breakLine() end
            elseif ty == "sym" and s == "," and top() == "b" then
                emit(tk)
                local len = 0 for _, p in ipairs(line) do len = len + #p end
                if len > 96 then breakLine() wrapped = true end
            else
                if isValue(prev) and startsStmt(tk, prev) and top() ~= "b" then breakLine() end
                emit(tk)
            end
            k = k + 1
        end
        flush()
        return table.concat(out, "\n")
    end

    local function cleanTokens(toks, stats)
        passEscapes(toks, stats)
        for _ = 1, 3 do passFold(toks, stats) passConcat(toks, stats) end
        passHex(toks, stats)
    end

    -- quick pass used by the safety scan: decoded text + any embedded scripts
    function M.reveal(code)
        if #code > 400000 then return nil end
        local toks = lex(code)
        local stats = { escapes = 0, fold = 0, concat = 0, hex = 0 }
        cleanTokens(toks, stats)
        local text = join(toks)
        local payloads = collect(toks)
        for i = 1, math.min(#payloads, 4) do
            text = text .. "\n" .. payloads[i].text
        end
        return text
    end

    function M.run(code, depth)
        depth = depth or 0
        local res = { steps = {}, notes = {}, urls = {}, payloads = {} }
        local stats = { escapes = 0, fold = 0, concat = 0, hex = 0 }
        local fam, vm = detect(code)
        res.family, res.vm = fam, vm
        if #code > 400000 then
            res.text = code res.notes[1] = "Script is too big to clean on this device (over 400k characters)"
            return res
        end
        local toks = lex(code)
        cleanTokens(toks, stats)
        local revealed = join(toks)
        if stats.escapes > 0 then res.steps[#res.steps + 1] = "Decoded " .. stats.escapes .. " escaped string(s)" end
        if stats.fold > 0 then res.steps[#res.steps + 1] = "Rebuilt " .. stats.fold .. " string(s) from string.char / reverse" end
        if stats.concat > 0 then res.steps[#res.steps + 1] = "Joined " .. stats.concat .. " split string piece(s)" end
        if stats.hex > 0 then res.steps[#res.steps + 1] = "Converted " .. stats.hex .. " hex number(s)" end
        local okB, pretty = pcall(beautify, revealed)
        if okB and pretty and pretty ~= "" then
            res.text = pretty
            res.steps[#res.steps + 1] = "Re-indented the code"
        else
            res.text = revealed
            res.notes[#res.notes + 1] = "Could not re-indent this script, showing the decoded text as is"
        end
        local payloads = collect(toks)
        for i = 1, math.min(#payloads, 3) do
            local p = payloads[i]
            local inner = depth < 2 and M.run(p.text, depth + 1) or { text = p.text }
            res.payloads[#res.payloads + 1] = { how = p.how, text = inner.text }
            res.steps[#res.steps + 1] = "Found an embedded script (" .. p.how .. ", " .. #p.text .. " characters)"
        end
        res.urls = urlsOf(revealed)
        do
            local seenU = {}
            for _, u in ipairs(res.urls) do seenU[u] = true end
            for _, p in ipairs(res.payloads) do
                for _, u in ipairs(urlsOf(p.text)) do
                    if not seenU[u] and #res.urls < 16 then seenU[u] = true res.urls[#res.urls + 1] = u end
                end
            end
        end
        res.revealed = revealed
        res.changed = revealed ~= code
        if vm then
            res.notes[#res.notes + 1] = "This is virtual-machine protected (" .. tostring(fam) .. "). The real code is stored as encrypted bytecode, so a static cleanup can only reveal readable strings and links. Nothing was run."
        elseif fam then
            res.notes[#res.notes + 1] = "Looks like: " .. fam
        end
        return res
    end
    M.lex, M.join, M.beautify = lex, join, beautify
    return M
end)()

do -- loads the newest Deobfuscator from your GitHub in the background; the built-in copy is used until then (and if the download fails)
    local url = (getgenv and getgenv().ScriptSearcherDeobfURL) or "https://raw.githubusercontent.com/OysterZone/Deobfuscator/refs/heads/main/Deobfuscator.lua"
    if type(url) == "string" and url ~= "" then
        task.spawn(function()
            pcall(function()
                local mod = loadstring(game:HttpGet(url))()
                if type(mod) == "table" and type(mod.run) == "function" and type(mod.reveal) == "function" then api.Deobf = mod end
            end)
        end)
    end
end

-- ===== safety scan (looks for risky behaviour before you run something) =====
local function scanCode(code)
    local findings, lower = {}, code:lower()
    local function add(level, text) findings[#findings + 1] = { level = level, text = text } end
    local function has(x) return lower:find(x, 1, true) ~= nil end
    if has("discord.com/api/webhooks") or has("discordapp.com/api/webhooks") or has("/api/webhooks/") then add("danger", "Sends data to a Discord webhook") end
    if has("roblosecurity") then add("danger", "Mentions your Roblox login cookie (.ROBLOSECURITY)") end
    if has("ipify") or has("ip-api.com") or has("ipinfo.io") or has("checkip") then add("warn", "Looks up your IP address") end
    if has("httppost") or lower:find("method%s*=%s*[\"']post[\"']") then add("warn", "Sends data out with POST requests") end
    if has("writefile") or has("delfile") or has("appendfile") or has("delfolder") then add("warn", "Writes or deletes files on your device") end
    if has("queue_on_teleport") or has("queueonteleport") then add("warn", "Keeps running after you teleport") end
    if has("teleportservice") or has("teleportasync") then add("warn", "Can teleport you to another place or server") end
    if lower:find(":kick%(") then add("warn", "Can kick you from the game") end
    local escapes = select(2, code:gsub("\\%d%d?%d?", ""))
    local lines = select(2, code:gsub("\n", "")) + 1
    if escapes > 120 or has("moonsec") or has("luraph") or has("ironbrew") or has("obfuscated") or has("prometheus") or (#code > 6000 and lines <= 6) then
        add("warn", "Obfuscated or minified code - open View code and tap Clean to see what it does")
    end
    if has("setclipboard") or has("toclipboard") then add("info", "Changes your clipboard") end
    if has("loadstring") and (has("httpget") or has("http_get")) then add("info", "Downloads and runs more code from the internet") end
    return findings
end
local function scanAll(code)
    local findings = scanCode(code)
    do -- also scan what the code looks like once its string tricks are decoded
        local okR, revealed = pcall(api.Deobf.reveal, code)
        if okR and type(revealed) == "string" and revealed ~= code then
            local seen = {}
            for _, f in ipairs(findings) do seen[f.text] = true end
            for _, f in ipairs(scanCode(revealed)) do
                if not seen[f.text] and not f.text:find("^Obfuscated") then
                    seen[f.text] = true
                    findings[#findings + 1] = { level = f.level, text = f.text .. " (hidden inside obfuscated strings)" }
                end
            end
        end
    end
    local url = #code < 1200 and code:match('[Hh]ttp[Gg]et%(%s*["\']([^"\']+)["\']')
    if url then
        local body = httpGet(url, {})
        if body and body ~= "" then
            for _, f in ipairs(scanCode(body)) do findings[#findings + 1] = { level = f.level, text = f.text .. " (in the code it downloads)" } end
        else
            findings[#findings + 1] = { level = "info", text = "Loader script: could not download the code it runs, so that part was not scanned" }
        end
    end
    local rank = { danger = 1, warn = 2, info = 3 }
    table.sort(findings, function(a, b) return rank[a.level] < rank[b.level] end)
    return findings
end

local function safeName(x)
    local t = tostring(x):gsub("[^%w%-_ ]", ""):gsub("%s+", "_")
    if t == "" then t = "script" end
    return t:sub(1, 40)
end
local function saveScriptFile(d, codeOverride, langOverride)
    if not (writefile and makefolder) then return nil, "your executor has no writefile/makefolder" end
    local code, err = codeOverride or getCode(d)
    if not code then return nil, err end
    local lang = langOverride or ((d.src == "run") and "lua" or api.Lang.of(d, code))
    local info = api.Lang.info[lang] or api.Lang.info.text
    ensureFolder("ScriptSearcher") ensureFolder(SAVE_DIR)
    local base = tostring(d.title or "script"):match("([^/\\]+)$") or "script"
    base = base:gsub("%.%w+$", "")
    local h, idStr = 5381, tostring(d.id or "")
    for k = 1, #idStr do h = (h * 33 + idStr:byte(k)) % 268435456 end
    local path = SAVE_DIR .. "/" .. safeName(base) .. "_" .. string.format("%07x", h) .. "." .. info.ext
    local text = code
    if info.cm then
        text = info.cm[1] .. "Saved from ScriptSearcher: " .. tostring(d.title) .. " (" .. tostring(SRC_NAME[d.src] or d.src) .. ")" .. info.cm[2] .. "\n" .. code
    end
    local ok, e = pcall(writefile, path, text)
    if not ok then return nil, tostring(e) end
    return path
end

local function fmtNum(n)
    n = tonumber(n) or 0
    if n >= 1e6 then return string.format("%.1fm", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fk", n / 1e3) end
    return tostring(n)
end

-- full details (description / features) for the detail view
local function fetchDetails(d)
    if d.detailed then return end
    d.detailed = true
    if d.src == "rx" or d.src == "rb" or d.src == "lk" then return end
    if d.src == "gh" then
        local rd = httpGet("https://api.github.com/repos/" .. d.id .. "/readme", ghHeaders(true))
        if type(rd) == "string" and rd:match("%S") and not rd:find("^%s*{") then d.features = rd end
        local tr, terr = jget("https://api.github.com/repos/" .. d.id .. "/git/trees/" .. enc(d.branch) .. "?recursive=1", ghHeaders())
        local files = {}
        if tr and type(tr.tree) == "table" then
            for _, e in ipairs(tr.tree) do
                if type(e) == "table" and e.type == "blob" and type(e.path) == "string" then
                    local lp = e.path:lower()
                    if lp:match("%.lua$") or lp:match("%.luau$") then files[#files + 1] = { path = e.path, size = tonumber(e.size) or 0 } end
                end
            end
            d.treeTruncated = tr.truncated == true
        else
            d.filesErr = tostring(terr)
        end
        table.sort(files, function(a, b)
            local da, db = select(2, a.path:gsub("/", "")), select(2, b.path:gsub("/", ""))
            if da ~= db then return da < db end
            return a.path:lower() < b.path:lower()
        end)
        d.files = files
        return
    end
    local m
    if d.src == "sb" then
        local j = jget("https://scriptblox.com/api/script/" .. enc(d.id))
        local s = j and (j.script or (j.result and j.result.script))
        if type(s) == "table" then m = mapSB(s) end
    else
        local j = jget("https://rscripts.net/api/v2/script?id=" .. enc(d.id))
        local s = j and (j.script or j.result or j)
        if type(s) == "table" and s._id == nil and type(s[1]) == "table" then s = s[1] end
        if type(s) == "table" and s._id ~= nil then m = mapRS(s) end
    end
    if m then
        for _, k in ipairs({ "desc", "features", "likes", "dislikes", "created", "image", "code", "raw" }) do
            if m[k] ~= nil and d[k] == nil then d[k] = m[k] end
        end
    end
end

-- image loading (needs executor writefile + getcustomasset; otherwise a placeholder stays)
local canImg = writefile and (getcustomasset or getsynasset) and true or false
local assetFn = getcustomasset or getsynasset
local imgCache, imgWait, imgActive = {}, {}, 0
-- thumbnails are NOT kept on your device: each file is written only so the executor can show it,
-- then deleted as soon as the picture has loaded (needs delfile; without it the files have to stay)
local canDel = delfile and true or false
if canImg then
    pcall(function() if makefolder and not (isfolder and isfolder("ScriptSearcher")) then makefolder("ScriptSearcher") end end)
    if canDel and listfiles then -- remove thumbnails left behind by older versions
        pcall(function()
            for _, f in ipairs(listfiles("ScriptSearcher")) do
                local name = tostring(f):match("([^/\\]+)$") or ""
                if name:find("^img_") then pcall(delfile, f) end
            end
        end)
    end
end
local function hashStr(s)
    local h = 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
    return tostring(h)
end
local function loadImage(url, target, retried)
    if not canImg or not url then return end
    if imgCache[url] then
        target.Image = imgCache[url]
        if canDel and not retried then -- the file is gone, so make sure the engine still has the picture
            task.delay(2.5, function()
                if target.Parent and imgCache[url] and not target.IsLoaded then
                    imgCache[url] = nil
                    loadImage(url, target, true)
                end
            end)
        end
        return
    end
    if imgWait[url] then table.insert(imgWait[url], target) return end
    imgWait[url] = { target }
    task.spawn(function()
        while imgActive >= 3 do task.wait(0.1) end
        imgActive = imgActive + 1
        local path
        local ok = pcall(function()
            local data = httpGet(url, {})
            if not data or #data < 100 or #data > 1500000 then return end
            local isPng = data:sub(1, 4) == "\137PNG"
            local isJpg = data:sub(1, 3) == "\255\216\255"
            if not (isPng or isJpg) then return end -- webp/gif can hang getcustomasset
            path = "ScriptSearcher/img_" .. hashStr(url) .. (isPng and ".png" or ".jpg")
            writefile(path, data)
            task.wait()
            imgCache[url] = assetFn(path)
        end)
        imgActive = imgActive - 1
        local waiting = imgWait[url]
        imgWait[url] = nil
        if ok and imgCache[url] then
            local first
            for _, t in ipairs(waiting) do
                if t.Parent then t.Image = imgCache[url] first = first or t end
            end
            if canDel and path then
                task.spawn(function()
                    if first then pcall(function() game:GetService("ContentProvider"):PreloadAsync({ first }) end) end
                    local t0 = os.clock()
                    while first and first.Parent and not first.IsLoaded and os.clock() - t0 < 6 do task.wait(0.2) end
                    task.wait(0.5)
                    pcall(delfile, path)
                end)
            end
        elseif path and canDel then
            pcall(delfile, path)
        end
    end)
end

-- ===== window =====
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
local W = math.min(TOUCH and (SHORT and 560 or 460) or 400, math.max(260, vp.X - 16))
local H = math.clamp(vp.Y - (SHORT and 24 or 60), 200, TOUCH and 640 or 500)
local win = new("Frame", { Name = "Window", BackgroundColor3 = C.bg, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, math.max(6, (vp.Y - H) / 2)), Size = UDim2.fromOffset(W, H), Active = true }, gui)
stroke(win)
-- UI size: scales the whole window (saved in keys.json as "scale"); limited so it always fits the screen
local uiScale = new("UIScale", { Scale = 1 }, win)
local SCALE_MIN, SCALE_MAX = 0.6, 1.6
local function setScale(sc, save)
    local maxFit = math.min((vp.X - 8) / W, (vp.Y - 8) / H)
    sc = math.clamp(tonumber(sc) or 1, math.min(SCALE_MIN, maxFit), math.min(SCALE_MAX, maxFit))
    sc = math.floor(sc * 20 + 0.5) / 20
    uiScale.Scale = sc
    win.Position = UDim2.new(0.5, 0, 0, math.max(4, (vp.Y - H * sc) / 2) / sc)
    if save then KEYS.scale = string.format("%.2f", sc) saveKeys() end
    return sc
end
setScale((getgenv and tonumber(getgenv().ScriptSearcherScale)) or tonumber(KEYS.scale) or 1, false)
new("Frame", { BackgroundColor3 = C.accent, Size = UDim2.new(1, 0, 0, 2), ZIndex = 5 }, win)

local header = new("Frame", { BackgroundColor3 = C.panel, Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, HH), Active = true }, win)
icon(header, "search", IS + 2, C.accent, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
label(header, "SCRIPT SEARCHER", TOUCH and 15 or 14, C.text, { Position = UDim2.fromOffset(10 + IS + 10, 0), Size = UDim2.new(1, -(20 + IS + 10 + HH * 4), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
local closeB = button(header, "", { icon = "x", size = UDim2.fromOffset(HH - 6, HH - 6) })
closeB.BackgroundTransparency = 1 closeB:SetAttribute("baseT", 1) pcall(function() closeB:FindFirstChildOfClass("UIStroke"):Destroy() end) closeB.AnchorPoint = Vector2.new(1, 0.5) closeB.Position = UDim2.new(1, -3, 0.5, 0)
closeB.Activated:Connect(function() if api.SetOpen then api.SetOpen(false) end end)
local minB = button(header, "", { icon = "minus", size = UDim2.fromOffset(HH - 6, HH - 6) })
minB.BackgroundTransparency = 1 minB:SetAttribute("baseT", 1) pcall(function() minB:FindFirstChildOfClass("UIStroke"):Destroy() end) minB.AnchorPoint = Vector2.new(1, 0.5) minB.Position = UDim2.new(1, -(HH - 3), 0.5, 0)
local gearB = button(header, "", { icon = "settings", size = UDim2.fromOffset(HH - 6, HH - 6) })
gearB.BackgroundTransparency = 1 gearB:SetAttribute("baseT", 1) pcall(function() gearB:FindFirstChildOfClass("UIStroke"):Destroy() end)
gearB.AnchorPoint = Vector2.new(1, 0.5) gearB.Position = UDim2.new(1, -(2 * (HH - 3)), 0.5, 0)
local pwrB = button(header, "", { icon = "power", size = UDim2.fromOffset(HH - 6, HH - 6) })
pwrB.BackgroundTransparency = 1 pwrB:SetAttribute("baseT", 1) pcall(function() pwrB:FindFirstChildOfClass("UIStroke"):Destroy() end)
pwrB.AnchorPoint = Vector2.new(1, 0.5) pwrB.Position = UDim2.new(1, -(3 * (HH - 3)), 0.5, 0)
pwrB.Activated:Connect(function() api.Unload() end)
local minimized = false

header.InputBegan:Connect(function(i)
    if not isPress(i) then return end
    local start = Vector2.new(i.Position.X, i.Position.Y)
    local p0 = win.Position
    local mc, ec
    mc = UIS.InputChanged:Connect(function(m)
        if isMove(m) then
            local d = Vector2.new(m.Position.X, m.Position.Y) - start
            win.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X / uiScale.Scale, p0.Y.Scale, p0.Y.Offset + d.Y / uiScale.Scale)
        end
    end)
    ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() end end)
end)

local body = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, HH + 8), Size = UDim2.new(1, -12, 1, -(HH + 14)), ClipsDescendants = true }, win)
minB.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    win.Size = minimized and UDim2.fromOffset(W, HH + 4) or UDim2.fromOffset(W, H)
    if btnIcon[minB] then applyIcon(btnIcon[minB], minimized and "plus" or "minus") end
end)

-- source tabs
local srcRow = new("ScrollingFrame", {
    BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH), ScrollBarThickness = 0, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X,
}, body)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, srcRow)
local srcBtns = {}
local SRC_ICON = { all = "layers", sb = "package", rs = "file-code", rx = "terminal", rb = "globe", gh = "git-branch", lk = "link", fav = "star", files = "hard-drive", run = "code", cr = "info" }
for i, key in ipairs(SRC_ORDER) do
    srcBtns[key] = button(srcRow, SRC_NAME[key], { size = UDim2.fromOffset(TOUCH and 150 or 128, BH), order = i, icon = SRC_ICON[key] })
end

-- search
local Y_SEARCH = BH + 6
local goW = TOUCH and 52 or 44
local searchBox = new("TextBox", {
    BackgroundColor3 = C.raised, Text = "", PlaceholderText = "Search scripts...", PlaceholderColor3 = C.dim, TextColor3 = C.text,
    ClearTextOnFocus = false, FontFace = FONT, TextSize = TOUCH and 15 or 13, TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(0, Y_SEARCH), Size = UDim2.new(1, -(goW * 2 + 12), 0, BH),
}, body)
stroke(searchBox) pad(searchBox, 10, 0, 10, 0)
local goB = button(body, "", { accent = true, size = UDim2.fromOffset(goW, BH), icon = "search" })
goB.AnchorPoint = Vector2.new(1, 0) goB.Position = UDim2.new(1, 0, 0, Y_SEARCH)
local histB = button(body, "", { size = UDim2.fromOffset(goW, BH), icon = "history" })
histB.AnchorPoint = Vector2.new(1, 0) histB.Position = UDim2.new(1, -(goW + 6), 0, Y_SEARCH)

-- filter chips (swipe sideways if they don't all fit)
local Y_CHIPS = Y_SEARCH + BH + 6
local chipRow = new("ScrollingFrame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, Y_CHIPS), Size = UDim2.new(1, 0, 0, CH),
    ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollingDirection = Enum.ScrollingDirection.X,
}, body)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
local chips = {}
local function chip(id, text, iconName, order)
    local b = new("TextButton", { AutoButtonColor = false, Text = text, FontFace = FONT, TextSize = TOUCH and 13 or 11, TextColor3 = C.dim,
        BackgroundColor3 = C.panel, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, CH), LayoutOrder = order }, chipRow)
    local ic = TOUCH and 18 or 14
    pad(b, ic + 16, 0, 12, 0)
    local img = icon(b, iconName, ic, C.dim, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -(ic + 6), 0.5, 0) })
    chips[id] = { b = b, s = stroke(b), icon = img }
    return b
end

-- results list (scrollable)
local Y_LIST = Y_CHIPS + CH + 6
local list = new("ScrollingFrame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, Y_LIST), Size = UDim2.new(1, 0, 1, -Y_LIST), ScrollBarThickness = TOUCH and 6 or 4,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, body)
vlist(list, 8) pad(list, 0, 2, 8, 2)
local note = label(list, "", TS, C.dim, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 0, Visible = false })
local function setNote(t)
    note.Text = t or ""
    note.Visible = note.Text ~= ""
end
local moreB = button(list, "Load more", { size = UDim2.new(1, 0, 0, BH), order = 2147483001, icon = "chevrons-down" })
moreB.Visible = false
local credit = label(list, "Scripts from RoScripts - roscripts.io", 11, C.dim, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 2147483002, TextXAlignment = Enum.TextXAlignment.Center, Visible = false })

-- shared actions
local st                    -- search state (filled in further down)
local showConfirm, openViewer
local function execCode(d, code)
    local fn, cerr = loadstring(code)
    if not fn then notify("Script error: " .. tostring(cerr)) return end
    local ok, rerr = pcall(fn)
    notify(ok and ("Executed: " .. tostring(d.title)) or ("Script error: " .. tostring(rerr)))
end
local function guardedRun(d, code)
    if DATA.safety then
        local fs = scanAll(code)
        for _, f in ipairs(fs) do
            if f.level ~= "info" then showConfirm(d, code, fs) return end
        end
    end
    execCode(d, code)
end
local function runScript(d)
    task.spawn(function()
        local code, err = getCode(d)
        if not code then notify("Script failed: " .. tostring(err)) return end
        local lg = api.Lang.info[api.Lang.of(d, code)]
        if not lg.run then notify("This is " .. lg.name .. " - only Lua can be run. Use Save or Copy instead.") return end
        guardedRun(d, code)
    end)
end
local function copyScript(d)
    task.spawn(function()
        local t, err = copyText(d)
        if not t then notify("Copy failed: " .. tostring(err)) return end
        if setclipboard then setclipboard(t) notify("Copied to clipboard") else notify("Clipboard not supported") end
    end)
end

-- ===== detail view (click a script) =====
local detail = new("Frame", { BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 10 }, body)
local backB = button(detail, "Back", { size = UDim2.fromOffset(TOUCH and 104 or 84, BH), icon = "arrow-left" })
local dScroll = new("ScrollingFrame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, BH + 6), Size = UDim2.new(1, 0, 1, -(BH + 6 + 3 * BH + 12 + 10)), ScrollBarThickness = TOUCH and 6 or 4,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, detail)
vlist(dScroll, 6) pad(dScroll, 0, 0, 8, 0)
local dImg = new("ImageLabel", { BackgroundColor3 = C.panel, Size = UDim2.new(1, 0, 0, 140), ScaleType = Enum.ScaleType.Crop, LayoutOrder = 1 }, dScroll)
stroke(dImg)
local dNoImg = label(dImg, "NO IMAGE", TOUCH and 12 or 11, C.dim, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
local dTitle = label(dScroll, "", 15, C.text, { Size = UDim2.new(1, 0, 0, 20), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2 })
local dMeta = label(dScroll, "", 11, C.dim, { Size = UDim2.new(1, 0, 0, 14), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 3 })
local dBadges = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 4 }, dScroll)
wrap(dBadges, 5)
local dDescH = label(dScroll, "DESCRIPTION", 11, C.accent, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 5 })
local dDesc = label(dScroll, "", 12, C.text, { Size = UDim2.new(1, 0, 0, 16), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 6 })
local dFeatH = label(dScroll, "FEATURES", 11, C.accent, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 7 })
local dFeat = label(dScroll, "", 12, C.text, { Size = UDim2.new(1, 0, 0, 16), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 8 })
local dFilesH = label(dScroll, "LUA FILES", 11, C.accent, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 9, Visible = false })
local dFilesBox = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 10, Visible = false }, dScroll)
vlist(dFilesBox, 6)
local dFilter = new("TextBox", {
    BackgroundColor3 = C.raised, Text = "", PlaceholderText = "Filter files...", PlaceholderColor3 = C.dim, TextColor3 = C.text, ClearTextOnFocus = false,
    FontFace = FONT, TextSize = TOUCH and 14 or 12, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, BH - 4), LayoutOrder = 8, Visible = false,
}, dScroll)
stroke(dFilter) pad(dFilter, 10, 0, 10, 0)
local dActions = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 3 * BH + 12) }, detail)
new("UIGridLayout", { CellSize = UDim2.new(0.5, -3, 0, BH), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, dActions)
local dRun = button(dActions, "Execute", { accent = true, order = 1, icon = "play" })
local dCopy = button(dActions, "Copy", { order = 2, icon = "copy" })
local dCode = button(dActions, "View code", { order = 3, icon = "eye" })
local dLink = button(dActions, "Copy link", { order = 4, icon = "link" })
local dFav = button(dActions, "Favorite", { order = 5, icon = "star" })
local dSave = button(dActions, "Save file", { order = 6, icon = "save" })

local TextService = game:GetService("TextService")
local function setText(lbl, text, size)
    text = tostring(text or ""):gsub("[%z\1-\8\11\12\14-\31]", "")
    if #text > 2500 then text = text:sub(1, 2500) .. "..." end
    local h = size + 4
    pcall(function()
        h = TextService:GetTextSize(text, size, Enum.Font.Code, Vector2.new(W - 24, 100000)).Y + 4
    end)
    lbl.Text = text
    lbl.Size = UDim2.new(1, 0, 0, math.min(h, 3000))
end

local viewer, viewing, confirmBox   -- shared with the rest of the script
do -- (block keeps the script under the 200-local-variable limit)
-- ===== code viewer (line numbers, find, text size, safety summary) =====
viewer = new("Frame", { BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, body)
local BW = TOUCH and 104 or 84
local vBack = button(viewer, "Back", { size = UDim2.fromOffset(BW, BH), icon = "arrow-left" })
local vTitle = label(viewer, "", 12, C.dim, { Position = UDim2.fromOffset(BW + 8, 0), Size = UDim2.new(1, -(BW + 8), 0, BH), TextTruncate = Enum.TextTruncate.AtEnd })
local VS = math.max(30, BH - 6)
local vFind = new("TextBox", {
    BackgroundColor3 = C.raised, Text = "", PlaceholderText = "Find in code (or :123 for a line)...", PlaceholderColor3 = C.dim, TextColor3 = C.text, ClearTextOnFocus = false,
    FontFace = FONT, TextSize = TOUCH and 13 or 12, TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(0, BH + 4), Size = UDim2.new(1, -(VS * 3 + 18), 0, VS),
}, viewer)
stroke(vFind) pad(vFind, 8, 0, 8, 0)
local vTools = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, BH + 4), Size = UDim2.fromOffset(VS * 3 + 12, VS) }, viewer)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, vTools)
local vFindB = button(vTools, "", { size = UDim2.fromOffset(VS, VS), order = 1, icon = "search" })
local vSmaller = button(vTools, "A-", { size = UDim2.fromOffset(VS, VS), order = 2 })
local vBigger = button(vTools, "A+", { size = UDim2.fromOffset(VS, VS), order = 3 })
local vSafety = label(viewer, "", 11, C.dim, { Position = UDim2.fromOffset(0, BH + 4 + VS + 2), Size = UDim2.new(1, 0, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
local vTop = BH + 4 + VS + 2 + 18
local NAVH = math.max(26, VS - 4)
local vScroll = new("ScrollingFrame", {
    BackgroundColor3 = C.panel, Position = UDim2.fromOffset(0, vTop), Size = UDim2.new(1, 0, 1, -(vTop + BH + 10 + NAVH + 6)), ScrollBarThickness = TOUCH and 6 or 4,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY, ScrollingDirection = Enum.ScrollingDirection.XY,
}, viewer)
stroke(vScroll) pad(vScroll, 6, 6, 6, 6)
local vInner = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0) }, vScroll)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, vInner)
local vSize = TOUCH and 12 or 11
-- viewer state: the file is shown PAGE lines at a time with syntax colours (rich text); vS.render draws one page
local vS = { lines = {}, rich = {}, done = 0, page = 1, tok = 0, lang = "text", PAGE = 250 }
vS.nav = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -(BH + 6)), Size = UDim2.new(1, 0, 0, NAVH) }, viewer)
vS.prev = button(vS.nav, "", { size = UDim2.fromOffset(NAVH + 12, NAVH), icon = "chevron-left" })
vS.next = button(vS.nav, "", { size = UDim2.fromOffset(NAVH + 12, NAVH), icon = "chevron-right" })
vS.next.AnchorPoint = Vector2.new(1, 0) vS.next.Position = UDim2.new(1, 0, 0, 0)
vS.info = label(vS.nav, "", 11, C.dim, { Position = UDim2.fromOffset(NAVH + 18, 0), Size = UDim2.new(1, -(2 * (NAVH + 12) + 12), 1, 0), TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd })
local vActions = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BH) }, viewer)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, vActions)
local vts = TOUCH and 12 or 11
local vCopy = button(vActions, "Copy", { size = UDim2.new(0.2, -4, 1, 0), order = 1, icon = "copy", textSize = vts, iconSize = IS - 4 })
local vRaw = button(vActions, "Raw", { size = UDim2.new(0.2, -4, 1, 0), order = 2, icon = "link", textSize = vts, iconSize = IS - 4 })
local vSave = button(vActions, "Save", { size = UDim2.new(0.2, -4, 1, 0), order = 3, icon = "save", textSize = vts, iconSize = IS - 4 })
local vClean = button(vActions, "Clean", { size = UDim2.new(0.2, -4, 1, 0), order = 4, icon = "sparkles", textSize = vts, iconSize = IS - 4 })
local vRun = button(vActions, "Run", { accent = true, size = UDim2.new(0.2, -4, 1, 0), order = 5, icon = "play", textSize = vts, iconSize = IS - 4 })
local vFull, findFrom = "", 1
local vCl = { on = false, res = nil }   -- cleaned-code state for the Clean button
vCl.prep = function(code)
    local text = (code:gsub("[%z\1-\8\11\12\14-\31]", ""):gsub("\t", "    "))
    if #text > 400000 then text = text:sub(1, 400000) .. "\n\n[... truncated: " .. #code .. " characters in total - use Copy or Save for the full file ...]" end
    return text
end
vCl.build = function(res)
    local h = { "-- Cleaned by ScriptSearcher (static cleanup - nothing was run)" }
    if res.family then h[#h + 1] = "-- Looks like: " .. res.family .. (res.vm and " (virtual-machine protected)" or "") end
    for _, s in ipairs(res.steps) do h[#h + 1] = "--  * " .. s end
    for _, n in ipairs(res.notes) do h[#h + 1] = "-- NOTE: " .. n end
    if #res.urls > 0 then
        h[#h + 1] = "-- Links found in the code:"
        for _, u in ipairs(res.urls) do h[#h + 1] = "--    " .. u end
    end
    h[#h + 1] = ""
    local parts = { table.concat(h, "\n"), res.text }
    for i, p in ipairs(res.payloads) do
        parts[#parts + 1] = "\n-- ===== Embedded script #" .. i .. " (" .. p.how .. ") =====\n" .. p.text
    end
    return table.concat(parts, "\n")
end
local TextService2 = game:GetService("TextService")
vS.render = function(p, keepScroll)
    vS.tok = vS.tok + 1
    local my = vS.tok
    local lines = vS.lines
    local total = #lines
    local pages = math.max(1, math.ceil(total / vS.PAGE))
    p = math.clamp(p, 1, pages)
    local first, last = (p - 1) * vS.PAGE + 1, math.min(total, p * vS.PAGE)
    while vS.done < last do          -- colour lines up to the end of this page (keeps comment / string state between pages)
        local k = vS.done + 1
        vS.rich[k] = vS.hl(lines[k])
        vS.done = k
        if k % 600 == 0 then
            task.wait()
            if my ~= vS.tok then return end
        end
    end
    vS.page = p
    for _, ch in ipairs(vInner:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    local fmt = "%" .. #tostring(total) .. "d"
    local i, order = first, 0
    while i <= last do
        local nums, parts, size, j = {}, {}, 0, i
        while j <= last and (j == i or size < 6000) do
            nums[#nums + 1] = string.format(fmt, j)
            parts[#parts + 1] = vS.rich[j]
            size = size + #vS.rich[j] + 1
            j = j + 1
        end
        order = order + 1
        local row = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), LayoutOrder = order }, vInner)
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
        label(row, table.concat(nums, "\n"), vSize, C.dim, { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false, LayoutOrder = 1 })
        label(row, table.concat(parts, "\n"), vSize, C.text, { AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false, RichText = true, LayoutOrder = 2 })
        i = j
    end
    vS.info.Text = (api.Lang.info[vS.lang] or api.Lang.info.text).name .. "  \xC2\xB7  " .. first .. "-" .. last .. " / " .. total .. "  \xC2\xB7  page " .. p .. "/" .. pages
    if not keepScroll then vScroll.CanvasPosition = Vector2.new() end
end
vS.prev.Activated:Connect(function() task.spawn(vS.render, vS.page - 1) end)
vS.next.Activated:Connect(function() task.spawn(vS.render, vS.page + 1) end)
local function setViewerText(text, lang)
    vFull, findFrom = text, 1
    vS.lang = lang or "text"
    vS.hl = api.Lang.newHighlighter(vS.lang)
    local body = (text:gsub("\r\n?", "\n"):gsub("\n+$", ""))
    local lines = {}
    for ln in (body .. "\n"):gmatch("(.-)\n") do
        if #ln > 800 then ln = ln:sub(1, 800) .. " ... (+" .. (#ln - 800) .. " more characters)" end
        lines[#lines + 1] = ln
    end
    vS.lines, vS.rich, vS.done = lines, {}, 0
    vS.render(1)
end
openViewer = function(item)
    viewing = item
    vCl.on, vCl.res = false, nil
    vClean.Text = "Clean" vClean.Visible = true vRun.Visible = true
    viewer.Visible = true
    vTitle.Text = tostring(item.title or "")
    vSafety.Text = "Loading..." vSafety.TextColor3 = C.dim
    setViewerText("Loading...", "text")
    task.spawn(function()
        local code, err = getCode(item)
        if viewing ~= item or not viewer.Visible then return end
        if not code then setViewerText("Could not load: " .. tostring(err), "text") vSafety.Text = "" return end
        local lang = api.Lang.of(item, code)
        local info = api.Lang.info[lang]
        setViewerText(vCl.prep(code), lang)
        vClean.Visible = lang == "lua"
        vRun.Visible = info.run == true
        if not info.run then
            vSafety.Text = info.name .. " file - view, copy and save only (it can't be run)" vSafety.TextColor3 = C.dim
            return
        end
        local fs = scanAll(code)
        local nd, nw = 0, 0
        for _, f in ipairs(fs) do if f.level == "danger" then nd = nd + 1 elseif f.level == "warn" then nw = nw + 1 end end
        if viewing ~= item then return end
        if nd > 0 then vSafety.Text = "Safety: " .. nd .. " danger, " .. nw .. " warning(s) - " .. fs[1].text vSafety.TextColor3 = C.accent
        elseif nw > 0 then vSafety.Text = "Safety: " .. nw .. " warning(s) - " .. fs[1].text vSafety.TextColor3 = C.warn
        else vSafety.Text = "Safety: nothing suspicious found" vSafety.TextColor3 = C.good end
    end)
end
local function setVSize(n)
    vSize = math.clamp(n, 8, 20)
    if #vS.lines > 0 then task.spawn(vS.render, vS.page, true) end
end
vSmaller.Activated:Connect(function() setVSize(vSize - 1) end)
vBigger.Activated:Connect(function() setVSize(vSize + 1) end)
local function doFind()
    local needle = vFind.Text
    if needle == "" or vFull == "" then return end
    local jump = needle:match("^:(%d+)$")      -- ":120" jumps to line 120
    local line
    if jump then
        line = math.clamp(tonumber(jump), 1, math.max(1, #vS.lines))
    else
        local lowT, lowN = vFull:lower(), needle:lower()
        local i = lowT:find(lowN, findFrom, true)
        if not i and findFrom > 1 then findFrom = 1 i = lowT:find(lowN, 1, true) end
        if not i then notify("Not found") return end
        findFrom = i + 1
        line = 1
        for _ in vFull:sub(1, i):gmatch("\n") do line = line + 1 end
    end
    task.spawn(function()
        local pg = math.ceil(line / vS.PAGE)
        if pg ~= vS.page then vS.render(pg, true) task.wait() end
        local lh = vSize + 2
        pcall(function() lh = TextService2:GetTextSize("A", vSize, Enum.Font.Code, Vector2.new(100000, 100000)).Y end)
        vScroll.CanvasPosition = Vector2.new(0, math.max(0, (line - (pg - 1) * vS.PAGE - 2) * lh))
        notify("Line " .. line)
    end)
end
vFindB.Activated:Connect(doFind)
vFind.FocusLost:Connect(function(enter) if enter then doFind() end end)
vBack.Activated:Connect(function() viewer.Visible = false viewing = nil end)
vCopy.Activated:Connect(function()
    if not viewing then return end
    if vCl.on and vCl.res then
        if setclipboard then setclipboard(vCl.res.full) notify("Cleaned code copied") else notify("Clipboard not supported") end
        return
    end
    task.spawn(function()
        local code, err = getCode(viewing)
        if not code then notify("Copy failed: " .. tostring(err)) return end
        if setclipboard then setclipboard(code) notify("Code copied") else notify("Clipboard not supported") end
    end)
end)
vRaw.Activated:Connect(function()
    if viewing and viewing.raw and setclipboard then setclipboard(viewing.raw) notify("Raw link copied")
    else notify("No raw link for this script") end
end)
vSave.Activated:Connect(function()
    if not viewing then return end
    local item = viewing
    if vCl.on and vCl.res then
        local path, err = saveScriptFile({ title = tostring(item.title) .. "_cleaned", id = item.id, src = item.src }, vCl.res.full, "lua")
        notify(path and ("Saved cleaned copy to " .. path) or ("Save failed: " .. tostring(err)))
        return
    end
    task.spawn(function()
        local path, err = saveScriptFile(item)
        notify(path and ("Saved to " .. path) or ("Save failed: " .. tostring(err)))
    end)
end)
vRun.Activated:Connect(function() if viewing then runScript(viewing) end end)   -- always runs the ORIGINAL script
vClean.Activated:Connect(function()
    if not viewing then return end
    local item = viewing
    if vCl.on then      -- toggle back to the original text
        vCl.on, vCl.res = false, nil
        vClean.Text = "Clean"
        task.spawn(function()
            local code = getCode(item)
            if viewing ~= item or not code then return end
            setViewerText(vCl.prep(code), "lua")
            vScroll.CanvasPosition = Vector2.new()
        end)
        return
    end
    vSafety.Text = "Cleaning..." vSafety.TextColor3 = C.dim
    task.spawn(function()
        local code, err = getCode(item)
        if not code then notify("Clean failed: " .. tostring(err)) return end
        local ok, res = pcall(api.Deobf.run, code)
        if viewing ~= item then return end
        if not ok or type(res) ~= "table" or type(res.text) ~= "string" then notify("Clean failed: " .. tostring(res)) return end
        res.full = vCl.build(res)
        vCl.on, vCl.res = true, res
        vClean.Text = "Original"
        setViewerText(vCl.prep(res.full), "lua")
        vScroll.CanvasPosition = Vector2.new()
        local nd, nw = 0, 0
        for _, f in ipairs(scanCode(res.full)) do if f.level == "danger" then nd = nd + 1 elseif f.level == "warn" then nw = nw + 1 end end
        local base = res.vm and "VM-protected - only readable parts could be shown. " or ""
        if nd > 0 then vSafety.Text = base .. "Cleaned: " .. nd .. " danger found in the decoded code" vSafety.TextColor3 = C.accent
        elseif nw > 0 then vSafety.Text = base .. "Cleaned: " .. nw .. " warning(s) in the decoded code" vSafety.TextColor3 = C.warn
        elseif #res.steps == 0 then vSafety.Text = base .. "Nothing to decode - this script has no string tricks" vSafety.TextColor3 = C.dim
        else vSafety.Text = base .. "Cleaned (" .. #res.steps .. " step(s)) - nothing suspicious found" vSafety.TextColor3 = C.good end
    end)
end)

-- ===== safety warning overlay =====
confirmBox = new("Frame", { BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 40 }, body)
icon(confirmBox, "shield-alert", IS, C.accent, { Position = UDim2.fromOffset(0, 1) })
label(confirmBox, "SAFETY WARNING", 14, C.accent, { Position = UDim2.fromOffset(IS + 8, 0), Size = UDim2.new(1, -(IS + 8), 0, 22) })
local cSub = label(confirmBox, "", 11, C.dim, { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
local cScroll = new("ScrollingFrame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -(58 + BH + 10)), ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
}, confirmBox)
vlist(cScroll, 6) pad(cScroll, 0, 0, 6, 0)
local cActions = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BH) }, confirmBox)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, cActions)
local cCancel = button(cActions, "Cancel", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "x" })
local cView = button(cActions, "View code", { size = UDim2.new(1 / 3, -4, 1, 0), order = 2, icon = "eye" })
local cRun = button(cActions, "Run anyway", { size = UDim2.new(1 / 3, -4, 1, 0), order = 3, icon = "play" })
local pending
showConfirm = function(d, code, findings)
    pending = { d = d, code = code }
    cSub.Text = tostring(d.title) .. " - this script does things you may not want. Review before running."
    for _, ch in ipairs(cScroll:GetChildren()) do if ch:IsA("TextLabel") then ch:Destroy() end end
    for i, f in ipairs(findings) do
        local tag, col = "INFO", C.dim
        if f.level == "danger" then tag, col = "DANGER", C.accent elseif f.level == "warn" then tag, col = "WARNING", C.warn end
        label(cScroll, tag .. ":  " .. f.text, 12, col, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = i })
    end
    confirmBox.Visible = true
end
cCancel.Activated:Connect(function() confirmBox.Visible = false pending = nil end)
cView.Activated:Connect(function()
    if not pending then return end
    local d, code = pending.d, pending.code
    confirmBox.Visible = false pending = nil
    d.code = d.code or code
    openViewer(d)
end)
cRun.Activated:Connect(function()
    if not pending then return end
    local d, code = pending.d, pending.code
    confirmBox.Visible = false pending = nil
    task.spawn(execCode, d, code)
end)

end

-- stats text shown on cards / details
local function statText(d)
    if d.src == "gh" then
        local t = fmtNum(d.views) .. " stars"
        if d.forks and d.forks > 0 then t = t .. "  \xC2\xB7  " .. fmtNum(d.forks) .. " forks" end
        return t
    end
    if d.views > 0 then return fmtNum(d.views) .. " views" end
    return nil
end

local current
local fileLimit = 30
local buildFiles
buildFiles = function(d)
    for _, ch in ipairs(dFilesBox:GetChildren()) do if not ch:IsA("UIListLayout") then ch:Destroy() end end
    local function msg(t) label(dFilesBox, t, 12, C.dim, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1 }) end
    if not d.detailed then msg("Loading files...") return end
    local files = d.files or {}
    if #files == 0 then
        msg(d.filesErr and ("Could not list files (" .. d.filesErr .. ")") or "No Lua files found in this repo.")
        return
    end
    local filter, dir = (d.filter or ""):lower(), d.dir or ""
    local entries = {}
    if filter ~= "" then
        for _, f in ipairs(files) do
            if f.path:lower():find(filter, 1, true) then entries[#entries + 1] = { kind = "file", f = f } end
        end
    else
        local counts, names, direct = {}, {}, {}
        for _, f in ipairs(files) do
            if dir == "" or f.path:sub(1, #dir) == dir then
                local rest = f.path:sub(#dir + 1)
                local slash = rest:find("/", 1, true)
                if slash then
                    local dn = rest:sub(1, slash - 1)
                    if not counts[dn] then counts[dn] = 0 names[#names + 1] = dn end
                    counts[dn] = counts[dn] + 1
                else
                    direct[#direct + 1] = { kind = "file", f = f }
                end
            end
        end
        table.sort(names)
        if dir ~= "" then entries[#entries + 1] = { kind = "up" } end
        for _, dn in ipairs(names) do entries[#entries + 1] = { kind = "dir", name = dn, count = counts[dn] } end
        for _, e in ipairs(direct) do entries[#entries + 1] = e end
    end
    dFilesH.Text = "LUA FILES (" .. #files .. (d.treeTruncated and "+" or "") .. ")" .. ((dir ~= "" and filter == "") and ("   /" .. dir) or "")
    if #entries == 0 then msg("No matching Lua files.") return end
    for i = 1, math.min(#entries, fileLimit) do
        local e = entries[i]
        if e.kind == "up" then
            local b = button(dFilesBox, "Up one folder", { size = UDim2.new(1, 0, 0, BH - 4), order = i, icon = "corner-left-up" })
            b.Activated:Connect(function()
                d.dir = dir:match("^(.*/)[^/]+/$") or ""
                fileLimit = 30
                buildFiles(d)
            end)
        elseif e.kind == "dir" then
            local b = button(dFilesBox, e.name .. "/   (" .. e.count .. ")", { size = UDim2.new(1, 0, 0, BH - 4), order = i, icon = "folder" })
            b.Activated:Connect(function()
                d.dir = dir .. e.name .. "/"
                fileLimit = 30
                buildFiles(d)
            end)
        else
            local f = e.f
            local row = new("Frame", { BackgroundColor3 = C.raised, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = i }, dFilesBox)
            stroke(row) pad(row, 6, 6, 6, 6) vlist(row, 5)
            label(row, f.path .. "  (" .. fmtNum(f.size) .. " B)", 12, C.text, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 1 })
            local br = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH - 4), LayoutOrder = 2 }, row)
            new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, br)
            local raw = ghRaw(d, f.path)
            local item = { src = "lk", id = raw, raw = raw, title = f.path, game = d.id, views = 0, key = false, verified = false }
            local function fb(text, ic, order, fn, accent)
                local x = button(br, text, { size = UDim2.new(0.25, -3, 1, 0), order = order, icon = ic, accent = accent, textSize = TOUCH and 12 or 11, iconSize = IS - 4 })
                x.Activated:Connect(fn)
            end
            fb("View", "eye", 1, function() openViewer(item) end)
            fb("Raw", "link", 2, function() if setclipboard then setclipboard(raw) notify("Raw link copied") else notify("Clipboard not supported") end end)
            fb("Copy", "copy", 3, function() copyScript(item) end)
            fb("Run", "play", 4, function() runScript(item) end, true)
        end
    end
    if #entries > fileLimit then
        local more = button(dFilesBox, "Show more (" .. (#entries - fileLimit) .. " left)", { size = UDim2.new(1, 0, 0, BH), order = 100000, icon = "chevrons-down" })
        more.Activated:Connect(function() fileLimit = fileLimit + 30 if current == d then buildFiles(d) end end)
    end
end
local filterTick = 0
dFilter:GetPropertyChangedSignal("Text"):Connect(function()
    filterTick = filterTick + 1
    local my = filterTick
    task.delay(0.3, function()
        if my ~= filterTick or not current or current.src ~= "gh" then return end
        current.filter = dFilter.Text
        fileLimit = 30
        buildFiles(current)
    end)
end)

local function fill(d)
    setText(dTitle, d.title, 15)
    local parts = { SRC_NAME[d.src], d.game }
    local st1 = statText(d)
    if st1 then parts[#parts + 1] = st1 end
    if d.likes then parts[#parts + 1] = fmtNum(d.likes) .. " likes" end
    if d.dislikes then parts[#parts + 1] = fmtNum(d.dislikes) .. " dislikes" end
    if d.created then parts[#parts + 1] = (d.src == "gh" and "pushed " or "") .. d.created end
    if d.src == "rx" then parts[#parts + 1] = "roscripts.io" end
    setText(dMeta, table.concat(parts, "  \xC2\xB7  "), 11)
    for _, ch in ipairs(dBadges:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    if d.src == "gh" then
        badge(dBadges, "LUA", C.blue, 1)
        if d.license then badge(dBadges, d.license, C.dim, 2) end
        if d.branch then badge(dBadges, d.branch, C.good, 3) end
    elseif d.src == "lk" or d.src == "file" or d.src == "run" then
        badge(dBadges, api.Lang.tag(d), C.blue, 1)
    else
        badge(dBadges, d.key and "KEY SYSTEM" or "KEYLESS", d.key and C.warn or C.good, 1)
        if d.verified then badge(dBadges, "VERIFIED", C.blue, 2) end
        if d.patched then badge(dBadges, "PATCHED", C.warn, 3) end
    end
    local function none(v) return (v and v:match("%S")) and v or nil end
    setText(dDesc, none(d.desc) or (d.detailed and "No description provided." or "Loading..."), 12)
    local isGh = d.src == "gh"
    dFeatH.Text = isGh and "README" or "FEATURES"
    setText(dFeat, none(d.features) or (d.detailed and (isGh and "No README." or "No features listed.") or "Loading..."), 12)
    dFilesH.Visible = isGh dFilter.Visible = isGh dFilesBox.Visible = isGh
    dFilesH.LayoutOrder = isGh and 7 or 12 dFilter.LayoutOrder = isGh and 8 or 12 dFilesBox.LayoutOrder = isGh and 9 or 12
    dFeatH.LayoutOrder = isGh and 10 or 7 dFeat.LayoutOrder = isGh and 11 or 8
    dFilesH.Text = "LUA FILES"
    if isGh then buildFiles(d) end
    dRun.Visible = not isGh and api.Lang.canRun(d) dCopy.Visible = not isGh dCode.Visible = not isGh
    dLink.Visible = d.page ~= nil
    dFav.Text = isFav(d) and "Unfavorite" or "Favorite"
    dSave.Visible = not isGh
    dSave.Text = d.src == "file" and "Delete file" or "Save file"
    if btnIcon[dSave] then applyIcon(btnIcon[dSave], d.src == "file" and "trash-2" or "save") end
end
local function openDetail(d)
    current = d
    fileLimit = 30
    d.dir = d.dir or ""
    d.filter = ""
    dFilter.Text = ""
    detail.Visible = true
    dScroll.CanvasPosition = Vector2.new()
    dImg.Image = ""
    dNoImg.Text = canImg and (d.image and "LOADING IMAGE..." or "NO IMAGE") or "IMAGES NEED writefile + getcustomasset"
    fill(d)
    loadImage(d.image, dImg)
    if not d.detailed then
        task.spawn(function()
            pcall(fetchDetails, d)
            d.detailed = true
            if current == d and detail.Visible then pcall(fill, d) end
        end)
    end
end
backB.Activated:Connect(function() detail.Visible = false current = nil end)
dRun.Activated:Connect(function() if current then runScript(current) end end)
dCopy.Activated:Connect(function() if current then copyScript(current) end end)
dCode.Activated:Connect(function() if current then openViewer(current) end end)
dLink.Activated:Connect(function()
    if current and current.page and setclipboard then setclipboard(current.page) notify("Link copied")
    else notify("No link available") end
end)
dFav.Activated:Connect(function()
    if not current then return end
    local on = toggleFav(current)
    dFav.Text = on and "Unfavorite" or "Favorite"
    notify(on and "Added to favorites" or "Removed from favorites")
end)
dSave.Activated:Connect(function()
    if not current then return end
    local d = current
    task.spawn(function()
        if d.src == "file" then
            if delfile then
                pcall(delfile, d.id)
                notify("Deleted " .. tostring(d.title))
                detail.Visible = false current = nil
                if api.Reload then api.Reload() end
            else notify("Your executor has no delfile") end
        else
            local path, err = saveScriptFile(d)
            notify(path and ("Saved to " .. path) or ("Save failed: " .. tostring(err)))
        end
    end)
end)

-- result card (click to open details)
local function makeCard(d, order)
    local card = new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = C.raised, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = order }, list)
    stroke(card) pad(card, 8, 7, 8, 7) vlist(card, 5)
    card.MouseEnter:Connect(function() card.BackgroundColor3 = C.panel end)
    card.MouseLeave:Connect(function() card.BackgroundColor3 = C.raised end)
    card:SetAttribute("card", true)
    card.Activated:Connect(function() openDetail(d) end)

    local top = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 1 }, card)
    new("UISizeConstraint", { MinSize = Vector2.new(0, 56) }, top)
    local thumb = new("ImageLabel", { BackgroundColor3 = C.panel, Size = UDim2.fromOffset(56, 56), ScaleType = Enum.ScaleType.Crop }, top)
    stroke(thumb)
    if not (canImg and d.image) then icon(thumb, "image", 22, C.dim, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }) end
    loadImage(d.image, thumb)
    local col = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -(62 + 36), 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, top)
    vlist(col, 3)
    -- favorite star
    local star = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), ZIndex = 3 }, top)
    local starIcon = icon(star, "star", 20, isFav(d) and C.warn or C.dim, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 4 })
    star.Activated:Connect(function()
        local on = toggleFav(d)
        starIcon.ImageColor3 = on and C.warn or C.dim
        notify(on and "Added to favorites" or "Removed from favorites")
        if st and st.src == "fav" and not on then card:Destroy() end
    end)
    label(col, d.title, TOUCH and 14 or 13, C.text, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 1 })
    local parts = { SRC_NAME[d.src] }
    if d.game and d.game ~= "" then parts[#parts + 1] = d.game end
    local stx = statText(d)
    if stx then parts[#parts + 1] = stx end
    label(col, table.concat(parts, "  \xC2\xB7  "), 11, C.dim, { Size = UDim2.new(1, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2 })
    if d.src == "gh" and d.blurb and d.blurb ~= "" then
        label(col, d.blurb, 11, C.text, { Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 3 })
    end

    local bw = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = SHORT and 4 or 3 }, SHORT and col or card)
    wrap(bw, 5)
    if d.src == "gh" then
        badge(bw, "LUA", C.blue, 1)
        if d.license then badge(bw, d.license, C.dim, 2) end
    elseif d.src == "lk" or d.src == "file" then
        badge(bw, api.Lang.tag(d), C.blue, 1)
    else
        badge(bw, d.key and "KEY SYSTEM" or "KEYLESS", d.key and C.warn or C.good, 1)
        if d.verified then badge(bw, "VERIFIED", C.blue, 2) end
        if d.patched then badge(bw, "PATCHED", C.warn, 3) end
    end

    local br = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH), LayoutOrder = 5 }, card)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, br)
    if d.src == "gh" then
        button(br, "Browse files", { accent = true, size = UDim2.new(0.6, -3, 1, 0), order = 1, icon = "folder-open" }).Activated:Connect(function() openDetail(d) end)
        button(br, "Link", { size = UDim2.new(0.4, -3, 1, 0), order = 2, icon = "link" }).Activated:Connect(function()
            if setclipboard and d.page then setclipboard(d.page) notify("Link copied") else notify("Clipboard not supported") end
        end)
    else
        if api.Lang.canRun(d) then
            button(br, "Execute", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "play" }).Activated:Connect(function() runScript(d) end)
        else
            button(br, "Save", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "save" }).Activated:Connect(function()
                task.spawn(function()
                    local path, err = saveScriptFile(d)
                    notify(path and ("Saved to " .. path) or ("Save failed: " .. tostring(err)))
                end)
            end)
        end
        button(br, "Copy", { size = UDim2.new(1 / 3, -4, 1, 0), order = 2, icon = "copy" }).Activated:Connect(function() copyScript(d) end)
        button(br, "Details", { size = UDim2.new(1 / 3, -4, 1, 0), order = 3, icon = "info" }).Activated:Connect(function() openDetail(d) end)
    end
end

-- ===== search state =====
st = { src = "all", q = "", page = 1, key = nil, verified = false, busy = false, thisGame = false, trending = false, sort = "stars", sortBy = nil, hidePatched = true }
local gen = 0
local gameName
task.spawn(function()
    pcall(function() gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
end)

local function remote(s2) return s2 ~= "gh" and s2 ~= "lk" and s2 ~= "fav" and s2 ~= "files" and s2 ~= "run" end
local VIS = {
    all = remote, keyless = remote, key = remote, ver = remote, snew = remote, sview = remote,
    nopatch = function(s2) return s2 == "sb" or s2 == "rs" or s2 == "all" end,
    game = function(s2) return remote(s2) or s2 == "gh" end,
    trend = function(s2) return s2 == "rx" end,
    stars = function(s2) return s2 == "gh" end,
    updated = function(s2) return s2 == "gh" end,
}
local PLACEHOLDER = {
    gh = "Search Lua repos on GitHub...", lk = "Paste a link to any code file (Lua, HTML, CSS, Java...)",
    fav = "Filter favorites...", files = "Filter saved files...",
}
local runPanel   -- built further down

local function paint()
    for key, b in pairs(srcBtns) do
        local on = key == st.src
        b.BackgroundColor3 = on and C.accent or C.raised
        setBtnColor(b, on and C.bg or C.text)
    end
    local function set(id, on)
        chips[id].s.Color = on and C.accent or C.line
        chips[id].b.TextColor3 = on and C.accent or C.dim
        chips[id].icon.ImageColor3 = on and C.accent or C.dim
    end
    set("all", st.key == nil) set("keyless", st.key == false) set("key", st.key == true) set("ver", st.verified)
    set("game", st.thisGame) set("trend", st.trending) set("stars", st.sort == "stars") set("updated", st.sort == "updated")
    set("snew", st.sortBy == "new") set("sview", st.sortBy == "views") set("nopatch", st.hidePatched)
    local anyChip = false
    for id, c in pairs(chips) do
        local v = VIS[id](st.src)
        c.b.Visible = v
        if v then anyChip = true end
    end
    local run = st.src == "run"
    local cr = st.src == "cr"
    chipRow.Visible = anyChip and not run and not cr
    searchBox.Visible = not run and not cr goB.Visible = not run and not cr histB.Visible = not run and not cr
    list.Visible = not run and not cr
    if runPanel then runPanel.Visible = run end
    if api.crPanel then api.crPanel.Visible = cr end
    searchBox.PlaceholderText = PLACEHOLDER[st.src] or "Search scripts..."
    credit.Visible = st.src == "rx" or st.src == "all"
end

local function load(reset)
    if st.src == "run" or st.src == "cr" then return end   -- these tabs have no search
    if reset then detail.Visible = false viewer.Visible = false confirmBox.Visible = false current = nil viewing = nil end
    if st.busy and not reset then return end
    gen = gen + 1
    local myGen = gen
    st.busy = true
    if reset then
        st.page = 1
        for _, ch in ipairs(list:GetChildren()) do if ch:GetAttribute("card") then ch:Destroy() end end
        list.CanvasPosition = Vector2.new()
    end
    setNote("Loading...")
    moreB.Visible = false
    task.spawn(function()
        local q = st.q
        if st.thisGame and gameName and remote(st.src) or (st.thisGame and gameName and st.src == "gh") then q = (q == "" and gameName) or (q .. " " .. gameName) end
        local f = {
            key = st.key, verified = st.verified, sort = st.sort, sortBy = st.sortBy, hidePatched = st.hidePatched,
            placeId = (st.thisGame and remote(st.src)) and game.PlaceId or nil,
            trending = st.trending and st.src == "rx",
        }
        local fn = QUERY[st.src] or sbQuery
        local ok, out, more = pcall(fn, q, st.page, f)
        if myGen ~= gen or not list.Parent then return end
        st.busy = false
        if not ok then setNote("Error: " .. tostring(out)) return end
        if out == nil then setNote(tostring(more or "Request failed")) return end
        for i, d in ipairs(out) do makeCard(d, (st.page - 1) * 100 + i) end
        setNote((#out == 0 and st.page == 1) and "No scripts found." or "")
        moreB.Visible = more == true
    end)
end
api.Reload = function() load(true) end

local function doSearch()
    st.q = (searchBox.Text:gsub("^%s+", ""):gsub("%s+$", ""))
    if st.src ~= "fav" and st.src ~= "files" and st.src ~= "run" then addHistory(st.src, st.q) end
    load(true)
end

goB.Activated:Connect(doSearch)
searchBox.FocusLost:Connect(function(enter) if enter then doSearch() end end)
moreB.Activated:Connect(function() st.page = st.page + 1 load(false) end)
for key, b in pairs(srcBtns) do
    b.Activated:Connect(function() st.src = key paint() load(true) end)
end
chip("all", "All", "layout-grid", 1).Activated:Connect(function() st.key = nil paint() load(true) end)
chip("keyless", "Keyless", "unlock", 2).Activated:Connect(function() st.key = false paint() load(true) end)
chip("key", "Key system", "key-round", 3).Activated:Connect(function() st.key = true paint() load(true) end)
chip("ver", "Verified", "badge-check", 4).Activated:Connect(function() st.verified = not st.verified paint() load(true) end)
chip("game", "This game", "gamepad-2", 5).Activated:Connect(function() st.thisGame = not st.thisGame paint() load(true) end)
chip("trend", "Trending", "trending-up", 6).Activated:Connect(function() st.trending = not st.trending paint() load(true) end)
chip("stars", "Most stars", "star", 7).Activated:Connect(function() st.sort = "stars" paint() load(true) end)
chip("updated", "Recently updated", "clock", 8).Activated:Connect(function() st.sort = "updated" paint() load(true) end)
chip("snew", "Newest", "sparkles", 9).Activated:Connect(function() if st.sortBy == "new" then st.sortBy = nil else st.sortBy = "new" end paint() load(true) end)
chip("sview", "Top views", "eye", 10).Activated:Connect(function() if st.sortBy == "views" then st.sortBy = nil else st.sortBy = "views" end paint() load(true) end)
chip("nopatch", "Hide patched", "ban", 11).Activated:Connect(function() st.hidePatched = not st.hidePatched paint() load(true) end)

do
-- ===== API keys panel (gear button) =====
local keysPanel = new("ScrollingFrame", {
    BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 30, ScrollBarThickness = 4,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
}, body)
vlist(keysPanel, 8) pad(keysPanel, 0, 0, 6, 0)
label(keysPanel, "UI SIZE", 13, C.accent, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = -3 })
local sizeRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH), LayoutOrder = -2 }, keysPanel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, sizeRow)
local sMinus = button(sizeRow, "", { size = UDim2.new(0.25, -4, 1, 0), order = 1, icon = "minus" })
local sLabel = label(sizeRow, "100%", TOUCH and 15 or 13, C.text, { Size = UDim2.new(0.25, -4, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2 })
local sPlus = button(sizeRow, "", { size = UDim2.new(0.25, -4, 1, 0), order = 3, icon = "plus" })
local sReset = button(sizeRow, "", { size = UDim2.new(0.25, -4, 1, 0), order = 4, icon = "rotate-ccw" })
local function showScale() sLabel.Text = math.floor(uiScale.Scale * 100 + 0.5) .. "%" end
showScale()
sMinus.Activated:Connect(function() setScale(uiScale.Scale - 0.1, true) showScale() end)
sPlus.Activated:Connect(function() setScale(uiScale.Scale + 0.1, true) showScale() end)
sReset.Activated:Connect(function() setScale(1, true) showScale() end)
local safeB = button(keysPanel, "", { size = UDim2.new(1, 0, 0, BH), order = -1, icon = "shield-check" })
local function showSafe()
    safeB.Text = DATA.safety and "Safety check before running: ON" or "Safety check before running: OFF"
    if btnIcon[safeB] then applyIcon(btnIcon[safeB], DATA.safety and "shield-check" or "shield-off") end
    setBtnColor(safeB, DATA.safety and C.good or C.warn)
end
showSafe()
safeB.Activated:Connect(function() DATA.safety = not DATA.safety saveData() showSafe() end)
label(keysPanel, "OPTIONAL API KEYS", 13, C.accent, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 })
label(keysPanel, "Keys only raise rate limits. They are saved on this device in workspace/ScriptSearcher/keys.json. Leave a box empty to keep the saved key.", 11, C.dim, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2 })
local function keyBox(order)
    local tb = new("TextBox", {
        BackgroundColor3 = C.raised, Text = "", PlaceholderColor3 = C.dim, TextColor3 = C.text, ClearTextOnFocus = false, FontFace = FONT,
        TextSize = TOUCH and 14 or 12, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, BH), LayoutOrder = order, ClipsDescendants = true,
    }, keysPanel)
    stroke(tb) pad(tb, 10, 0, 10, 0)
    return tb
end
local kRx, kGh = keyBox(3), keyBox(4)
local function keyHints()
    kRx.PlaceholderText = KEYS.roscripts ~= "" and "RoScripts key saved (paste to replace)" or "RoScripts API key (rk_live_...)"
    kGh.PlaceholderText = KEYS.github ~= "" and "GitHub token saved (paste to replace)" or "GitHub token (optional)"
end
keyHints()
local kRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH), LayoutOrder = 5 }, keysPanel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, kRow)
local kSave = button(kRow, "Save", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "save" })
local kClear = button(kRow, "Clear", { size = UDim2.new(1 / 3, -4, 1, 0), order = 2, icon = "trash-2" })
local kClose = button(kRow, "Close", { size = UDim2.new(1 / 3, -4, 1, 0), order = 3, icon = "x" })
kSave.Activated:Connect(function()
    local rx, gh = kRx.Text:gsub("%s", ""), kGh.Text:gsub("%s", "")
    if rx ~= "" then KEYS.roscripts = rx end
    if gh ~= "" then KEYS.github = gh end
    kRx.Text, kGh.Text = "", ""
    saveKeys() keyHints() notify("Keys saved")
end)
kClear.Activated:Connect(function()
    KEYS.roscripts, KEYS.github = "", ""
    kRx.Text, kGh.Text = "", ""
    saveKeys() keyHints() notify("Keys cleared")
end)
kClose.Activated:Connect(function() keysPanel.Visible = false end)
gearB.Activated:Connect(function() keysPanel.Visible = not keysPanel.Visible end)

end

do
-- ===== recent searches panel (clock button next to the search box) =====
local histPanel = new("ScrollingFrame", {
    BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 30, ScrollBarThickness = 4,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
}, body)
vlist(histPanel, 6) pad(histPanel, 0, 0, 6, 0)
label(histPanel, "RECENT SEARCHES", 13, C.accent, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0 })
local function rebuildHistory()
    for _, ch in ipairs(histPanel:GetChildren()) do if ch:GetAttribute("hist") then ch:Destroy() end end
    if #DATA.history == 0 then
        label(histPanel, "Nothing yet - your searches will show up here.", 12, C.dim, { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1 }):SetAttribute("hist", true)
    end
    for i, h in ipairs(DATA.history) do
        local b = button(histPanel, (SRC_NAME[h.src] or tostring(h.src)) .. ": " .. tostring(h.q), { size = UDim2.new(1, 0, 0, BH), order = i, icon = "search" })
        b:SetAttribute("hist", true)
        b.Activated:Connect(function()
            histPanel.Visible = false
            st.src = h.src
            searchBox.Text = h.q
            paint()
            doSearch()
        end)
    end
end
local hRow = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH), LayoutOrder = 100000 }, histPanel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, hRow)
button(hRow, "Clear history", { size = UDim2.new(0.5, -3, 1, 0), order = 1, icon = "trash-2" }).Activated:Connect(function()
    DATA.history = {} saveData() rebuildHistory()
end)
button(hRow, "Close", { accent = true, size = UDim2.new(0.5, -3, 1, 0), order = 2, icon = "x" }).Activated:Connect(function() histPanel.Visible = false end)
histB.Activated:Connect(function() rebuildHistory() histPanel.Visible = true end)

end

do
-- ===== Run box: paste or type Lua and run it (goes through the same safety check) =====
runPanel = new("Frame", { BackgroundColor3 = C.bg, Position = UDim2.fromOffset(0, BH + 6), Size = UDim2.new(1, 0, 1, -(BH + 6)), Visible = false, ZIndex = 5 }, body)
label(runPanel, "RUN BOX - paste or type Lua, then run it", 12, C.accent, { Size = UDim2.new(1, 0, 0, 18) })
local rBox = new("TextBox", {
    BackgroundColor3 = C.panel, Text = "", PlaceholderText = "-- paste or type Lua code here", PlaceholderColor3 = C.dim, TextColor3 = C.text,
    MultiLine = true, ClearTextOnFocus = false, TextWrapped = true, FontFace = FONT, TextSize = TOUCH and 13 or 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 1, -(22 + BH + 8)),
}, runPanel)
stroke(rBox) pad(rBox, 8, 6, 8, 6)
local rRow = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BH) }, runPanel)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, rRow)
button(rRow, "Run", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "play" }).Activated:Connect(function()
    local code = rBox.Text
    if not code:match("%S") then notify("Nothing to run") return end
    task.spawn(guardedRun, { title = "Run box", src = "run", id = "runbox", code = code }, code)
end)
button(rRow, "Save", { size = UDim2.new(1 / 3, -4, 1, 0), order = 2, icon = "save" }).Activated:Connect(function()
    local code = rBox.Text
    if not code:match("%S") then notify("Nothing to save") return end
    local path, err = saveScriptFile({ title = "runbox", id = tostring(os.time()), src = "run" }, code)
    notify(path and ("Saved to " .. path) or ("Save failed: " .. tostring(err)))
end)
button(rRow, "Clear", { size = UDim2.new(1 / 3, -4, 1, 0), order = 3, icon = "trash-2" }).Activated:Connect(function() rBox.Text = "" end)
end


do
-- ===== Credits tab =====
local crPanel = new("ScrollingFrame", {
    Name = "CreditsPanel", BackgroundColor3 = C.bg, Position = UDim2.fromOffset(0, BH + 6), Size = UDim2.new(1, 0, 1, -(BH + 6)),
    Visible = false, ZIndex = 5, ScrollBarThickness = TOUCH and 6 or 4, ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Active = true,
}, body)
vlist(crPanel, 8) pad(crPanel, 0, 2, 8, 6)
label(crPanel, "CREDITS", TOUCH and 15 or 13, C.accent, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1, ZIndex = 6 })
local function crBox(text, color, order)
    local f = new("Frame", { BackgroundColor3 = C.panel, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = order, ZIndex = 6 }, crPanel)
    stroke(f, color) pad(f, 10, 10, 10, 10)
    label(f, text, TOUCH and 14 or 12, C.text, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7 })
end
crBox("THIS SCRIPT WAS MADE BY JLua In Scriptblox, Removing This Tab Will Get Your Script Site In Any ScriptHub Site Removed Immediately", C.accent, 2)
crBox("If Your A Staff Or Paid Reviewer In Any Of The ScriptHub Site Please Look For The Code ,If The Info Tab Is Removed Don't Accept The Script!", C.warn, 3)
api.crPanel = crPanel
end

paint()
load(true)

do
-- ===== floating toggle button (brings the UI back after you hide it) =====
local FB = TOUCH and 54 or 44
local fab = new("TextButton", {
    Name = "ToggleButton", AutoButtonColor = false, Text = "", FontFace = FONT, TextSize = 14, TextColor3 = C.bg,
    BackgroundColor3 = C.accent, Size = UDim2.fromOffset(FB, FB), AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.fromOffset(12, math.floor(vp.Y * 0.45)), ZIndex = 600,
}, gui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fab)
stroke(fab, C.text)
local fabIcon = icon(fab, "x", FB - 24, C.bg, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 601 })
task.spawn(function()
    while not lucideReady do task.wait(0.2) end
    if not Lucide then fab.Text = "SS" end   -- no icon library: show text instead
end)

local function setOpen(on)
    win.Visible = on
    fab.BackgroundColor3 = on and C.raised or C.accent
    fabIcon.ImageColor3 = on and C.accent or C.bg
    fab.TextColor3 = on and C.accent or C.bg
    if Lucide then applyIcon(fabIcon, on and "x" or "scroll-text") end
end
api.SetOpen = setOpen
api.Toggle = function() setOpen(not win.Visible) end

-- tap = toggle, drag = move the button anywhere on screen
fab.InputBegan:Connect(function(i)
    if not isPress(i) then return end
    local start = Vector2.new(i.Position.X, i.Position.Y)
    local p0 = fab.Position
    local moved = false
    local mc, ec
    mc = UIS.InputChanged:Connect(function(m)
        if not isMove(m) then return end
        local d = Vector2.new(m.Position.X, m.Position.Y) - start
        if d.Magnitude > 8 then moved = true end
        if moved then
            local cam = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vp
            local x = math.clamp(p0.X.Offset + d.X, 0, cam.X - FB)
            local y = math.clamp(p0.Y.Offset + d.Y, 0, cam.Y - FB)
            fab.Position = UDim2.fromOffset(x, y)
        end
    end)
    ec = UIS.InputEnded:Connect(function(e)
        if not isPress(e) then return end
        mc:Disconnect() ec:Disconnect()
        if not moved then setOpen(not win.Visible) end
    end)
end)

-- ===== resize handle (bottom-right corner of the window) =====
local GS = TOUCH and 34 or 22
local grip = new("TextButton", {
    Text = "", AutoButtonColor = false, BackgroundColor3 = C.raised, BackgroundTransparency = 0.15, Size = UDim2.fromOffset(GS, GS),
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), ZIndex = 500,
}, win)
stroke(grip, C.line)
icon(grip, "move-diagonal-2", GS - 10, C.dim, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 501 })
win:GetPropertyChangedSignal("Size"):Connect(function() grip.Visible = win.Size.Y.Offset > HH + 12 end)
grip.InputBegan:Connect(function(i)
    if not isPress(i) then return end
    local start = Vector2.new(i.Position.X, i.Position.Y)
    local w0, h0, p0 = W, H, win.Position
    local mc, ec
    mc = UIS.InputChanged:Connect(function(m)
        if not isMove(m) then return end
        local sc = uiScale.Scale
        local d = (Vector2.new(m.Position.X, m.Position.Y) - start) / sc
        local cam = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vp
        W = math.clamp(w0 + d.X, 260, math.max(260, (cam.X - 8) / sc))
        H = math.clamp(h0 + d.Y, 200, math.max(200, (cam.Y - 8) / sc))
        win.Size = UDim2.fromOffset(W, H)
        win.Position = UDim2.new(p0.X.Scale, p0.X.Offset + (W - w0) / 2, p0.Y.Scale, p0.Y.Offset)
    end)
    ec = UIS.InputEnded:Connect(function(e)
        if not isPress(e) then return end
        mc:Disconnect() ec:Disconnect()
    end)
end)

-- PC: RightShift also toggles
local keyConn = UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then setOpen(not win.Visible) end
end)
api.Unload = function()
    pcall(function() keyConn:Disconnect() end)
    pcall(function() gui:Destroy() end)
end
setOpen(true)
end
