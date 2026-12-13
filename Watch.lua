-- Finds the journal's frames. It tells nobody when it makes one, and most come on first use, so a
-- few times a second this looks for the windows still awaited, and at the number of children of
-- every frame watched; only a frame that got more, and shows, is gone through.

local _, ns = ... ---@type string, DungeonJournalSkinNamespace

local Watch = {}
ns.Watch = Watch

-- Seconds between two looks.
Watch.INTERVAL = 0.1

-- The windows not there yet.
local awaited = {} ---@type DungeonJournalSkinAwaited[]
-- The frames watched.
local watched = {} ---@type DungeonJournalSkinWatched[]
-- The children already visited.
local seen = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>

---Waits for a frame by the key it gets in a table.
---@param owner table _G, or the journal's namespace
---@param key string
---@param found fun(frame: Frame) run once, when it is there
function Watch.Await(owner, key, found)
    awaited[#awaited + 1] = { owner = owner, key = key, found = found }
end

---Gives a watched frame's new children to its visitor, each child once.
---@param entry DungeonJournalSkinWatched
local function visit(entry)
    entry.count = entry.frame:GetNumChildren()
    for _, child in ipairs({ entry.frame:GetChildren() }) do
        ---@cast child Frame
        if not seen[child] and not child:IsForbidden() then
            seen[child] = true
            entry.visitor(child, entry.frame)
        end
    end
end

---Watches a frame: its children now, and those it gets later.
---@param frame Frame
---@param visitor fun(child: Frame, parent: Frame)
function Watch.Add(frame, visitor)
    local entry = { frame = frame, visitor = visitor, count = 0 } ---@type DungeonJournalSkinWatched
    watched[#watched + 1] = entry
    visit(entry)
end

---One look.
local function look()
    for i = #awaited, 1, -1 do
        local frame = awaited[i].owner[awaited[i].key] --[[@as Frame?]]
        if frame then
            ns.Log("found", awaited[i].key)
            table.remove(awaited, i).found(frame)
        end
    end
    for i = 1, #watched do
        local entry = watched[i]
        if entry.frame:GetNumChildren() ~= entry.count and entry.frame:IsVisible() then visit(entry) end
    end
end

---Starts looking.
function Watch.Start()
    local wait = 0
    local frame = CreateFrame("Frame", nil, UIParent)
    ---@param _ Frame
    ---@param elapsed number
    local function onUpdate(_, elapsed)
        wait = wait + elapsed
        if wait < Watch.INTERVAL then return end
        wait = 0
        look()
    end
    frame:SetScript("OnUpdate", onUpdate)
end
