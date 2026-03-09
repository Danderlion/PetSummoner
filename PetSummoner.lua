-- =============================================
-- BLOCK A: Addon Frame & Events
-- =============================================
local addonName = "PetSummoner"
local addon = CreateFrame("Frame", addonName, UIParent)
addon:RegisterEvent("ADDON_LOADED")
addon:RegisterEvent("PLAYER_LOGIN")
addon:RegisterEvent("UNIT_PET")

-- =============================================
-- BLOCK B: Saved Variables
-- =============================================
PetSummonerDB = PetSummonerDB or {}

-- =============================================
-- BLOCK C: UI Element Creation
-- =============================================
local button = CreateFrame("Button", "PetSummonerButton", UIParent, "SecureActionButtonTemplate")
button:SetSize(100, 100)
button:SetPoint("CENTER")
button:SetMovable(true)
button:EnableMouse(true)
button:RegisterForDrag("LeftButton")
button:RegisterForClicks("AnyUp", "AnyDown")
button:SetClampedToScreen(true)

-- Secure attributes for summoning
button:SetAttribute("type1", "macro")
button:SetAttribute("type2", "macro") 
button:SetAttribute("type3", "macro")
button:SetAttribute("macrotext1", "/cast Call Pet 1")
button:SetAttribute("macrotext2", "/cast Call Pet 2")
button:SetAttribute("macrotext3", "/cast Call Pet 3")

-- Dismiss on Ctrl+Left using secure attributes
button:SetAttribute("ctrl-type1", "macro")
button:SetAttribute("ctrl-macrotext1", "/cast [pet] Dismiss Pet")
-- =============================================
-- BLOCK D: Textures and Fonts
-- =============================================


local icon = button:CreateTexture(nil, "ARTWORK")
icon:SetSize(80, 80)
icon:SetPoint("TOP", 0, -5)
icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

local nameText = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
nameText:SetPoint("BOTTOM", 0, 5)
nameText:SetText("No Pet")

-- =============================================
-- BLOCK E: Tooltip Scripts
-- =============================================
button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine("Hunter Pet Summoner", 1, 1, 1)
    GameTooltip:AddLine("Left: Slot 1 | Right: Slot 2 | Middle: Slot 3", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Ctrl+Left: Dismiss Pet", 1, 0.5, 0.5)
    GameTooltip:Show()
end)

button:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

-- =============================================
-- BLOCK F: Drag Scripts
-- =============================================
button:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)

button:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    -- Save position could be added here
end)

-- =============================================
-- BLOCK G: Core Functions
-- =============================================
local function UpdatePets()
    -- Check if we have a pet summoned
    if HasPetUI() then
        -- Get pet name
        local petName = UnitName("pet")
        if petName then
            nameText:SetText(petName)
        else
            nameText:SetText("Pet")
        end
        
        -- Use generic pet icon
        icon:SetTexture("Interface\\Icons\\Ability_Hunter_Pet_Wolf")
    else
        nameText:SetText("No Pet")
        icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
end

-- =============================================
-- BLOCK H: Event Handlers
-- =============================================
addon:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        -- Do nothing yet
    elseif event == "PLAYER_LOGIN" then
        C_Timer.After(1, UpdatePets)
    elseif event == "UNIT_PET" and arg1 == "player" then
        UpdatePets()
    end
end)

-- =============================================
-- BLOCK I: Slash Commands
-- =============================================
SLASH_PETSUMMONER1 = "/petsummoner"
SlashCmdList["PETSUMMONER"] = function()
    UpdatePets()
    print("Pet Summoner: Refreshed")
end