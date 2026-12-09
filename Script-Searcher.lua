-- Script Searcher
--[[
    THIS SCRIPT WAS MADE BY JLua In Scriptblox, Removing This Tab Will Get Your Script Site In Any ScriptHub Site Removed Immediately

    If Your A Staff Or Paid Reviewer In Any Of The ScriptHub Site Please Look For The Code ,If The Info Tab Is Removed Don't Accept The Script!
    (The tab is the "Credits" tab - search this file for "credits tab content")
]]
-- Search ScriptBlox / RScripts / RoScripts / RobloxScripts / Pastebin (Lua only) / GitHub + GitLab + Codeberg (Lua repos), or paste a link.
-- Links work with or without https:// (pastebin.com/abc, github.com/user/repo/blob/main/x.lua ...) from ANY tab.
-- Browse details, view code, copy raw links, Execute or Copy.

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
local SRC_NAME = { all = "All sources", sb = "ScriptBlox", rs = "RScripts", rx = "RoScripts", rb = "RobloxScripts", pb = "Pastebin Lua", gh = "GitHub", gl = "GitLab", cb = "Codeberg", lk = "Link", cr = "Credits" }
local SRC_ORDER = { "all", "sb", "rs", "rx", "rb", "pb", "gh", "gl", "cb", "lk", "cr" }
local REPO = { gh = true, gl = true, cb = true }   -- sources that list repositories (browse Lua files inside)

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
        likes = tonumber(s.likeCount), dislikes = tonumber(s.dislikeCount),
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
    for _, s in ipairs(list) do if type(s) == "table" and not s.isPatched then out[#out + 1] = mapSB(s) end end
    return out, #list >= 20
end

local RS_BASES = { "https://rscripts.net/api/v2/scripts", "https://api.rscripts.net/v1/scripts" }
local function rsQuery(q, page, f)
    local params = "page=" .. page .. "&orderBy=date&sort=desc&notPaid=true&unpatched=true"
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

-- GitLab (gitlab.com/api/v4, no key): public projects whose language is Lua
local function encPath(path)
    return (path:gsub("[^%w%-%._~/]", function(c) return string.format("%%%02X", c:byte()) end))
end
local function sortFiles(files)
    table.sort(files, function(a, b)
        local da, db = select(2, a.path:gsub("/", "")), select(2, b.path:gsub("/", ""))
        if da ~= db then return da < db end
        return a.path:lower() < b.path:lower()
    end)
end
local function isLuaPath(p)
    local lp = p:lower()
    return lp:match("%.lua$") ~= nil or lp:match("%.luau$") ~= nil
end
local function topicText(blurb, topics)
    return blurb .. (#topics > 0 and ("\n\nTopics: " .. table.concat(topics, ", ")) or "")
end
local function mapGL(r)
    local ns = type(r.namespace) == "table" and r.namespace or {}
    local topics = type(r.topics) == "table" and r.topics or (type(r.tag_list) == "table" and r.tag_list or {})
    local blurb = type(r.description) == "string" and r.description or ""
    local readme = type(r.readme_url) == "string" and r.readme_url:gsub("/%-/blob/", "/-/raw/"):gsub("/blob/", "/-/raw/") or nil
    return {
        src = "gl", id = tostring(r.path_with_namespace or ""), pid = r.id, title = tostring(r.name or r.path or "project"),
        game = tostring(ns.full_path or ns.name or ""), views = tonumber(r.star_count) or 0, forks = tonumber(r.forks_count) or 0,
        key = false, verified = false, blurb = blurb, desc = topicText(blurb, topics),
        image = absUrl("https://gitlab.com", r.avatar_url or ns.avatar_url), created = type(r.last_activity_at) == "string" and r.last_activity_at:sub(1, 10) or nil,
        branch = tostring(r.default_branch or "main"), page = r.web_url, readme = readme, detailed = false,
    }
end
local function glQuery(q, page, f)
    local order = f.sort == "updated" and "last_activity_at" or "star_count"
    local url = "https://gitlab.com/api/v4/projects?with_programming_language=Lua&order_by=" .. order .. "&sort=desc&per_page=20&page=" .. page
    if q ~= "" then url = url .. "&search=" .. enc(q) end
    local d, err = jget(url)
    if not d then
        local e = tostring(err)
        if e:find("429") then return nil, "GitLab rate limit reached - wait a minute and try again" end
        return nil, "GitLab unavailable (" .. e .. ")"
    end
    local out = {}
    for _, r in ipairs(d) do
        if type(r) == "table" and r.path_with_namespace then out[#out + 1] = mapGL(r) end
    end
    return out, #d >= 20
end
local function glDetails(d)
    if d.readme then
        local rd = httpGet(d.readme, {})
        if type(rd) == "string" and rd:match("%S") and not rd:find("^%s*<") then d.features = rd end
    end
    local files, truncated = {}, false
    for page = 1, 5 do
        local tr, terr = jget("https://gitlab.com/api/v4/projects/" .. tostring(d.pid) .. "/repository/tree?recursive=true&per_page=100&ref=" .. enc(d.branch) .. "&page=" .. page)
        if not tr then
            if page == 1 then d.filesErr = tostring(terr) end
            break
        end
        for _, e in ipairs(tr) do
            if type(e) == "table" and e.type == "blob" and type(e.path) == "string" and isLuaPath(e.path) then
                files[#files + 1] = { path = e.path, size = 0 }
            end
        end
        if #tr < 100 then break end
        if page == 5 then truncated = true end
    end
    sortFiles(files)
    d.files, d.treeTruncated = files, truncated
end

-- Codeberg (Forgejo / Gitea API, no key). Repo search has no language filter, so Lua repos are filtered here:
-- a search can show fewer than 50 repos per page - press "Load more" to keep going.
local CB_HOST = "https://codeberg.org"
local function mapCB(r)
    local o = type(r.owner) == "table" and r.owner or {}
    local topics = type(r.topics) == "table" and r.topics or {}
    local blurb = type(r.description) == "string" and r.description or ""
    local av = (type(r.avatar_url) == "string" and r.avatar_url ~= "") and r.avatar_url or o.avatar_url
    return {
        src = "cb", id = tostring(r.full_name or ""), title = tostring(r.name or r.full_name or "repo"), game = tostring(o.login or o.username or ""),
        views = tonumber(r.stars_count) or 0, forks = tonumber(r.forks_count) or 0, key = false, verified = false,
        blurb = blurb, desc = topicText(blurb, topics), image = av,
        created = type(r.updated_at) == "string" and r.updated_at:sub(1, 10) or nil,
        branch = tostring(r.default_branch or "main"), page = r.html_url, detailed = false,
    }
end
local function cbQuery(q, page, f)
    local sort = f.sort == "updated" and "updated" or "stars"
    local url = CB_HOST .. "/api/v1/repos/search?q=" .. enc(q ~= "" and q or "lua") .. "&includeDesc=true&sort=" .. sort .. "&order=desc&limit=50&page=" .. page
    local d, err = jget(url)
    if not d then
        local e = tostring(err)
        if e:find("429") then return nil, "Codeberg rate limit reached - wait a minute and try again" end
        return nil, "Codeberg unavailable (" .. e .. ")"
    end
    local list = type(d.data) == "table" and d.data or d
    local out = {}
    for _, r in ipairs(list) do
        if type(r) == "table" and r.full_name then
            local lang = tostring(r.language or ""):lower()
            if lang == "lua" or lang == "luau" then out[#out + 1] = mapCB(r) end
        end
    end
    return out, #list >= 50
end
local function cbDetails(d)
    local rd = httpGet(CB_HOST .. "/" .. d.id .. "/raw/branch/" .. d.branch .. "/README.md", {})
    if type(rd) == "string" and rd:match("%S") and not rd:find("^%s*<") then d.features = rd end
    local tr, terr = jget(CB_HOST .. "/api/v1/repos/" .. d.id .. "/git/trees/" .. enc(d.branch) .. "?recursive=true&per_page=1000")
    local files = {}
    if tr and type(tr.tree) == "table" then
        for _, e in ipairs(tr.tree) do
            if type(e) == "table" and e.type == "blob" and type(e.path) == "string" and isLuaPath(e.path) then
                files[#files + 1] = { path = e.path, size = tonumber(e.size) or 0 }
            end
        end
        d.treeTruncated = tr.truncated == true
    else
        d.filesErr = tostring(terr)
    end
    sortFiles(files)
    d.files = files
end
local function repoRaw(d, path)
    if d.src == "gl" then return "https://gitlab.com/" .. d.id .. "/-/raw/" .. d.branch .. "/" .. encPath(path) end
    if d.src == "cb" then return CB_HOST .. "/" .. d.id .. "/raw/branch/" .. d.branch .. "/" .. encPath(path) end
    return ghRaw(d, path)
end

-- Link: paste Pastebin / GitHub / Gist / any raw URL  (https:// is optional)
local function looksLikeLink(s)
    s = (s:gsub("^%s+", ""):gsub("%s+$", ""))
    if s == "" or s:find("%s") then return false end
    if s:find("^https?://") then return true end
    local host = s:match("^([%w%-]+%.[%w%-%.]+)/.+$")      -- domain.tld/something
    return host ~= nil and host:match("%.%a%a+$") ~= nil
end
local function fixLink(u)
    u = (u:gsub("^%s+", ""):gsub("%s+$", ""))
    if not u:find("^https?://") then u = "https://" .. (u:gsub("^/+", "")) end
    return (u:gsub("^(https?://)www%.", "%1"))
end
local function normalizeLink(u)
    local b = (u:gsub("[?#].*$", ""))
    local pb = b:match("^https?://pastebin%.com/(%w+)/?$")
    if pb then return "https://pastebin.com/raw/" .. pb end
    local gu, gr, gb, gp = b:match("^https?://github%.com/([^/]+)/([^/]+)/blob/([^/]+)/(.+)$")
    if gu then return "https://raw.githubusercontent.com/" .. gu .. "/" .. gr .. "/" .. gb .. "/" .. gp end
    local su, sid = b:match("^https?://gist%.github%.com/([^/]+)/(%w+)/?$")
    if su then return "https://gist.githubusercontent.com/" .. su .. "/" .. sid .. "/raw" end
    return u
end
local function lkQuery(q)
    if q == "" then return nil, "Paste a script link (Pastebin, GitHub file, Gist or any raw URL) - https:// is optional" end
    if not looksLikeLink(q) then return nil, "That doesn't look like a link. Try pastebin.com/xxxxxxxx or github.com/user/repo/blob/main/file.lua" end
    local full = fixLink(q)
    if full:match("^https?://github%.com/[^/]+/[^/]+/?$") then
        return nil, "That is a repo page - search it in the GitHub tab, or paste a link to a .lua file"
    end
    local raw = normalizeLink(full)
    local title = (raw:match("([^/]+)$") or raw):gsub("%?.*$", "")
    return { {
        src = "lk", id = raw, title = title, game = raw:match("^https?://([^/]+)") or "link", views = 0, key = false, verified = false,
        raw = raw, desc = "Script loaded from a link:\n" .. raw, page = full, detailed = true,
    } }, false
end

-- Pastebin (Lua only). Pastebin has no public search API, so this reads the public Lua archive
-- (pastebin.com/archive/lua), downloads each paste and keeps only real Roblox scripts. Typing words filters
-- by title / code. Pastes are cached, so View / Execute / Copy are instant.
local PB_ROBLOX = {
    "game:GetService", "game:HttpGet", "game%.Players", "game%.Workspace", "game%.Lighting", "game%.ReplicatedStorage",
    "Instance%.new", "LocalPlayer", "getgenv", "ReplicatedStorage", "HumanoidRootPart", "FireServer", "InvokeServer",
    "Drawing%.new", "hookfunction", "hookmetamethod", "firetouchinterest", "fireclickdetector", "fireproximityprompt",
    "Enum%.KeyCode", "Enum%.Material", "RunService", "UserInputService", "TweenService", "task%.wait", "task%.spawn",
    "workspace%.CurrentCamera", "[Rr][Oo][Bb][Ll][Oo][Xx]",
}
local PB_SKIP = { archive = true, messages = true, settings = true, projects = true, languages = true, trending = true, tools = true }
local PB = { list = nil, stamp = 0, info = {}, cursor = 1 }

local function isRobloxLua(body)
    local head = #body > 300000 and body:sub(1, 300000) or body
    for _, p in ipairs(PB_ROBLOX) do if head:find(p) then return true end end
    return false
end
local function htmlText(s)
    s = s:gsub("<[^>]*>", "")
    s = s:gsub("&amp;", "&"):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&#0?39;", "'")
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
local function pbParseArchive(html)
    local out, at = {}, {}
    for id, inner in html:gmatch('<a%s+[^>]-href="/(%w+)"[^>]*>(.-)</a>') do
        if #id == 8 and not PB_SKIP[id:lower()] then
            local title = htmlText(inner)
            if at[id] then
                if out[at[id]].title == "Untitled" and title ~= "" then out[at[id]].title = title end
            else
                out[#out + 1] = { id = id, title = title ~= "" and title or "Untitled" }
                at[id] = #out
            end
        end
    end
    return out
end
local function pbLoadList()
    if PB.list and os.time() - PB.stamp < 120 then return true end
    local html, code = httpGet("https://pastebin.com/archive/lua", { Accept = "text/html" })
    if not html then return nil, "HTTP " .. tostring(code) end
    local list = pbParseArchive(html)
    if #list == 0 then return nil, "no pastes found on the Lua archive page" end
    PB.list, PB.stamp = list, os.time()
    return true
end
local function pbFetchBodies(batch)
    local pending = 0
    for _, it in ipairs(batch) do
        if PB.info[it.id] == nil then
            pending = pending + 1
            task.spawn(function()
                local body = httpGet("https://pastebin.com/raw/" .. it.id, {})
                if type(body) == "string" and body ~= "" and not body:find("^%s*<[!%a]") then
                    PB.info[it.id] = { body = body, rb = isRobloxLua(body) }
                end
                pending = pending - 1
            end)
        end
    end
    local t0 = os.clock()
    while pending > 0 and os.clock() - t0 < 20 do task.wait(0.1) end
end
local function pbMatches(words, title, body)
    if #words == 0 then return true end
    local tl, bl = title:lower(), nil
    for _, w in ipairs(words) do
        if not tl:find(w, 1, true) then
            bl = bl or body:lower()
            if not bl:find(w, 1, true) then return false end
        end
    end
    return true
end
local function pbQuery(q, page, f)
    if page == 1 then PB.cursor = 1 end
    local ok, err = pbLoadList()
    if not ok then return nil, "Pastebin unavailable (" .. tostring(err) .. ") - try again, or paste a pastebin.com link" end
    local words = {}
    for w in q:lower():gmatch("%S+") do words[#words + 1] = w end
    local cap = #words == 0 and 40 or 100
    local out, scanned, bad = {}, 0, 0
    while #out < 20 and PB.cursor <= #PB.list and scanned < cap do
        local batch = {}
        for i = PB.cursor, math.min(PB.cursor + 11, #PB.list) do batch[#batch + 1] = PB.list[i] end
        PB.cursor = PB.cursor + #batch
        scanned = scanned + #batch
        pbFetchBodies(batch)
        for _, it in ipairs(batch) do
            local inf = PB.info[it.id]
            if not inf then
                bad = bad + 1
            elseif inf.rb and pbMatches(words, it.title, inf.body) then
                local _, lines = inf.body:gsub("\n", "")
                out[#out + 1] = {
                    src = "pb", id = it.id, title = it.title, game = "pastebin.com/" .. it.id, views = 0, key = false, verified = false,
                    raw = "https://pastebin.com/raw/" .. it.id, code = inf.body, page = "https://pastebin.com/" .. it.id, detailed = true,
                    desc = "Roblox Lua script from Pastebin\n" .. (lines + 1) .. " lines  -  " .. #inf.body .. " characters\nhttps://pastebin.com/" .. it.id,
                }
            end
        end
    end
    if #out == 0 and scanned > 0 and bad == scanned then
        return nil, "Pastebin blocked the requests - wait a minute and try again, or paste a pastebin.com link"
    end
    return out, PB.cursor <= #PB.list
end

local QUERY = { sb = sbQuery, rs = rsQuery, rx = rxQuery, rb = rbQuery, pb = pbQuery, gh = ghQuery, gl = glQuery, cb = cbQuery, lk = lkQuery }

-- All sources at once: ScriptBlox + RScripts + RoScripts + RobloxScripts, results interleaved
local ALL_SOURCES = { "sb", "rs", "rx", "rb" }
QUERY.all = function(q, page, f)
    local results, failed, anyMore, pending = {}, {}, false, #ALL_SOURCES
    for i, key in ipairs(ALL_SOURCES) do
        task.spawn(function()
            local ok, out, m = pcall(QUERY[key], q, page, { key = f.key, verified = f.verified, placeId = f.placeId })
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
    if #out == 0 and #failed > 0 then return nil, "No source responded (" .. table.concat(failed, ", ") .. ")" end
    return out, anyMore
end

local function getCode(d)
    if d.code and d.code ~= "" then return d.code end
    if d.src == "sb" then
        local j = jget("https://scriptblox.com/api/script/" .. enc(d.id))
        local s = j and (j.script or (j.result and j.result.script))
        if type(s) == "table" and type(s.script) == "string" and s.script ~= "" then d.code = s.script return d.code end
        local body = httpGet("https://scriptblox.com/raw/" .. d.id, {})
        if body and body ~= "" then d.code = body return body end
        return nil, "could not load script"
    end
    if d.src == "rx" or d.src == "rb" or d.src == "lk" or d.src == "pb" then
        if d.raw then
            local body, code = httpGet(d.raw, {})
            if body and body ~= "" then d.code = body return body end
            if code == 402 then return nil, "paid script - source not available" end
            if code == 403 then return nil, "key-system script - get the key on its page" end
            return nil, "could not load script (HTTP " .. tostring(code) .. ")"
        end
        return nil, "could not load script"
    end
    if REPO[d.src] then return nil, "open the repo and pick a Lua file" end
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
    if (d.src == "rs" or d.src == "rx" or d.src == "rb" or d.src == "lk" or d.src == "pb") and d.raw and d.raw:find("^https?://") then
        return 'loadstring(game:HttpGet("' .. d.raw .. '"))()'
    end
    return getCode(d)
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
    if d.src == "rx" or d.src == "rb" or d.src == "lk" or d.src == "pb" then return end
    if d.src == "gl" then glDetails(d) return end
    if d.src == "cb" then cbDetails(d) return end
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
if canImg then
    pcall(function() if makefolder and not (isfolder and isfolder("ScriptSearcher")) then makefolder("ScriptSearcher") end end)
end
local function hashStr(s)
    local h = 5381
    for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
    return tostring(h)
end
local function loadImage(url, target)
    if not canImg or not url then return end
    if imgCache[url] then target.Image = imgCache[url] return end
    if imgWait[url] then table.insert(imgWait[url], target) return end
    imgWait[url] = { target }
    task.spawn(function()
        while imgActive >= 3 do task.wait(0.1) end
        imgActive = imgActive + 1
        local ok = pcall(function()
            local data = httpGet(url, {})
            if not data or #data < 100 or #data > 1500000 then return end
            local isPng = data:sub(1, 4) == "\137PNG"
            local isJpg = data:sub(1, 3) == "\255\216\255"
            if not (isPng or isJpg) then return end -- webp/gif can hang getcustomasset
            local path = "ScriptSearcher/img_" .. hashStr(url) .. (isPng and ".png" or ".jpg")
            writefile(path, data)
            task.wait()
            imgCache[url] = assetFn(path)
        end)
        imgActive = imgActive - 1
        local waiting = imgWait[url]
        imgWait[url] = nil
        if ok and imgCache[url] then
            for _, t in ipairs(waiting) do if t.Parent then t.Image = imgCache[url] end end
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
local SRC_ICON = { all = "layers", sb = "package", rs = "file-code", rx = "terminal", rb = "globe", pb = "clipboard", gh = "git-branch", gl = "git-merge", cb = "git-fork", lk = "link", cr = "info" }
for i, key in ipairs(SRC_ORDER) do
    srcBtns[key] = button(srcRow, SRC_NAME[key], { size = UDim2.fromOffset(TOUCH and 150 or 128, BH), order = i, icon = SRC_ICON[key] })
end

-- credits tab content (shown only when the Credits tab is selected)
do   -- scoped in a do-block: the main chunk is close to Lua's 200-local limit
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
    return f
end
crBox("THIS SCRIPT WAS MADE BY JLua In Scriptblox, Removing This Tab Will Get Your Script Site In Any ScriptHub Site Removed Immediately", C.accent, 2)
crBox("If Your A Staff Or Paid Reviewer In Any Of The ScriptHub Site Please Look For The Code ,If The Info Tab Is Removed Don't Accept The Script!", C.warn, 3)
api.crPanel = crPanel
end

-- search
local Y_SEARCH = BH + 6
local goW = TOUCH and 52 or 44
local searchBox = new("TextBox", {
    BackgroundColor3 = C.raised, Text = "", PlaceholderText = "Search scripts...", PlaceholderColor3 = C.dim, TextColor3 = C.text,
    ClearTextOnFocus = false, FontFace = FONT, TextSize = TOUCH and 15 or 13, TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.fromOffset(0, Y_SEARCH), Size = UDim2.new(1, -(goW + 6), 0, BH),
}, body)
stroke(searchBox) pad(searchBox, 10, 0, 10, 0)
local goB = button(body, "", { accent = true, size = UDim2.fromOffset(goW, BH), icon = "search" })
goB.AnchorPoint = Vector2.new(1, 0) goB.Position = UDim2.new(1, 0, 0, Y_SEARCH)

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
local function runScript(d)
    task.spawn(function()
        local code, err = getCode(d)
        if not code then notify("Script failed: " .. tostring(err)) return end
        local fn, cerr = loadstring(code)
        if not fn then notify("Script error: " .. tostring(cerr)) return end
        local ok, rerr = pcall(fn)
        notify(ok and ("Executed: " .. d.title) or ("Script error: " .. tostring(rerr)))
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
    BackgroundTransparency = 1, Position = UDim2.fromOffset(0, BH + 6), Size = UDim2.new(1, 0, 1, -(BH + 6 + 2 * BH + 6 + 10)), ScrollBarThickness = TOUCH and 6 or 4,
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
local dActions = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2 * BH + 6) }, detail)
new("UIGridLayout", { CellSize = UDim2.new(0.5, -3, 0, BH), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, dActions)
local dRun = button(dActions, "Execute", { accent = true, order = 1, icon = "play" })
local dCopy = button(dActions, "Copy", { order = 2, icon = "copy" })
local dCode = button(dActions, "View code", { order = 3, icon = "eye" })
local dLink = button(dActions, "Copy link", { order = 4, icon = "link" })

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

-- ===== code viewer =====
local viewer = new("Frame", { BackgroundColor3 = C.bg, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 }, body)
local vBack = button(viewer, "Back", { size = UDim2.fromOffset(TOUCH and 104 or 84, BH), icon = "arrow-left" })
local vTitle = label(viewer, "", 12, C.dim, { Position = UDim2.fromOffset((TOUCH and 104 or 84) + 8, 0), Size = UDim2.new(1, -((TOUCH and 104 or 84) + 8), 0, BH), TextTruncate = Enum.TextTruncate.AtEnd })
local vScroll = new("ScrollingFrame", {
    BackgroundColor3 = C.panel, Position = UDim2.fromOffset(0, BH + 6), Size = UDim2.new(1, 0, 1, -(BH + 6 + BH + 10)), ScrollBarThickness = TOUCH and 6 or 4,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
}, viewer)
stroke(vScroll) pad(vScroll, 6, 6, 6, 6)
local vCode = label(vScroll, "", TOUCH and 12 or 11, C.text, { Size = UDim2.new(1, 0, 0, 16), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
local vActions = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, BH) }, viewer)
new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, vActions)
local vCopy = button(vActions, "Copy code", { size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "copy" })
local vRaw = button(vActions, "Raw link", { size = UDim2.new(1 / 3, -4, 1, 0), order = 2, icon = "link" })
local vRun = button(vActions, "Run", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 3, icon = "play" })
local viewing
local TextService2 = game:GetService("TextService")
local function openViewer(item)
    viewing = item
    viewer.Visible = true
    vTitle.Text = tostring(item.title or "")
    vScroll.CanvasPosition = Vector2.new()
    vCode.Text = "Loading..."
    vCode.Size = UDim2.new(1, 0, 0, 18)
    task.spawn(function()
        local code, err = getCode(item)
        if viewing ~= item or not viewer.Visible then return end
        if not code then vCode.Text = "Could not load: " .. tostring(err) return end
        local text = code:gsub("[%z\1-\8\11\12\14-\31]", ""):gsub("\t", "    ")
        if #text > 15000 then text = text:sub(1, 15000) .. "\n\n-- ... truncated (" .. #code .. " characters in total). Use Copy code for the full script." end
        local h = 400
        pcall(function() h = TextService2:GetTextSize(text, TOUCH and 12 or 11, Enum.Font.Code, Vector2.new(W - 36, 100000)).Y + 6 end)
        vCode.Text = text
        vCode.Size = UDim2.new(1, 0, 0, math.min(h, 60000))
    end)
end
vBack.Activated:Connect(function() viewer.Visible = false viewing = nil end)
vCopy.Activated:Connect(function()
    if not viewing then return end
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
vRun.Activated:Connect(function() if viewing then runScript(viewing) end end)

-- stats text shown on cards / details
local function statText(d)
    if REPO[d.src] then
        local t = fmtNum(d.views) .. " stars"
        if d.forks and d.forks > 0 then t = t .. "  \xC2\xB7  " .. fmtNum(d.forks) .. " forks" end
        return t
    end
    if d.views > 0 then return fmtNum(d.views) .. " views" end
    return nil
end

local current
local fileLimit = 30
local function buildFiles(d)
    for _, ch in ipairs(dFilesBox:GetChildren()) do if not ch:IsA("UIListLayout") then ch:Destroy() end end
    local function msg(t, order) label(dFilesBox, t, 12, C.dim, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = order or 1 }) end
    if not d.detailed then msg("Loading files...") return end
    local files = d.files or {}
    if #files == 0 then
        msg(d.filesErr and ("Could not list files (" .. d.filesErr .. ")") or "No Lua files found in this repo.")
        return
    end
    dFilesH.Text = "LUA FILES (" .. #files .. (d.treeTruncated and "+" or "") .. ")"
    for i = 1, math.min(#files, fileLimit) do
        local f = files[i]
        local row = new("Frame", { BackgroundColor3 = C.raised, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = i }, dFilesBox)
        stroke(row) pad(row, 6, 6, 6, 6) vlist(row, 5)
        label(row, f.path .. ((f.size and f.size > 0) and ("  (" .. fmtNum(f.size) .. " B)") or ""), 12, C.text, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 1 })
        local br = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH - 4), LayoutOrder = 2 }, row)
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, br)
        local raw = repoRaw(d, f.path)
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
    if #files > fileLimit then
        local more = button(dFilesBox, "Show more files (" .. (#files - fileLimit) .. " left)", { size = UDim2.new(1, 0, 0, BH), order = 100000, icon = "chevrons-down" })
        more.Activated:Connect(function() fileLimit = fileLimit + 30 if current == d then buildFiles(d) end end)
    end
end

local function fill(d)
    setText(dTitle, d.title, 15)
    local parts = { SRC_NAME[d.src], d.game }
    local st1 = statText(d)
    if st1 then parts[#parts + 1] = st1 end
    if d.likes then parts[#parts + 1] = fmtNum(d.likes) .. " likes" end
    if d.dislikes then parts[#parts + 1] = fmtNum(d.dislikes) .. " dislikes" end
    if d.created then parts[#parts + 1] = (REPO[d.src] and "pushed " or "") .. d.created end
    if d.src == "rx" then parts[#parts + 1] = "roscripts.io" end
    setText(dMeta, table.concat(parts, "  \xC2\xB7  "), 11)
    for _, ch in ipairs(dBadges:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
    if REPO[d.src] then
        badge(dBadges, "LUA", C.blue, 1)
        if d.license then badge(dBadges, d.license, C.dim, 2) end
        if d.branch then badge(dBadges, d.branch, C.good, 3) end
    elseif d.src == "pb" then
        badge(dBadges, "LUA", C.blue, 1)
        badge(dBadges, "ROBLOX", C.good, 2)
    elseif d.src == "lk" then
        badge(dBadges, "LINK", C.blue, 1)
    else
        badge(dBadges, d.key and "KEY SYSTEM" or "KEYLESS", d.key and C.warn or C.good, 1)
        if d.verified then badge(dBadges, "VERIFIED", C.blue, 2) end
    end
    local function none(v) return (v and v:match("%S")) and v or nil end
    setText(dDesc, none(d.desc) or (d.detailed and "No description provided." or "Loading..."), 12)
    local isGh = REPO[d.src] == true
    dFeatH.Text = isGh and "README" or "FEATURES"
    setText(dFeat, none(d.features) or (d.detailed and (isGh and "No README." or "No features listed.") or "Loading..."), 12)
    dFilesH.Visible = isGh dFilesBox.Visible = isGh
    dFilesH.LayoutOrder = isGh and 7 or 9 dFilesBox.LayoutOrder = isGh and 8 or 10
    dFeatH.LayoutOrder = isGh and 9 or 7 dFeat.LayoutOrder = isGh and 10 or 8
    dFilesH.Text = "LUA FILES"
    if isGh then buildFiles(d) end
    dRun.Visible = not isGh dCopy.Visible = not isGh dCode.Visible = not isGh
    dLink.Visible = d.page ~= nil
end
local function openDetail(d)
    current = d
    fileLimit = 30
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
    local col = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -62, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, top)
    vlist(col, 3)
    label(col, d.title, TOUCH and 14 or 13, C.text, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 1 })
    local parts = { SRC_NAME[d.src] }
    if d.game and d.game ~= "" then parts[#parts + 1] = d.game end
    local stx = statText(d)
    if stx then parts[#parts + 1] = stx end
    label(col, table.concat(parts, "  \xC2\xB7  "), 11, C.dim, { Size = UDim2.new(1, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2 })
    if REPO[d.src] and d.blurb and d.blurb ~= "" then
        label(col, d.blurb, 11, C.text, { Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 3 })
    end

    local bw = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = SHORT and 4 or 3 }, SHORT and col or card)
    wrap(bw, 5)
    if REPO[d.src] then
        badge(bw, "LUA", C.blue, 1)
        if d.license then badge(bw, d.license, C.dim, 2) end
    elseif d.src == "pb" then
        badge(bw, "LUA", C.blue, 1)
        badge(bw, "ROBLOX", C.good, 2)
    elseif d.src == "lk" then
        badge(bw, "LINK", C.blue, 1)
    else
        badge(bw, d.key and "KEY SYSTEM" or "KEYLESS", d.key and C.warn or C.good, 1)
        if d.verified then badge(bw, "VERIFIED", C.blue, 2) end
    end

    local br = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, BH), LayoutOrder = 5 }, card)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, br)
    if REPO[d.src] then
        button(br, "Browse files", { accent = true, size = UDim2.new(0.6, -3, 1, 0), order = 1, icon = "folder-open" }).Activated:Connect(function() openDetail(d) end)
        button(br, "Link", { size = UDim2.new(0.4, -3, 1, 0), order = 2, icon = "link" }).Activated:Connect(function()
            if setclipboard and d.page then setclipboard(d.page) notify("Link copied") else notify("Clipboard not supported") end
        end)
    else
        button(br, "Execute", { accent = true, size = UDim2.new(1 / 3, -4, 1, 0), order = 1, icon = "play" }).Activated:Connect(function() runScript(d) end)
        button(br, "Copy", { size = UDim2.new(1 / 3, -4, 1, 0), order = 2, icon = "copy" }).Activated:Connect(function() copyScript(d) end)
        button(br, "Details", { size = UDim2.new(1 / 3, -4, 1, 0), order = 3, icon = "info" }).Activated:Connect(function() openDetail(d) end)
    end
end

-- ===== search state =====
local st = { src = "all", q = "", page = 1, key = nil, verified = false, busy = false, thisGame = false, trending = false, sort = "stars" }
local gen = 0
local gameName
task.spawn(function()
    pcall(function() gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
end)

local function notGhLk(s) return not REPO[s] and s ~= "lk" and s ~= "pb" end
local VIS = {
    all = notGhLk, keyless = notGhLk, key = notGhLk, ver = notGhLk,
    game = function(s) return s ~= "lk" and s ~= "pb" end,
    trend = function(s) return s == "rx" end,
    stars = function(s) return REPO[s] == true end,
    updated = function(s) return REPO[s] == true end,
}
local PLACEHOLDER = {
    gh = "Search Lua repos on GitHub...", gl = "Search Lua projects on GitLab...", cb = "Search Lua repos on Codeberg...", pb = "Filter Roblox Lua pastes on Pastebin...",
    lk = "Paste a link - https:// optional (pastebin.com/xxxx)...",
}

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
    for id, c in pairs(chips) do c.b.Visible = VIS[id](st.src) end
    local isCr = st.src == "cr"
    chipRow.Visible = st.src ~= "lk" and st.src ~= "pb" and not isCr
    api.crPanel.Visible = isCr
    searchBox.Visible, goB.Visible, list.Visible = not isCr, not isCr, not isCr
    searchBox.PlaceholderText = PLACEHOLDER[st.src] or "Search scripts or paste a link..."
    credit.Visible = st.src == "rx" or st.src == "all"
end

local function load(reset)
    if reset then detail.Visible = false viewer.Visible = false current = nil viewing = nil end
    if st.src == "cr" then gen = gen + 1 st.busy = false return end   -- Credits tab: nothing to search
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
        if st.thisGame and gameName and st.src ~= "lk" then q = (q == "" and gameName) or (q .. " " .. gameName) end
        local f = {
            key = st.key, verified = st.verified, sort = st.sort,
            placeId = (st.thisGame and st.src ~= "gh" and st.src ~= "lk") and game.PlaceId or nil,
            trending = st.trending and st.src == "rx",
        }
        local fn = QUERY[st.src] or sbQuery
        if st.src ~= "lk" and looksLikeLink(st.q) then fn = lkQuery q = st.q end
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

local function doSearch()
    st.q = (searchBox.Text:gsub("^%s+", ""):gsub("%s+$", ""))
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

paint()
load(true)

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

-- PC: RightShift also toggles
local keyConn = UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then setOpen(not win.Visible) end
end)
api.Unload = function()
    pcall(function() keyConn:Disconnect() end)
    pcall(function() gui:Destroy() end)
end
setOpen(true)
