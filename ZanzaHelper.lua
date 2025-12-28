local ADDON = "ZanzaHelper"
local NPC_NAME = "Rin'wosho the Trader"
local TOKEN_NAME = "Zandalar Honor Token"

-- Choose reward by exact name)
local PREFERRED_REWARD = "Spirit of Zanza"

local function msg(s)
  if DEFAULT_CHAT_FRAME then
    DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00"..ADDON..":|r "..tostring(s))
  end
end

local function countItemByName(name)
  local total = 0
  for bag = 0, 4 do
    local slots = GetContainerNumSlots(bag)
    for slot = 1, slots do
      local link = GetContainerItemLink(bag, slot)
      if link and string.find(link, name, 1, true) then
        local _, count = GetContainerItemInfo(bag, slot)
        total = total + (count or 1)
      end
    end
  end
  return total
end

local function selectGossipLineByText(needle)
  if not GetGossipOptions then return false end
  local opts = { GetGossipOptions() }
  -- opts structure: text1, type1, text2, type2, ...
  for i = 1, #opts, 2 do
    local text = opts[i]
    if text and string.find(text, needle, 1, true) then
      SelectGossipOption((i+1)/2)
      return true
    end
  end
  return false
end

local function chooseReward()
  local n = GetNumQuestChoices and GetNumQuestChoices() or 0
  if n <= 0 then
    GetQuestReward(1)
    return true
  end

  if PREFERRED_REWARD then
    for i = 1, n do
      local name = GetQuestItemInfo("choice", i)
      if name == PREFERRED_REWARD then
        GetQuestReward(i)
        return true
      end
    end
  end

  GetQuestReward(1)
  return true
end

-- One “advance” action per click.
local function advance()
  local tokens = countItemByName(TOKEN_NAME)
  if tokens <= 0 then
    msg("No tokens left.")
    return
  end

  -- 1) If no target, target NPC
  if not UnitExists("target") or UnitName("target") ~= NPC_NAME then
    TargetByName(NPC_NAME, true)
    msg("Targeting "..NPC_NAME.." (right-click to talk if not already). Tokens="..tokens)
    return
  end

  -- 2) If gossip is open, pick the exchange line
  if GossipFrame and GossipFrame:IsVisible() then
    -- This text must match what you see in the gossip list.
    -- From your screenshot: "Zanza's Potent Potables"
    if selectGossipLineByText("Zanza's Potent Potables") then return end
    -- fallback: sometimes it’s an option line rather than a header
    if selectGossipLineByText("Potent Potables") then return end
    msg("Gossip open, but no matching option found.")
    return
  end

  -- 3) Quest detail -> accept
  if QuestFrame and QuestFrame:IsVisible() and QuestDetailFrame and QuestDetailFrame:IsVisible() then
    AcceptQuest()
    return
  end

  -- 4) Quest progress -> complete
  if QuestFrame and QuestFrame:IsVisible() and QuestProgressFrame and QuestProgressFrame:IsVisible() then
    CompleteQuest()
    return
  end

  -- 5) Quest complete -> choose reward
  if QuestFrame and QuestFrame:IsVisible() and QuestRewardFrame and QuestRewardFrame:IsVisible() then
    chooseReward()
    return
  end

  msg("Nothing to advance. Right-click NPC to open gossip.")
end

-- UI button + keybind
local f = CreateFrame("Frame", "ZanzaHelperFrame", UIParent)
f:SetWidth(140); f:SetHeight(28)
f:SetPoint("CENTER", UIParent, "CENTER", 0, -140)

local b = CreateFrame("Button", "ZanzaHelperButton", f, "UIPanelButtonTemplate")
b:SetAllPoints(f)
b:SetText("Zanza: Advance")
b:SetScript("OnClick", advance)

SLASH_ZANZAHELPER1 = "/zanza"
SlashCmdList["ZANZAHELPER"] = function()
  advance()
end

msg("Loaded. Use button or /zanza. Set reward in lua if needed.")