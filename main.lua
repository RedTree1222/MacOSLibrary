for _, v in pairs(game:GetService("Lighting"):GetChildren()) do
    if v:IsA("DepthOfFieldEffect") then v:Destroy() end
end
local Lib = {}
local Blur = loadstring(game:HttpGet("https://raw.githubusercontent.com/RedTree1222/MacOSLibrary/main/Blur.luau"))()
local LucideIcons = loadstring(game:HttpGet("https://raw.githubusercontent.com/latte-soft/lucide-roblox/master/lib/Icons.luau"))()
Lib.ButtonStyle = "Lotus"
Lib.FolderName = "MacOSLibrary"
local Sections = {}
local Workareas = {}
local MainTabs = {}
local ExtraTabs = {}
local IsExtraMode = false
local TabSwapCooldown = false
local IsSidebarCollapsed = false
local ExpandedSidebarWidth = 190
local CollapseCooldown = false
local visible = true
local Dbcooper = false
local BlurEnabled = false
local CleanupKeybinds = {}
local CleanupToggles = {}
local RegisteredElements = {}
local ActiveKeybindData = {}
local IsPromptingKeybind = false
local KeybindPromptCallback = nil
local KeybindPromptElementName = nil
local RefreshKeybindsUI = nil
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local function Tp(ins, pos, time)
    TweenService:Create(ins, TweenInfo.new(time, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {Position = pos}):Play()
end
local ThemeElements = {}
local HttpService = game:GetService("HttpService")
local ConfigManager = {
    Elements = {},
    CurrentTheme = "dark",
    AccentColor = Color3.fromRGB(168, 85, 247)
}
function ConfigManager:Save(name)
    local Data = { Elements = {}, Keybinds = {} }
    for Flag, element in pairs(self.Elements) do
        if element.Value ~= nil and not string.find(Flag, "^Settings_") then
            Data.Elements[Flag] = element.Value
        end
    end
    for _, bindInfo in ipairs(ActiveKeybindData) do
        Data.Keybinds[bindInfo.Name] = { Key = bindInfo.Key, Enabled = bindInfo.Enabled }
    end
    if makefolder and not isfolder(Lib.FolderName) then makefolder(Lib.FolderName) end
    if makefolder and not isfolder(Lib.FolderName .. "/Configs") then makefolder(Lib.FolderName .. "/Configs") end
    writefile(Lib.FolderName .. "/Configs/" .. name .. ".json", HttpService:JSONEncode(Data))
end
function ConfigManager:Load(name)
    local Path = Lib.FolderName .. "/Configs/" .. name .. ".json"
    if isfile and not isfile(Path) then return end
    local Ok, Content = pcall(function() return readfile(Path) end)
    if Ok and type(Content) == "string" and Content ~= "" then
        local Success, Data = pcall(function() return HttpService:JSONDecode(Content) end)
        if Success and Data then
            local ElementsData = Data.Elements or Data
            for Flag, value in pairs(ElementsData) do
                if self.Elements[Flag] and self.Elements[Flag].Set then
                    pcall(function() self.Elements[Flag]:Set(value) end)
                end
            end
            if Data.Keybinds then
                for elemName, bindData in pairs(Data.Keybinds) do
                    local KeyName = type(bindData) == "table" and bindData.Key or bindData
                    local IsEnabled = type(bindData) == "table" and bindData.Enabled or true
                    local keyCode = Enum.KeyCode[KeyName]
                    if keyCode and RegisteredElements[elemName] then
                        local AlreadyBound = false
                        for _, existing in ipairs(ActiveKeybindData) do
                            if existing.Name == elemName then AlreadyBound = true break end
                        end
                        if not AlreadyBound then
                            table.insert(ActiveKeybindData, { Name = elemName, Key = KeyName, Enabled = IsEnabled, Callback = RegisteredElements[elemName] })
                        end
                    end
                end
                if RefreshKeybindsUI then RefreshKeybindsUI() end
            end
        end
    end
end
function ConfigManager:Delete(name)
    local Path = Lib.FolderName .. "/Configs/" .. name .. ".json"
    if isfile and isfile(Path) then
        pcall(function() delfile(Path) end)
    elseif pcall(function() return readfile(Path) end) then
        delfile(Path)
    end
end
function ConfigManager:GetConfigs()
    local Configs = {}
    if isfolder(Lib.FolderName .. "/Configs") then
        local Files = listfiles(Lib.FolderName .. "/Configs")
        for _, file in ipairs(Files) do
            local name = string.match(file, "([^/\\]+)%.json$")
            if name then table.insert(Configs, name) end
        end
    end
    return Configs
end
function ConfigManager:SaveAutoLoad(name)
    if makefolder and not isfolder(Lib.FolderName) then makefolder(Lib.FolderName) end
    writefile(Lib.FolderName .. "/autoload.txt", name)
end
function ConfigManager:GetAutoLoad()
    local Path = Lib.FolderName .. "/autoload.txt"
    if isfile and isfile(Path) then
        local Ok, Content = pcall(function() return readfile(Path) end)
        if Ok and type(Content) == "string" and Content ~= "" then
            return Content
        end
    end
    return nil
end
function ConfigManager:SaveUISettings()
    if makefolder and not isfolder(Lib.FolderName) then makefolder(Lib.FolderName) end
    local Data = {
        theme = self.CurrentTheme,
        style = self.Style,
        disableSplash = self.DisableSplash,
        accentR = self.AccentColor and self.AccentColor.R or nil,
        accentG = self.AccentColor and self.AccentColor.G or nil,
        accentB = self.AccentColor and self.AccentColor.B or nil,
        rainbow = self.Rainbow,
        welcomeShown = self.WelcomeShown,
        Settings = {}
    }
    for Flag, element in pairs(self.Elements) do
        if element.Value ~= nil and type(Flag) == "string" and string.find(Flag, "^Settings_") then
            Data.Settings[Flag] = element.Value
        end
    end
    writefile(Lib.FolderName .. "/ui_settings.json", HttpService:JSONEncode(Data))
end
function ConfigManager:LoadUISettings()
    local Path = Lib.FolderName .. "/ui_settings.json"
    if isfile and not isfile(Path) then return end
    local Ok, Content = pcall(function() return readfile(Path) end)
    if Ok and type(Content) == "string" and Content ~= "" then
        local Success, Data = pcall(function() return HttpService:JSONDecode(Content) end)
        if Success and Data then
            if Data.theme then self.CurrentTheme = Data.theme end
            if Data.style then self.Style = Data.style end
            if Data.disableSplash ~= nil then self.DisableSplash = Data.disableSplash end
            if Data.accentR and Data.accentG and Data.accentB then self.AccentColor = Color3.new(Data.accentR, Data.accentG, Data.accentB) end
            if Data.rainbow ~= nil then self.Rainbow = Data.rainbow end
            if Data.welcomeShown ~= nil then self.WelcomeShown = Data.welcomeShown end
            if Data.Settings then
                for Flag, val in pairs(Data.Settings) do
                    if self.Elements[Flag] then
                        pcall(function() self.Elements[Flag]:Set(val) end)
                    else
                        self.Elements[Flag] = { Value = val }
                    end
                end
            end
        end
    end
end
local CurrentTheme = ConfigManager.CurrentTheme
local CurrentAccentColor = Color3.fromRGB(168, 85, 247)
local IconMap = {
    ["arrow-left-to-line"] = "rbxassetid://10709768114",
    ["refresh-ccw"] = "rbxassetid://10734933056",
    ["settings"] = "rbxassetid://10734950309",
    ["users"] = "rbxassetid://10747373426",
    ["keyboard"] = "rbxassetid://10723416765",
    ["bell"] = "rbxassetid://10709775704",
    ["package"] = "rbxassetid://10734909540",
    ["warning"] = "rbxassetid://12608260095",
    ["info"] = "rbxassetid://4871684504"
}

-- ============================================================
-- UI Style system
-- A style is a colour palette (named roles, light + dark) plus a
-- Spec table describing layout, geometry, type and control shapes.
-- Lib.ApplyStyle(name) rebuilds the whole window from the active Spec.
-- ============================================================
local StyleRoles = {
    ["245,245,250|18,18,24"]   = "Main",
    ["238,238,245|24,24,32"]   = "Workarea",
    ["235,235,242|32,32,40"]   = "Card",
    ["200,200,215|50,50,65"]   = "CardStroke",
    ["216,216,216|40,40,40"]   = "StrokeSoft",
    ["228,228,238|32,32,42"]   = "Search",
    ["255,255,255|40,40,40"]   = "Notif",
    ["252,252,255|20,20,26"]   = "Tooltip",
    ["210,210,220|70,70,86"]   = "TooltipStroke",
    ["15,15,20|240,240,245"]   = "TextStrong",
    ["60,60,65|220,220,230"]   = "TextMid",
    ["95,95,95|200,200,200"]   = "TextMid2",
    ["70,70,82|238,238,248"]   = "TextMid3",
    ["140,140,155|160,160,180"]= "TextSoft",
    ["140,140,155|100,100,120"]= "TextSoftB",
    ["150,150,165|110,110,130"]= "TextSoftC",
    ["100,100,100|140,140,155"]= "TextDim",
    ["120,120,130|180,180,190"]= "TextIcon",
    ["214,214,224|52,52,66"]   = "SwitchOff",
    ["249,249,255|18,18,24"]   = "KeybindBg",
}
local function ColorKey(L, D)
    return string.format("%d,%d,%d|%d,%d,%d",
        math.floor(L.R*255+0.5), math.floor(L.G*255+0.5), math.floor(L.B*255+0.5),
        math.floor(D.R*255+0.5), math.floor(D.G*255+0.5), math.floor(D.B*255+0.5))
end
local function RGB(t) return Color3.fromRGB(t[1], t[2], t[3]) end
local function SafeFont(name, fallback)
    local Ok, Font = pcall(function() return Enum.Font[name] end)
    if Ok and Font then return Font end
    return fallback
end
local GothamFonts = { Regular = Enum.Font.Gotham, Medium = Enum.Font.GothamMedium, Bold = Enum.Font.GothamBold, Black = Enum.Font.GothamBlack }
local BuilderFonts = {
    Regular = SafeFont("BuilderSans", Enum.Font.Gotham),
    Medium = SafeFont("BuilderSansMedium", Enum.Font.GothamMedium),
    Bold = SafeFont("BuilderSansBold", Enum.Font.GothamBold),
    Black = SafeFont("BuilderSansExtraBold", Enum.Font.GothamBlack),
}

Lib.Styles = {
    ["Big Sur"] = {
        label = "Big Sur (default)",
        -- legacy roles (identical to the original palette)
        Main        = {L={245,245,250}, D={18,18,24}},
        Workarea    = {L={238,238,245}, D={24,24,32}},
        Card        = {L={235,235,242}, D={32,32,40}},
        CardStroke  = {L={200,200,215}, D={50,50,65}},
        StrokeSoft  = {L={216,216,216}, D={40,40,40}},
        Search      = {L={228,228,238}, D={32,32,42}},
        Notif       = {L={255,255,255}, D={40,40,40}},
        KeybindBg   = {L={249,249,255}, D={18,18,24}},
        TextStrong  = {L={15,15,20},    D={240,240,245}},
        TextMid     = {L={60,60,65},    D={220,220,230}},
        TextSoft    = {L={140,140,155}, D={160,160,180}},
        TextSoftB   = {L={140,140,155}, D={100,100,120}},
        TextSoftC   = {L={150,150,165}, D={110,110,130}},
        TextIcon    = {L={120,120,130}, D={180,180,190}},
        SwitchOff   = {L={214,214,224}, D={52,52,66}},
        -- style roles
        SidebarBg   = {L={226,226,234}, D={30,30,40}},
        SidebarText = {L={70,70,82},    D={190,190,206}},
        SidebarHead = {L={140,140,155}, D={100,100,120}},
        SidebarSel  = {L={210,210,220}, D={60,60,74}},
        Hover       = {L={0,0,0},       D={255,255,255}},
        Hairline    = {L={0,0,0},       D={255,255,255}},
        Label       = {L={64,64,74},    D={206,206,218}},
        LabelSoft   = {L={140,140,155}, D={120,120,140}},
        Field       = {L={228,228,238}, D={34,34,46}},
        FieldText   = {L={15,15,20},    D={240,240,245}},
        ButtonBg    = {L={252,252,255}, D={40,40,52}},
        ButtonHover = {L={255,255,255}, D={52,52,66}},
        ButtonText  = {L={25,25,35},    D={240,240,248}},
        Rail        = {L={200,200,215}, D={52,52,66}},
        Knob        = {L={255,255,255}, D={255,255,255}},
        KnobOff     = {L={255,255,255}, D={255,255,255}},
        Menu        = {L={246,246,250}, D={36,36,46}},
        MenuStroke  = {L={190,190,205}, D={70,70,88}},
        Picker      = {L={245,245,245}, D={40,40,40}},
        Spec = {
            font = GothamFonts,
            type = { title = 15, header = 13, body = 14, label = 10, small = 12, upperLabels = true },
            window = { w = 721, h = 584, radius = 14, shadowSpread = 56, shadowOffset = 10, shadowT = 0.5, shadowColor = {0,0,0}, stroke = "StrokeSoft", strokeT = 0.6 },
            topbar = { h = 52, traffic = true, title = "center", tools = "sidebar", hairline = true, toolbar = false },
            sidebar = { w = 190, collapsedW = 41, margin = 12, top = 94, bottom = 46, search = true, searchY = 50, searchH = 30, searchRadius = 8,
                rowH = 34, gap = 2, radius = 10, textX = 36, iconCX = 15, icon = 17, tile = false, chevron = false,
                select = "accent", hlT = 0, selText = "white", selIcon = "white", idleT = 1, hoverT = 0.94, headerH = 24,
                panelT = 0.3, line = false, brand = false, footer = false },
            work = { top = 58, pad = 14, gap = 6, mode = "flat", colGap = 10 },
            group = { radius = 10, bgT = 0.35, strokeT = 0.55, header = true, headerH = 34, chevron = true, caption = false, padX = 10, padTop = 0, padBottom = 8, gap = 2 },
            row = { h = 36, dividers = false, labelSize = 14, labelFont = "Medium" },
            label = { align = "center", size = 14, role = "TextSoftB" },
            paragraph = { titleSize = 17, bodySize = 13 },
            divider = { h = 32, size = 10, line = true },
            button = { kind = "pill", h = 34, radius = 8, size = 14 },
            switch = { kind = "ios", w = 42, h = 24, knob = 20, radius = "pill", knobRadius = "pill" },
            slider = { w = 190, rail = 4, thumb = 14, thumbAccent = true, valueW = 38, valueSize = 14, valueBox = false, valueAccent = true },
            dropdown = { w = 210, h = 28, radius = 8, chevron = "chevron-down", bg = true, align = "left", size = 13 },
            textfield = { w = 210, h = 28, radius = 8, stroke = false, size = 13 },
            color = { w = 46, h = 22, radius = 6, stroke = false },
            keybind = { w = 64, h = 26, radius = "pill", size = 12 },
            menu = { radius = 10, itemH = 26, bgT = 0.06, hover = "accent", pad = 5, check = true, blur = true, size = 13 },
            notif = { radius = 18 },
            tabbox = { size = 12 },
        },
    },
    ["Ventura"] = {
        label = "macOS Ventura",
        Main        = {L={242,242,242}, D={30,30,32}},
        KeybindBg   = {L={250,250,250}, D={34,34,36}},
        Workarea    = {L={242,242,242}, D={30,30,32}},
        Card        = {L={255,255,255}, D={44,44,46}},
        CardStroke  = {L={220,220,220}, D={60,60,64}},
        StrokeSoft  = {L={210,210,210}, D={62,62,66}},
        Search      = {L={222,222,222}, D={52,52,56}},
        Notif       = {L={252,252,252}, D={48,48,52}},
        Tooltip     = {L={252,252,252}, D={40,40,44}},
        TooltipStroke={L={214,214,214}, D={78,78,84}},
        TextStrong  = {L={22,22,24},    D={242,242,246}},
        TextMid     = {L={40,40,44},    D={226,226,232}},
        TextMid2    = {L={70,70,74},    D={206,206,212}},
        TextSoft    = {L={120,120,126}, D={160,160,168}},
        TextSoftB   = {L={120,120,126}, D={140,140,148}},
        TextSoftC   = {L={120,120,126}, D={140,140,148}},
        SwitchOff   = {L={224,224,224}, D={72,72,76}},
        SidebarBg   = {L={232,232,232}, D={40,40,42}},
        SidebarText = {L={28,28,30},    D={232,232,236}},
        SidebarHead = {L={130,130,136}, D={140,140,148}},
        SidebarSel  = {L={212,212,212}, D={70,70,74}},
        Hover       = {L={0,0,0},       D={255,255,255}},
        Hairline    = {L={0,0,0},       D={255,255,255}},
        Label       = {L={28,28,30},    D={234,234,238}},
        LabelSoft   = {L={128,128,134}, D={150,150,158}},
        Field       = {L={255,255,255}, D={58,58,62}},
        FieldText   = {L={22,22,24},    D={240,240,244}},
        ButtonBg    = {L={255,255,255}, D={44,44,46}},
        ButtonHover = {L={0,0,0},       D={255,255,255}},
        ButtonText  = {L={22,22,24},    D={240,240,244}},
        Rail        = {L={218,218,218}, D={74,74,78}},
        Knob        = {L={255,255,255}, D={255,255,255}},
        KnobOff     = {L={255,255,255}, D={226,226,230}},
        Menu        = {L={250,250,250}, D={44,44,48}},
        MenuStroke  = {L={200,200,200}, D={80,80,86}},
        Picker      = {L={250,250,250}, D={50,50,54}},
        Spec = {
            font = BuilderFonts,
            type = { title = 17, header = 13, body = 13, label = 11, small = 12, upperLabels = true },
            window = { w = 760, h = 584, radius = 12, shadowSpread = 30, shadowOffset = 4, shadowT = 0.72, shadowColor = {0,0,0}, stroke = "StrokeSoft", strokeT = 0.35 },
            topbar = { h = 52, traffic = true, title = "left", nav = true, tools = "right", hairline = false, toolbar = false },
            sidebar = { w = 220, collapsedW = 41, margin = 10, top = 90, bottom = 12, search = true, searchY = 46, searchH = 28, searchRadius = 7,
                rowH = 36, gap = 1, radius = 7, textX = 42, iconCX = 17, icon = 14, tile = true, chevron = true,
                select = "gray", hlT = 0, selText = "normal", selIcon = "white", idleT = 1, hoverT = 0.96, headerH = 26,
                panelT = 0, line = true, brand = false, footer = false },
            work = { top = 54, pad = 20, gap = 12, mode = "cards", colGap = 12 },
            group = { radius = 10, bgT = 0, strokeT = 0.2, header = true, headerH = 38, chevron = false, caption = false, padX = 14, padTop = 0, padBottom = 0, gap = 0 },
            row = { h = 44, dividers = true, labelSize = 13, labelFont = "Regular" },
            label = { align = "left", size = 13, role = "LabelSoft" },
            paragraph = { titleSize = 15, bodySize = 12 },
            divider = { h = 26, size = 11, line = false },
            button = { kind = "list", h = 44, radius = 0, size = 13 },
            switch = { kind = "ios", w = 38, h = 22, knob = 20, radius = "pill", knobRadius = "pill" },
            slider = { w = 210, rail = 4, thumb = 18, thumbAccent = false, valueW = 34, valueSize = 12, valueBox = false, valueAccent = false },
            dropdown = { w = 210, h = 26, radius = 6, chevron = "chevrons-up-down", bg = false, align = "right", size = 13 },
            textfield = { w = 210, h = 26, radius = 6, stroke = true, size = 13 },
            color = { w = 44, h = 24, radius = 6, stroke = true },
            keybind = { w = 64, h = 24, radius = 6, size = 12 },
            menu = { radius = 8, itemH = 24, bgT = 0.02, hover = "accent", pad = 5, check = true, blur = false, size = 13 },
            notif = { radius = 14 },
            tabbox = { size = 12 },
        },
    },
    ["Neverlose"] = {
        label = "Neverlose",
        ForceTheme  = "dark",
        AccentOverride = {76, 139, 245},
        Main        = {L={21,25,42},    D={21,25,42}},
        KeybindBg   = {L={21,25,42},    D={21,25,42}},
        Workarea    = {L={21,25,42},    D={21,25,42}},
        Card        = {L={29,34,51},    D={29,34,51}},
        CardStroke  = {L={38,44,66},    D={38,44,66}},
        StrokeSoft  = {L={40,46,70},    D={40,46,70}},
        Search      = {L={30,35,54},    D={30,35,54}},
        Notif       = {L={29,34,51},    D={29,34,51}},
        Tooltip     = {L={29,34,51},    D={29,34,51}},
        TooltipStroke={L={52,60,88},    D={52,60,88}},
        TextStrong  = {L={230,232,240}, D={230,232,240}},
        TextMid     = {L={210,214,226}, D={210,214,226}},
        TextMid2    = {L={190,194,208}, D={190,194,208}},
        TextMid3    = {L={220,224,236}, D={220,224,236}},
        TextSoft    = {L={130,138,160}, D={130,138,160}},
        TextSoftB   = {L={108,116,138}, D={108,116,138}},
        TextSoftC   = {L={108,116,138}, D={108,116,138}},
        TextDim     = {L={100,108,130}, D={100,108,130}},
        TextIcon    = {L={130,138,160}, D={130,138,160}},
        SwitchOff   = {L={44,51,74},    D={44,51,74}},
        SidebarBg   = {L={17,20,34},    D={17,20,34}},
        SidebarText = {L={150,158,180}, D={150,158,180}},
        SidebarHead = {L={96,104,128},  D={96,104,128}},
        SidebarSel  = {L={40,46,70},    D={40,46,70}},
        Hover       = {L={255,255,255}, D={255,255,255}},
        Hairline    = {L={255,255,255}, D={255,255,255}},
        Label       = {L={230,232,240}, D={230,232,240}},
        LabelSoft   = {L={120,128,150}, D={120,128,150}},
        Field       = {L={36,42,62},    D={36,42,62}},
        FieldText   = {L={230,232,240}, D={230,232,240}},
        ButtonBg    = {L={36,42,62},    D={36,42,62}},
        ButtonHover = {L={46,54,80},    D={46,54,80}},
        ButtonText  = {L={230,232,240}, D={230,232,240}},
        Rail        = {L={44,51,74},    D={44,51,74}},
        Knob        = {L={255,255,255}, D={255,255,255}},
        KnobOff     = {L={128,136,160}, D={128,136,160}},
        Menu        = {L={29,34,51},    D={29,34,51}},
        MenuStroke  = {L={48,56,82},    D={48,56,82}},
        Picker      = {L={25,29,46},    D={25,29,46}},
        Spec = {
            font = GothamFonts,
            type = { title = 15, header = 12, body = 13, label = 10, small = 12, upperLabels = true },
            window = { w = 780, h = 560, radius = 10, shadowSpread = 44, shadowOffset = 0, shadowT = 0.8, shadowColor = {60,105,220}, stroke = "StrokeSoft", strokeT = 0 },
            topbar = { h = 52, traffic = false, title = "none", tools = "toolbar", hairline = true, toolbar = true },
            sidebar = { w = 180, collapsedW = 41, margin = 10, top = 70, bottom = 64, search = false, searchY = 0, searchH = 0, searchRadius = 6,
                rowH = 32, gap = 2, radius = 6, textX = 36, iconCX = 15, icon = 16, tile = false, chevron = false,
                select = "accent", hlT = 0.82, selText = "white", selIcon = "accent", idleT = 1, hoverT = 0.96, headerH = 26,
                panelT = 0, line = true, brand = true, footer = true },
            work = { top = 52, pad = 12, gap = 10, mode = "groups", colGap = 10 },
            group = { radius = 8, bgT = 0, strokeT = 0, header = false, headerH = 0, chevron = false, caption = true, padX = 10, padTop = 8, padBottom = 8, gap = 6 },
            row = { h = 28, dividers = false, labelSize = 13, labelFont = "Medium" },
            label = { align = "left", size = 12, role = "LabelSoft" },
            paragraph = { titleSize = 13, bodySize = 12 },
            divider = { h = 24, size = 10, line = true },
            button = { kind = "tile", h = 28, radius = 6, size = 13 },
            switch = { kind = "square", w = 30, h = 16, knob = 12, radius = 4, knobRadius = 3 },
            slider = { w = 160, rail = 3, thumb = 10, thumbAccent = false, valueW = 40, valueSize = 12, valueBox = true, valueAccent = true },
            dropdown = { w = 160, h = 24, radius = 5, chevron = "chevron-down", bg = true, align = "left", size = 12 },
            textfield = { w = 160, h = 24, radius = 5, stroke = false, size = 12 },
            color = { w = 28, h = 16, radius = 4, stroke = false },
            keybind = { w = 56, h = 22, radius = 4, size = 11 },
            menu = { radius = 6, itemH = 26, bgT = 0, hover = "tint", pad = 4, check = false, blur = false, size = 12 },
            notif = { radius = 10 },
            tabbox = { size = 11 },
        },
    },
}
Lib.StyleOrder = {"Big Sur", "Ventura", "Neverlose"}
Lib.CurrentStyle = "Big Sur"

local function ActiveStyle()
    return Lib.Styles[Lib.CurrentStyle] or Lib.Styles["Big Sur"]
end
local function RoleColors(role)
    local Entry = ActiveStyle()[role] or Lib.Styles["Big Sur"][role]
    if type(Entry) ~= "table" or not Entry.L then return nil, nil end
    return RGB(Entry.L), RGB(Entry.D or Entry.L)
end
local function RoleColor(role)
    local L, D = RoleColors(role)
    if not L then return Color3.fromRGB(255, 0, 255) end
    return (CurrentTheme == "light") and L or D
end
-- Maps one of the library's original light/dark pairs onto the active style's palette.
local function RemapPair(L, D)
    if typeof(L) ~= "Color3" or typeof(D) ~= "Color3" then return L, D end
    local Role = StyleRoles[ColorKey(L, D)]
    local Entry = Role and ActiveStyle()[Role]
    if type(Entry) ~= "table" then return L, D end
    return Entry.L and RGB(Entry.L) or L, Entry.D and RGB(Entry.D) or D
end
local function RegisterTheme(instance, propertyName, lightValue, darkValue)
    local L, D = RemapPair(lightValue, darkValue)
    table.insert(ThemeElements, {
        Instance = instance,
        Property = propertyName,
        Light = L,
        Dark = D,
        BaseLight = lightValue,
        BaseDark = darkValue
    })
    instance[propertyName] = (CurrentTheme == "light") and L or D
end
-- Like RegisterTheme, but takes a palette role name from the active style.
local function ThemeRole(instance, propertyName, role)
    local L, D = RoleColors(role)
    if not L then return end
    table.insert(ThemeElements, {
        Instance = instance,
        Property = propertyName,
        Light = L,
        Dark = D,
        Role = role
    })
    instance[propertyName] = (CurrentTheme == "light") and L or D
end
-- After a style change: drop entries whose instance is gone, recolour the survivors.
local function RestyleThemeElements()
    local Kept = {}
    for _, item in ipairs(ThemeElements) do
        local Alive = false
        pcall(function() Alive = item.Instance ~= nil and item.Instance:IsDescendantOf(game) end)
        if Alive then
            if item.Role then
                local L, D = RoleColors(item.Role)
                if L then item.Light, item.Dark = L, D end
            elseif item.BaseLight ~= nil then
                item.Light, item.Dark = RemapPair(item.BaseLight, item.BaseDark)
            end
            pcall(function() item.Instance[item.Property] = (CurrentTheme == "light") and item.Light or item.Dark end)
            table.insert(Kept, item)
        end
    end
    table.clear(ThemeElements)
    for _, item in ipairs(Kept) do table.insert(ThemeElements, item) end
end
function Lib.ApplyStyle(name)
    if not Lib.Styles[name] then return end
    if Lib._Rebuild then
        Lib._Rebuild(name)
        return
    end
    -- Called before Init: just remember it, Init builds with it.
    Lib.CurrentStyle = name
    Lib._PreInitStyle = name
    ConfigManager.Style = name
end

function Lib:Init(ti, dosplash, visiblekey, deleteprevious)
    ConfigManager:LoadUISettings()
    do
        local BindPath = Lib.FolderName .. "/menu_bind.txt"
        if isfile and isfile(BindPath) then
            local Ok, Saved = pcall(readfile, BindPath)
            if Ok and Saved and Saved ~= "" then
                local Kc = Enum.KeyCode[Saved]
                if Kc then visiblekey = Kc end
            end
        end
    end
    local IconMap = {
        ["arrow-left-to-line"] = "rbxassetid://10709768114",
        ["refresh-ccw"] = "rbxassetid://10734933056",
        ["settings"] = "rbxassetid://10734950309",
        ["users"] = "rbxassetid://10747373426",
        ["keyboard"] = "rbxassetid://10723416765",
        ["bell"] = "rbxassetid://10709775704",
        ["package"] = "rbxassetid://10734909540",
        ["warning"] = "rbxassetid://12608260095",
        ["info"] = "rbxassetid://4871684504"
    }
    local function ResolveIcon(imageLabel, iconId)
        if type(iconId) ~= "string" then iconId = "rbxassetid://10709768114" end
        if string.find(iconId, "rbxassetid://") then
            imageLabel.Image = iconId
            imageLabel.ImageRectSize = Vector2.new(0, 0)
            imageLabel.ImageRectOffset = Vector2.new(0, 0)
        elseif LucideIcons["48px"] and LucideIcons["48px"][iconId] then
            local Data = LucideIcons["48px"][iconId]
            imageLabel.Image = "rbxassetid://" .. tostring(Data[1])
            imageLabel.ImageRectSize = Vector2.new(Data[2][1], Data[2][2])
            imageLabel.ImageRectOffset = Vector2.new(Data[3][1], Data[3][2])
        elseif IconMap[iconId] then
            imageLabel.Image = IconMap[iconId]
            imageLabel.ImageRectSize = Vector2.new(0, 0)
            imageLabel.ImageRectOffset = Vector2.new(0, 0)
        else
            imageLabel.Image = "rbxassetid://10734909540"
            imageLabel.ImageRectSize = Vector2.new(0, 0)
            imageLabel.ImageRectOffset = Vector2.new(0, 0)
        end
    end
    -- Pick the style: Lib.ApplyStyle before Init wins, then ui_settings.json, then Big Sur.
    if Lib._PreInitStyle and Lib.Styles[Lib._PreInitStyle] then
        ConfigManager.Style = Lib._PreInitStyle
    end
    if not (ConfigManager.Style and Lib.Styles[ConfigManager.Style]) then
        ConfigManager.Style = "Big Sur"
    end
    Lib.CurrentStyle = ConfigManager.Style
    if ConfigManager.Elements["Settings_UIStyle"] then
        ConfigManager.Elements["Settings_UIStyle"].Value = ConfigManager.Style
    end
    CurrentTheme = ConfigManager.CurrentTheme
    if ActiveStyle().ForceTheme then CurrentTheme = ActiveStyle().ForceTheme end
    -- Build with the saved accent from the start (no recolour pass needed).
    if typeof(ConfigManager.AccentColor) == "Color3" then CurrentAccentColor = ConfigManager.AccentColor end
    if Lib._PreInitStyle and ActiveStyle().AccentOverride then
        local O = ActiveStyle().AccentOverride
        CurrentAccentColor = Color3.fromRGB(O[1], O[2], O[3])
        ConfigManager.AccentColor = CurrentAccentColor
    end
    local ErrorCatcherEnabled = false
    if ConfigManager.DisableSplash then dosplash = false end
    local IsPromptingKeybind = false
    local KeybindPromptCallback = nil
    if deleteprevious then
        local Container = gethui and gethui() or game:GetService("CoreGui")
        for _, v in pairs(Container:GetChildren()) do
            if v.Name == "MacOSLibrary_GUI" then
                v:Destroy()
            end
        end
    end
    scrgui = Instance.new("ScreenGui")
    scrgui.Name = "MacOSLibrary_GUI"
    if gethui then scrgui.Parent = gethui() else scrgui.Parent = game:GetService("CoreGui") end
    scrgui.IgnoreGuiInset = true
    scrgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    scrgui.ResetOnSpawn = false
    local ModalUnlocker = Instance.new("TextButton")
    ModalUnlocker.Name = "ModalUnlocker"
    ModalUnlocker.Parent = scrgui
    ModalUnlocker.BackgroundTransparency = 1
    ModalUnlocker.Text = ""
    ModalUnlocker.Size = UDim2.new(0, 0, 0, 0)
    ModalUnlocker.Modal = false

    local IsMob = UserInputService.TouchEnabled
    local CScale = IsMob and 0.85 or 1.0
    local TargetScale = CScale
    local S = ActiveStyle().Spec
    ExpandedSidebarWidth = S.sidebar.w

    -- Connections owned by the current build. Rebuilding the window disconnects them all.
    local BuildConns = {}
    local function BConn(signal, fn)
        local Conn = signal:Connect(fn)
        table.insert(BuildConns, Conn)
        return Conn
    end
    local LayoutCounter = 0
    local function NextOrder()
        -- Steps of 10 leave room for panels that sit right under a row (sub-options, colour picker).
        LayoutCounter = LayoutCounter + 10
        return LayoutCounter
    end
    local Replaying = false

    -- Window chrome. BuildChrome() reassigns these on every (re)build, so every
    -- closure that refers to them always sees the live instances.
    local Main, MainShadow, BlurFrame, Uiscale, MainStroke, Topbar, Toolbar
    local SidebarPanel, SidebarPanelFill, Sidebar, SidebarList, SidebarResizer, BrandBlock, FooterBlock
    local Workarea, Workareacornerhider, Title, WorkHairline
    local Search, Searchicon, Searchtextbox
    local Buttons, Close, Minimize, Resize
    local EllipsisBtn, CollapseBtn, RefreshBtn, Moonbtn
    local MenuLayer
    local Notif, Notificon, Notifbutton1, Notiftitle, Notiftext, Notifdarkness
    local Notif2, Notif2icon, Notif2title, Notif2text, Notif2button1, Notif2button2, Notif2darkness
    local KeybindPromptFrame, KpTitle, KpSub
    local KeybindsWindowFrame, Kb_container
    local ConfigNameBtn, ScopeBtn
    local VisibleKeyConn
    local ActiveConfigName = "Unnamed"
    local RainbowConnection
    local SecByButton = {}
    local EllipsisExpanded = false

    local function New(Class, Props, Parent)
        local Obj = Instance.new(Class)
        if Props then
            for Key, Value in pairs(Props) do Obj[Key] = Value end
        end
        if Parent then Obj.Parent = Parent end
        return Obj
    end
    local function Corner(Parent, Radius)
        local C = Instance.new("UICorner")
        if Radius == "pill" then
            C.CornerRadius = UDim.new(1, 0)
        else
            C.CornerRadius = UDim.new(0, Radius or 8)
        end
        C.Parent = Parent
        return C
    end
    local function Stroke(Parent, Role, Transparency, Thickness)
        local St = Instance.new("UIStroke")
        St.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        St.Thickness = Thickness or 1
        St.Transparency = Transparency or 0
        St.Parent = Parent
        if Role then ThemeRole(St, "Color", Role) end
        return St
    end
    local function Pad(Parent, L, R, T, B)
        local P = Instance.new("UIPadding")
        P.PaddingLeft = UDim.new(0, L or 0)
        P.PaddingRight = UDim.new(0, R or 0)
        P.PaddingTop = UDim.new(0, T or 0)
        P.PaddingBottom = UDim.new(0, B or 0)
        P.Parent = Parent
        return P
    end
    local function List(Parent, Gap, Horizontal)
        local L = Instance.new("UIListLayout")
        L.SortOrder = Enum.SortOrder.LayoutOrder
        L.Padding = UDim.new(0, Gap or 0)
        if Horizontal then L.FillDirection = Enum.FillDirection.Horizontal end
        L.Parent = Parent
        return L
    end
    local function Icon(Parent, Name, Size, Role)
        local Img = Instance.new("ImageLabel")
        Img.BackgroundTransparency = 1
        Img.Size = UDim2.new(0, Size, 0, Size)
        Img.ScaleType = Enum.ScaleType.Fit
        ResolveIcon(Img, Name)
        if Role then ThemeRole(Img, "ImageColor3", Role) end
        Img.Parent = Parent
        return Img
    end
    -- 9-slice soft shadow (same asset the tooltip uses).
    local function SoftShadow(Parent, Spread, Transparency, Color, ZIndex)
        local Sh = Instance.new("ImageLabel")
        Sh.Name = "shadow"
        Sh.BackgroundTransparency = 1
        Sh.AnchorPoint = Vector2.new(0.5, 0.5)
        Sh.Position = UDim2.new(0.5, 0, 0.5, math.floor(Spread / 6))
        Sh.Size = UDim2.new(1, Spread, 1, Spread)
        Sh.Image = "rbxassetid://5028857084"
        Sh.ImageColor3 = Color or Color3.new(0, 0, 0)
        Sh.ImageTransparency = Transparency or 0.6
        Sh.ScaleType = Enum.ScaleType.Slice
        Sh.SliceCenter = Rect.new(24, 24, 276, 276)
        Sh.ZIndex = ZIndex or 0
        Sh.Parent = Parent
        return Sh
    end
    -- Ratio between on-screen pixels and Main's own offset units (UI scale, mobile scale).
    local function UIScaleNow()
        if not Main then return 1 end
        local Offset = Main.Size.X.Offset
        if Offset <= 0 then return 1 end
        local Scale = Main.AbsoluteSize.X / Offset
        if Scale < 0.01 then return 1 end
        return Scale
    end
    local function IsShown(Gui)
        local Node = Gui
        while Node and Node ~= scrgui do
            if Node:IsA("GuiObject") and not Node.Visible then return false end
            Node = Node.Parent
        end
        return Node == scrgui
    end
    local function SettingValue(Flag, Default)
        local E = ConfigManager.Elements[Flag]
        if E and E.Value ~= nil then return E.Value end
        return Default
    end

    Window = {}

    if dosplash then
        -- The shadow is a sibling behind the card so it never darkens the card itself.
        local Splash = New("Frame", { Name = "splash", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 2, 0), Size = UDim2.new(0, 340, 0, 340), ZIndex = 40 }, scrgui)
        New("ImageLabel", {
            Name = "sshadow", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1.2, 0, 1.2, 0), ZIndex = 1, Image = "rbxassetid://313486536", ImageColor3 = Color3.fromRGB(0, 0, 0),
            ImageTransparency = 0.4, TileSize = UDim2.new(0, 1, 0, 1)
        }, Splash)
        local SplashCard = New("Frame", { Name = "card", BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.6, Size = UDim2.new(1, 0, 1, 0), ZIndex = 2 }, Splash)
        Corner(SplashCard, 18)
        local Sicon = New("ImageLabel", {
            Name = "sicon", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 191, 0, 190), ZIndex = 3, Image = "rbxassetid://12621719043", ScaleType = Enum.ScaleType.Fit
        }, SplashCard)
        local Ug = Instance.new("UIGradient")
        Ug.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(0.01, Color3.fromRGB(61, 61, 61)), ColorSequenceKeypoint.new(0.47, Color3.fromRGB(41, 41, 41)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 0, 0))}
        Ug.Rotation = 90
        Ug.Parent = Sicon
        Splash:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), "InOut", "Quart", 1)
        task.wait(2)
        Splash:TweenPosition(UDim2.new(0.5, 0, 2, 0), "InOut", "Quart", 1)
        game:GetService("Debris"):AddItem(Splash, 1)
    end
    if IsMob then
        local Fab = Instance.new("ImageButton")
        Fab.Name = "MobileFAB"
        Fab.Parent = scrgui
        Fab.ZIndex = 99999
        Fab.AnchorPoint = Vector2.new(1, 0.5)
        Fab.Position = UDim2.new(1, -20, 0.5, 0)
        Fab.Size = UDim2.new(0, 46, 0, 46)
        Fab.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
        Fab.Image = "rbxassetid://12621719043"
        Fab.ImageRectOffset = Vector2.new(0, 0)
        Fab.ImageRectSize = Vector2.new(0, 0)
        Fab.ScaleType = Enum.ScaleType.Fit
        local FabCorner = Instance.new("UICorner")
        FabCorner.CornerRadius = UDim.new(1, 0)
        FabCorner.Parent = Fab
        local FabStroke = Instance.new("UIStroke")
        FabStroke.Parent = Fab
        FabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        FabStroke.Color = Color3.fromRGB(41, 41, 41)
        FabStroke.Thickness = 1.5
        local FabDrag = false
        local FabStart = nil
        local FabStartPos = nil
        Fab.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                FabDrag = true
                FabStart = input.Position
                FabStartPos = Fab.Position
                for _, v in ipairs(scrgui:GetDescendants()) do
                    if v:IsA("ScrollingFrame") then v.ScrollingEnabled = false end
                end
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if FabDrag and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
                local Delta = input.Position - FabStart
                Fab.Position = UDim2.new(FabStartPos.X.Scale, FabStartPos.X.Offset + Delta.X, FabStartPos.Y.Scale, FabStartPos.Y.Offset + Delta.Y)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                if FabDrag and FabStart then
                    local Dist = (input.Position - FabStart).Magnitude
                    if Dist < 10 then
                        if Window.ToggleVisible then Window:ToggleVisible() end
                    end
                end
                if FabDrag then
                    for _, v in ipairs(scrgui:GetDescendants()) do
                        if v:IsA("ScrollingFrame") then v.ScrollingEnabled = true end
                    end
                end
                FabDrag = false
            end
        end)
    end
    do
        local GuiService = game:GetService("GuiService")
        local HostParent = (gethui and gethui()) or game:GetService("CoreGui")
        local ExistingTooltip = HostParent:FindFirstChild("LotusTooltip")
        if ExistingTooltip then ExistingTooltip:Destroy() end

        local TooltipGui = Instance.new("ScreenGui")
        TooltipGui.Name = "LotusTooltip"
        TooltipGui.IgnoreGuiInset = true
        TooltipGui.DisplayOrder = 2147483647
        TooltipGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        TooltipGui.ResetOnSpawn = false
        TooltipGui.Parent = HostParent

        local TooltipHolder = Instance.new("Frame")
        TooltipHolder.Name = "Holder"
        TooltipHolder.Parent = TooltipGui
        TooltipHolder.AnchorPoint = Vector2.new(0, 0)
        TooltipHolder.Size = UDim2.fromOffset(0, 0)
        TooltipHolder.BackgroundTransparency = 1
        TooltipHolder.Visible = false
        TooltipHolder.ZIndex = 2000000000
        TooltipHolder.ClipsDescendants = false

        local TooltipFrame = Instance.new("Frame")
        TooltipFrame.Name = "Tooltip"
        TooltipFrame.Parent = TooltipHolder
        TooltipFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        TooltipFrame.Position = UDim2.fromScale(0.5, 0.5)
        TooltipFrame.Size = UDim2.fromScale(1, 1)
        TooltipFrame.BorderSizePixel = 0
        TooltipFrame.BackgroundTransparency = 1
        TooltipFrame.ZIndex = 2000000000
        TooltipFrame.ClipsDescendants = false
        RegisterTheme(TooltipFrame, "BackgroundColor3", Color3.fromRGB(252, 252, 255), Color3.fromRGB(20, 20, 26))

        local TooltipScale = Instance.new("UIScale")
        TooltipScale.Scale = 0.9
        TooltipScale.Parent = TooltipFrame

        local TooltipCorner = Instance.new("UICorner")
        TooltipCorner.CornerRadius = UDim.new(0, 9)
        TooltipCorner.Parent = TooltipFrame

        local TooltipStroke = Instance.new("UIStroke")
        TooltipStroke.Parent = TooltipFrame
        TooltipStroke.Transparency = 1
        TooltipStroke.Thickness = 1
        TooltipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        RegisterTheme(TooltipStroke, "Color", Color3.fromRGB(210, 210, 220), Color3.fromRGB(70, 70, 86))

        local TooltipGradient = Instance.new("UIGradient")
        TooltipGradient.Rotation = 90
        TooltipGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 0.12),
        })
        TooltipGradient.Parent = TooltipFrame

        local TooltipShadow = Instance.new("ImageLabel")
        TooltipShadow.Name = "Shadow"
        TooltipShadow.Parent = TooltipFrame
        TooltipShadow.AnchorPoint = Vector2.new(0.5, 0.5)
        TooltipShadow.Position = UDim2.fromScale(0.5, 0.52)
        TooltipShadow.Size = UDim2.new(1, 28, 1, 28)
        TooltipShadow.BackgroundTransparency = 1
        TooltipShadow.Image = "rbxassetid://5028857084"
        TooltipShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
        TooltipShadow.ImageTransparency = 1
        TooltipShadow.ScaleType = Enum.ScaleType.Slice
        TooltipShadow.SliceCenter = Rect.new(24, 24, 276, 276)
        TooltipShadow.ZIndex = 1999999999

        local TooltipText = Instance.new("TextLabel")
        TooltipText.Name = "TooltipText"
        TooltipText.Parent = TooltipFrame
        TooltipText.AnchorPoint = Vector2.new(0, 0)
        TooltipText.Position = UDim2.fromOffset(11, 7)
        TooltipText.Size = UDim2.fromOffset(0, 0)
        TooltipText.BackgroundTransparency = 1
        TooltipText.Font = Enum.Font.GothamMedium
        TooltipText.TextSize = 12
        TooltipText.TextWrapped = true
        TooltipText.TextTransparency = 1
        TooltipText.TextXAlignment = Enum.TextXAlignment.Left
        TooltipText.TextYAlignment = Enum.TextYAlignment.Top
        TooltipText.LineHeight = 1.15
        TooltipText.ZIndex = 2000000001
        RegisterTheme(TooltipText, "TextColor3", Color3.fromRGB(70, 70, 82), Color3.fromRGB(238, 238, 248))

        local TooltipRegistry = {}
        local RegistryByGui = {}
        local TooltipToken = 0
        local TooltipVisible = false
        local TooltipWidth = 0
        local TooltipHeight = 0
        local TooltipDelay = 0.2
        local HideGrace = 0.08
        local CurrentEntry = nil
        local HoverStarted = 0
        local LostAt = 0
        local HideTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local ShowTweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local MoveTweenInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local ActiveMoveTween = nil

        local function AncestorIgnoresInset(Gui)
            local Node = Gui
            while Node and Node ~= game do
                if Node:IsA("ScreenGui") then
                    return Node.IgnoreGuiInset == true
                end
                Node = Node.Parent
            end
            return false
        end

        local function IsGuiVisible(Gui)
            local Node = Gui
            while Node and Node ~= TooltipGui do
                if Node:IsA("GuiObject") and not Node.Visible then return false end
                if Node:IsA("ScreenGui") and not Node.Enabled then return false end
                Node = Node.Parent
            end
            return true
        end

        local function GetMousePixel()
            local Raw = UserInputService:GetMouseLocation()
            return Vector2.new(Raw.X, Raw.Y)
        end

        local function MousePointForGui(Gui)
            local Mouse = GetMousePixel()
            if AncestorIgnoresInset(Gui) then
                local Inset = GuiService:GetGuiInset()
                return Vector2.new(Mouse.X + Inset.X, Mouse.Y + Inset.Y)
            end
            return Mouse
        end

        local function MouseIsOverGui(Gui)
            if not Gui or not Gui.Parent or not IsGuiVisible(Gui) then return false end
            local Position = Gui.AbsolutePosition
            local SizePx = Gui.AbsoluteSize
            if SizePx.X <= 0 or SizePx.Y <= 0 then return false end
            local Mouse = MousePointForGui(Gui)
            return Mouse.X >= Position.X and Mouse.X <= Position.X + SizePx.X
                and Mouse.Y >= Position.Y and Mouse.Y <= Position.Y + SizePx.Y
        end

        local function ResolvePlacement(Width, Height)
            local Mouse = GetMousePixel()
            local Viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
            local X = Mouse.X + 16
            local Y = Mouse.Y + 20
            if X + Width > Viewport.X - 8 then X = Mouse.X - Width - 12 end
            if Y + Height > Viewport.Y - 8 then Y = Mouse.Y - Height - 12 end
            X = math.clamp(X, 8, math.max(8, Viewport.X - Width - 8))
            Y = math.clamp(Y, 8, math.max(8, Viewport.Y - Height - 8))
            return X, Y
        end

        local function SnapPlacement()
            local X, Y = ResolvePlacement(TooltipWidth, TooltipHeight)
            TooltipHolder.Position = UDim2.fromOffset(X, Y)
        end

        local function GlidePlacement()
            local X, Y = ResolvePlacement(TooltipWidth, TooltipHeight)
            if ActiveMoveTween then ActiveMoveTween:Cancel() end
            ActiveMoveTween = TweenService:Create(TooltipHolder, MoveTweenInfo, {
                Position = UDim2.fromOffset(X, Y)
            })
            ActiveMoveTween:Play()
        end

        local function HideTooltip()
            if not TooltipVisible and not TooltipHolder.Visible then return end
            TooltipToken = TooltipToken + 1
            local Token = TooltipToken
            TooltipVisible = false
            TweenService:Create(TooltipFrame, HideTweenInfo, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(TooltipText, HideTweenInfo, { TextTransparency = 1 }):Play()
            TweenService:Create(TooltipStroke, HideTweenInfo, { Transparency = 1 }):Play()
            TweenService:Create(TooltipShadow, HideTweenInfo, { ImageTransparency = 1 }):Play()
            TweenService:Create(TooltipScale, HideTweenInfo, { Scale = 0.92 }):Play()
            task.delay(0.12, function()
                if Token == TooltipToken then
                    TooltipHolder.Visible = false
                end
            end)
        end

        local function ShowTooltip(Text)
            if not Text or Text == "" then return end
            TooltipToken = TooltipToken + 1
            local Bounds = TextService:GetTextSize(Text, 12, Enum.Font.GothamMedium, Vector2.new(260, 10000))
            TooltipWidth = math.max(68, math.ceil(Bounds.X) + 22)
            TooltipHeight = math.ceil(Bounds.Y) + 14
            TooltipText.Text = Text
            TooltipText.Size = UDim2.fromOffset(math.ceil(Bounds.X) + 2, math.ceil(Bounds.Y) + 2)
            TooltipHolder.Size = UDim2.fromOffset(TooltipWidth, TooltipHeight)
            TooltipHolder.Visible = true
            TooltipScale.Scale = 0.88
            TooltipFrame.BackgroundTransparency = 1
            TooltipText.TextTransparency = 1
            TooltipStroke.Transparency = 1
            TooltipShadow.ImageTransparency = 1
            TooltipVisible = true
            SnapPlacement()
            TweenService:Create(TooltipFrame, ShowTweenInfo, { BackgroundTransparency = 0.04 }):Play()
            TweenService:Create(TooltipText, ShowTweenInfo, { TextTransparency = 0 }):Play()
            TweenService:Create(TooltipStroke, ShowTweenInfo, { Transparency = 0.5 }):Play()
            TweenService:Create(TooltipShadow, ShowTweenInfo, { ImageTransparency = 0.55 }):Play()
            TweenService:Create(TooltipScale, ShowTweenInfo, { Scale = 1 }):Play()
        end

        function Window:ShowTooltip(Text, Gui) ShowTooltip(Text) end
        function Window:HideTooltip() HideTooltip() end

        RunService.RenderStepped:Connect(function()
            local Found
            for Index = #TooltipRegistry, 1, -1 do
                local Entry = TooltipRegistry[Index]
                if Entry and Entry.Gui and Entry.Gui.Parent then
                    if MouseIsOverGui(Entry.Gui) then
                        Found = Entry
                        break
                    end
                else
                    if Entry and Entry.Gui then RegistryByGui[Entry.Gui] = nil end
                    table.remove(TooltipRegistry, Index)
                end
            end

            if Found ~= CurrentEntry then
                if Found and CurrentEntry and Found.Text == CurrentEntry.Text then
                    CurrentEntry = Found
                    LostAt = 0
                elseif Found == nil and CurrentEntry ~= nil then
                    if LostAt == 0 then LostAt = os.clock() end
                    if os.clock() - LostAt >= HideGrace then
                        CurrentEntry = nil
                        LostAt = 0
                        HideTooltip()
                    end
                else
                    CurrentEntry = Found
                    HoverStarted = os.clock()
                    LostAt = 0
                    if TooltipVisible then HideTooltip() end
                end
            else
                LostAt = 0
            end

            if CurrentEntry and os.clock() - HoverStarted >= TooltipDelay then
                if not TooltipVisible or TooltipText.Text ~= CurrentEntry.Text then
                    ShowTooltip(CurrentEntry.Text)
                else
                    GlidePlacement()
                end
            end
        end)

        function Window:SetTooltip(Gui, Text)
            if not Gui or not Text or Text == "" then return end
            local Existing = RegistryByGui[Gui]
            if Existing then
                Existing.Text = Text
                return
            end
            local Entry = { Gui = Gui, Text = Text }
            RegistryByGui[Gui] = Entry
            table.insert(TooltipRegistry, Entry)
            Gui.AncestryChanged:Connect(function(_, Parent)
                if not Parent then
                    RegistryByGui[Gui] = nil
                    for Index = #TooltipRegistry, 1, -1 do
                        if TooltipRegistry[Index].Gui == Gui then
                            table.remove(TooltipRegistry, Index)
                        end
                    end
                    if CurrentEntry and CurrentEntry.Gui == Gui then
                        CurrentEntry = nil
                        HideTooltip()
                    end
                end
            end)
        end

        function Window:ClearTooltip(Gui)
            if not Gui then return end
            RegistryByGui[Gui] = nil
            for Index = #TooltipRegistry, 1, -1 do
                if TooltipRegistry[Index].Gui == Gui then
                    table.remove(TooltipRegistry, Index)
                end
            end
            if CurrentEntry and CurrentEntry.Gui == Gui then
                CurrentEntry = nil
                HideTooltip()
            end
        end

        function Window:GetTooltipTargets()
            local Result = {}
            for _, Entry in ipairs(TooltipRegistry) do
                table.insert(Result, { Gui = Entry.Gui, Text = Entry.Text })
            end
            return Result
        end
    end

    -------------------------------------------------------------------
    -- Shared state for the chrome. Functions are forward-declared so the
    -- builder can wire them before they are defined.
    -------------------------------------------------------------------
    local LayoutSidebar, PaintSidebarRow, MoveHighlight, FollowHighlight, GetSelectedButton
    local SetExtraMode, ToggleExtraMode, SetToolsExpanded, ToggleTheme, ToggleCollapse, ResetLayout
    local ApplySearchFilter, OpenMenu, CloseMenu, DefaultMainSize
    local NLSetSearchOpen
    local ThemeHooks = {}
    local LifeConns = {}
    local Dragging, ActiveResize, IsAnimatingVis = false, false, false
    local DragStart, StartPos
    local TargetX, TargetY, CurrentX, CurrentY = 0, 0, 0, 0
    local UserResized = false
    local SidebarResizing, SidebarStartX, SidebarStartWidth = false, 0, ExpandedSidebarWidth
    local KbDragging, KbDragStart, KbStartPos = false, nil, nil
    local LastX, LastY = 0, 0
    local ResizeStartSize, ResizeStartMouse, ResizeStartPos
    local OriginalMouseIconEnabled = true
    local HighlightFollowToken = 0
    local TileColors = {
        {0, 122, 255}, {255, 59, 48}, {255, 149, 0}, {52, 199, 89},
        {175, 82, 222}, {255, 45, 85}, {90, 200, 250}, {142, 142, 147}
    }
    local function Initials(Text)
        Text = tostring(Text or "")
        local Out = ""
        for Word in string.gmatch(Text, "%w+") do
            Out = Out .. string.sub(Word, 1, 1)
            if #Out >= 2 then break end
        end
        if #Out < 2 then Out = string.sub(Text, 1, 2) end
        if Out == "" then Out = "UI" end
        return string.upper(Out)
    end

    function DefaultMainSize()
        local Vp = workspace.CurrentCamera.ViewportSize
        local W = S.window
        return UDim2.new(0, math.clamp(W.w, 400, math.max(400, Vp.X - 40)), 0, math.clamp(W.h, 300, math.max(300, Vp.Y - 40)))
    end

    -------------------------------------------------------------------
    -- Floating menu (dropdowns and toolbar menus). One at a time.
    -------------------------------------------------------------------
    local MenuState = nil
    function CloseMenu()
        local M = MenuState
        if not M then return end
        MenuState = nil
        if M.BlurTarget then
            pcall(function()
                if Blur:HasBinding(M.BlurTarget) then Blur:UnbindFrame(M.BlurTarget) end
            end)
        end
        if M.OnClose then pcall(M.OnClose) end
        if M.Root then M.Root:Destroy() end
    end
    function OpenMenu(Anchor, Options, Opts)
        CloseMenu()
        if not MenuLayer or not Main or not Anchor then return end
        Opts = Opts or {}
        Options = Options or {}
        local MS = S.menu
        local Root = New("Frame", { Name = "menuRoot", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 1 }, MenuLayer)
        -- Clicking anywhere else in the window closes the menu (like macOS).
        local Catcher = New("TextButton", { Name = "catcher", BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0), ZIndex = 1 }, Root)
        Catcher.MouseButton1Click:Connect(function() CloseMenu() end)
        Catcher.MouseButton2Click:Connect(function() CloseMenu() end)
        local Sc = UIScaleNow()
        local ItemH = MS.itemH
        local W = math.max(math.floor(Anchor.AbsoluteSize.X / Sc), Opts.MinWidth or 150)
        local H = math.min(math.max(#Options, 1) * ItemH + MS.pad * 2, Opts.MaxHeight or 230)
        local MA = Main.AbsolutePosition
        local AP, AS = Anchor.AbsolutePosition, Anchor.AbsoluteSize
        local X = (AP.X - MA.X) / Sc + AS.X / Sc - W
        local Y = (AP.Y - MA.Y) / Sc + AS.Y / Sc + 4
        local MainW, MainH = Main.Size.X.Offset, Main.Size.Y.Offset
        local Above = false
        if Y + H > MainH - 8 then
            local Up = (AP.Y - MA.Y) / Sc - H - 4
            if Up >= 8 then Y = Up; Above = true else Y = math.max(8, MainH - 8 - H) end
        end
        X = math.clamp(X, 8, math.max(8, MainW - W - 8))
        local Holder = New("Frame", { Name = "menu", BackgroundTransparency = 1, Position = UDim2.fromOffset(X, Y), Size = UDim2.fromOffset(W, H), ZIndex = 2 }, Root)
        local Sh = SoftShadow(Holder, 26, 1, nil, 2)
        local Panel = New("ScrollingFrame", {
            Name = "panel", BorderSizePixel = 0, BackgroundTransparency = MS.bgT,
            Size = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(0, Above and 1 or 0),
            Position = UDim2.new(0, 0, Above and 1 or 0, 0),
            ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
            ClipsDescendants = true, ZIndex = 3
        }, Holder)
        Panel.ScrollBarImageColor3 = CurrentAccentColor
        ThemeRole(Panel, "BackgroundColor3", "Menu")
        Corner(Panel, MS.radius)
        Stroke(Panel, "MenuStroke", 0.3)
        Pad(Panel, MS.pad, MS.pad, MS.pad, MS.pad)
        List(Panel, 0)
        local Items = {}
        local function PaintItem(Item)
            local Selected = Opts.IsSelected and Opts.IsSelected(Item.Opt) or false
            local TextCol
            if Item.Hover and MS.hover == "accent" then
                Item.Btn.BackgroundColor3 = CurrentAccentColor
                Item.Btn.BackgroundTransparency = 0
                TextCol = Color3.new(1, 1, 1)
            else
                Item.Btn.BackgroundColor3 = RoleColor("Hover")
                Item.Btn.BackgroundTransparency = Item.Hover and 0.93 or 1
                if Selected and not MS.check then
                    TextCol = CurrentAccentColor
                else
                    TextCol = RoleColor("TextStrong")
                end
            end
            Item.Btn.TextColor3 = TextCol
            if Item.Check then
                Item.Check.Visible = Selected
                Item.Check.ImageColor3 = TextCol
            end
        end
        for _, Opt in ipairs(Options) do
            local Btn = New("TextButton", {
                Name = "optbtn", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, ItemH), Text = tostring(Opt), Font = S.font.Medium, TextSize = MS.size,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                LayoutOrder = NextOrder(), ZIndex = 4
            }, Panel)
            Corner(Btn, math.max(MS.radius - 4, 3))
            Pad(Btn, MS.check and 24 or 8, 8, 0, 0)
            local Item = { Btn = Btn, Opt = Opt, Hover = false }
            if MS.check then
                local Chk = Icon(Btn, "check", 12)
                Chk.Name = "check"
                Chk.AnchorPoint = Vector2.new(0.5, 0.5)
                Chk.Position = UDim2.new(0, -12, 0.5, 0)
                Chk.ZIndex = 5
                Item.Check = Chk
            end
            Btn.MouseEnter:Connect(function() Item.Hover = true; PaintItem(Item) end)
            Btn.MouseLeave:Connect(function() Item.Hover = false; PaintItem(Item) end)
            Btn.MouseButton1Click:Connect(function()
                if not Opts.Multi then CloseMenu() end
                if Opts.OnPick then Opts.OnPick(Opt) end
                if Opts.Multi then
                    for _, It in ipairs(Items) do PaintItem(It) end
                end
            end)
            table.insert(Items, Item)
            PaintItem(Item)
        end
        if #Options == 0 then
            local Empty = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ItemH), Text = "No options", Font = S.font.Regular, TextSize = MS.size, ZIndex = 4 }, Panel)
            ThemeRole(Empty, "TextColor3", "TextSoft")
        end
        local State = { Root = Root, Anchor = Anchor, OnClose = Opts.OnClose }
        if MS.blur and BlurEnabled then
            local BlurTarget = New("Frame", { Name = "blurTarget", BackgroundTransparency = 1, Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 1, -12), ZIndex = 0 }, Holder)
            pcall(function() Blur:BindFrame(BlurTarget, { Transparency = 0.98, Color = Color3.fromRGB(255, 255, 255) }) end)
            State.BlurTarget = BlurTarget
        end
        MenuState = State
        TweenService:Create(Panel, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 1, 0) }):Play()
        TweenService:Create(Sh, TweenInfo.new(0.14), { ImageTransparency = 0.62 }):Play()
    end

    -------------------------------------------------------------------
    -- Sidebar painting, highlight and layout
    -------------------------------------------------------------------
    function GetSelectedButton()
        for _, B in ipairs(Sections) do
            if B.Name == "sidebar2_selected" and B.Visible and B.Parent then return B end
        end
        return nil
    end
    function PaintSidebarRow(Btn)
        if not Btn or not Btn.Parent then return end
        local SB = S.sidebar
        local Sel = Btn.Name == "sidebar2_selected"
        local Hov = Btn:GetAttribute("Hover") == true
        local TextCol = RoleColor("SidebarText")
        if Sel and SB.selText == "white" then TextCol = Color3.new(1, 1, 1) end
        Btn.TextColor3 = TextCol
        Btn.BackgroundColor3 = RoleColor("Hover")
        Btn.BackgroundTransparency = Sel and 1 or (Hov and SB.hoverT or SB.idleT)
        local Ico = Btn:FindFirstChild("iconImg")
        if Ico and not SB.tile then
            if Sel and SB.selIcon == "accent" then
                Ico.ImageColor3 = CurrentAccentColor
            elseif Sel and SB.selIcon == "white" then
                Ico.ImageColor3 = Color3.new(1, 1, 1)
            else
                Ico.ImageColor3 = TextCol
            end
        end
    end
    function MoveHighlight(Btn, Snap)
        if not Sidebar or not SidebarList or not Sidebar.Parent then return end
        local SB = S.sidebar
        local Highlight = Sidebar:FindFirstChild("TabHighlight")
        if not Btn then
            if Highlight then Highlight.Visible = false end
            return
        end
        local IsNew = false
        if not Highlight then
            IsNew = true
            Highlight = New("Frame", { Name = "TabHighlight", BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 16 }, Sidebar)
            Corner(Highlight, SB.radius)
            if SB.select == "gray" then
                ThemeRole(Highlight, "BackgroundColor3", "SidebarSel")
            else
                Highlight.BackgroundColor3 = CurrentAccentColor
                table.insert(ThemeElements, { Instance = Highlight, Property = "BackgroundColor3", Light = CurrentAccentColor, Dark = CurrentAccentColor })
            end
        end
        local WasHidden = not Highlight.Visible
        Highlight.Visible = true
        local Sc = UIScaleNow()
        local X = (Btn.AbsolutePosition.X - SidebarList.AbsolutePosition.X) / Sc
        local Y = (Btn.AbsolutePosition.Y - SidebarList.AbsolutePosition.Y) / Sc
        local Pos = UDim2.new(0, X, 0, Y)
        local Size = UDim2.new(0, Btn.Size.X.Offset, 0, Btn.Size.Y.Offset)
        if IsNew or WasHidden then
            Highlight.Position = Pos
            Highlight.Size = Size
            Highlight.BackgroundTransparency = 1
            TweenService:Create(Highlight, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = SB.hlT }):Play()
        elseif Snap then
            Highlight.Position = Pos
            Highlight.Size = Size
            Highlight.BackgroundTransparency = SB.hlT
        else
            TweenService:Create(Highlight, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = Pos, Size = Size, BackgroundTransparency = SB.hlT
            }):Play()
        end
    end
    function FollowHighlight(Duration)
        HighlightFollowToken = HighlightFollowToken + 1
        local Token = HighlightFollowToken
        local Start = os.clock()
        local Conn
        Conn = RunService.RenderStepped:Connect(function()
            if Token ~= HighlightFollowToken or os.clock() - Start > Duration then
                Conn:Disconnect()
                return
            end
            MoveHighlight(GetSelectedButton(), true)
        end)
        table.insert(BuildConns, Conn)
    end
    local function SidebarMetrics()
        local SB = S.sidebar
        local SW = IsSidebarCollapsed and SB.collapsedW or ExpandedSidebarWidth
        return SW, SW + SB.margin * 2, SW - 7
    end
    function LayoutSidebar(Animated)
        if not Main or not Sidebar then return end
        local SB, TB = S.sidebar, S.topbar
        local SW, PanelW, RowW = SidebarMetrics()
        local Collapsed = IsSidebarCollapsed
        local Info = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local function Go(Obj, Props)
            if not Obj then return end
            if Animated then
                TweenService:Create(Obj, Info, Props):Play()
            else
                for K, V in pairs(Props) do Obj[K] = V end
            end
        end
        Go(SidebarPanel, { Size = UDim2.new(0, PanelW, 1, 0) })
        Go(Sidebar, { Size = UDim2.new(0, SW, 1, -(SB.top + SB.bottom)) })
        if SidebarResizer then
            SidebarResizer.Position = UDim2.new(0, SB.margin + SW - 5, 0, SB.top)
            SidebarResizer.Size = UDim2.new(0, 10, 1, -(SB.top + SB.bottom))
        end
        Go(Workarea, { Position = UDim2.new(0, PanelW, 0, 0), Size = UDim2.new(1, -PanelW, 1, 0) })
        if Toolbar then
            Go(Toolbar, { Position = UDim2.new(0, PanelW, 0, 0), Size = UDim2.new(1, -PanelW, 0, TB.h) })
        end
        if SB.search and Search then
            Go(Search, { Size = UDim2.new(0, Collapsed and 34 or RowW, 0, SB.searchH) })
            if Searchtextbox then Searchtextbox.Visible = not Collapsed end
            Go(Searchicon, { Position = Collapsed and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 16, 0.5, 0) })
        end
        for _, Blk in ipairs({ BrandBlock, FooterBlock }) do
            if Blk then
                Go(Blk, { Size = UDim2.new(0, SW, 0, Blk.Size.Y.Offset) })
                for _, D in ipairs(Blk:GetDescendants()) do
                    if D:IsA("TextLabel") and D.Name ~= "badge" then
                        Go(D, { TextTransparency = Collapsed and 1 or 0 })
                    elseif D:IsA("ImageLabel") and D.Name == "chev" then
                        D.Visible = not Collapsed
                    end
                end
            end
        end
        -- first visible divider collapses to nothing in the narrow sidebar
        local FirstDivider, FirstOrder = nil, math.huge
        for _, Child in ipairs(SidebarList:GetChildren()) do
            if Child:IsA("TextLabel") and Child.Name == "sidebardivider" and Child.Visible and Child.LayoutOrder < FirstOrder then
                FirstDivider, FirstOrder = Child, Child.LayoutOrder
            end
        end
        for _, Child in ipairs(SidebarList:GetChildren()) do
            if Child:IsA("TextButton") and (Child.Name == "sidebar2" or Child.Name == "sidebar2_selected") then
                Go(Child, { Size = UDim2.new(0, Collapsed and 34 or RowW, 0, SB.rowH), TextTransparency = Collapsed and 1 or 0 })
                local Ico = Child:FindFirstChild("iconImg")
                local P = Child:FindFirstChildOfClass("UIPadding")
                if P then
                    Go(P, {
                        PaddingLeft = UDim.new(0, Collapsed and 0 or (Ico and SB.textX or 12)),
                        PaddingRight = UDim.new(0, Collapsed and 0 or (SB.chevron and 22 or 6))
                    })
                end
                if Ico then
                    Go(Ico, { Position = Collapsed and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, SB.iconCX - SB.textX, 0.5, 0) })
                end
                local Chev = Child:FindFirstChild("chev")
                if Chev then Chev.Visible = not Collapsed end
            elseif Child:IsA("TextLabel") and Child.Name == "sidebardivider" then
                local IsFirst = (Child == FirstDivider)
                local H = Collapsed and (IsFirst and 0 or 12) or SB.headerH
                Go(Child, { Size = UDim2.new(0, Collapsed and 34 or RowW, 0, H), TextTransparency = Collapsed and 1 or 0 })
                local Line = Child:FindFirstChild("Line")
                if Line then Go(Line, { BackgroundTransparency = (Collapsed and not IsFirst) and 0.5 or 1 }) end
            end
        end
        if Animated then
            FollowHighlight(0.45)
        else
            local Sel = GetSelectedButton()
            task.spawn(function()
                RunService.RenderStepped:Wait()
                MoveHighlight(GetSelectedButton(), true)
            end)
            MoveHighlight(Sel, true)
        end
    end

    -------------------------------------------------------------------
    -- Tools (ellipsis menu: collapse sidebar, reset layout, theme)
    -------------------------------------------------------------------
    local function ToolSlots()
        local Slots = { CollapseBtn, RefreshBtn }
        if not ActiveStyle().ForceTheme then table.insert(Slots, Moonbtn) end
        return Slots
    end
    local function ToolPosition(Index)
        local TB, SB = S.topbar, S.sidebar
        if TB.tools == "sidebar" then
            return UDim2.new(0, SB.margin + 8 + Index * 30, 1, -36), Vector2.new(0, 0)
        elseif TB.tools == "toolbar" then
            return UDim2.new(1, -46 - Index * 30, 0, (TB.h - 22) / 2), Vector2.new(1, 0)
        end
        return UDim2.new(1, -16 - Index * 30, 0, (TB.h - 22) / 2), Vector2.new(1, 0)
    end
    function SetToolsExpanded(Expanded, Instant)
        if not EllipsisBtn then return end
        EllipsisExpanded = Expanded and true or false
        local Info = TweenInfo.new(Instant and 0.01 or 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local Base, Anchor = ToolPosition(0)
        for _, B in ipairs({ EllipsisBtn, CollapseBtn, RefreshBtn, Moonbtn }) do B.AnchorPoint = Anchor end
        EllipsisBtn.Position = Base
        if EllipsisExpanded then
            if NLSetSearchOpen then NLSetSearchOpen(false) end
            for Index, B in ipairs(ToolSlots()) do
                B.Visible = true
                B.Active = true
                TweenService:Create(B, Info, { Position = (ToolPosition(Index)), ImageTransparency = 0 }):Play()
            end
            TweenService:Create(EllipsisBtn, Info, { Rotation = 90 }):Play()
        else
            for _, B in ipairs({ CollapseBtn, RefreshBtn, Moonbtn }) do
                B.Active = false
                TweenService:Create(B, Info, { Position = Base, ImageTransparency = 1 }):Play()
            end
            TweenService:Create(EllipsisBtn, Info, { Rotation = 0 }):Play()
            task.delay(Instant and 0.02 or 0.3, function()
                if not EllipsisExpanded then
                    for _, B in ipairs({ CollapseBtn, RefreshBtn, Moonbtn }) do
                        if B and B.Parent then B.Visible = false end
                    end
                end
            end)
        end
    end

    function ToggleTheme()
        if ActiveStyle().ForceTheme then return end
        CurrentTheme = (CurrentTheme == "light") and "dark" or "light"
        ConfigManager.CurrentTheme = CurrentTheme
        pcall(function() ConfigManager:SaveUISettings() end)
        if Moonbtn then ResolveIcon(Moonbtn, CurrentTheme == "light" and "moon" or "sun") end
        for _, item in ipairs(ThemeElements) do
            pcall(function()
                if item.IsToggle and item.GetToggleState() then
                    item.Instance[item.Property] = CurrentAccentColor
                else
                    item.Instance[item.Property] = (CurrentTheme == "light") and item.Light or item.Dark
                end
            end)
        end
        for _, B in ipairs(Sections) do PaintSidebarRow(B) end
        for _, Fn in ipairs(ThemeHooks) do pcall(Fn) end
    end

    function ToggleCollapse()
        if CollapseCooldown then return end
        CollapseCooldown = true
        IsSidebarCollapsed = not IsSidebarCollapsed
        if CollapseBtn then
            TweenService:Create(CollapseBtn, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = IsSidebarCollapsed and 180 or 0 }):Play()
        end
        LayoutSidebar(true)
        task.delay(0.4, function() CollapseCooldown = false end)
    end

    function ResetLayout()
        local Info = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        if RefreshBtn then TweenService:Create(RefreshBtn, Info, { Rotation = RefreshBtn.Rotation + 360 }):Play() end
        UserResized = false
        TweenService:Create(Main, Info, { Size = DefaultMainSize() }):Play()
        ExpandedSidebarWidth = S.sidebar.w
        LayoutSidebar(true)
    end

    function SetExtraMode(Extra, NoSelect)
        IsExtraMode = Extra and true or false
        CloseMenu()
        if Searchtextbox and Searchtextbox.Text ~= "" then Searchtextbox.Text = "" end
        for _, T in ipairs(MainTabs) do
            if T.IsDivider then T.Label.Visible = not IsExtraMode else T.TabButton.Visible = not IsExtraMode end
        end
        for _, T in ipairs(ExtraTabs) do
            if T.IsDivider then T.Label.Visible = IsExtraMode else T.TabButton.Visible = IsExtraMode end
        end
        if ScopeBtn then
            local V = ScopeBtn:FindFirstChild("value")
            if V then V.Text = IsExtraMode and "Settings" or "Global" end
        end
        if FooterBlock then
            local Sub = FooterBlock:FindFirstChild("sub", true)
            if Sub then Sub.Text = IsExtraMode and "Back to menu" or "Settings" end
        end
        LayoutSidebar(false)
        if SidebarList then
            SidebarList.Position = UDim2.new(0, 0, 0, 10)
            TweenService:Create(SidebarList, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
            FollowHighlight(0.3)
        end
        if not NoSelect then
            local Incoming = IsExtraMode and ExtraTabs or MainTabs
            for _, T in ipairs(Incoming) do
                if not T.IsDivider and type(T.Select) == "function" then
                    task.spawn(function()
                        RunService.RenderStepped:Wait()
                        T:Select(true)
                    end)
                    break
                end
            end
        end
    end
    function ToggleExtraMode()
        if TabSwapCooldown then return end
        TabSwapCooldown = true
        SetExtraMode(not IsExtraMode)
        task.delay(0.3, function() TabSwapCooldown = false end)
    end

    function ApplySearchFilter()
        if not Searchtextbox then return end
        local InputText = string.upper(Searchtextbox.Text)
        local AllTabs = IsExtraMode and ExtraTabs or MainTabs
        if InputText == "" then
            for _, t in ipairs(AllTabs) do
                if t.IsDivider then t.Label.Visible = true else t.TabButton.Visible = true end
                if t.ElementsList then
                    for _, elemData in ipairs(t.ElementsList) do
                        if elemData.gui then elemData.gui.Visible = true end
                    end
                end
            end
        else
            for _, t in ipairs(AllTabs) do
                if t.IsDivider then
                    t.Label.Visible = false
                else
                    local Match = string.find(string.upper(t.TabButton.Text), InputText, 1, true) ~= nil
                    if t.ElementsList then
                        for _, elemData in ipairs(t.ElementsList) do
                            local ElemMatch = string.find(elemData.text, InputText, 1, true) ~= nil
                            if elemData.gui then elemData.gui.Visible = ElemMatch end
                            if ElemMatch then Match = true end
                        end
                    end
                    t.TabButton.Visible = Match
                end
            end
        end
        LayoutSidebar(false)
    end

    -------------------------------------------------------------------
    -- Builders
    -------------------------------------------------------------------
    local function BuildKeybindsWindow()
        local WasVisible, Pos = false, UDim2.new(0.85, 0, 0.5, 0)
        if KeybindsWindowFrame then
            WasVisible = KeybindsWindowFrame.Visible
            Pos = KeybindsWindowFrame.Position
            local Old = KeybindsWindowFrame:FindFirstChild("blurFrame")
            if Old then pcall(function() if Blur:HasBinding(Old) then Blur:UnbindFrame(Old) end end) end
            KeybindsWindowFrame:Destroy()
        end
        KeybindsWindowFrame = New("Frame", {
            Name = "keybindsWindowFrame", BorderSizePixel = 0, Size = UDim2.new(0, 220, 0, 40),
            Position = Pos, AnchorPoint = Vector2.new(0.5, 0.5), AutomaticSize = Enum.AutomaticSize.Y, Visible = WasVisible
        }, scrgui)
        RegisterTheme(KeybindsWindowFrame, "BackgroundColor3", Color3.fromRGB(249, 249, 255), Color3.fromRGB(18, 18, 24))
        KeybindsWindowFrame.BackgroundTransparency = SettingValue("Settings_UITransparency", 15) / 100
        New("Frame", { Name = "blurFrame", BackgroundTransparency = 1, Position = UDim2.new(0, 24, 0, 24), Size = UDim2.new(1, -48, 1, -48), ZIndex = 0 }, KeybindsWindowFrame)
        Corner(KeybindsWindowFrame, math.max(S.window.radius - 4, 6))
        Stroke(KeybindsWindowFrame, "CardStroke", 0.3)
        local Kb_topbar = New("Frame", { Name = "topbar", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36) }, KeybindsWindowFrame)
        local Kb_title = New("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -28, 1, 0),
            Font = S.font.Bold, Text = S.work.mode == "groups" and "KEYBINDS" or "Keybinds",
            TextSize = S.work.mode == "groups" and S.type.label + 1 or S.type.header, TextXAlignment = Enum.TextXAlignment.Left
        }, Kb_topbar)
        ThemeRole(Kb_title, "TextColor3", "TextSoft")
        Kb_container = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 36), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, KeybindsWindowFrame)
        List(Kb_container, 5)
        Pad(Kb_container, 0, 0, 0, 10)
        Kb_topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                KbDragging = true
                KbDragStart = input.Position
                KbStartPos = KeybindsWindowFrame.Position
                local c; c = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        KbDragging = false
                        c:Disconnect()
                    end
                end)
            end
        end)
    end

    local function BuildDialogs()
        local NR = S.notif.radius
        local function Dialog(Name, H)
            local F = New("Frame", { Name = Name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 304, 0, H), Visible = false, ZIndex = 101 }, Main)
            RegisterTheme(F, "BackgroundColor3", Color3.fromRGB(255, 255, 255), Color3.fromRGB(40, 40, 40))
            Corner(F, NR)
            Stroke(F, "CardStroke", 0.4)
            return F
        end
        local function Darkness(Name)
            local D = New("Frame", { Name = Name, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6, Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, 0, 1, 0), ZIndex = 100, Visible = false }, Main)
            Corner(D, S.window.radius)
            return D
        end
        local function Text(Parent, Name, Font, Size, Pos, Sz, Wrapped)
            local T = New("TextLabel", { Name = Name, BackgroundTransparency = 1, Position = Pos, Size = Sz, ZIndex = 102, Font = Font, TextSize = Size, TextWrapped = Wrapped or false }, Parent)
            RegisterTheme(T, "TextColor3", Color3.fromRGB(95, 95, 95), Color3.fromRGB(200, 200, 200))
            return T
        end
        local function DialogButton(Parent, Name, Pos, Sz, Filled)
            local B = New("TextButton", { Name = Name, Position = Pos, Size = Sz, ZIndex = 102, Font = S.font.Medium, TextSize = 18, AutoButtonColor = false, BackgroundColor3 = CurrentAccentColor }, Parent)
            Corner(B, math.max(NR - 8, 6))
            if Filled then
                B.TextColor3 = Color3.new(1, 1, 1)
            else
                B.BackgroundTransparency = 1
                RegisterTheme(B, "TextColor3", Color3.fromRGB(95, 95, 95), Color3.fromRGB(200, 200, 200))
            end
            return B
        end

        Notif = Dialog("notif", 362)
        Notificon = New("ImageLabel", { Name = "notificon", BackgroundTransparency = 1, Position = UDim2.new(0.335526317, 0, 0.0994475111, 0), Size = UDim2.new(0, 100, 0, 100), ZIndex = 102, Image = "rbxassetid://4871684504", ScaleType = Enum.ScaleType.Fit }, Notif)
        RegisterTheme(Notificon, "ImageColor3", Color3.fromRGB(95, 95, 95), Color3.fromRGB(200, 200, 200))
        Notiftitle = Text(Notif, "notiftitle", S.font.Bold, 24, UDim2.new(0.05, 0, 0.375690609, 0), UDim2.new(0.9, 0, 0, 50))
        Notiftext = Text(Notif, "notiftext", S.font.Regular, 15, UDim2.new(0.0822368413, 0, 0.513812184, 0), UDim2.new(0, 254, 0, 66), true)
        Notiftext.TextScaled = true
        Notifbutton1 = DialogButton(Notif, "notifbutton1", UDim2.new(0.0559210554, 0, 0.817679524, 0), UDim2.new(0, 270, 0, 46), true)
        Notifdarkness = Darkness("notifdarkness")

        Notif2 = Dialog("notif2", 362)
        Notif2icon = New("ImageLabel", { Name = "notif2icon", BackgroundTransparency = 1, Position = UDim2.new(0.335526317, 0, 0.0994475111, 0), Size = UDim2.new(0, 100, 0, 100), ZIndex = 102, Image = "rbxassetid://12608260095", ScaleType = Enum.ScaleType.Fit }, Notif2)
        RegisterTheme(Notif2icon, "ImageColor3", Color3.fromRGB(95, 95, 95), Color3.fromRGB(200, 200, 200))
        Notif2title = Text(Notif2, "notif2title", S.font.Bold, 24, UDim2.new(0.05, 0, 0.375690609, 0), UDim2.new(0.9, 0, 0, 50))
        Notif2text = Text(Notif2, "notif2text", S.font.Regular, 15, UDim2.new(0.0822368413, 0, 0.513812184, 0), UDim2.new(0, 254, 0, 66), true)
        Notif2button1 = DialogButton(Notif2, "notif2button1", UDim2.new(0.0559210517, 0, 0.715469658, 0), UDim2.new(0, 270, 0, 40), true)
        Notif2button2 = DialogButton(Notif2, "notif2button2", UDim2.new(0.0526315793, 0, 0.842541456, 0), UDim2.new(0, 270, 0, 40), false)
        Notif2darkness = Darkness("notif2darkness")

        KeybindPromptFrame = Dialog("keybindPromptFrame", 160)
        KpTitle = Text(KeybindPromptFrame, "kpTitle", S.font.Medium, 22, UDim2.new(0, 0, 0, 30), UDim2.new(1, 0, 0, 50))
        KpTitle.Text = "Press a key to bind..."
        KpSub = Text(KeybindPromptFrame, "kpSub", S.font.Regular, 15, UDim2.new(0, 0, 0, 80), UDim2.new(1, 0, 0, 30))
        KpSub.Text = "Press ESC to cancel"
        ThemeRole(KpSub, "TextColor3", "TextSoft")
    end

    local function BuildChrome()
        S = ActiveStyle().Spec
        local W, SB, TB = S.window, S.sidebar, S.topbar
        BuildKeybindsWindow()
        local PrevSize = Main and UserResized and Main.Size or nil
        if Main then Main:Destroy() end
        Main = New("Frame", {
            Name = "main", ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, CurrentX, 0.5, CurrentY), BorderSizePixel = 0, ZIndex = 2
        }, scrgui)
        Main.Size = PrevSize or DefaultMainSize()
        RegisterTheme(Main, "BackgroundColor3", Color3.fromRGB(245, 245, 250), Color3.fromRGB(18, 18, 24))
        Main.BackgroundTransparency = SettingValue("Settings_UITransparency", 15) / 100
        Corner(Main, W.radius)
        MainStroke = Stroke(Main, W.stroke, W.strokeT)
        Uiscale = New("UIScale", { Scale = visible and TargetScale or 0 }, Main)
        BlurFrame = New("Frame", { Name = "blurFrame", BackgroundTransparency = 1, Position = UDim2.new(0, 24, 0, 24), Size = UDim2.new(1, -48, 1, -48), ZIndex = 0 }, Main)
        if not MainShadow or not MainShadow.Parent then
            MainShadow = SoftShadow(scrgui, 0, 1, nil, 1)
            MainShadow.Name = "MainShadow"
        end
        MainShadow.ImageColor3 = RGB(W.shadowColor)
        BConn(Main:GetPropertyChangedSignal("Position"), function()
            if not Dragging and not ActiveResize and not IsAnimatingVis then
                TargetX = Main.Position.X.Offset
                TargetY = Main.Position.Y.Offset
            end
        end)

        -- Sidebar panel: a tinted column. The fill is wider than the clip frame so
        -- only its left corners are rounded.
        SidebarPanel = New("Frame", { Name = "sidebarPanel", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(0, SB.w + SB.margin * 2, 1, 0), ZIndex = 1 }, Main)
        SidebarPanelFill = New("Frame", { Name = "fill", BorderSizePixel = 0, Size = UDim2.new(1, W.radius + 2, 1, 0), BackgroundTransparency = SB.panelT, ZIndex = 1 }, SidebarPanel)
        ThemeRole(SidebarPanelFill, "BackgroundColor3", "SidebarBg")
        Corner(SidebarPanelFill, W.radius)
        if SB.line then
            local Edge = New("Frame", { Name = "edge", BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0), ZIndex = 2 }, SidebarPanel)
            ThemeRole(Edge, "BackgroundColor3", "CardStroke")
        end

        -- Drag handle across the top of the window.
        Topbar = New("TextButton", { Name = "topbar", BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, TB.h), ZIndex = 20 }, Main)
        Topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                DragStart = input.Position
                StartPos = Main.Position
                local c; c = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                        c:Disconnect()
                    end
                end)
            end
        end)

        -- Workarea (content column) and its title.
        Workarea = New("Frame", { Name = "workarea", BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, Main)
        RegisterTheme(Workarea, "BackgroundColor3", Color3.fromRGB(238, 238, 245), Color3.fromRGB(24, 24, 32))
        Corner(Workarea, W.radius)
        Workareacornerhider = New("Frame", { Name = "workareacornerhider", BorderSizePixel = 0, BackgroundTransparency = 1, Size = UDim2.new(0, W.radius + 2, 1, 0), ZIndex = 3 }, Workarea)
        RegisterTheme(Workareacornerhider, "BackgroundColor3", Color3.fromRGB(238, 238, 245), Color3.fromRGB(24, 24, 32))
        Title = New("TextLabel", { Name = "title", BackgroundTransparency = 1, Font = S.font.Bold, TextSize = S.type.title, Text = ti or "", TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, Workarea)
        ThemeRole(Title, "TextColor3", "TextStrong")
        if TB.title == "center" then
            Title.Position = UDim2.new(0, 70, 0, 0)
            Title.Size = UDim2.new(1, -140, 0, TB.h)
            Title.TextXAlignment = Enum.TextXAlignment.Center
        elseif TB.title == "left" then
            local NavX = S.work.pad
            if TB.nav then
                for i, Name in ipairs({ "chevron-left", "chevron-right" }) do
                    local Nav = Icon(Workarea, Name, 18, "TextSoft")
                    Nav.AnchorPoint = Vector2.new(0, 0.5)
                    Nav.Position = UDim2.new(0, NavX + (i - 1) * 24, 0, TB.h / 2)
                    Nav.ImageTransparency = i == 1 and 0.2 or 0.55
                    Nav.ZIndex = 4
                end
                NavX = NavX + 56
            end
            Title.Position = UDim2.new(0, NavX, 0, 0)
            Title.Size = UDim2.new(1, -(NavX + 80), 0, TB.h)
            Title.TextXAlignment = Enum.TextXAlignment.Left
        else
            Title.Visible = false
        end
        if TB.hairline then
            WorkHairline = New("Frame", { Name = "hairline", BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, TB.h - 1), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.92, ZIndex = 4 }, Workarea)
            ThemeRole(WorkHairline, "BackgroundColor3", "Hairline")
        else
            WorkHairline = nil
        end

        -- Traffic lights (Big Sur / Ventura).
        Buttons, Close, Minimize, Resize = nil, nil, nil, nil
        if TB.traffic then
            Buttons = New("Frame", { Name = "buttons", BackgroundTransparency = 1, Position = UDim2.new(0, SB.margin + 8, 0, 0), Size = UDim2.new(0, 64, 0, 44), ZIndex = 25 }, Main)
            local BL = List(Buttons, 8, true)
            BL.VerticalAlignment = Enum.VerticalAlignment.Center
            local Glyphs = {}
            local function Light(Name, Color, Glyph)
                local B = New("TextButton", { Name = Name, AutoButtonColor = false, Text = "", BackgroundColor3 = Color, Size = UDim2.new(0, 12, 0, 12), ZIndex = 26, LayoutOrder = NextOrder() }, Buttons)
                Corner(B, "pill")
                local St = Stroke(B, nil, 0.8)
                St.Color = Color3.new(0, 0, 0)
                local G = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = Glyph, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(80, 30, 20), TextTransparency = 1, ZIndex = 27 }, B)
                table.insert(Glyphs, G)
                return B
            end
            Close = Light("close", Color3.fromRGB(254, 94, 86), "x")
            Minimize = Light("minimize", Color3.fromRGB(255, 189, 46), "-")
            Resize = Light("resize", Color3.fromRGB(39, 200, 63), "+")
            local function ShowGlyphs(On)
                for _, G in ipairs(Glyphs) do G.TextTransparency = On and 0.35 or 1 end
            end
            Buttons.MouseEnter:Connect(function() ShowGlyphs(true) end)
            Buttons.MouseLeave:Connect(function() ShowGlyphs(false) end)
            Close.MouseButton1Click:Connect(function() Window:Unload() end)
            Minimize.MouseButton1Click:Connect(function()
                if visiblekey or IsMob then Window:ToggleVisible() end
            end)
            Resize.MouseButton1Click:Connect(function() ToggleExtraMode() end)
        end

        -- Sidebar search (Big Sur / Ventura).
        Search, Searchicon, Searchtextbox = nil, nil, nil
        NLSetSearchOpen = nil
        if SB.search then
            Search = New("Frame", { Name = "search", Position = UDim2.new(0, SB.margin + 3.5, 0, SB.searchY), Size = UDim2.new(0, SB.w - 7, 0, SB.searchH), ZIndex = 25, ClipsDescendants = true, BorderSizePixel = 0 }, Main)
            ThemeRole(Search, "BackgroundColor3", "Search")
            Search.BackgroundTransparency = SB.panelT > 0 and 0.3 or 0
            Corner(Search, SB.searchRadius)
            Searchicon = New("ImageButton", { Name = "searchicon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.new(0, 14, 0, 14), ZIndex = 26, ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false }, Search)
            ResolveIcon(Searchicon, "search")
            ThemeRole(Searchicon, "ImageColor3", "TextSoft")
            Searchtextbox = New("TextBox", {
                Name = "searchtextbox", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.new(0, 30, 0, 0),
                Size = UDim2.new(1, -36, 1, 0), Font = S.font.Medium, TextSize = S.type.body, PlaceholderText = "Search", Text = "",
                TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ZIndex = 26
            }, Search)
            ThemeRole(Searchtextbox, "TextColor3", "TextStrong")
            ThemeRole(Searchtextbox, "PlaceholderColor3", "TextSoft")
            Searchicon.MouseButton1Click:Connect(function() Searchtextbox:CaptureFocus() end)
        end

        -- Toolbar (Neverlose): save, config name, scope, search.
        Toolbar, ConfigNameBtn, ScopeBtn = nil, nil, nil
        if TB.toolbar then
            Toolbar = New("Frame", { Name = "toolbar", BackgroundTransparency = 1, Size = UDim2.new(1, -200, 0, TB.h), ZIndex = 25 }, Main)
            local function ToolTile(Width, X)
                local B = New("TextButton", { AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, X, 0.5, 0), Size = UDim2.new(0, Width, 0, 28), ZIndex = 26, BorderSizePixel = 0 }, Toolbar)
                ThemeRole(B, "BackgroundColor3", "Field")
                Corner(B, 6)
                B.MouseEnter:Connect(function() TweenService:Create(B, TweenInfo.new(0.12), { BackgroundColor3 = RoleColor("ButtonHover") }):Play() end)
                B.MouseLeave:Connect(function() TweenService:Create(B, TweenInfo.new(0.12), { BackgroundColor3 = RoleColor("Field") }):Play() end)
                return B
            end
            local function TileValue(B, Text)
                local V = New("TextLabel", { Name = "value", BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -30, 1, 0), Font = S.font.Medium, TextSize = 12, Text = Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 27 }, B)
                ThemeRole(V, "TextColor3", "TextStrong")
                local Chev = Icon(B, "chevron-down", 12, "TextSoft")
                Chev.AnchorPoint = Vector2.new(1, 0.5)
                Chev.Position = UDim2.new(1, -9, 0.5, 0)
                Chev.ZIndex = 27
                return V
            end
            local X0 = S.work.pad
            local SaveBtn = ToolTile(28, X0)
            local SaveIco = Icon(SaveBtn, "save", 14, "TextSoft")
            SaveIco.AnchorPoint = Vector2.new(0.5, 0.5)
            SaveIco.Position = UDim2.new(0.5, 0, 0.5, 0)
            SaveIco.ZIndex = 27
            SaveBtn.MouseButton1Click:Connect(function()
                local Name = (ActiveConfigName ~= "" and ActiveConfigName) or "Unnamed"
                local Ok = pcall(function() ConfigManager:Save(Name) end)
                if Ok then
                    Window:TempNotify("Config Saved", "Saved config as " .. Name, "save")
                else
                    Window:TempNotify("Save Failed", "This executor could not write the config file.", "warning")
                end
            end)
            ConfigNameBtn = ToolTile(132, X0 + 36)
            local CfgLabel = TileValue(ConfigNameBtn, ActiveConfigName)
            ConfigNameBtn.MouseButton1Click:Connect(function()
                local Names = {}
                pcall(function() Names = ConfigManager:GetConfigs() end)
                local Seen = false
                for _, N in ipairs(Names) do if N == ActiveConfigName then Seen = true end end
                if not Seen then table.insert(Names, 1, ActiveConfigName) end
                OpenMenu(ConfigNameBtn, Names, {
                    MinWidth = 160,
                    IsSelected = function(O) return O == ActiveConfigName end,
                    OnPick = function(O)
                        ActiveConfigName = O
                        CfgLabel.Text = O
                        local Exists = false
                        pcall(function() Exists = isfile(Lib.FolderName .. "/Configs/" .. O .. ".json") end)
                        if Exists then
                            ConfigManager:Load(O)
                            Window:TempNotify("Config Loaded", "Loaded config " .. O, "save")
                        end
                    end
                })
            end)
            ScopeBtn = ToolTile(110, X0 + 36 + 140)
            TileValue(ScopeBtn, IsExtraMode and "Settings" or "Global")
            ScopeBtn.MouseButton1Click:Connect(function()
                OpenMenu(ScopeBtn, { "Global", "Settings" }, {
                    MinWidth = 140,
                    IsSelected = function(O) return (O == "Settings") == IsExtraMode end,
                    OnPick = function(O)
                        if (O == "Settings") ~= IsExtraMode then SetExtraMode(O == "Settings") end
                    end
                })
            end)
            local SearchBtn = New("ImageButton", { Name = "searchBtn", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.new(0, 18, 0, 18), ZIndex = 27, ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false }, Toolbar)
            ResolveIcon(SearchBtn, "search")
            ThemeRole(SearchBtn, "ImageColor3", "TextSoft")
            Searchicon = SearchBtn
            Search = New("Frame", { Name = "search", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -42, 0.5, 0), Size = UDim2.new(0, 0, 0, 28), ClipsDescendants = true, ZIndex = 26, Visible = false, BorderSizePixel = 0 }, Toolbar)
            ThemeRole(Search, "BackgroundColor3", "Field")
            Corner(Search, 6)
            Searchtextbox = New("TextBox", {
                Name = "searchtextbox", BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -20, 1, 0),
                Font = S.font.Medium, TextSize = 12, PlaceholderText = "Search", Text = "", TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false, ZIndex = 27
            }, Search)
            ThemeRole(Searchtextbox, "TextColor3", "TextStrong")
            ThemeRole(Searchtextbox, "PlaceholderColor3", "TextSoft")
            local SearchOpen = false
            NLSetSearchOpen = function(Open)
                if not Search or not Search.Parent then return end
                if Open == SearchOpen then return end
                SearchOpen = Open
                if Open then
                    if EllipsisExpanded then SetToolsExpanded(false) end
                    if EllipsisBtn then EllipsisBtn.Visible = false end
                    Search.Visible = true
                    TweenService:Create(Search, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(0, 190, 0, 28) }):Play()
                    task.defer(function() if Searchtextbox and Searchtextbox.Parent then Searchtextbox:CaptureFocus() end end)
                else
                    TweenService:Create(Search, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 0, 28) }):Play()
                    task.delay(0.2, function()
                        if not SearchOpen and Search and Search.Parent then
                            Search.Visible = false
                            if EllipsisBtn then EllipsisBtn.Visible = true end
                        end
                    end)
                end
            end
            SearchBtn.MouseButton1Click:Connect(function() NLSetSearchOpen(not SearchOpen) end)
            Searchtextbox.FocusLost:Connect(function()
                if Searchtextbox.Text == "" then NLSetSearchOpen(false) end
            end)
        end
        if Searchtextbox then
            Searchtextbox:GetPropertyChangedSignal("Text"):Connect(function() ApplySearchFilter() end)
        end

        -- Branding block (Neverlose, top of sidebar).
        BrandBlock = nil
        if SB.brand then
            BrandBlock = New("Frame", { Name = "brand", BackgroundTransparency = 1, Position = UDim2.new(0, SB.margin, 0, 6), Size = UDim2.new(0, SB.w, 0, 56), ZIndex = 25, ClipsDescendants = true }, Main)
            local Badge = New("TextLabel", { Name = "badge", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.new(0, 35, 0, 35), Font = S.font.Black, TextSize = 13, Text = Initials(ti), TextColor3 = Color3.new(1, 1, 1), ZIndex = 26 }, BrandBlock)
            ThemeRole(Badge, "BackgroundColor3", "Card")
            Corner(Badge, 8)
            Stroke(Badge, "CardStroke", 0)
            local BrandName = New("TextLabel", { Name = "name", BackgroundTransparency = 1, Position = UDim2.new(0, 48, 0, 11), Size = UDim2.new(1, -52, 0, 18), Font = S.font.Bold, TextSize = 14, Text = ti or "Menu", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 26 }, BrandBlock)
            ThemeRole(BrandName, "TextColor3", "TextStrong")
            local BrandSub = New("TextLabel", { Name = "brandSub", BackgroundTransparency = 1, Position = UDim2.new(0, 48, 0, 30), Size = UDim2.new(1, -52, 0, 14), Font = S.font.Medium, TextSize = 10, Text = "MacOSLibrary", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26 }, BrandBlock)
            ThemeRole(BrandSub, "TextColor3", "TextSoftB")
        end

        -- Account block (Neverlose, bottom of sidebar). Opens the settings tabs.
        FooterBlock = nil
        if SB.footer then
            FooterBlock = New("TextButton", { Name = "footer", AutoButtonColor = false, Text = "", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, SB.margin, 1, -10), Size = UDim2.new(0, SB.w, 0, 46), ZIndex = 25, ClipsDescendants = true }, Main)
            ThemeRole(FooterBlock, "BackgroundColor3", "Hover")
            Corner(FooterBlock, 8)
            local Lp = game:GetService("Players").LocalPlayer
            local Avatar = New("ImageLabel", { Name = "avatar", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.new(0, 32, 0, 32), ZIndex = 26 }, FooterBlock)
            ThemeRole(Avatar, "BackgroundColor3", "Card")
            Corner(Avatar, "pill")
            if Lp then Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(Lp.UserId) .. "&w=48&h=48" end
            local Who = New("TextLabel", { Name = "name", BackgroundTransparency = 1, Position = UDim2.new(0, 44, 0, 7), Size = UDim2.new(1, -66, 0, 17), Font = S.font.Bold, TextSize = 13, Text = Lp and Lp.DisplayName or "Player", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 26 }, FooterBlock)
            ThemeRole(Who, "TextColor3", "TextStrong")
            local Sub = New("TextLabel", { Name = "sub", BackgroundTransparency = 1, Position = UDim2.new(0, 44, 0, 24), Size = UDim2.new(1, -66, 0, 14), Font = S.font.Medium, TextSize = 11, Text = IsExtraMode and "Back to menu" or "Settings", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 26 }, FooterBlock)
            Sub.TextColor3 = CurrentAccentColor
            local Chev = Icon(FooterBlock, "chevron-right", 14, "TextSoft")
            Chev.Name = "chev"
            Chev.AnchorPoint = Vector2.new(1, 0.5)
            Chev.Position = UDim2.new(1, -6, 0.5, 0)
            Chev.ZIndex = 26
            FooterBlock.MouseEnter:Connect(function() TweenService:Create(FooterBlock, TweenInfo.new(0.12), { BackgroundTransparency = 0.95 }):Play() end)
            FooterBlock.MouseLeave:Connect(function() TweenService:Create(FooterBlock, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play() end)
            FooterBlock.MouseButton1Click:Connect(function() ToggleExtraMode() end)
        end

        -- Sidebar list.
        Sidebar = New("ScrollingFrame", {
            Name = "sidebar", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.new(0, SB.margin, 0, SB.top),
            Size = UDim2.new(0, ExpandedSidebarWidth, 1, -(SB.top + SB.bottom)), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarThickness = 0, ZIndex = 5
        }, Main)
        SidebarList = New("Frame", { Name = "sidebarList", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 20 }, Sidebar)
        local SL = List(SidebarList, SB.gap)
        SL.HorizontalAlignment = Enum.HorizontalAlignment.Left
        Pad(SidebarList, 3.5, 0, 0, 6)
        SidebarResizer = New("TextButton", { Name = "SidebarResizer", BackgroundTransparency = 1, Text = "", ZIndex = 50 }, Main)
        SidebarResizer.InputBegan:Connect(function(input)
            if not IsSidebarCollapsed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                SidebarResizing = true
                SidebarStartX = input.Position.X
                SidebarStartWidth = ExpandedSidebarWidth
            end
        end)

        -- Tools.
        local function ToolButton(Name, IconName, Z)
            local B = New("ImageButton", { Name = Name, BackgroundTransparency = 1, Size = UDim2.new(0, 22, 0, 22), ZIndex = Z, ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false }, Main)
            ResolveIcon(B, IconName)
            ThemeRole(B, "ImageColor3", "TextSoft")
            return B
        end
        EllipsisBtn = ToolButton("ellipsisBtn", TB.tools == "sidebar" and "ellipsis" or "ellipsis-vertical", 27)
        CollapseBtn = ToolButton("collapseBtn", "panel-left-close", 26)
        RefreshBtn = ToolButton("refreshBtn", "rotate-cw", 26)
        Moonbtn = ToolButton("moonbtn", CurrentTheme == "light" and "moon" or "sun", 26)
        for _, B in ipairs({ CollapseBtn, RefreshBtn, Moonbtn }) do
            B.ImageTransparency = 1
            B.Active = false
            B.Visible = false
        end
        SetToolsExpanded(false, true)
        EllipsisBtn.MouseButton1Click:Connect(function() SetToolsExpanded(not EllipsisExpanded) end)
        CollapseBtn.MouseButton1Click:Connect(function() ToggleCollapse() end)
        RefreshBtn.MouseButton1Click:Connect(function() ResetLayout() end)
        Moonbtn.MouseButton1Click:Connect(function()
            TweenService:Create(Moonbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = Moonbtn.Rotation - 180 }):Play()
            ToggleTheme()
        end)

        -- Window resize handles.
        local function ResizeHandle(Name, Size, Pos, Z, Kind)
            local B = New("TextButton", { Name = Name, BackgroundTransparency = 1, Text = "", Size = Size, Position = Pos, ZIndex = Z }, Main)
            B.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    ActiveResize = Kind
                    ResizeStartSize = Main.Size
                    ResizeStartMouse = input.Position
                    ResizeStartPos = Main.Position
                    local c; c = input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            ActiveResize = false
                            c:Disconnect()
                        end
                    end)
                end
            end)
        end
        ResizeHandle("resizeRight", UDim2.new(0, 8, 1, -10), UDim2.new(1, -8, 0, 0), 11, "right")
        ResizeHandle("resizeBottom", UDim2.new(1, -10, 0, 8), UDim2.new(0, 0, 1, -8), 11, "bottom")
        ResizeHandle("resizeCorner", UDim2.new(0, 15, 0, 15), UDim2.new(1, -15, 1, -15), 12, "corner")

        MenuLayer = New("Frame", { Name = "menuLayer", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 90 }, Main)
        BuildDialogs()
        LayoutSidebar(false)
    end

    -------------------------------------------------------------------
    -- Global input (connected once, survives rebuilds)
    -------------------------------------------------------------------
    table.insert(LifeConns, UserInputService.InputChanged:Connect(function(input)
        local Moving = input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
        if not Moving then return end
        if Dragging and DragStart and StartPos then
            local Delta = input.Position - DragStart
            TargetX = StartPos.X.Offset + Delta.X
            TargetY = StartPos.Y.Offset + Delta.Y
        end
        if KbDragging and KeybindsWindowFrame and KbDragStart and KbStartPos then
            local Delta = input.Position - KbDragStart
            KeybindsWindowFrame.Position = UDim2.new(KbStartPos.X.Scale, KbStartPos.X.Offset + Delta.X, KbStartPos.Y.Scale, KbStartPos.Y.Offset + Delta.Y)
        end
        if SidebarResizing and Main then
            local DeltaX = (input.Position.X - SidebarStartX) / UIScaleNow()
            ExpandedSidebarWidth = math.clamp(SidebarStartWidth + DeltaX, 100, 400)
            if not IsSidebarCollapsed then LayoutSidebar(false) end
        end
        if ActiveResize and Main and ResizeStartSize then
            local Delta = input.Position - ResizeStartMouse
            local NewWidth = Main.Size.X.Offset
            local NewHeight = Main.Size.Y.Offset
            if ActiveResize == "right" or ActiveResize == "corner" then
                NewWidth = math.max(ResizeStartSize.X.Offset + Delta.X, 350)
            end
            if ActiveResize == "bottom" or ActiveResize == "corner" then
                NewHeight = math.max(ResizeStartSize.Y.Offset + Delta.Y, 250)
            end
            local DeltaWidth = NewWidth - ResizeStartSize.X.Offset
            local DeltaHeight = NewHeight - ResizeStartSize.Y.Offset
            TargetX = ResizeStartPos.X.Offset + (DeltaWidth / 2)
            TargetY = ResizeStartPos.Y.Offset + (DeltaHeight / 2)
            Main.Size = UDim2.new(0, NewWidth, 0, NewHeight)
            UserResized = true
            CurrentX = TargetX
            CurrentY = TargetY
            Main.Position = UDim2.new(0.5, CurrentX, 0.5, CurrentY)
        end
    end))
    table.insert(LifeConns, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            SidebarResizing = false
        end
    end))
    table.insert(LifeConns, RunService.RenderStepped:Connect(function(dt)
        local FollowSpeed = 15
        CurrentX = CurrentX + (TargetX - CurrentX) * (1 - math.exp(-FollowSpeed * dt))
        CurrentY = CurrentY + (TargetY - CurrentY) * (1 - math.exp(-FollowSpeed * dt))
        if Main and Main.Parent then
            Main.Position = UDim2.new(0.5, CurrentX, 0.5, CurrentY)
            if MainShadow and MainShadow.Parent then
                local W = S.window
                local Sc = Uiscale and Uiscale.Scale or 1
                MainShadow.Position = UDim2.new(0.5, CurrentX, 0.5, CurrentY + W.shadowOffset * Sc)
                MainShadow.Size = UDim2.new(0, (Main.Size.X.Offset + W.shadowSpread) * Sc, 0, (Main.Size.Y.Offset + W.shadowSpread) * Sc)
                MainShadow.ImageTransparency = (Sc > 0.05) and W.shadowT or 1
            end
        end
    end))
    table.insert(LifeConns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if Main and Main.Parent and not UserResized then Main.Size = DefaultMainSize() end
    end))

    BuildChrome()
    if ti then Title.Text = ti end

    -------------------------------------------------------------------
    -- Window: visibility, keybind prompt, unload
    -------------------------------------------------------------------
    local CursorRenderName = "AppleLibMouseUnlock"
    pcall(function() RunService:UnbindFromRenderStep(CursorRenderName) end)
    RunService:BindToRenderStep(CursorRenderName, 2000, function()
        if visible then
            UserInputService.MouseIconEnabled = true
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            end
        end
    end)
    function Window:PromptKeybind(callback, Flag)
        if IsPromptingKeybind then return end
        IsPromptingKeybind = true
        KeybindPromptCallback = callback
        KeybindPromptElementName = Flag or "Unknown"
        if KpTitle then KpTitle.Text = "Binding: " .. tostring(Flag or "") end
        if KpSub then KpSub.Text = "Press a key... [ESC to cancel]" end
        if Notifdarkness then
            Notifdarkness.ZIndex = 100
            Notifdarkness.Visible = true
        end
        if KeybindPromptFrame then KeybindPromptFrame.Visible = true end
    end
    function Window:ToggleVisible()
        if Dbcooper then return end
        if not visible then
            OriginalMouseIconEnabled = UserInputService.MouseIconEnabled
        end
        visible = not visible
        Dbcooper = true
        IsAnimatingVis = true
        ModalUnlocker.Modal = visible
        if visible then
            if BlurEnabled then
                Blur:BindFrame(BlurFrame, {
                    Transparency = 0.98,
                    Color = Color3.fromRGB(255, 255, 255)
                })
            end
            TargetX = LastX
            TargetY = LastY
            CurrentX = LastX
            CurrentY = LastY
            Uiscale.Scale = 0
            Main.Position = UDim2.new(0.5, CurrentX, 0.5, CurrentY)
            TweenService:Create(Uiscale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = TargetScale}):Play()
            task.delay(0.3, function()
                Dbcooper = false
                IsAnimatingVis = false
            end)
        else
            CloseMenu()
            if Blur:HasBinding(BlurFrame) then
                Blur:UnbindFrame(BlurFrame)
            end
            LastX = TargetX
            LastY = TargetY
            TweenService:Create(Uiscale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0}):Play()
            task.delay(0.25, function()
                if not visible then
                    TargetY = -2000
                    CurrentY = -2000
                    UserInputService.MouseIconEnabled = OriginalMouseIconEnabled
                end
                Dbcooper = false
                IsAnimatingVis = false
            end)
        end
    end
    local function RebindVisibleKey(newKey)
        if VisibleKeyConn then VisibleKeyConn:Disconnect() end
        visiblekey = newKey
        if not newKey then return end
        VisibleKeyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if input.KeyCode == visiblekey and not UserInputService:GetFocusedTextBox() then
                Window:ToggleVisible()
            end
        end)
    end
    Window.RebindVisibleKey = RebindVisibleKey
    if visiblekey then
        RebindVisibleKey(visiblekey)
    end
    function Window:Unload()
        CloseMenu()
        pcall(function() if BlurFrame and Blur:HasBinding(BlurFrame) then Blur:UnbindFrame(BlurFrame) end end)
        pcall(function()
            local KbBlur = KeybindsWindowFrame and KeybindsWindowFrame:FindFirstChild("blurFrame")
            if KbBlur and Blur:HasBinding(KbBlur) then Blur:UnbindFrame(KbBlur) end
        end)
        for _, v in pairs(game:GetService("Lighting"):GetChildren()) do
            if v:IsA("DepthOfFieldEffect") then v:Destroy() end
        end
        local NeonFolder = workspace.CurrentCamera:FindFirstChild("Neon")
        if NeonFolder then NeonFolder:Destroy() end
        pcall(function() RunService:UnbindFromRenderStep(CursorRenderName) end)
        UserInputService.MouseIconEnabled = true
        task.delay(0.1, function()
            UserInputService.MouseIconEnabled = true
        end)
        if VisibleKeyConn then VisibleKeyConn:Disconnect() end
        if RainbowConnection then RainbowConnection:Disconnect() end
        for _, conn in ipairs(CleanupKeybinds) do
            if conn.Connected then conn:Disconnect() end
        end
        for _, conn in ipairs(BuildConns) do conn:Disconnect() end
        for _, conn in ipairs(LifeConns) do conn:Disconnect() end
        for Flag, toggleInfo in pairs(CleanupToggles) do
            -- The library's own settings keep their saved values.
            if toggleInfo.callback and not (type(Flag) == "string" and string.find(Flag, "^Settings_")) then
                pcall(toggleInfo.callback, toggleInfo.default)
            end
        end
        Lib._Rebuild = nil
        scrgui:Destroy()
    end

    function Window:TempNotify(text1, text2, icon, options)
        local TempNotifContainer = scrgui:FindFirstChild("TempNotifContainer")
        if not TempNotifContainer then
            TempNotifContainer = New("Frame", {
                Name = "TempNotifContainer", BackgroundTransparency = 1, Position = UDim2.new(1, -20, 0, 30),
                Size = UDim2.new(0, 400, 1, -60), AnchorPoint = Vector2.new(1, 0), ZIndex = 1000, ClipsDescendants = false
            }, scrgui)
            local UIList = List(TempNotifContainer, 10)
            UIList.HorizontalAlignment = Enum.HorizontalAlignment.Right
            UIList.VerticalAlignment = Enum.VerticalAlignment.Top
        end
        local NR = math.min(S.notif.radius, 16)
        -- Holder keeps the shadow behind the card (children always draw above their parent).
        local TempHolder = New("Frame", { Name = "tempnotifHolder", BackgroundTransparency = 1, Size = UDim2.new(0, 380, 0, 88), ZIndex = 1000, LayoutOrder = NextOrder() }, TempNotifContainer)
        local Tshadow = SoftShadow(TempHolder, 34, 1, nil, 1)
        local Tempnotif = New("Frame", { Name = "tempnotif", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 2 }, TempHolder)
        RegisterTheme(Tempnotif, "BackgroundColor3", Color3.fromRGB(255, 255, 255), Color3.fromRGB(40, 40, 40))
        Corner(Tempnotif, NR)
        local Tstroke = Stroke(Tempnotif, "CardStroke", 1)
        local T1 = New("TextLabel", { Name = "t1", BackgroundTransparency = 1, Position = UDim2.new(0, 72, 0, 16), Size = UDim2.new(1, -88, 0, 22), ZIndex = 1002, Font = S.font.Bold, Text = tostring(text1 or ""), TextTransparency = 1, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, Tempnotif)
        ThemeRole(T1, "TextColor3", "TextStrong")
        local T2 = New("TextLabel", { Name = "t2", BackgroundTransparency = 1, Position = UDim2.new(0, 72, 0, 40), Size = UDim2.new(1, -88, 0, 36), ZIndex = 1002, Font = S.font.Regular, Text = tostring(text2 or ""), TextTransparency = 1, TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, Tempnotif)
        ThemeRole(T2, "TextColor3", "LabelSoft")
        local Ticon = New("ImageLabel", { Name = "ticon", BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 20), Size = UDim2.new(0, 40, 0, 40), ZIndex = 1002, ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit }, Tempnotif)
        ResolveIcon(Ticon, icon)
        ThemeRole(Ticon, "ImageColor3", "TextMid")
        local InInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(Tempnotif, InInfo, { BackgroundTransparency = S.work.mode == "groups" and 0 or 0.08 }):Play()
        TweenService:Create(T1, InInfo, { TextTransparency = 0 }):Play()
        TweenService:Create(T2, InInfo, { TextTransparency = 0 }):Play()
        TweenService:Create(Ticon, InInfo, { ImageTransparency = 0 }):Play()
        TweenService:Create(Tshadow, InInfo, { ImageTransparency = 0.6 }):Play()
        TweenService:Create(Tstroke, InInfo, { Transparency = 0.4 }):Play()
        local function FadeOut()
            if Tempnotif and Tempnotif.Parent then
                local OutInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                local TwOut = TweenService:Create(Tempnotif, OutInfo, { BackgroundTransparency = 1 })
                TweenService:Create(T1, OutInfo, { TextTransparency = 1 }):Play()
                TweenService:Create(T2, OutInfo, { TextTransparency = 1 }):Play()
                TweenService:Create(Ticon, OutInfo, { ImageTransparency = 1 }):Play()
                TweenService:Create(Tshadow, OutInfo, { ImageTransparency = 1 }):Play()
                TweenService:Create(Tstroke, OutInfo, { Transparency = 1 }):Play()
                TwOut:Play()
                TwOut.Completed:Connect(function()
                    TempHolder:Destroy()
                end)
            end
        end
        local NotifyObj = {}
        function NotifyObj:ChangeDescription(newText)
            if T2 and T2.Parent then T2.Text = newText end
        end
        function NotifyObj:Destroy()
            FadeOut()
        end
        if not (options and options.Persist) then
            task.delay((options and options.Time) or 4.5, FadeOut)
        end
        return NotifyObj
    end
    function Window:Notify(txt1, txt2, b1, icohn, callback)
        if Notif.Visible == true or Notif2.Visible == true then return "Already visible" end
        Notiftitle.Text = txt1
        Notiftext.Text = txt2
        ResolveIcon(Notificon, icohn)
        if not Notif:FindFirstChild("NotifScale") then
            local NotifScale = Instance.new("UIScale")
            NotifScale.Name = "NotifScale"
            NotifScale.Parent = Notif
        end
        local NotifScale = Notif.NotifScale
        Notif.Size = UDim2.new(0, 304, 0, 362)
        NotifScale.Scale = 0.8
        Notif.Position = UDim2.new(0.5, 0, 0.5, 40)
        Notifdarkness.Visible = true
        Notif.Visible = true
        Notifbutton1.Text = b1
        TweenService:Create(NotifScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        TweenService:Create(Notif, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, 0, 0.5, 0)
        }):Play()
        con1 = Notifbutton1.MouseButton1Click:Connect(function()
            if con1 then con1:Disconnect() end
            if callback then callback() end
            TweenService:Create(NotifScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0.8}):Play()
            TweenService:Create(Notif, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                Position = UDim2.new(0.5, 0, 0.5, 40)
            }):Play()
            task.delay(0.3, function()
                Notif.Visible = false
                Notifdarkness.Visible = false
            end)
        end)
    end
    function Window:Notify2(txt1, txt2, b1, b2, icohn, callback, callback2)
        if Notif.Visible == true or Notif2.Visible == true then return "Already visible" end
        Notif2title.Text = txt1
        Notif2text.Text = txt2
        ResolveIcon(Notif2icon, icohn)
        if not Notif2:FindFirstChild("Notif2Scale") then
            local Notif2Scale = Instance.new("UIScale")
            Notif2Scale.Name = "Notif2Scale"
            Notif2Scale.Parent = Notif2
        end
        local Notif2Scale = Notif2.Notif2Scale
        Notif2.Size = UDim2.new(0, 304, 0, 362)
        Notif2Scale.Scale = 0.8
        Notif2.Position = UDim2.new(0.5, 0, 0.5, 40)
        Notif2darkness.Visible = true
        Notif2.Visible = true
        Notif2button1.Text = b1
        Notif2button2.Text = b2
        TweenService:Create(Notif2Scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
        TweenService:Create(Notif2, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, 0, 0.5, 0)
        }):Play()
        con1 = Notif2button1.MouseButton1Click:Connect(function()
            if con1 then con1:Disconnect() end
            if con2 then con2:Disconnect() end
            if callback then callback() end
            TweenService:Create(Notif2Scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0.8}):Play()
            TweenService:Create(Notif2, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                Position = UDim2.new(0.5, 0, 0.5, 40)
            }):Play()
            task.delay(0.3, function()
                Notif2.Visible = false
                Notif2darkness.Visible = false
            end)
        end)
        con2 = Notif2button2.MouseButton1Click:Connect(function()
            if con1 then con1:Disconnect() end
            if con2 then con2:Disconnect() end
            if callback2 then callback2() end
            TweenService:Create(Notif2Scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0.8}):Play()
            TweenService:Create(Notif2, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                Position = UDim2.new(0.5, 0, 0.5, 40)
            }):Play()
            task.delay(0.3, function()
                Notif2.Visible = false
                Notif2darkness.Visible = false
            end)
        end)
    end

    -------------------------------------------------------------------
    -- Content: sections, containers and elements. Everything reads its
    -- sizes, radii and shapes from the active Spec (S).
    -------------------------------------------------------------------
    local U = {} -- content helpers, kept in tables to stay far below the local limit
    local E = {} -- element constructors: E.X(Sec, Parent, ...)
    local RealDivider, RealSection, ApplyAccent
    local AL, AR, AC = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
    local AutoY = Enum.AutomaticSize.Y
    local MB1, Touch = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch
    local MouseMove = Enum.UserInputType.MouseMovement

    function U.Font(Kind) return S.font[Kind] or S.font.Medium end
    function U.Upper(Text)
        Text = tostring(Text or "")
        return S.type.upperLabels and string.upper(Text) or Text
    end
    -- Handle methods work with both handle.Fn(v) and handle:Fn(v).
    function U.Arg(Handle, A, B)
        if A == Handle then return B end
        return A
    end
    function U.SaveIfSetting(Flag)
        if type(Flag) == "string" and string.find(Flag, "^Settings_") then
            pcall(function() ConfigManager:SaveUISettings() end)
        end
    end
    function U.Saved(Flag)
        local El = ConfigManager.Elements[Flag]
        if El then return El.Value end
        return nil
    end
    function U.Store(Flag, Value)
        local El = ConfigManager.Elements[Flag]
        if El then El.Value = Value end
    end
    function U.Tip(Gui, Tooltip)
        if Tooltip and Tooltip ~= "" and Window.SetTooltip then Window:SetTooltip(Gui, Tooltip) end
    end
    function U.Register(Sec, Text, Gui)
        table.insert(Sec.SearchableText, string.upper(tostring(Text or "")))
        table.insert(Sec.ElementsList, { text = string.upper(tostring(Text or "")), gui = Gui })
    end
    -- A translucent veil over a disabled row; it also swallows clicks.
    function U.Disabler(Row)
        local Veil
        return function(State)
            if State and not Veil then
                Veil = New("TextButton", { Name = "veil", Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 0.45, Size = UDim2.new(1, 0, 1, 0), ZIndex = 60 }, Row)
                ThemeRole(Veil, "BackgroundColor3", "Main")
                Corner(Veil, 6)
            elseif not State and Veil then
                Veil:Destroy()
                Veil = nil
            end
        end
    end

    -- One row of content. In list styles (Ventura) rows inside a card get a hairline between them.
    function U.Row(Parent, H, Name)
        local Row = New("Frame", { Name = Name or "row", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, H or S.row.h), LayoutOrder = NextOrder(), ZIndex = 5 }, Parent)
        if S.row.dividers and Parent:GetAttribute("Card") then
            local Count = Parent:GetAttribute("Rows") or 0
            if Count > 0 then
                local Line = New("Frame", { Name = "sep", BorderSizePixel = 0, BackgroundTransparency = 0.9, Size = UDim2.new(1, 0, 0, 1), ZIndex = 6 }, Row)
                ThemeRole(Line, "BackgroundColor3", "Hairline")
            end
            Parent:SetAttribute("Rows", Count + 1)
        end
        return Row
    end
    function U.RowLabel(Row, Text, RightW)
        local L = New("TextLabel", {
            Name = "label", BackgroundTransparency = 1, Size = UDim2.new(1, -((RightW or 0) + 12), 1, 0),
            Font = U.Font(S.row.labelFont), TextSize = S.row.labelSize, Text = tostring(Text or ""),
            TextXAlignment = AL, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7
        }, Row)
        ThemeRole(L, "TextColor3", "Label")
        return L
    end
    -- Keeps a row label clear of a control whose width depends on the row width.
    function U.FitLabel(L, Ctrl)
        local function Fit()
            if not L.Parent or not Ctrl.Parent then return end
            local W = Ctrl.AbsoluteSize.X / UIScaleNow()
            L.Size = UDim2.new(1, -(W + 12 + (L:GetAttribute("Extra") or 0)), 1, 0)
        end
        Ctrl:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)
        L:GetAttributeChangedSignal("Extra"):Connect(Fit)
        task.defer(Fit)
    end
    -- A right-aligned control that takes 62% of the row, capped at the spec width.
    function U.Control(Row, W, H, Class, Props)
        local C = New(Class or "Frame", Props, Row)
        C.AnchorPoint = Vector2.new(1, 0.5)
        C.Position = UDim2.new(1, 0, 0.5, 0)
        C.Size = UDim2.new(0.62, 0, 0, H)
        C.ZIndex = 8
        New("UISizeConstraint", { MaxSize = Vector2.new(W, H) }, C)
        return C
    end
    -- Optional "..." button that reveals extra elements under a row.
    function U.SubOptions(Sec, Row, Handle, RightW)
        Handle.SubOptions = function()
            if Handle._Sub then return Handle._Sub end
            local Box = New("Frame", { Name = "suboptions", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Visible = false, LayoutOrder = Row.LayoutOrder + 5, ZIndex = 5 }, Row.Parent)
            Pad(Box, 12, 0, 2, 6)
            List(Box, math.max(S.group.gap, 2))
            local Dots = New("ImageButton", { Name = "subBtn", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(RightW + 8), 0.5, 0), Size = UDim2.new(0, 16, 0, 16), ScaleType = Enum.ScaleType.Fit, ZIndex = 9 }, Row)
            ResolveIcon(Dots, "ellipsis")
            ThemeRole(Dots, "ImageColor3", "TextSoft")
            local L = Row:FindFirstChild("label")
            if L then L:SetAttribute("Extra", 26) end
            Dots.MouseButton1Click:Connect(function()
                Box.Visible = not Box.Visible
                Dots.ImageColor3 = Box.Visible and CurrentAccentColor or RoleColor("TextSoft")
            end)
            Handle._Sub = U.Api(Sec, Box, { Frame = Box })
            return Handle._Sub
        end
    end

    -------------------------------------------------------------------
    -- Containers
    -------------------------------------------------------------------
    function U.NewCard(Parent)
        local G = S.group
        local Card = New("Frame", { Name = "card", BorderSizePixel = 0, BackgroundTransparency = G.bgT, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = NextOrder(), ZIndex = 5 }, Parent)
        ThemeRole(Card, "BackgroundColor3", "Card")
        Corner(Card, G.radius)
        if G.strokeT < 1 then Stroke(Card, "CardStroke", G.strokeT) end
        Pad(Card, G.padX, G.padX, G.padTop, G.padBottom)
        List(Card, G.gap)
        Card:SetAttribute("Card", true)
        return Card
    end
    function U.Columns(Sec)
        if Sec._Cols and Sec._Cols.Parent then return Sec._Cols end
        local Gap = S.work.colGap
        local Cols = New("Frame", { Name = "ColumnsFrame", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = NextOrder(), ZIndex = 4 }, Sec._Main)
        for i, Side in ipairs({ "Left", "Right" }) do
            local C = New("Frame", { Name = Side, BackgroundTransparency = 1, Position = UDim2.new((i - 1) * 0.5, (i - 1) * Gap / 2, 0, 0), Size = UDim2.new(0.5, -Gap / 2, 0, 0), AutomaticSize = AutoY, ZIndex = 4 }, Cols)
            List(C, S.work.gap)
        end
        Sec._Cols = Cols
        return Cols
    end
    -- Groupbox: caption above a card (Neverlose), header with chevron (Big Sur),
    -- or header with a hairline (Ventura).
    function U.Group(Sec, Title, Side, Implicit)
        local G = S.group
        local Cols = U.Columns(Sec)
        if Implicit then
            Sec._ImplicitN = (Sec._ImplicitN or 0) + 1
            Side = (Sec._ImplicitN % 2 == 1) and "left" or "right"
        end
        local Col = Cols:FindFirstChild(Side == "right" and "Right" or "Left")
        local Holder = New("Frame", { Name = "groupbox", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = NextOrder(), ZIndex = 5 }, Col)
        List(Holder, 6)
        if G.caption then
            local Cap = New("TextLabel", { Name = "caption", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = U.Font("Bold"), TextSize = S.type.label, Text = U.Upper(Title), TextXAlignment = AL, LayoutOrder = 1, ZIndex = 6 }, Holder)
            ThemeRole(Cap, "TextColor3", "SidebarHead")
            Pad(Cap, 2, 0, 0, 0)
        end
        local Card = New("Frame", { Name = "card", BorderSizePixel = 0, BackgroundTransparency = G.bgT, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, ZIndex = 5 }, Holder)
        ThemeRole(Card, "BackgroundColor3", "Card")
        Corner(Card, G.radius)
        if G.strokeT < 1 then Stroke(Card, "CardStroke", G.strokeT) end
        List(Card, 0)
        local Content = New("Frame", { Name = "content", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, ZIndex = 6 }, Card)
        Pad(Content, G.padX, G.padX, G.padTop, G.padBottom)
        List(Content, G.gap)
        Content:SetAttribute("Card", true)
        if G.header then
            local Header = New("TextButton", { Name = "header", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, G.headerH), LayoutOrder = 1, ZIndex = 6 }, Card)
            local HT = New("TextLabel", { Name = "title", BackgroundTransparency = 1, Position = UDim2.new(0, G.padX, 0, 0), Size = UDim2.new(1, -(G.padX * 2 + 20), 1, 0), Font = U.Font("Bold"), TextSize = S.type.header, Text = tostring(Title or ""), TextXAlignment = AL, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7 }, Header)
            ThemeRole(HT, "TextColor3", "TextStrong")
            local Line = New("Frame", { Name = "sep", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, G.padX, 1, 0), Size = UDim2.new(1, -G.padX * 2, 0, 1), BackgroundTransparency = 0.9, ZIndex = 7 }, Header)
            ThemeRole(Line, "BackgroundColor3", "Hairline")
            if G.chevron then
                local Chev = Icon(Header, "chevron-down", 14, "TextSoft")
                Chev.AnchorPoint = Vector2.new(1, 0.5)
                Chev.Position = UDim2.new(1, -G.padX, 0.5, 0)
                Chev.ZIndex = 7
                local Collapsed = false
                Header.MouseButton1Click:Connect(function()
                    Collapsed = not Collapsed
                    Content.Visible = not Collapsed
                    Line.Visible = not Collapsed
                    TweenService:Create(Chev, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = Collapsed and -90 or 0 }):Play()
                end)
            end
        end
        return { Frame = Holder, Card = Card, _Content = Content }
    end
    -- Where an element goes when it was added straight to a section.
    function U.Target(Sec, P)
        if P then return P end
        local Mode = S.work.mode
        if Mode == "cards" then
            if not (Sec._Card and Sec._Card.Parent) then Sec._Card = U.NewCard(Sec._Main) end
            return Sec._Card
        elseif Mode == "groups" then
            if not (Sec._Implicit and Sec._Implicit.Parent) then
                Sec._Implicit = U.Group(Sec, Sec._PendingCaption or Sec._Name, nil, true)._Content
                Sec._PendingCaption = nil
            end
            return Sec._Implicit
        end
        return Sec._Main
    end
    -- The element methods shared by groupboxes, tabbox tabs and sub-options.
    function U.Api(Sec, P, Obj)
        Obj = Obj or {}
        local function Bind(Names, Fn)
            for _, N in ipairs(Names) do Obj[N] = Fn end
        end
        Bind({ "Switch", "AddToggle", "Toggle", "AddSwitch" }, function(_, n, d, c, f, t) return Sec:Switch(n, d, c, f, P, t) end)
        Bind({ "Button", "AddButton" }, function(_, n, c, dz, t) return Sec:Button(n, c, dz, P, t) end)
        Bind({ "Slider", "AddSlider" }, function(_, n, mn, mx, d, c, f, t) return Sec:Slider(n, mn, mx, d, c, f, P, t) end)
        Bind({ "Dropdown", "AddDropdown" }, function(_, n, o, d, c, f, t) return Sec:Dropdown(n, o, d, c, f, P, t) end)
        Bind({ "MultiDropdown", "AddMultiDropdown" }, function(_, n, o, d, c, f, t) return Sec:MultiDropdown(n, o, d, c, f, P, t) end)
        Bind({ "ColorPicker", "AddColorPicker" }, function(_, n, d, c, f) return Sec:ColorPicker(n, d, c, f, P) end)
        Bind({ "Keybind", "AddKeybind" }, function(_, n, d, c, f, r) return Sec:Keybind(n, d, c, f, P, r) end)
        Bind({ "Label", "AddLabel" }, function(_, n) return Sec:Label(n, P) end)
        Bind({ "Paragraph", "AddParagraph" }, function(_, a, b) return Sec:Paragraph(a, b, P) end)
        Bind({ "TextField", "AddTextField", "AddInput" }, function(_, n, p, c, f, t) return Sec:TextField(n, p, c, f, P, t) end)
        Bind({ "Divider", "AddDivider" }, function(_, n) return Sec:Divider(n, P) end)
        return Obj
    end

    -------------------------------------------------------------------
    -- Elements
    -------------------------------------------------------------------
    function E.Divider(Sec, P, Name)
        local HasLabel = Name ~= nil and Name ~= ""
        local Mode = S.work.mode
        if not P and Mode == "groups" then
            -- Neverlose: a divider starts a new captioned group.
            Sec._Implicit = nil
            Sec._PendingCaption = HasLabel and Name or nil
            return
        end
        if not P and Mode == "cards" then
            -- Ventura: a divider is a heading between cards.
            Sec._Card = nil
            local H = New("TextLabel", { Name = "section", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HasLabel and S.divider.h or 6), Font = U.Font("Bold"), TextSize = S.type.header, Text = HasLabel and tostring(Name) or "", TextXAlignment = AL, TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = NextOrder(), ZIndex = 5 }, Sec._Main)
            Pad(H, 4, 0, 0, 2)
            ThemeRole(H, "TextColor3", "TextStrong")
            U.Register(Sec, Name, H)
            return
        end
        local Target = P or Sec._Main
        local Frame = New("Frame", { Name = "section", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HasLabel and S.divider.h or 10), LayoutOrder = NextOrder(), ZIndex = 5 }, Target)
        if Target:GetAttribute("Card") then Target:SetAttribute("Rows", 0) end
        if HasLabel then
            local L = New("TextLabel", { Name = "sectionlabel", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, S.divider.line and -6 or -3), Size = UDim2.new(1, -2, 0, 14), Font = U.Font("Bold"), TextSize = S.divider.size, Text = U.Upper(Name), TextXAlignment = AL, ZIndex = 6 }, Frame)
            ThemeRole(L, "TextColor3", "SidebarHead")
            if S.divider.line then
                local Line = New("Frame", { Name = "Line", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.9, ZIndex = 6 }, Frame)
                ThemeRole(Line, "BackgroundColor3", "Hairline")
            end
        end
        U.Register(Sec, Name, Frame)
    end

    function E.Label(Sec, P, Text)
        local Row = U.Row(U.Target(Sec, P), nil, "label")
        Row.Size = UDim2.new(1, 0, 0, 0)
        Row.AutomaticSize = AutoY
        local Centered = S.label.align == "center" and not P
        local L = New("TextLabel", {
            Name = "text", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY,
            Font = U.Font(Centered and "Medium" or "Regular"), TextSize = S.label.size, TextWrapped = true,
            Text = tostring(Text or ""), TextXAlignment = Centered and AC or AL, ZIndex = 7
        }, Row)
        ThemeRole(L, "TextColor3", S.label.role)
        local V = math.max(4, math.floor((S.row.h - S.label.size - 4) / 2))
        Pad(L, 0, 0, V, V)
        U.Register(Sec, Text, Row)
        local H = { Row = Row, Label = L }
        function H.SetText(A, B) L.Text = tostring(U.Arg(H, A, B) or "") end
        H.Set = H.SetText
        return H
    end

    function E.Paragraph(Sec, P, Title, Content)
        local Row = U.Row(U.Target(Sec, P), nil, "paragraph")
        Row.Size = UDim2.new(1, 0, 0, 0)
        Row.AutomaticSize = AutoY
        local Inner = New("Frame", { Name = "inner", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, ZIndex = 6 }, Row)
        Pad(Inner, 0, 0, 8, 8)
        List(Inner, 3)
        local T = New("TextLabel", { Name = "title", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Font = U.Font("Bold"), TextSize = S.paragraph.titleSize, TextWrapped = true, Text = tostring(Title or ""), TextXAlignment = AL, LayoutOrder = 1, ZIndex = 7 }, Inner)
        ThemeRole(T, "TextColor3", "TextStrong")
        local B = New("TextLabel", { Name = "body", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Font = U.Font("Regular"), TextSize = S.paragraph.bodySize, TextWrapped = true, Text = tostring(Content or ""), TextXAlignment = AL, LayoutOrder = 2, ZIndex = 7 }, Inner)
        ThemeRole(B, "TextColor3", "LabelSoft")
        U.Register(Sec, tostring(Title or "") .. " " .. tostring(Content or ""), Row)
        local H = { Row = Row }
        function H.SetTitle(A, X) T.Text = tostring(U.Arg(H, A, X) or "") end
        function H.SetContent(A, X) B.Text = tostring(U.Arg(H, A, X) or "") end
        function H.SetText(A, X) B.Text = tostring(U.Arg(H, A, X) or "") end
        return H
    end

    function E.Button(Sec, P, Name, Callback, Destructive, Tooltip)
        local BS = S.button
        local Kind = BS.kind
        local Flag = Name
        RegisteredElements[Flag] = Callback
        local Row = U.Row(U.Target(Sec, P), Kind == "list" and S.row.h or (BS.h + 4), "buttonrow")
        local Btn = New("TextButton", {
            Name = "button", AutoButtonColor = false, BorderSizePixel = 0, Text = tostring(Name or ""),
            Font = U.Font("Medium"), TextSize = BS.size, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8
        }, Row)
        local Red, RedHover = Color3.fromRGB(232, 72, 72), Color3.fromRGB(244, 92, 92)
        local Hovering, Disabled = false, false
        local Lift, BtnStroke
        if Kind == "list" then
            Btn.Size = UDim2.new(1, 0, 1, 0)
            Btn.BackgroundTransparency = 1
            Btn.TextXAlignment = AL
            local Chev = Icon(Btn, "chevron-right", 12, "TextSoft")
            Chev.AnchorPoint = Vector2.new(1, 0.5)
            Chev.Position = UDim2.new(1, -2, 0.5, 0)
            Chev.ZIndex = 9
        else
            Btn.AnchorPoint = Vector2.new(0, 0.5)
            Btn.Position = UDim2.new(0, 0, 0.5, 0)
            Btn.Size = UDim2.new(1, 0, 0, BS.h)
            Corner(Btn, BS.radius)
            if Kind == "pill" then
                New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(226, 226, 234)) }, Btn)
                BtnStroke = Stroke(Btn, "CardStroke", Destructive and 1 or 0.55)
            else
                BtnStroke = Stroke(Btn, nil, 1)
                BtnStroke.Color = CurrentAccentColor
            end
            Lift = New("UIScale", { Scale = 1 }, Btn)
        end
        local function Paint(Instant)
            local Props
            if Kind == "list" then
                Btn.BackgroundColor3 = RoleColor("Hover")
                Btn.TextColor3 = Destructive and Red or CurrentAccentColor
                Props = { BackgroundTransparency = Hovering and 0.95 or 1 }
            else
                local Bg = Destructive and (Hovering and RedHover or Red) or RoleColor(Hovering and "ButtonHover" or "ButtonBg")
                Btn.TextColor3 = Destructive and Color3.new(1, 1, 1) or RoleColor("ButtonText")
                Props = { BackgroundColor3 = Bg, BackgroundTransparency = 0 }
                if Kind == "tile" then
                    Props.Position = UDim2.new(0, 0, 0.5, Hovering and -2 or 0)
                    if BtnStroke then
                        BtnStroke.Color = CurrentAccentColor
                        TweenService:Create(BtnStroke, TweenInfo.new(0.14), { Transparency = Hovering and 0.55 or 1 }):Play()
                    end
                end
            end
            if Instant then
                for K, V in pairs(Props) do Btn[K] = V end
            else
                TweenService:Create(Btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), Props):Play()
            end
        end
        Paint(true)
        table.insert(ThemeHooks, function() Paint(true) end)
        Btn.MouseEnter:Connect(function() Hovering = true; Paint() end)
        Btn.MouseLeave:Connect(function()
            Hovering = false
            Paint()
            if Lift then TweenService:Create(Lift, TweenInfo.new(0.1), { Scale = 1 }):Play() end
        end)
        if Lift then
            Btn.MouseButton1Down:Connect(function() TweenService:Create(Lift, TweenInfo.new(0.08), { Scale = 0.97 }):Play() end)
            Btn.MouseButton1Up:Connect(function() TweenService:Create(Lift, TweenInfo.new(0.12), { Scale = 1 }):Play() end)
        end
        Btn.MouseButton1Click:Connect(function()
            if Disabled then return end
            if Callback then Callback() end
        end)
        Btn.MouseButton2Click:Connect(function()
            Window:PromptKeybind(RegisteredElements[Flag] or Callback, Flag)
        end)
        U.Tip(Btn, Tooltip)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local H = { Row = Row, Button = Btn }
        function H.SetDisabled(A, B)
            Disabled = U.Arg(H, A, B) and true or false
            Veil(Disabled)
        end
        function H.SetText(A, B) Btn.Text = tostring(U.Arg(H, A, B) or "") end
        return H
    end

    function E.Switch(Sec, P, Name, Default, Callback, Flag, Tooltip)
        Flag = Flag or Name
        local Mode = Default and true or false
        local SavedV = U.Saved(Flag)
        if SavedV ~= nil then Mode = SavedV and true or false end
        CleanupToggles[Flag] = { default = Default, callback = Callback }
        local SW = S.switch
        local Row = U.Row(U.Target(Sec, P), nil, "toggleswitch")
        local Hit = New("TextButton", { Name = "hit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 6 }, Row)
        U.RowLabel(Row, Name, SW.w)
        local Track = New("TextButton", { Name = "track", Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, SW.w, 0, SW.h), ZIndex = 8 }, Row)
        Corner(Track, SW.radius)
        if SW.kind == "square" then Stroke(Track, "CardStroke", 0.4) end
        local Knob = New("Frame", { Name = "knob", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, SW.knob, 0, SW.knob), ZIndex = 9 }, Track)
        Corner(Knob, SW.knobRadius)
        if SW.kind == "ios" then
            local KS = Stroke(Knob, nil, 0.85)
            KS.Color = Color3.new(0, 0, 0)
        end
        local Inset = (SW.h - SW.knob) / 2
        local function KnobPos(On) return UDim2.new(0, On and (SW.w - SW.knob - Inset) or Inset, 0.5, 0) end
        local Disabled = false
        local function Paint(Animate)
            local TrackCol = Mode and CurrentAccentColor or RoleColor("SwitchOff")
            local KnobCol = (Mode or SW.kind == "ios") and RoleColor("Knob") or RoleColor("KnobOff")
            if Animate then
                local Info = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                TweenService:Create(Knob, Info, { Position = KnobPos(Mode), BackgroundColor3 = KnobCol }):Play()
                TweenService:Create(Track, Info, { BackgroundColor3 = TrackCol }):Play()
                if SW.kind == "ios" then
                    -- the knob stretches a little while it travels, like iOS
                    Knob.Size = UDim2.new(0, SW.knob + 5, 0, SW.knob)
                    TweenService:Create(Knob, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, SW.knob, 0, SW.knob) }):Play()
                end
            else
                Knob.Position = KnobPos(Mode)
                Knob.BackgroundColor3 = KnobCol
                Track.BackgroundColor3 = TrackCol
            end
        end
        Paint(false)
        local OffL, OffD = RoleColors("SwitchOff")
        table.insert(ThemeElements, { Instance = Track, Property = "BackgroundColor3", Light = OffL, Dark = OffD, IsToggle = true, GetToggleState = function() return Mode end })
        table.insert(ThemeHooks, function() Paint(false) end)
        local function Toggle()
            if Disabled then return end
            Mode = not Mode
            U.Store(Flag, Mode)
            U.SaveIfSetting(Flag)
            Paint(true)
            if Callback then Callback(Mode) end
        end
        Hit.MouseButton1Click:Connect(Toggle)
        Track.MouseButton1Click:Connect(Toggle)
        Hit.MouseButton2Click:Connect(function() Window:PromptKeybind(Toggle, Flag) end)
        Track.MouseButton2Click:Connect(function() Window:PromptKeybind(Toggle, Flag) end)
        U.Tip(Track, Tooltip)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local function SetDisabled(State)
            Disabled = State and true or false
            Veil(Disabled)
        end
        RegisteredElements[Flag] = Toggle
        ConfigManager.Elements[Flag] = { Value = Mode, Set = function(_, V) if Mode ~= (V and true or false) then Toggle() end end, SetDisabled = SetDisabled }
        if Callback and not Replaying then pcall(Callback, Mode) end
        local H = { Row = Row }
        function H.SetDisabled(A, B) SetDisabled(U.Arg(H, A, B)) end
        function H.Set(A, B) local V = U.Arg(H, A, B); if Mode ~= (V and true or false) then Toggle() end end
        function H.GetValue() return Mode end
        U.SubOptions(Sec, Row, H, SW.w)
        return H
    end

    function E.TextField(Sec, P, Name, Placeholder, Callback, Flag, Tooltip)
        Flag = Flag or Name
        local SavedV = U.Saved(Flag)
        local Value = type(SavedV) == "string" and SavedV or ""
        local T = S.textfield
        local Row = U.Row(U.Target(Sec, P), nil, "textfield")
        local L = U.RowLabel(Row, Name)
        local Box = U.Control(Row, T.w, T.h, "TextBox", {
            Name = "box", BorderSizePixel = 0, ClearTextOnFocus = false, Text = Value, PlaceholderText = tostring(Placeholder or ""),
            Font = U.Font("Regular"), TextSize = T.size, TextXAlignment = AL, ClipsDescendants = true
        })
        Pad(Box, 8, 8, 0, 0)
        Corner(Box, T.radius)
        ThemeRole(Box, "BackgroundColor3", "Field")
        ThemeRole(Box, "TextColor3", "FieldText")
        ThemeRole(Box, "PlaceholderColor3", "TextSoft")
        local RestT = T.stroke and 0.2 or 1
        local St = Stroke(Box, "CardStroke", RestT)
        U.FitLabel(L, Box)
        Box.Focused:Connect(function()
            St.Color = CurrentAccentColor
            TweenService:Create(St, TweenInfo.new(0.15), { Transparency = 0 }):Play()
        end)
        Box.FocusLost:Connect(function()
            St.Color = RoleColor("CardStroke")
            TweenService:Create(St, TweenInfo.new(0.15), { Transparency = RestT }):Play()
            Value = Box.Text
            U.Store(Flag, Value)
            U.SaveIfSetting(Flag)
            if Callback then Callback(Value) end
        end)
        U.Tip(Box, Tooltip)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local function Set(V)
            V = tostring(V or "")
            Box.Text = V
            Value = V
            U.Store(Flag, V)
            if Callback then Callback(V) end
        end
        ConfigManager.Elements[Flag] = { Value = Value, Set = function(_, V) Set(V) end, SetDisabled = function(State) Veil(State and true or false) end }
        local H = { Row = Row }
        function H.Set(A, B) Set(U.Arg(H, A, B)) end
        function H.SetDisabled(A, B) Veil(U.Arg(H, A, B) and true or false) end
        function H.GetValue() return Value end
        return H
    end

    function E.Slider(Sec, P, Name, Min, Max, Default, Callback, Flag, Tooltip)
        Flag = Flag or Name
        Min, Max = tonumber(Min) or 0, tonumber(Max) or 100
        local Integer = math.floor(Min) == Min and math.floor(Max) == Max
        local function Round(V)
            V = math.clamp(tonumber(V) or Min, math.min(Min, Max), math.max(Min, Max))
            if Integer then return math.floor(V + 0.5) end
            return math.floor(V * 100 + 0.5) / 100
        end
        local function Fmt(V)
            if Integer then return tostring(V) end
            return (string.gsub(string.format("%.2f", V), "%.?0+$", ""))
        end
        local Value = Round(tonumber(U.Saved(Flag)) or tonumber(Default) or Min)
        local SL = S.slider
        local Row = U.Row(U.Target(Sec, P), nil, "sliderrow")
        local L = U.RowLabel(Row, Name)
        local Ctrl = U.Control(Row, SL.w + SL.valueW + 8, 22, "Frame", { Name = "slider", BackgroundTransparency = 1 })
        U.FitLabel(L, Ctrl)
        local Rail = New("Frame", { Name = "rail", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, SL.thumb / 2, 0.5, 0), Size = UDim2.new(1, -(SL.valueW + 8 + SL.thumb), 0, SL.rail), ZIndex = 8 }, Ctrl)
        ThemeRole(Rail, "BackgroundColor3", "Rail")
        Corner(Rail, "pill")
        local Fill = New("Frame", { Name = "fill", BorderSizePixel = 0, BackgroundColor3 = CurrentAccentColor, Size = UDim2.new(0, 0, 1, 0), ZIndex = 9 }, Rail)
        Corner(Fill, "pill")
        local Thumb = New("Frame", { Name = "thumb", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, SL.thumb, 0, SL.thumb), ZIndex = 10 }, Rail)
        Corner(Thumb, "pill")
        if SL.thumbAccent then
            Thumb.BackgroundColor3 = CurrentAccentColor
            local TS = Stroke(Thumb, nil, 0, 2)
            TS.Color = Color3.new(1, 1, 1)
        else
            ThemeRole(Thumb, "BackgroundColor3", "Knob")
            local TS = Stroke(Thumb, nil, 0.8)
            TS.Color = Color3.new(0, 0, 0)
        end
        local ValBox = New("TextBox", {
            Name = "value", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, SL.valueW, 0, 20),
            BackgroundTransparency = SL.valueBox and 0 or 1, BorderSizePixel = 0, ClearTextOnFocus = false, Font = U.Font("Medium"),
            TextSize = SL.valueSize, TextXAlignment = SL.valueBox and AC or AR, ZIndex = 9
        }, Ctrl)
        if SL.valueBox then
            ThemeRole(ValBox, "BackgroundColor3", "Field")
            Corner(ValBox, 4)
        end
        if SL.valueAccent then ValBox.TextColor3 = CurrentAccentColor else ThemeRole(ValBox, "TextColor3", "LabelSoft") end
        local Disabled, Dragging = false, false
        local function Render(Animate)
            local Pct = (Max ~= Min) and math.clamp((Value - Min) / (Max - Min), 0, 1) or 0
            if Animate then
                local Info = TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                TweenService:Create(Fill, Info, { Size = UDim2.new(Pct, 0, 1, 0) }):Play()
                TweenService:Create(Thumb, Info, { Position = UDim2.new(Pct, 0, 0.5, 0) }):Play()
            else
                Fill.Size = UDim2.new(Pct, 0, 1, 0)
                Thumb.Position = UDim2.new(Pct, 0, 0.5, 0)
            end
            if not ValBox:IsFocused() then ValBox.Text = Fmt(Value) end
        end
        local function SetValue(V, Fire, Force)
            V = Round(V)
            local Changed = V ~= Value
            Value = V
            U.Store(Flag, Value)
            Render(true)
            if Fire and (Changed or Force) and Callback then Callback(Value) end
        end
        Render(false)
        local Hit = New("TextButton", { Name = "hit", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, -(SL.valueW + 4), 0, 22), ZIndex = 11 }, Ctrl)
        local function FromX(X)
            local Pct = math.clamp((X - Rail.AbsolutePosition.X) / math.max(Rail.AbsoluteSize.X, 1), 0, 1)
            SetValue(Min + (Max - Min) * Pct, true)
        end
        Hit.InputBegan:Connect(function(input)
            if Disabled then return end
            if input.UserInputType == MB1 or input.UserInputType == Touch then
                Dragging = true
                Sec._Main.ScrollingEnabled = false
                FromX(input.Position.X)
            end
        end)
        Hit.MouseEnter:Connect(function() TweenService:Create(Thumb, TweenInfo.new(0.1), { Size = UDim2.new(0, SL.thumb + 3, 0, SL.thumb + 3) }):Play() end)
        Hit.MouseLeave:Connect(function() TweenService:Create(Thumb, TweenInfo.new(0.1), { Size = UDim2.new(0, SL.thumb, 0, SL.thumb) }):Play() end)
        Hit.MouseButton2Click:Connect(function() if not Disabled then ValBox:CaptureFocus() end end)
        BConn(UserInputService.InputChanged, function(input)
            if Dragging and (input.UserInputType == MouseMove or input.UserInputType == Touch) then FromX(input.Position.X) end
        end)
        BConn(UserInputService.InputEnded, function(input)
            if Dragging and (input.UserInputType == MB1 or input.UserInputType == Touch) then
                Dragging = false
                if Sec._Main and Sec._Main.Parent then Sec._Main.ScrollingEnabled = true end
                U.SaveIfSetting(Flag)
            end
        end)
        ValBox.FocusLost:Connect(function()
            local N = tonumber(ValBox.Text)
            if N and not Disabled then SetValue(N, true) end
            ValBox.Text = Fmt(Value)
            U.SaveIfSetting(Flag)
        end)
        U.Tip(Rail, Tooltip)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local function SetDisabled(State)
            Disabled = State and true or false
            Veil(Disabled)
        end
        ConfigManager.Elements[Flag] = { Value = Value, Set = function(_, V) SetValue(V, true, true) end, SetDisabled = SetDisabled }
        local H = { Row = Row }
        function H.Set(A, B) SetValue(U.Arg(H, A, B), true, true) end
        function H.SetDisabled(A, B) SetDisabled(U.Arg(H, A, B)) end
        function H.GetValue() return Value end
        U.SubOptions(Sec, Row, H, SL.w + SL.valueW + 8)
        return H
    end

    -- The closed state of a dropdown: value + chevron.
    function U.DropShell(Row)
        local D = S.dropdown
        local Btn = U.Control(Row, D.w, D.h, "TextButton", { Name = "dropbtn", Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = D.bg and 0 or 1 })
        ThemeRole(Btn, "BackgroundColor3", D.bg and "Field" or "Hover")
        Corner(Btn, D.radius)
        local V = New("TextLabel", {
            Name = "value", BackgroundTransparency = 1, Position = UDim2.new(0, D.bg and 9 or 0, 0, 0),
            Size = UDim2.new(1, -(16 + (D.bg and 15 or 6)), 1, 0), Font = U.Font("Medium"), TextSize = D.size,
            TextXAlignment = D.align == "right" and AR or AL, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9
        }, Btn)
        ThemeRole(V, "TextColor3", D.bg and "FieldText" or "LabelSoft")
        local Chev = Icon(Btn, D.chevron, 13, "TextSoft")
        Chev.AnchorPoint = Vector2.new(1, 0.5)
        Chev.Position = UDim2.new(1, D.bg and -8 or -2, 0.5, 0)
        Chev.ZIndex = 9
        Btn.MouseEnter:Connect(function()
            if D.bg then
                TweenService:Create(Btn, TweenInfo.new(0.12), { BackgroundColor3 = RoleColor("ButtonHover") }):Play()
            else
                TweenService:Create(Btn, TweenInfo.new(0.12), { BackgroundTransparency = 0.95 }):Play()
            end
        end)
        Btn.MouseLeave:Connect(function()
            if D.bg then
                TweenService:Create(Btn, TweenInfo.new(0.12), { BackgroundColor3 = RoleColor("Field") }):Play()
            else
                TweenService:Create(Btn, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
            end
        end)
        local Shell = { Btn = Btn, Label = V }
        function Shell.Set(Text) V.Text = (Text == nil or Text == "") and "Select" or tostring(Text) end
        function Shell.Open(On)
            if D.chevron == "chevron-down" and Chev.Parent then
                TweenService:Create(Chev, TweenInfo.new(0.15), { Rotation = On and 180 or 0 }):Play()
            end
        end
        return Shell
    end

    function E.Dropdown(Sec, P, Name, Options, Default, Callback, Flag, Tooltip)
        Flag = Flag or Name
        Options = type(Options) == "table" and Options or {}
        local SavedV = U.Saved(Flag)
        local Current = (SavedV ~= nil and type(SavedV) ~= "table") and SavedV or Default
        local Row = U.Row(U.Target(Sec, P), nil, "droprow")
        local L = U.RowLabel(Row, Name)
        local Shell = U.DropShell(Row)
        U.FitLabel(L, Shell.Btn)
        Shell.Set(Current)
        local Disabled = false
        local function Pick(V, Fire)
            Current = V
            Shell.Set(V)
            U.Store(Flag, V)
            U.SaveIfSetting(Flag)
            if Fire and Callback then Callback(V) end
        end
        Shell.Btn.MouseButton1Click:Connect(function()
            if Disabled then return end
            Shell.Open(true)
            OpenMenu(Shell.Btn, Options, {
                MinWidth = S.dropdown.w,
                IsSelected = function(O) return O == Current end,
                OnPick = function(O) Pick(O, true) end,
                OnClose = function() Shell.Open(false) end
            })
        end)
        U.Tip(Shell.Btn, Tooltip)
        U.Register(Sec, tostring(Name or "") .. " " .. table.concat((function() local T = {} for _, O in ipairs(Options) do table.insert(T, tostring(O)) end return T end)(), " "), Row)
        local Veil = U.Disabler(Row)
        local function SetDisabled(State)
            Disabled = State and true or false
            Veil(Disabled)
        end
        ConfigManager.Elements[Flag] = { Value = Current, Set = function(_, V) Pick(V, true) end, SetDisabled = SetDisabled }
        local H = { Row = Row }
        function H.Refresh(A, B)
            local NewOptions = U.Arg(H, A, B)
            if type(NewOptions) == "table" then Options = NewOptions end
        end
        function H.Set(A, B) Pick(U.Arg(H, A, B), true) end
        function H.SetDisabled(A, B) SetDisabled(U.Arg(H, A, B)) end
        function H.GetValue() return Current end
        U.SubOptions(Sec, Row, H, S.dropdown.w)
        return H
    end

    function E.MultiDropdown(Sec, P, Name, Options, Defaults, Callback, Flag, Tooltip)
        Flag = Flag or Name
        Options = type(Options) == "table" and Options or {}
        local Current = {}
        local SavedV = U.Saved(Flag)
        local Source = type(SavedV) == "table" and SavedV or (type(Defaults) == "table" and Defaults or {})
        for _, V in ipairs(Source) do table.insert(Current, V) end
        local Row = U.Row(U.Target(Sec, P), nil, "droprow")
        local L = U.RowLabel(Row, Name)
        local Shell = U.DropShell(Row)
        U.FitLabel(L, Shell.Btn)
        local function UpdateLabel()
            local Parts = {}
            for _, V in ipairs(Current) do table.insert(Parts, tostring(V)) end
            Shell.Set(#Parts > 0 and table.concat(Parts, ", ") or "None")
        end
        UpdateLabel()
        local Disabled = false
        local function Commit(Fire)
            U.Store(Flag, Current)
            UpdateLabel()
            U.SaveIfSetting(Flag)
            if Fire and Callback then Callback(Current) end
        end
        Shell.Btn.MouseButton1Click:Connect(function()
            if Disabled then return end
            Shell.Open(true)
            OpenMenu(Shell.Btn, Options, {
                Multi = true,
                MinWidth = S.dropdown.w,
                IsSelected = function(O) return table.find(Current, O) ~= nil end,
                OnPick = function(O)
                    local Index = table.find(Current, O)
                    if Index then table.remove(Current, Index) else table.insert(Current, O) end
                    Commit(true)
                end,
                OnClose = function() Shell.Open(false) end
            })
        end)
        U.Tip(Shell.Btn, Tooltip)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local function SetDisabled(State)
            Disabled = State and true or false
            Veil(Disabled)
        end
        local function Set(V)
            if type(V) ~= "table" then return end
            Current = {}
            for _, X in ipairs(V) do table.insert(Current, X) end
            Commit(true)
        end
        ConfigManager.Elements[Flag] = { Value = Current, Set = function(_, V) Set(V) end, SetDisabled = SetDisabled }
        local H = { Row = Row }
        function H.Refresh(A, B)
            local NewOptions = U.Arg(H, A, B)
            if type(NewOptions) == "table" then Options = NewOptions end
        end
        function H.Set(A, B) Set(U.Arg(H, A, B)) end
        function H.SetDisabled(A, B) SetDisabled(U.Arg(H, A, B)) end
        function H.GetValue() return Current end
        return H
    end

    function E.ColorPicker(Sec, P, Name, Default, Callback, Flag)
        Flag = Flag or Name
        local Col = typeof(Default) == "Color3" and Default or Color3.new(1, 1, 1)
        local SavedV = U.Saved(Flag)
        if type(SavedV) == "table" and SavedV.R and SavedV.G and SavedV.B then Col = Color3.new(SavedV.R, SavedV.G, SavedV.B) end
        local Hu, Sa, Va = Color3.toHSV(Col)
        local C = S.color
        local Target = U.Target(Sec, P)
        local Row = U.Row(Target, nil, "cprow")
        U.RowLabel(Row, Name, C.w)
        local Swatch = New("TextButton", { Name = "swatch", Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, C.w, 0, C.h), ZIndex = 8 }, Row)
        Corner(Swatch, C.radius)
        Stroke(Swatch, "CardStroke", C.stroke and 0.1 or 0.5)
        -- Inline picker panel that opens under the row.
        local PanelH = 156
        local Panel = New("Frame", { Name = "picker", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0), Visible = false, LayoutOrder = Row.LayoutOrder + 5, ZIndex = 8 }, Target)
        local SV = New("TextButton", { Name = "sv", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 6), Size = UDim2.new(1, -36, 0, 110), ZIndex = 9 }, Panel)
        Corner(SV, 6)
        local WhiteL = New("Frame", { Name = "white", BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 1, 0), ZIndex = 10 }, SV)
        Corner(WhiteL, 6)
        New("UIGradient", { Transparency = NumberSequence.new(0, 1) }, WhiteL)
        local BlackL = New("Frame", { Name = "black", BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.new(1, 0, 1, 0), ZIndex = 11 }, SV)
        Corner(BlackL, 6)
        New("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90 }, BlackL)
        local SVCursor = New("Frame", { Name = "cursor", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 10, 0, 10), ZIndex = 12 }, SV)
        Corner(SVCursor, "pill")
        local SC = Stroke(SVCursor, nil, 0, 2)
        SC.Color = Color3.new(1, 1, 1)
        local HueBar = New("TextButton", { Name = "hue", Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 6), Size = UDim2.new(0, 24, 0, 110), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 9 }, Panel)
        Corner(HueBar, 6)
        local Keys = {}
        for i = 0, 6 do table.insert(Keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((1 - i / 6) % 1, 1, 1))) end
        New("UIGradient", { Color = ColorSequence.new(Keys), Rotation = 90 }, HueBar)
        local HueCursor = New("Frame", { Name = "cursor", BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), ZIndex = 10 }, HueBar)
        Corner(HueCursor, 2)
        local Hex = New("TextBox", { Name = "hex", BorderSizePixel = 0, ClearTextOnFocus = false, Position = UDim2.new(0, 0, 0, 124), Size = UDim2.new(1, 0, 0, 24), Font = U.Font("Medium"), TextSize = 12, ZIndex = 9 }, Panel)
        ThemeRole(Hex, "BackgroundColor3", "Field")
        ThemeRole(Hex, "TextColor3", "FieldText")
        Corner(Hex, 5)
        local function RefreshDisplay(Silent)
            local NewCol = Color3.fromHSV(Hu, Sa, Va)
            Swatch.BackgroundColor3 = NewCol
            SV.BackgroundColor3 = Color3.fromHSV(Hu, 1, 1)
            SVCursor.Position = UDim2.new(Sa, 0, 1 - Va, 0)
            HueCursor.Position = UDim2.new(0.5, 0, 1 - Hu, 0)
            if not Hex:IsFocused() then Hex.Text = "#" .. string.upper(NewCol:ToHex()) end
            U.Store(Flag, { R = NewCol.R, G = NewCol.G, B = NewCol.B })
            if not Silent and Callback then Callback(NewCol) end
        end
        local DragSV, DragHue = false, false
        local function UpdateSV(Pos)
            Sa = math.clamp((Pos.X - SV.AbsolutePosition.X) / math.max(SV.AbsoluteSize.X, 1), 0, 1)
            Va = 1 - math.clamp((Pos.Y - SV.AbsolutePosition.Y) / math.max(SV.AbsoluteSize.Y, 1), 0, 1)
            RefreshDisplay()
        end
        local function UpdateHue(Pos)
            Hu = 1 - math.clamp((Pos.Y - HueBar.AbsolutePosition.Y) / math.max(HueBar.AbsoluteSize.Y, 1), 0, 1)
            RefreshDisplay()
        end
        local Disabled = false
        SV.InputBegan:Connect(function(input)
            if input.UserInputType == MB1 or input.UserInputType == Touch then
                DragSV = true
                Sec._Main.ScrollingEnabled = false
                UpdateSV(input.Position)
            end
        end)
        HueBar.InputBegan:Connect(function(input)
            if input.UserInputType == MB1 or input.UserInputType == Touch then
                DragHue = true
                Sec._Main.ScrollingEnabled = false
                UpdateHue(input.Position)
            end
        end)
        BConn(UserInputService.InputChanged, function(input)
            if input.UserInputType ~= MouseMove and input.UserInputType ~= Touch then return end
            if DragSV then UpdateSV(input.Position) elseif DragHue then UpdateHue(input.Position) end
        end)
        BConn(UserInputService.InputEnded, function(input)
            if (DragSV or DragHue) and (input.UserInputType == MB1 or input.UserInputType == Touch) then
                DragSV, DragHue = false, false
                if Sec._Main and Sec._Main.Parent then Sec._Main.ScrollingEnabled = true end
                U.SaveIfSetting(Flag)
            end
        end)
        Hex.FocusLost:Connect(function()
            local Ok, Parsed = pcall(function() return Color3.fromHex((string.gsub(Hex.Text, "#", ""))) end)
            if Ok and typeof(Parsed) == "Color3" then
                Hu, Sa, Va = Color3.toHSV(Parsed)
                RefreshDisplay()
                U.SaveIfSetting(Flag)
            else
                RefreshDisplay(true)
            end
        end)
        local Open = false
        Swatch.MouseButton1Click:Connect(function()
            if Disabled then return end
            Open = not Open
            if Open then
                Panel.Visible = true
                TweenService:Create(Panel, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, PanelH) }):Play()
            else
                TweenService:Create(Panel, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(1, 0, 0, 0) }):Play()
                task.delay(0.14, function() if not Open and Panel.Parent then Panel.Visible = false end end)
            end
        end)
        RefreshDisplay(true)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local function Set(V)
            local NewCol
            if typeof(V) == "Color3" then
                NewCol = V
            elseif type(V) == "table" and V.R and V.G and V.B then
                NewCol = Color3.new(V.R, V.G, V.B)
            end
            if not NewCol then return end
            Hu, Sa, Va = Color3.toHSV(NewCol)
            RefreshDisplay()
        end
        local function SetDisabled(State)
            Disabled = State and true or false
            Veil(Disabled)
        end
        ConfigManager.Elements[Flag] = { Value = U.Saved(Flag), Set = function(_, V) Set(V) end, SetDisabled = SetDisabled }
        U.Store(Flag, { R = Color3.fromHSV(Hu, Sa, Va).R, G = Color3.fromHSV(Hu, Sa, Va).G, B = Color3.fromHSV(Hu, Sa, Va).B })
        local H = { Row = Row }
        function H.Set(A, B) Set(U.Arg(H, A, B)) end
        function H.SetDisabled(A, B) SetDisabled(U.Arg(H, A, B)) end
        function H.GetValue() return Color3.fromHSV(Hu, Sa, Va) end
        return H
    end

    function E.Keybind(Sec, P, Name, Default, Callback, Flag, OnRebind)
        Flag = Flag or Name
        local Key = (typeof(Default) == "EnumItem") and Default or nil
        local SavedV = U.Saved(Flag)
        if type(SavedV) == "string" then
            if SavedV == "None" then
                Key = nil
            else
                local Ok, Kc = pcall(function() return Enum.KeyCode[SavedV] end)
                if Ok and Kc then Key = Kc end
            end
        end
        local K = S.keybind
        local Row = U.Row(U.Target(Sec, P), nil, "kbrow")
        local L = U.RowLabel(Row, Name, K.w)
        local Btn = New("TextButton", {
            Name = "kbbtn", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0, K.w, 0, K.h), AutomaticSize = Enum.AutomaticSize.X, Font = U.Font("Medium"), TextSize = K.size, ZIndex = 8
        }, Row)
        Pad(Btn, 8, 8, 0, 0)
        ThemeRole(Btn, "BackgroundColor3", "Field")
        ThemeRole(Btn, "TextColor3", "FieldText")
        Corner(Btn, K.radius)
        local BtnStroke = Stroke(Btn, nil, 1)
        BtnStroke.Color = CurrentAccentColor
        U.FitLabel(L, Btn)
        local Picking, Disabled = false, false
        local function Show()
            Btn.Text = Picking and "..." or (Key and Key.Name or "None")
            BtnStroke.Color = CurrentAccentColor
            BtnStroke.Transparency = Picking and 0 or 1
        end
        Show()
        Btn.MouseButton1Click:Connect(function()
            if Disabled then return end
            Picking = true
            Show()
        end)
        local Conn = BConn(UserInputService.InputBegan, function(input, gameProcessed)
            if Picking then
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    Picking = false
                    if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                        Key = nil
                    else
                        Key = input.KeyCode
                    end
                    Show()
                    U.Store(Flag, Key and Key.Name or "None")
                    U.SaveIfSetting(Flag)
                    if OnRebind then pcall(OnRebind, Key) end
                end
                return
            end
            if not gameProcessed and Key and input.KeyCode == Key and not UserInputService:GetFocusedTextBox() then
                if Callback then Callback() end
            end
        end)
        table.insert(CleanupKeybinds, Conn)
        U.Register(Sec, Name, Row)
        local Veil = U.Disabler(Row)
        local function Set(V)
            if typeof(V) == "EnumItem" then V = V.Name end
            if type(V) ~= "string" then return end
            if V == "None" then
                Key = nil
            else
                local Ok, Kc = pcall(function() return Enum.KeyCode[V] end)
                if Ok and Kc then Key = Kc else return end
            end
            Show()
            U.Store(Flag, Key and Key.Name or "None")
        end
        local function SetDisabled(State)
            Disabled = State and true or false
            Veil(Disabled)
        end
        ConfigManager.Elements[Flag] = { Value = Key and Key.Name or "None", Set = function(_, V) Set(V) end, SetDisabled = SetDisabled }
        local H = { Row = Row }
        function H.Set(A, B) Set(U.Arg(H, A, B)) end
        function H.SetDisabled(A, B) SetDisabled(U.Arg(H, A, B)) end
        function H.GetValue() return Key end
        return H
    end

    -- Tabbox: a card with a segmented control (Big Sur, Ventura) or accent underline tabs (Neverlose).
    function E.Tabbox(Sec, Side)
        local G = S.group
        local Cols = U.Columns(Sec)
        local Col = Cols:FindFirstChild(Side == "right" and "Right" or "Left")
        local Card = New("Frame", { Name = "tabbox", BorderSizePixel = 0, BackgroundTransparency = G.bgT, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = NextOrder(), ZIndex = 5 }, Col)
        ThemeRole(Card, "BackgroundColor3", "Card")
        Corner(Card, G.radius)
        if G.strokeT < 1 then Stroke(Card, "CardStroke", G.strokeT) end
        List(Card, 0)
        local Segmented = S.work.mode ~= "groups"
        local Strip = New("Frame", { Name = "tabs", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, Segmented and 38 or 34), LayoutOrder = 1, ZIndex = 6 }, Card)
        local Track = New("Frame", { Name = "track", BorderSizePixel = 0, Position = UDim2.new(0, 8, 0, Segmented and 8 or 4), Size = UDim2.new(1, -16, 0, Segmented and 24 or 28), BackgroundTransparency = Segmented and 0 or 1, ZIndex = 6 }, Strip)
        ThemeRole(Track, "BackgroundColor3", "Field")
        Corner(Track, 7)
        local Indicator = New("Frame", { Name = "indicator", BorderSizePixel = 0, ZIndex = 7 }, Track)
        if Segmented then
            ThemeRole(Indicator, "BackgroundColor3", "ButtonBg")
            Corner(Indicator, 6)
            Stroke(Indicator, "CardStroke", 0.6)
        else
            Indicator.BackgroundColor3 = CurrentAccentColor
            Indicator.AnchorPoint = Vector2.new(0, 1)
            Corner(Indicator, 1)
            local Base = New("Frame", { Name = "base", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.9, ZIndex = 6 }, Track)
            ThemeRole(Base, "BackgroundColor3", "Hairline")
        end
        local Buttons = New("Frame", { Name = "buttons", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 8 }, Track)
        List(Buttons, 0, true)
        local Pages = New("Frame", { Name = "pages", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, ZIndex = 6 }, Card)
        local Box = { Tabs = {}, Frame = Card }
        local function Layout(Animate)
            local N = math.max(#Box.Tabs, 1)
            local Index = table.find(Box.Tabs, Box.ActiveTab) or 1
            for _, T in ipairs(Box.Tabs) do
                T.Btn.Size = UDim2.new(1 / N, 0, 1, 0)
                T.Btn.TextTransparency = (T == Box.ActiveTab) and 0 or 0.45
                T.Frame.Visible = (T == Box.ActiveTab)
            end
            local Props
            if Segmented then
                Props = { Position = UDim2.new((Index - 1) / N, 2, 0, 2), Size = UDim2.new(1 / N, -4, 1, -4) }
            else
                Props = { Position = UDim2.new((Index - 1) / N, 8, 1, 0), Size = UDim2.new(1 / N, -16, 0, 2) }
            end
            if Animate then
                TweenService:Create(Indicator, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), Props):Play()
            else
                for K, V in pairs(Props) do Indicator[K] = V end
            end
        end
        function Box.AddTab(_, Name)
            local Btn = New("TextButton", { Name = "tab", Text = tostring(Name or ""), AutoButtonColor = false, BackgroundTransparency = 1, Font = U.Font("Medium"), TextSize = S.tabbox.size, LayoutOrder = #Box.Tabs + 1, ZIndex = 9 }, Buttons)
            ThemeRole(Btn, "TextColor3", "TextStrong")
            local Page = New("Frame", { Name = "page", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Visible = false, ZIndex = 6 }, Pages)
            Pad(Page, G.padX, G.padX, 4, 8)
            List(Page, G.gap)
            Page:SetAttribute("Card", true)
            local T = U.Api(Sec, Page, { Frame = Page, Btn = Btn })
            table.insert(Box.Tabs, T)
            if not Box.ActiveTab then Box.ActiveTab = T end
            Btn.MouseButton1Click:Connect(function()
                if Box.ActiveTab == T then return end
                Box.ActiveTab = T
                Layout(true)
            end)
            Layout(false)
            return T
        end
        Layout(false)
        return Box
    end

    -------------------------------------------------------------------
    -- Sidebar rows and section pages
    -------------------------------------------------------------------
    function RealDivider(Name, Extra)
        local SB = S.sidebar
        local _, _, RowW = SidebarMetrics()
        local D = New("TextLabel", {
            Name = "sidebardivider", BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.new(0, IsSidebarCollapsed and 34 or RowW, 0, SB.headerH), Font = U.Font("Bold"),
            Text = U.Upper(Name), TextSize = S.type.label, TextXAlignment = AL, TextYAlignment = Enum.TextYAlignment.Bottom,
            TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = NextOrder(), ZIndex = 20
        }, SidebarList)
        ThemeRole(D, "TextColor3", "SidebarHead")
        Pad(D, 10, 0, 0, 5)
        local Line = New("Frame", { Name = "Line", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -5, 0.5, 0), Size = UDim2.new(0, 20, 0, 1), BackgroundTransparency = 1, ZIndex = 21 }, D)
        ThemeRole(Line, "BackgroundColor3", "SidebarHead")
        if Extra then
            table.insert(ExtraTabs, { IsDivider = true, Label = D })
            D.Visible = IsExtraMode
        else
            table.insert(MainTabs, { IsDivider = true, Label = D })
            D.Visible = not IsExtraMode
        end
        if not Replaying then LayoutSidebar(false) end
    end

    function RealSection(Name, IconId, Extra)
        local SB, W = S.sidebar, S.work
        local _, _, RowW = SidebarMetrics()
        local Btn = New("TextButton", {
            Name = "sidebar2", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(0, RowW, 0, SB.rowH),
            Font = U.Font("Medium"), Text = tostring(Name or ""), TextSize = S.type.body, TextXAlignment = AL,
            TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = NextOrder(), ZIndex = 20
        }, SidebarList)
        Corner(Btn, SB.radius)
        Pad(Btn, IconId and SB.textX or 12, SB.chevron and 22 or 6, 0, 0)
        if IconId then
            if SB.tile then
                -- Ventura: white glyph on a coloured rounded tile.
                local Tint = TileColors[(#Sections % #TileColors) + 1]
                local Tile = New("Frame", { Name = "iconImg", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, SB.iconCX - SB.textX, 0.5, 0), Size = UDim2.new(0, 22, 0, 22), BackgroundColor3 = RGB(Tint), ZIndex = 21 }, Btn)
                Corner(Tile, 6)
                local Glyph = Icon(Tile, IconId, SB.icon)
                Glyph.AnchorPoint = Vector2.new(0.5, 0.5)
                Glyph.Position = UDim2.new(0.5, 0, 0.5, 0)
                Glyph.ImageColor3 = Color3.new(1, 1, 1)
                Glyph.ZIndex = 22
            else
                local Ico = Icon(Btn, IconId, SB.icon)
                Ico.Name = "iconImg"
                Ico.AnchorPoint = Vector2.new(0.5, 0.5)
                Ico.Position = UDim2.new(0, SB.iconCX - SB.textX, 0.5, 0)
                Ico.ZIndex = 21
            end
        end
        if SB.chevron then
            local Chev = Icon(Btn, "chevron-right", 12, "SidebarHead")
            Chev.Name = "chev"
            Chev.AnchorPoint = Vector2.new(0.5, 0.5)
            Chev.Position = UDim2.new(1, 11, 0.5, 0)
            Chev.ZIndex = 21
        end
        Btn.MouseEnter:Connect(function() Btn:SetAttribute("Hover", true); PaintSidebarRow(Btn) end)
        Btn.MouseLeave:Connect(function() Btn:SetAttribute("Hover", false); PaintSidebarRow(Btn) end)
        PaintSidebarRow(Btn)
        table.insert(Sections, Btn)

        local Page = New("ScrollingFrame", {
            Name = "workareamain", Active = true, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, W.top), Size = UDim2.new(1, 0, 1, -W.top),
            CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = AutoY, ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 3, ScrollBarImageTransparency = 0.4, Visible = false, ZIndex = 4
        }, Workarea)
        ThemeRole(Page, "ScrollBarImageColor3", "TextSoft")
        Pad(Page, W.pad, W.pad, 4, W.pad)
        List(Page, W.gap)
        table.insert(Workareas, Page)

        local Sec = { ElementsList = {}, SearchableText = {}, TabButton = Btn, _Main = Page, _Name = Name }
        SecByButton[Btn] = Sec
        function Sec:Select(Force)
            if Page.Visible and Btn.Name == "sidebar2_selected" and not Force then return end
            CloseMenu()
            for _, B in ipairs(Sections) do
                if B ~= Btn and B.Name ~= "sidebar2" then
                    B.Name = "sidebar2"
                    PaintSidebarRow(B)
                end
            end
            Btn.Name = "sidebar2_selected"
            PaintSidebarRow(Btn)
            MoveHighlight(Btn)
            task.spawn(function()
                RunService.RenderStepped:Wait()
                if Btn.Parent and Btn.Name == "sidebar2_selected" then MoveHighlight(Btn) end
            end)
            for _, V in ipairs(Workareas) do
                if V ~= Page then V.Visible = false end
            end
            Page.Visible = true
            Page.Position = UDim2.new(0, 0, 0, W.top + 14)
            TweenService:Create(Page, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, W.top) }):Play()
        end
        function Sec:GetContainer() return Page end
        function Sec:Groupbox(Title, Side)
            local G = U.Group(Sec, Title, Side, false)
            return U.Api(Sec, G._Content, { Frame = G.Frame, _Content = G._Content })
        end
        function Sec:AddLeftGroupbox(Title) return Sec:Groupbox(Title, "left") end
        function Sec:AddRightGroupbox(Title) return Sec:Groupbox(Title, "right") end
        function Sec:Tabbox(Side) return E.Tabbox(Sec, Side) end
        function Sec:AddLeftTabbox() return Sec:Tabbox("left") end
        function Sec:AddRightTabbox() return Sec:Tabbox("right") end
        Sec.LeftGroupbox = Sec.AddLeftGroupbox
        Sec.RightGroupbox = Sec.AddRightGroupbox
        Sec.AddGroupbox = Sec.Groupbox
        function Sec:Divider(N, tp) return E.Divider(Sec, tp, N) end
        function Sec:Label(N, tp) return E.Label(Sec, tp, N) end
        function Sec:Paragraph(T, C, tp) return E.Paragraph(Sec, tp, T, C) end
        function Sec:Button(N, Cb, Dz, tp, Tip) return E.Button(Sec, tp, N, Cb, Dz, Tip) end
        function Sec:Switch(N, D, Cb, F, tp, Tip) return E.Switch(Sec, tp, N, D, Cb, F, Tip) end
        function Sec:TextField(N, Ph, Cb, F, tp, Tip) return E.TextField(Sec, tp, N, Ph, Cb, F, Tip) end
        function Sec:Slider(N, Mn, Mx, D, Cb, F, tp, Tip) return E.Slider(Sec, tp, N, Mn, Mx, D, Cb, F, Tip) end
        function Sec:Dropdown(N, O, D, Cb, F, tp, Tip) return E.Dropdown(Sec, tp, N, O, D, Cb, F, Tip) end
        function Sec:MultiDropdown(N, O, D, Cb, F, tp, Tip) return E.MultiDropdown(Sec, tp, N, O, D, Cb, F, Tip) end
        function Sec:ColorPicker(N, D, Cb, F, tp) return E.ColorPicker(Sec, tp, N, D, Cb, F) end
        function Sec:Keybind(N, D, Cb, F, tp, R) return E.Keybind(Sec, tp, N, D, Cb, F, R) end
        Sec.AddToggle = function(_, ...) return Sec:Switch(...) end

        if Extra then
            table.insert(ExtraTabs, Sec)
            Btn.Visible = IsExtraMode
        else
            table.insert(MainTabs, Sec)
            Btn.Visible = not IsExtraMode
        end
        Btn.MouseButton1Click:Connect(function() Sec:Select() end)
        if not Replaying then
            LayoutSidebar(false)
            if not Extra then
                -- The first main section opens by itself.
                task.defer(function()
                    if Btn.Parent and not IsExtraMode and not GetSelectedButton() then Sec:Select(true) end
                end)
            end
        end
        return Sec
    end

    -------------------------------------------------------------------
    -- Call recorder. Window:Divider / Window:Section and every method
    -- called on what they return are recorded, so a style change can
    -- destroy the window, rebuild it from the new Spec and replay the
    -- calls. Values live in ConfigManager.Elements, callbacks in the
    -- recorded arguments, so both survive.
    -------------------------------------------------------------------
    local Rec = {
        Root = {},
        NoRecord = { Select = true, GetContainer = true, Set = true, GetValue = true },
        Collapse = { SetText = true, SetTitle = true, SetContent = true, SetDisabled = true },
    }
    function Rec.Pack(...) return { n = select("#", ...), ... } end
    function Rec.Wrap(Node)
        local Proxy = {}
        setmetatable(Proxy, {
            __index = function(_, Key)
                local Real = Node.Real
                local Value = Real and Real[Key]
                if type(Value) ~= "function" then return Value end
                return function(First, ...)
                    local Live = Node.Real
                    local Fn = Live and Live[Key]
                    if type(Fn) ~= "function" then return nil end
                    local HasSelf = (First == Proxy) or (First == Live)
                    local Args, Results
                    if HasSelf then
                        Args = Rec.Pack(...)
                        Results = Rec.Pack(Fn(Live, ...))
                    else
                        Args = Rec.Pack(First, ...)
                        Results = Rec.Pack(Fn(First, ...))
                    end
                    if Rec.NoRecord[Key] then return table.unpack(Results, 1, Results.n) end
                    if Key == "Refresh" then
                        -- Remember the new option list in the creation call instead.
                        if Node.Origin and Args.n >= 1 then Node.Origin.Args[2] = Args[1] end
                        return table.unpack(Results, 1, Results.n)
                    end
                    if Rec.Collapse[Key] then
                        for i = #Node.Calls, 1, -1 do
                            if Node.Calls[i].Method == Key then table.remove(Node.Calls, i) end
                        end
                    end
                    local Call = { Method = Key, Args = Args, HasSelf = HasSelf }
                    table.insert(Node.Calls, Call)
                    if type(Results[1]) == "table" then
                        local Child = { Real = Results[1], Calls = {}, Origin = Call }
                        Call.Child = Child
                        return Rec.Wrap(Child), table.unpack(Results, 2, Results.n)
                    end
                    return table.unpack(Results, 1, Results.n)
                end
            end,
            __newindex = function(_, Key, Value)
                if Node.Real then Node.Real[Key] = Value end
            end
        })
        return Proxy
    end
    function Rec.ReplayNode(Node)
        for _, Call in ipairs(Node.Calls) do
            local Live = Node.Real
            local Fn = Live and Live[Call.Method]
            if type(Fn) == "function" then
                local A = Call.Args
                local Ok, Res
                if Call.HasSelf then
                    Ok, Res = pcall(Fn, Live, table.unpack(A, 1, A.n))
                else
                    Ok, Res = pcall(Fn, table.unpack(A, 1, A.n))
                end
                if not Ok then warn("[MacOSLibrary] could not rebuild " .. tostring(Call.Method) .. ": " .. tostring(Res)) end
                if Call.Child then
                    Call.Child.Real = (Ok and type(Res) == "table") and Res or nil
                    if Call.Child.Real then Rec.ReplayNode(Call.Child) end
                end
            end
        end
    end
    function Rec.ReplayRoot()
        for _, Call in ipairs(Rec.Root) do
            local A = Call.Args
            if Call.Method == "Divider" then
                local Ok, Err = pcall(RealDivider, table.unpack(A, 1, A.n))
                if not Ok then warn("[MacOSLibrary] could not rebuild a divider: " .. tostring(Err)) end
            else
                local Ok, Res = pcall(RealSection, table.unpack(A, 1, A.n))
                Call.Child.Real = Ok and Res or nil
                if Ok then
                    Rec.ReplayNode(Call.Child)
                else
                    warn("[MacOSLibrary] could not rebuild a section: " .. tostring(Res))
                end
            end
        end
    end
    function Window:Divider(Name, Extra)
        table.insert(Rec.Root, { Method = "Divider", Args = Rec.Pack(Name, Extra) })
        RealDivider(Name, Extra)
    end
    function Window:Section(Name, IconId, Extra)
        local Call = { Method = "Section", Args = Rec.Pack(Name, IconId, Extra) }
        table.insert(Rec.Root, Call)
        local Child = { Real = RealSection(Name, IconId, Extra), Calls = {}, Origin = Call }
        Call.Child = Child
        return Rec.Wrap(Child)
    end

    -------------------------------------------------------------------
    -- Re-applies the window-level settings to freshly built chrome.
    -------------------------------------------------------------------
    local BlurProps = { Transparency = 0.98, Color = Color3.fromRGB(255, 255, 255) }
    local function ApplyChromeSettings()
        local T = (tonumber(SettingValue("Settings_UITransparency", 15)) or 15) / 100
        if Main then Main.BackgroundTransparency = T end
        if KeybindsWindowFrame then
            KeybindsWindowFrame.BackgroundTransparency = T
            KeybindsWindowFrame.Visible = SettingValue("Settings_KeybindsWindow", false) and true or false
        end
        local Solid = SettingValue("Settings_TransparentSidebar", false) and true or false
        if Workarea then Workarea.BackgroundTransparency = Solid and 0 or 1 end
        if Workareacornerhider then Workareacornerhider.BackgroundTransparency = Solid and 0 or 1 end
        TargetScale = tonumber(SettingValue("Settings_UIScale", CScale)) or CScale
        if visible and Uiscale then Uiscale.Scale = TargetScale end
        if BlurEnabled and visible then
            pcall(function()
                if BlurFrame and not Blur:HasBinding(BlurFrame) then Blur:BindFrame(BlurFrame, BlurProps) end
                local Bf = KeybindsWindowFrame and KeybindsWindowFrame:FindFirstChild("blurFrame")
                if Bf and KeybindsWindowFrame.Visible and not Blur:HasBinding(Bf) then Blur:BindFrame(Bf, BlurProps) end
            end)
        end
    end

    -------------------------------------------------------------------
    -- Style switch: tear down, rebuild from the new Spec, replay.
    -------------------------------------------------------------------
    local Rebuilding = false
    local function Rebuild(Name)
        if Rebuilding or not Lib.Styles[Name] or not scrgui or not scrgui.Parent then return end
        Rebuilding = true
        local PrevStyle = ActiveStyle()
        local SelIndex
        local Sel = GetSelectedButton()
        for i, B in ipairs(Sections) do
            if B == Sel then SelIndex = i end
        end
        local WasExtra = IsExtraMode
        CloseMenu()
        pcall(function() if BlurFrame and Blur:HasBinding(BlurFrame) then Blur:UnbindFrame(BlurFrame) end end)
        for _, C in ipairs(BuildConns) do pcall(function() C:Disconnect() end) end
        table.clear(BuildConns)
        for _, C in ipairs(CleanupKeybinds) do pcall(function() C:Disconnect() end) end
        table.clear(CleanupKeybinds)
        table.clear(Sections)
        table.clear(Workareas)
        table.clear(MainTabs)
        table.clear(ExtraTabs)
        table.clear(ThemeHooks)
        SecByButton = {}

        Lib.CurrentStyle = Name
        ConfigManager.Style = Name
        local St = ActiveStyle()
        CurrentTheme = St.ForceTheme or ConfigManager.CurrentTheme or "dark"
        IsSidebarCollapsed = false
        ExpandedSidebarWidth = St.Spec.sidebar.w
        EllipsisExpanded = false
        if ConfigManager.Elements["Settings_UIStyle"] then ConfigManager.Elements["Settings_UIStyle"].Value = Name end
        local NewAccent
        if St.AccentOverride then
            if not PrevStyle.AccentOverride then Lib._UserAccent = CurrentAccentColor end
            NewAccent = RGB(St.AccentOverride)
        elseif PrevStyle.AccentOverride and Lib._UserAccent then
            NewAccent = Lib._UserAccent
            Lib._UserAccent = nil
        end

        BuildChrome()
        Title.Text = ti or ""
        Replaying = true
        local Ok, Err = pcall(Rec.ReplayRoot)
        Replaying = false
        if not Ok then warn("[MacOSLibrary] style rebuild failed: " .. tostring(Err)) end
        RestyleThemeElements()
        if RefreshKeybindsUI then pcall(RefreshKeybindsUI) end
        ApplyChromeSettings()
        SetExtraMode(WasExtra, true)
        local Target = SelIndex and Sections[SelIndex]
        local TargetSec = Target and SecByButton[Target]
        if TargetSec and Target.Visible then
            TargetSec:Select(true)
        else
            for _, T in ipairs(WasExtra and ExtraTabs or MainTabs) do
                if not T.IsDivider then T:Select(true) break end
            end
        end
        if NewAccent and Window.SetAccent then pcall(function() Window:SetAccent(NewAccent) end) end
        pcall(function() ConfigManager:SaveUISettings() end)
        Rebuilding = false
    end
    Lib._Rebuild = Rebuild
    function Window:SetStyle(Name) Lib.ApplyStyle(Name) end
    function Window:GetStyle() return Lib.CurrentStyle end

    -------------------------------------------------------------------
    -- Settings tab
    -------------------------------------------------------------------
    local function MatchColor(c1, c2)
        return math.abs(c1.R - c2.R) < 0.01 and math.abs(c1.G - c2.G) < 0.01 and math.abs(c1.B - c2.B) < 0.01
    end
    function ApplyAccent(c)
        local OldAccent = CurrentAccentColor
        CurrentAccentColor = c
        for _, item in ipairs(ThemeElements) do
            if typeof(item.Light) == "Color3" and MatchColor(item.Light, OldAccent) then item.Light = c end
            if typeof(item.Dark) == "Color3" and MatchColor(item.Dark, OldAccent) then item.Dark = c end
        end
        for _, obj in ipairs(scrgui:GetDescendants()) do
            if obj:IsA("GuiObject") then
                if MatchColor(obj.BackgroundColor3, OldAccent) then obj.BackgroundColor3 = c end
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    if MatchColor(obj.TextColor3, OldAccent) then obj.TextColor3 = c end
                elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    if MatchColor(obj.ImageColor3, OldAccent) then obj.ImageColor3 = c end
                elseif obj:IsA("ScrollingFrame") then
                    if MatchColor(obj.ScrollBarImageColor3, OldAccent) then obj.ScrollBarImageColor3 = c end
                end
            elseif obj:IsA("UIStroke") then
                if MatchColor(obj.Color, OldAccent) then obj.Color = c end
            end
        end
    end
    function Window:SetAccent(c)
        if typeof(c) ~= "Color3" then return end
        local El = ConfigManager.Elements["Settings_AccentColor"]
        if El and El.Set then
            El:Set(c)
        else
            ConfigManager.AccentColor = c
            ApplyAccent(c)
            pcall(function() ConfigManager:SaveUISettings() end)
        end
    end
    function Window:SetElement(Flag, Value)
        local Element = ConfigManager.Elements[Flag]
        if not Element then return false end
        if Element.Set then
            local Ok = pcall(Element.Set, Element, Value)
            return Ok
        end
        Element.Value = Value
        return true
    end

    local function CreateSettingsTab()
        local Setsec = Window:Section("Settings", "settings", true)

        local LeftGroup = Setsec:AddLeftGroupbox("UI Settings")
        LeftGroup:Button("Unload Library", function() Window:Unload() end, true)
        LeftGroup:Keybind("Menu Bind", visiblekey or Enum.KeyCode.LeftControl, nil, "Settings_MenuBind", function(Key)
            RebindVisibleKey(Key)
            if Key then
                pcall(function()
                    if makefolder and not isfolder(Lib.FolderName) then makefolder(Lib.FolderName) end
                    writefile(Lib.FolderName .. "/menu_bind.txt", Key.Name)
                end)
            end
        end)
        LeftGroup:Switch("Keybinds Window", false, function(v)
            if not KeybindsWindowFrame then return end
            KeybindsWindowFrame.Visible = v
            if BlurEnabled then
                pcall(function()
                    local Bf = KeybindsWindowFrame:FindFirstChild("blurFrame")
                    if not Bf then return end
                    if v and visible then
                        if not Blur:HasBinding(Bf) then Blur:BindFrame(Bf, BlurProps) end
                    elseif Blur:HasBinding(Bf) then
                        Blur:UnbindFrame(Bf)
                    end
                end)
            end
        end, "Settings_KeybindsWindow")
        LeftGroup:Switch("Disable Splash Screen", ConfigManager.DisableSplash or false, function(v)
            ConfigManager.DisableSplash = v
            pcall(function() ConfigManager:SaveUISettings() end)
        end, "Settings_DisableSplash")

        local RightGroup = Setsec:AddRightGroupbox("Config Manager")
        local ConfigsList = ConfigManager:GetConfigs()
        if #ConfigsList == 0 then ConfigsList = { "Default" } end
        local ActiveConfig = ConfigsList[1]
        local function ShowConfigName(N)
            ActiveConfigName = N
            local V = ConfigNameBtn and ConfigNameBtn:FindFirstChild("value")
            if V then V.Text = N end
        end
        local ConfigDropdown
        local function RefreshList()
            local NewList = ConfigManager:GetConfigs()
            if #NewList == 0 then NewList = { "Default" } end
            if ConfigDropdown and ConfigDropdown.Refresh then ConfigDropdown:Refresh(NewList) end
        end
        ConfigDropdown = RightGroup:Dropdown("Select Config", ConfigsList, ConfigsList[1], function(opt)
            ActiveConfig = opt
        end, "Settings_ConfigDropdown")
        RightGroup:Button("Refresh Configs", RefreshList)
        RightGroup:TextField("Create New Config", "Type name and save...", function(txt)
            ActiveConfig = txt
        end, "ConfigNameInput")
        RightGroup:Button("Save Config", function()
            if ActiveConfig and ActiveConfig ~= "" then
                ConfigManager:Save(ActiveConfig)
                ShowConfigName(ActiveConfig)
                Window:TempNotify("Config Saved", "Saved config as " .. ActiveConfig, "save")
                RefreshList()
            end
        end)
        RightGroup:Button("Load Config", function()
            if ActiveConfig and ActiveConfig ~= "" then
                ConfigManager:Load(ActiveConfig)
                ShowConfigName(ActiveConfig)
                Window:TempNotify("Config Loaded", "Loaded config " .. ActiveConfig, "save")
            end
        end)
        RightGroup:Button("Delete Config", function()
            if ActiveConfig and ActiveConfig ~= "" then
                ConfigManager:Delete(ActiveConfig)
                Window:TempNotify("Config Deleted", "Deleted config " .. ActiveConfig, "trash-2")
                RefreshList()
            end
        end, true)
        RightGroup:Button("Set as AutoLoad", function()
            if ActiveConfig and ActiveConfig ~= "" then
                ConfigManager:SaveAutoLoad(ActiveConfig)
                Window:TempNotify("AutoLoad Set", ActiveConfig .. " will now auto-load on start.", "rbxassetid://12608259004")
            end
        end)

        local CustomGroup = Setsec:AddLeftGroupbox("UI Customization")
        CustomGroup:Dropdown("UI Style", Lib.StyleOrder, Lib.CurrentStyle, function(opt)
            if opt == Lib.CurrentStyle or not Lib.Styles[opt] then return end
            -- Deferred: this callback runs inside the menu that the rebuild destroys.
            task.defer(Lib.ApplyStyle, opt)
        end, "Settings_UIStyle")
        CustomGroup:Slider("UI Transparency", 0, 100, 15, function(v)
            if Main then Main.BackgroundTransparency = v / 100 end
            if KeybindsWindowFrame then KeybindsWindowFrame.BackgroundTransparency = v / 100 end
        end, "Settings_UITransparency")
        CustomGroup:ColorPicker("Accent Color", ConfigManager.AccentColor or Color3.fromRGB(168, 85, 247), function(c)
            ConfigManager.AccentColor = c
            pcall(function() ConfigManager:SaveUISettings() end)
            ApplyAccent(c)
        end, "Settings_AccentColor")
        CustomGroup:Switch("Rainbow Accent", ConfigManager.Rainbow or false, function(v)
            ConfigManager.Rainbow = v
            pcall(function() ConfigManager:SaveUISettings() end)
            if RainbowConnection then
                RainbowConnection:Disconnect()
                RainbowConnection = nil
            end
            if v then
                local Hue = 0
                RainbowConnection = RunService.RenderStepped:Connect(function(dt)
                    Hue = (Hue + dt * 0.1) % 1
                    ApplyAccent(Color3.fromHSV(Hue, 1, 1))
                end)
            elseif typeof(ConfigManager.AccentColor) == "Color3" then
                ApplyAccent(ConfigManager.AccentColor)
            end
        end, "Settings_Rainbow")
        CustomGroup:Switch("Transparent Sidebar", false, function(v)
            if Workarea then Workarea.BackgroundTransparency = v and 0 or 1 end
            if Workareacornerhider then Workareacornerhider.BackgroundTransparency = v and 0 or 1 end
        end, "Settings_TransparentSidebar")
        CustomGroup:Switch("Global Error Catcher", false, function(v)
            ErrorCatcherEnabled = v
        end, "Settings_ErrorCatcher")
        CustomGroup:Switch("Blur Background", false, function(v)
            BlurEnabled = v
            pcall(function()
                local Bf = KeybindsWindowFrame and KeybindsWindowFrame:FindFirstChild("blurFrame")
                if v then
                    if visible and BlurFrame and not Blur:HasBinding(BlurFrame) then Blur:BindFrame(BlurFrame, BlurProps) end
                    if visible and Bf and KeybindsWindowFrame.Visible and not Blur:HasBinding(Bf) then Blur:BindFrame(Bf, BlurProps) end
                else
                    if BlurFrame and Blur:HasBinding(BlurFrame) then Blur:UnbindFrame(BlurFrame) end
                    if Bf and Blur:HasBinding(Bf) then Blur:UnbindFrame(Bf) end
                end
            end)
        end, "Settings_BlurBackground")
        CustomGroup:Slider("UI Scale", 0.4, 1.5, CScale, function(v)
            TargetScale = v
            if visible and Uiscale then Uiscale.Scale = v end
        end, "Settings_UIScale")
    end

    -------------------------------------------------------------------
    -- Keybinds tab and the floating keybinds window
    -------------------------------------------------------------------
    local KbHint
    local function CreateKeybindsTab()
        local KeybindSec = Window:Section("Keybinds", "keyboard", true)
        KbHint = KeybindSec:Label("Right-click a button or switch to bind it to a key.")
        RefreshKeybindsUI = function()
            if Kb_container and Kb_container.Parent then
                for _, C in ipairs(Kb_container:GetChildren()) do
                    if C:IsA("Frame") then C:Destroy() end
                end
                for _, Info in ipairs(ActiveKeybindData) do
                    local Row = New("Frame", { Name = "kbline", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = NextOrder() }, Kb_container)
                    local El = ConfigManager.Elements[Info.Name]
                    local IsToggle = El and type(El.Value) == "boolean"
                    local X = 14
                    if IsToggle then
                        local Dot = New("Frame", { Name = "state", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.new(0, 8, 0, 8), ZIndex = 2 }, Row)
                        Corner(Dot, "pill")
                        X = 30
                        task.spawn(function()
                            while Dot.Parent do
                                local Now = ConfigManager.Elements[Info.Name]
                                Dot.BackgroundColor3 = (Now and Now.Value) and CurrentAccentColor or RoleColor("SwitchOff")
                                task.wait(0.15)
                            end
                        end)
                    end
                    local N = New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, X, 0, 0), Size = UDim2.new(0.62, -X, 1, 0), Font = U.Font("Medium"), TextSize = 13, Text = tostring(Info.Name), TextXAlignment = AL, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2 }, Row)
                    ThemeRole(N, "TextColor3", "TextMid")
                    New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0.62, 0, 0, 0), Size = UDim2.new(0.38, -14, 1, 0), Font = U.Font("Bold"), TextSize = 12, Text = "[" .. tostring(Info.Key) .. "]", TextColor3 = CurrentAccentColor, TextXAlignment = AR, ZIndex = 2 }, Row)
                end
            end
            local Container = KbHint and KbHint.Row and KbHint.Row.Parent
            if not Container then return end
            for _, C in ipairs(Container:GetChildren()) do
                if C.Name == "kbentry" then C:Destroy() end
            end
            for _, Info in ipairs(ActiveKeybindData) do
                local Row = U.Row(Container, nil, "kbentry")
                local SW, K = S.switch, S.keybind
                local Track = New("TextButton", { Name = "track", Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, SW.w, 0, SW.h), ZIndex = 8 }, Row)
                Corner(Track, SW.radius)
                local Knob = New("Frame", { Name = "knob", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, SW.knob, 0, SW.knob), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 9 }, Track)
                Corner(Knob, SW.knobRadius)
                local Inset = (SW.h - SW.knob) / 2
                local function PaintBind()
                    Track.BackgroundColor3 = Info.Enabled and CurrentAccentColor or RoleColor("SwitchOff")
                    Knob.Position = UDim2.new(0, Info.Enabled and (SW.w - SW.knob - Inset) or Inset, 0.5, 0)
                end
                PaintBind()
                Track.MouseButton1Click:Connect(function()
                    Info.Enabled = not Info.Enabled
                    PaintBind()
                end)
                local NameL = New("TextLabel", { Name = "label", BackgroundTransparency = 1, Position = UDim2.new(0, SW.w + 10, 0, 0), Size = UDim2.new(1, -(SW.w + 10 + 90 + K.h), 1, 0), Font = U.Font(S.row.labelFont), TextSize = S.row.labelSize, Text = tostring(Info.Name), TextXAlignment = AL, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7 }, Row)
                ThemeRole(NameL, "TextColor3", "Label")
                local Rebind = New("TextButton", { Name = "rebind", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(K.h + 8), 0.5, 0), Size = UDim2.new(0, 72, 0, K.h), Font = U.Font("Medium"), TextSize = K.size, Text = tostring(Info.Key), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8 }, Row)
                ThemeRole(Rebind, "BackgroundColor3", "Field")
                ThemeRole(Rebind, "TextColor3", "FieldText")
                Corner(Rebind, K.radius)
                Rebind.MouseButton1Click:Connect(function()
                    Window:PromptKeybind(RegisteredElements[Info.Name] or Info.Callback, Info.Name)
                end)
                local Del = New("ImageButton", { Name = "delete", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, K.h, 0, K.h), BackgroundColor3 = Color3.fromRGB(232, 72, 72), ZIndex = 8 }, Row)
                Corner(Del, K.radius)
                local DelIco = Icon(Del, "trash-2", 13)
                DelIco.AnchorPoint = Vector2.new(0.5, 0.5)
                DelIco.Position = UDim2.new(0.5, 0, 0.5, 0)
                DelIco.ImageColor3 = Color3.new(1, 1, 1)
                DelIco.ZIndex = 9
                Del.MouseButton1Click:Connect(function()
                    local Index = table.find(ActiveKeybindData, Info)
                    if Index then table.remove(ActiveKeybindData, Index) end
                    RefreshKeybindsUI()
                end)
            end
        end
    end

    CreateSettingsTab()
    CreateKeybindsTab()
    ApplyChromeSettings()
    if RefreshKeybindsUI then pcall(RefreshKeybindsUI) end

    local AutoloadConfig = ConfigManager:GetAutoLoad()
    if AutoloadConfig then
        task.spawn(function()
            task.wait(1)
            if not scrgui.Parent then return end
            ConfigManager:Load(AutoloadConfig)
            ActiveConfigName = AutoloadConfig
            local V = ConfigNameBtn and ConfigNameBtn:FindFirstChild("value")
            if V then V.Text = AutoloadConfig end
            Window:TempNotify("AutoLoad", "Loaded config: " .. AutoloadConfig, "rbxassetid://12608259004")
        end)
    end
    local SeenErrors = {}
    table.insert(LifeConns, game:GetService("ScriptContext").Error:Connect(function(message, trace)
        if ErrorCatcherEnabled then
            local ErrMsg = tostring(message)
            if not SeenErrors[ErrMsg] then
                SeenErrors[ErrMsg] = true
                task.spawn(function()
                    task.wait(0.5)
                    Window:Notify2("Script Error", ErrMsg, "Copy", "OK", "rbxassetid://12608259004", function()
                        if setclipboard then setclipboard(ErrMsg .. "\n" .. tostring(trace)) end
                    end, function() end)
                end)
            end
        end
    end))
    table.insert(LifeConns, UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if IsPromptingKeybind and input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape then
                IsPromptingKeybind = false
                if KeybindPromptFrame then KeybindPromptFrame.Visible = false end
                if Notifdarkness then Notifdarkness.Visible = false end
            elseif input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= Enum.KeyCode.Backspace then
                IsPromptingKeybind = false
                if KeybindPromptFrame then KeybindPromptFrame.Visible = false end
                if Notifdarkness then Notifdarkness.Visible = false end
                for i = #ActiveKeybindData, 1, -1 do
                    if ActiveKeybindData[i].Name == KeybindPromptElementName then
                        table.remove(ActiveKeybindData, i)
                    end
                end
                table.insert(ActiveKeybindData, { Name = KeybindPromptElementName, Key = input.KeyCode.Name, Enabled = true, Callback = KeybindPromptCallback })
                if RefreshKeybindsUI then RefreshKeybindsUI() end
                Window:TempNotify("Keybind Set", "Bound to: " .. input.KeyCode.Name, "keyboard")
            end
            return
        end
        if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard and not UserInputService:GetFocusedTextBox() then
            for _, bindInfo in ipairs(ActiveKeybindData) do
                if bindInfo.Enabled and bindInfo.Key == input.KeyCode.Name then
                    -- Look the callback up by name so binds keep working after a style rebuild.
                    local Cb = RegisteredElements[bindInfo.Name] or bindInfo.Callback
                    if Cb then pcall(Cb) end
                end
            end
        end
    end))

    if not ConfigManager.WelcomeShown then
        Window:Notify("Welcome to MacOSLibrary!", "Right click a toggle or button to set a keybind for it. Press the green window button (or the account block in Neverlose) to open Settings, where you can change the UI style. Drag the sidebar edge or the window corners to resize.", "Got it!", "info", function()
            ConfigManager.WelcomeShown = true
            pcall(function() ConfigManager:SaveUISettings() end)
        end)
    end

    return Window
end
return Lib
