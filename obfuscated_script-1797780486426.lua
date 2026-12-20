--[[
    scoot ui library
    made by samet
    
    https://discord.gg/VhvTd5HV8d
    ^^ join for custom commissions

    example/documentation is at the bottom
    date: 19.07.2025
]]

if not game:IsLoaded() then game.Loaded:Wait() end
repeat task.wait(0.1) until game:GetService("Players").LocalPlayer and workspace.CurrentCamera

-- ใส่เสียงเมื่อรันสคริปต์ (ลดความดัง + ลบเสียงทิ้งหลังเล่นจบ)
task.spawn(function()
    local SoundService = game:GetService("SoundService")
    local Sound = Instance.new("Sound")
    Sound.SoundId = "rbxassetid://125770097962649" -- เปลี่ยนตัวเลข ID เสียงที่ต้องการ
    Sound.Volume = 0.5 -- ระดับความดัง (0 - 1 หรือมากกว่า)
    Sound.Parent = SoundService
    Sound:Play()

    -- ลบเสียงทิ้งหลังจากเล่นจบเพื่อไม่ให้รกแรม
    Sound.Ended:Connect(function()
        pcall(function() Sound:Destroy() end)
    end)
    task.delay(15, function()
        pcall(function() if Sound and Sound.Parent then Sound:Destroy() end end)
    end)
end)

-- ฟังก์ชันนี้เคยถูกเรียกใช้แต่ไม่มีการประกาศ (ทำให้ปุ่ม Bypass Popup error)
function CheckAndDestroyText(desc)
    if not desc or not _G.BypassPopup then return end
    pcall(function()
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            local txt = string.lower(tostring(desc.Text or ""))
            for _, kw in ipairs({"popup", "แจ้งเตือน", "ประกาศ", "กรุณา", "ซื้อ", "gamepass", "robux"}) do
                if string.find(txt, kw, 1, true) then
                    desc:Destroy()
                    break
                end
            end
        end
    end)
end

-- P888_Bind: ตัด connection อัตโนมัติเมื่อโหลดสคริปต์ซ้ำ/Unload (กันลูปและ connection ซ้อน)
getgenv().__P888_GEN = getgenv().__P888_GEN or 0
function P888_Bind(signal, fn)
    local gen = getgenv().__P888_GEN
    local conn
    conn = signal:Connect(function(...)
        if getgenv().__P888_GEN ~= gen then
            if conn then pcall(function() conn:Disconnect() end) end
            return
        end
        return fn(...)
    end)
    return conn
end

if Library and Library.Unload then
    pcall(function() Library:Unload() end)
end

local LoadTick = os.clock()

local Library do
    local Workspace = game:GetService("Workspace")
    local UserInputService = game:GetService("UserInputService")
    local Players = game:GetService("Players")
    local HttpService = game:GetService("HttpService")
    local RunService = game:GetService("RunService")
    local CoreGui = cloneref and cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")
    local TweenService = game:GetService("TweenService")

    gethui = gethui or function()
        return CoreGui
    end

    local LocalPlayer = Players.LocalPlayer
    local Camera = Workspace.CurrentCamera
    local Mouse = LocalPlayer:GetMouse()

    local FromRGB = Color3.fromRGB
    local FromHSV = Color3.fromHSV
    local FromHex = Color3.fromHex

    local RGBSequence = ColorSequence.new
    local RGBSequenceKeypoint = ColorSequenceKeypoint.new
    local NumSequence = NumberSequence.new
    local NumSequenceKeypoint = NumberSequenceKeypoint.new

    local UDim2New = UDim2.new
    local UDimNew = UDim.new
    local Vector2New = Vector2.new

    local MathClamp = math.clamp
    local MathFloor = math.floor
    local MathAbs = math.abs
    local MathSin = math.sin

    local TableInsert = table.insert
    local TableFind = table.find
    local TableRemove = table.remove
    local TableConcat = table.concat
    local TableClone = table.clone
    local TableUnpack = table.unpack

    local StringFormat = string.format
    local StringFind = string.find
    local StringGSub = string.gsub
    local StringLower = string.lower
    local StringLen = string.len

    local InstanceNew = Instance.new

    local RectNew = Rect.new

    local IsMobile = UserInputService.TouchEnabled or false

    Library = {
        Theme =  { },

        MenuKeybind = tostring(Enum.KeyCode.RightControl), 
        Flags = { },

        Tween = {
            Time = 0.2,
            Style = Enum.EasingStyle.Quad,
            Direction = Enum.EasingDirection.Out
        },

        FadeSpeed = 0.2,
        FastPageSwitch = true, -- P888: ข้ามการ fade ทุก element ตอนสลับหน้า (แก้กระตุก)

        Folders = {
            Directory = "scoot",
            Configs = "scoot/Configs",
            Assets = "scoot/Assets",
        },

        Images = {
            ["Saturation"] = {"Saturation.png", "https://github.com/sametexe001/images/blob/main/saturation.png?raw=true" },
            ["Value"] = { "Value.png", "https://github.com/sametexe001/images/blob/main/value.png?raw=true" },
            ["Hue"] = { "Hue.png", "https://github.com/sametexe001/images/blob/main/horizontalhue.png?raw=true" },
            ["Checkers"] = { "Checkers.png", "https://github.com/sametexe001/images/blob/main/checkers.png?raw=true" },
        },

        -- Ignore below
        Pages = { },
        Sections = { },

        Connections = { },
        Threads = { },

        ThemeMap = { },
        ThemeItems = { },

        CopiedColor = nil,

        OpenFrames = { },

        CurrentPage = nil,

        SearchItems = { },

        SetFlags = { },

        UnnamedConnections = 0,
        UnnamedFlags = 0,

        Holder = nil,
        NotifHolder = nil,
        UnusedHolder = nil,
        Font = nil,
        KeyList = nil,

        Colorpickers = { },
    }

    Library.__index = Library
    Library.Sections.__index = Library.Sections
    Library.Pages.__index = Library.Pages

    local Keys = {
        ["Unknown"]           = "Unknown",
        ["Backspace"]         = "Back",
        ["Tab"]               = "Tab",
        ["Clear"]             = "Clear",
        ["Return"]            = "Return",
        ["Pause"]             = "Pause",
        ["Escape"]            = "Escape",
        ["Space"]             = "Space",
        ["QuotedDouble"]      = '"',
        ["Hash"]              = "#",
        ["Dollar"]            = "$",
        ["Percent"]           = "%",
        ["Ampersand"]         = "&",
        ["Quote"]             = "'",
        ["LeftParenthesis"]   = "(",
        ["RightParenthesis"]  = ")",
        ["Asterisk"]          = "*",
        ["Plus"]              = "+",
        ["Comma"]             = ",",
        ["Minus"]             = "-",
        ["Period"]            = ".",
        ["Slash"]             = "/",
        ["Three"]             = "3",
        ["Seven"]             = "7",
        ["Eight"]             = "8",
        ["Colon"]             = ":",
        ["Semicolon"]         = ";",
        ["LessThan"]          = "<",
        ["GreaterThan"]       = ">",
        ["Question"]          = "?",
        ["Equals"]            = "=",
        ["At"]                = "@",
        ["LeftBracket"]       = "LeftBracket",
        ["RightBracket"]      = "RightBracket",
        ["BackSlash"]         = "BackSlash",
        ["Caret"]             = "^",
        ["Underscore"]        = "_",
        ["Backquote"]         = "`",
        ["LeftCurly"]         = "{",
        ["Pipe"]              = "|",
        ["RightCurly"]        = "}",
        ["Tilde"]             = "~",
        ["Delete"]            = "Delete",
        ["End"]               = "End",
        ["KeypadZero"]        = "Keypad0",
        ["KeypadOne"]         = "Keypad1",
        ["KeypadTwo"]         = "Keypad2",
        ["KeypadThree"]       = "Keypad3",
        ["KeypadFour"]        = "Keypad4",
        ["KeypadFive"]        = "Keypad5",
        ["KeypadSix"]         = "Keypad6",
        ["KeypadSeven"]       = "Keypad7",
        ["KeypadEight"]       = "Keypad8",
        ["KeypadNine"]        = "Keypad9",
        ["KeypadPeriod"]      = "KeypadP",
        ["KeypadDivide"]      = "KeypadD",
        ["KeypadMultiply"]    = "KeypadM",
        ["KeypadMinus"]       = "KeypadM",
        ["KeypadPlus"]        = "KeypadP",
        ["KeypadEnter"]       = "KeypadE",
        ["KeypadEquals"]      = "KeypadE",
        ["Insert"]            = "Insert",
        ["Home"]              = "Home",
        ["PageUp"]            = "PageUp",
        ["PageDown"]          = "PageDown",
        ["RightShift"]        = "RightShift",
        ["LeftShift"]         = "LeftShift",
        ["RightControl"]      = "RightControl",
        ["LeftControl"]       = "LeftControl",
        ["LeftAlt"]           = "LeftAlt",
        ["RightAlt"]          = "RightAlt"
    }

   local Themes = {
        ["Preset"] = {
          ["Background"] = FromRGB(12, 13, 17),
            ["Border"] = FromRGB(8, 9, 12),
            ["Inline"] = FromRGB(18, 19, 25),
            ["Hovered Element"] = FromRGB(38, 39, 49),
            ["Page Background"] = FromRGB(25, 26, 34),
            ["Outline"] = FromRGB(43, 44, 56),
            ["Element"] = FromRGB(31, 32, 42),
            ["Gradient"] = FromRGB(126, 137, 255),
            ["Text"] = FromRGB(238, 239, 245),
            ["Text Stroke"] = FromRGB(0, 0, 0),
            ["Placeholder Text"] = FromRGB(195, 198, 210),
            ["Accent"] = FromRGB(112, 116, 255)
        }
    }

    Library.Theme = TableClone(Themes["Preset"])

    -- Folders
    for Index, Value in Library.Folders do 
        if not isfolder(Value) then
            makefolder(Value)
        end
    end

    -- Images
    for Index, Value in Library.Images do 
        local ImageData = Value

        local ImageName = ImageData[1]
        local ImageLink = ImageData[2]
        
        if not isfile(Library.Folders.Assets .. "/" .. ImageName) then
            writefile(Library.Folders.Assets .. "/" .. ImageName, request({Url = ImageLink, Method = "GET"}).Body)
        end
    end

    -- Tweening
    local Tween = { } do
        Tween.__index = Tween

        Tween.Create = function(self, Item, Info, Goal, IsRawItem)
            Item = IsRawItem and Item or Item.Instance
            Info = Info or TweenInfo.new(Library.Tween.Time, Library.Tween.Style, Library.Tween.Direction)

            local NewTween = {
                Tween = TweenService:Create(Item, Info, Goal),
                Info = Info,
                Goal = Goal,
                Item = Item
            }

            NewTween.Tween:Play()

            setmetatable(NewTween, Tween)

            return NewTween
        end

        Tween.GetProperty = function(self, Item)
            Item = Item or self.Item 

            if Item:IsA("Frame") then
                return { "BackgroundTransparency" }
            elseif Item:IsA("TextLabel") or Item:IsA("TextButton") then
                return { "TextTransparency", "BackgroundTransparency" }
            elseif Item:IsA("ImageLabel") or Item:IsA("ImageButton") then
                return { "BackgroundTransparency", "ImageTransparency" }
            elseif Item:IsA("ScrollingFrame") then
                return { "BackgroundTransparency", "ScrollBarImageTransparency" }
            elseif Item:IsA("TextBox") then
                return { "TextTransparency", "BackgroundTransparency" }
            elseif Item:IsA("UIStroke") then 
                return { "Transparency" }
            end
        end

        Tween.FadeItem = function(self, Item, Property, Visibility, Speed)
            local Item = Item or self.Item 

            local OldTransparency = Item[Property]
            Item[Property] = Visibility and 1 or OldTransparency

            local NewTween = Tween:Create(Item, TweenInfo.new(Speed or Library.Tween.Time, Library.Tween.Style, Library.Tween.Direction), {
                [Property] = Visibility and OldTransparency or 1
            }, true)

            Library:Connect(NewTween.Tween.Completed, function()
                if not Visibility then 
                    task.wait()
                    Item[Property] = OldTransparency
                end
            end)

            return NewTween
        end

        Tween.Get = function(self)
            if not self.Tween then 
                return
            end

            return self.Tween, self.Info, self.Goal
        end

        Tween.Pause = function(self)
            if not self.Tween then 
                return
            end

            self.Tween:Pause()
        end

        Tween.Play = function(self)
            if not self.Tween then 
                return
            end

            self.Tween:Play()
        end

        Tween.Clean = function(self)
            if not self.Tween then 
                return
            end

            Tween:Pause()
            self = nil
        end
    end

    -- Instances
    local Instances = { } do
        Instances.__index = Instances

        Instances.Create = function(self, Class, Properties)
            local NewItem = {
                Instance = InstanceNew(Class),
                Properties = Properties,
                Class = Class
            }

            setmetatable(NewItem, Instances)

            for Property, Value in NewItem.Properties do
                NewItem.Instance[Property] = Value
            end

            return NewItem
        end

        Instances.FadeItem = function(self, Visibility, Speed)
            local Item = self.Instance

            if Visibility == true then 
                Item.Visible = true
            end

            local Descendants = Item:GetDescendants()
            TableInsert(Descendants, Item)

            local NewTween

            for Index, Value in Descendants do 
                local TransparencyProperty = Tween:GetProperty(Value)

                if TransparencyProperty then 
                    if type(TransparencyProperty) == "table" then 
                        for _, Property in TransparencyProperty do 
                            NewTween = Tween:FadeItem(Value, Property, not Visibility, Speed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, not Visibility, Speed)
                    end
                end
            end
        end

        Instances.AddToTheme = function(self, Properties)
            if not self.Instance then 
                return
            end

            Library:AddToTheme(self, Properties)
        end

        Instances.ChangeItemTheme = function(self, Properties)
            if not self.Instance then 
                return
            end

            Library:ChangeItemTheme(self, Properties)
        end

        Instances.Connect = function(self, Event, Callback, Name)
            if not self.Instance then 
                return
            end

            if not self.Instance[Event] then 
                return
            end

            if IsMobile then
                if Event == "MouseButton1Down" or Event == "MouseButton1Click" then
                    Event = "TouchTap"
                elseif Event == "MouseButton2Down" or Event == "MouseButton2Click" then
                    Event = "TouchLongPress"
                end
            end

            return Library:Connect(self.Instance[Event], Callback, Name)
        end

        Instances.Tween = function(self, Info, Goal)
            if not self.Instance then 
                return
            end

            return Tween:Create(self, Info, Goal)
        end

        Instances.Disconnect = function(self, Name)
            if not self.Instance then 
                return
            end

            return Library:Disconnect(Name)
        end

        Instances.Clean = function(self)
            if not self.Instance then 
                return
            end

            self.Instance:Destroy()
            self = nil
        end

        Instances.MakeDraggable = function(self)
            if not self.Instance then 
                return
            end

            local Gui = self.Instance

            local Dragging = false 
            local DragStart
            local StartPosition 

            local Set = function(Input)
                local DragDelta = Input.Position - DragStart
                self:Tween(TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(StartPosition.X.Scale, StartPosition.X.Offset + DragDelta.X, StartPosition.Y.Scale, StartPosition.Y.Offset + DragDelta.Y)})
            end

            local InputChanged

            self:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Dragging = true

                    DragStart = Input.Position
                    StartPosition = Gui.Position

                    if InputChanged then 
                        return
                    end

                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Dragging = false

                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Dragging then
                        Set(Input)
                    end
                end
            end)

            return Dragging
        end

        Instances.MakeResizeable = function(self, Minimum, Maximum)
            if not self.Instance then 
                return
            end

            local Gui = self.Instance

            local Resizing = false 
            local Start = UDim2New()
            local Delta = UDim2New()
            local ResizeMax = Gui.Parent.AbsoluteSize - Gui.AbsoluteSize

            local ResizeButton = Instances:Create("ImageButton", {
				Parent = Gui,
                Image = "rbxassetid://",
				AnchorPoint = Vector2New(1, 1),
				BorderColor3 = FromRGB(0, 0, 0),
				Size = UDim2New(0, 6, 0, 6),
				Position = UDim2New(1, -4, 1, -4),
                Name = "\0",
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
                ZIndex = 5,
				AutoButtonColor = false,
                Visible = true,
			})  ResizeButton:AddToTheme({ImageColor3 = "Accent"})

            local InputChanged

            ResizeButton:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then

                    Resizing = true

                    Start = Gui.Size - UDim2New(0, Input.Position.X, 0, Input.Position.Y)

                    if InputChanged then 
                        return
                    end

                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Resizing = false

                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Resizing then
                        ResizeMax = Maximum or Gui.Parent.AbsoluteSize - Gui.AbsoluteSize

                        Delta = Start + UDim2New(0, Input.Position.X, 0, Input.Position.Y)
                        Delta = UDim2New(0, math.clamp(Delta.X.Offset, Minimum.X, ResizeMax.X), 0, math.clamp(Delta.Y.Offset, Minimum.Y, ResizeMax.Y))

                        Tween:Create(Gui, TweenInfo.new(0.17, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = Delta}, true)
                    end
                end
            end)

            return Resizing
        end

        Instances.OnHover = function(self, Function)
            if not self.Instance then 
                return
            end
            
            return Library:Connect(self.Instance.MouseEnter, Function)
        end

        Instances.OnHoverLeave = function(self, Function)
            if not self.Instance then 
                return
            end
            
            return Library:Connect(self.Instance.MouseLeave, Function)
        end

        Instances.Border = function(self, Type)
            if not self.Instance then 
                return
            end

            local Color = Type == "Border" and Library.Theme.Border or Type == "Outline" and Library.Theme.Outline
        
            local UIStroke = Instances:Create("UIStroke", {
                Parent = self.Instance,
                Color = Color,
                Thickness = 1,
                LineJoinMode = Enum.LineJoinMode.Round
            })  UIStroke:AddToTheme({Color = Type})

            return UIStroke
        end

        Instances.TextBorder = function(self)
            if not self.Instance then 
                return
            end

            local UIStroke = Instances:Create("UIStroke", {
                Parent = self.Instance,
                Color = Library.Theme["Text Stroke"],
                Thickness = 0,
                Transparency = 1,
                LineJoinMode = Enum.LineJoinMode.Round
            })  UIStroke:AddToTheme({Color = "Text Stroke"})

            return UIStroke
        end 
    end

    -- Custom font
    local CustomFont = { } do
        function CustomFont:New(Name, Weight, Style, Data)
            if isfile(Library.Folders.Assets .. "/" .. Name .. ".json") then
                return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
            end

            if not isfile(Library.Folders.Assets .. "/" .. Name .. ".ttf") then 
                writefile(Library.Folders.Assets .. "/" .. Name .. ".ttf", request({Url = Data.Url, Method = "GET"}).Body)
            end

            local FontData = {
                name = Name,
                faces = { {
                    name = "Regular",
                    weight = Weight,
                    style = Style,
                    assetId = getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".ttf")
                } }
            }

            writefile(Library.Folders.Assets .. "/" .. Name .. ".json", HttpService:JSONEncode(FontData))
            return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
        end

        function CustomFont:Get(Name)
            if isfile(Library.Folders.Assets .. "/" .. Name .. ".json") then
                return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
            end
        end

        CustomFont:New("Monaco", 1000, "Regular", {
            Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/Monaco.ttf"
        })

        do
            local okFont, newFont = pcall(function()
                return Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.SemiBold)
            end)
            local okReg, fontReg = pcall(function()
                return Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular)
            end)
            Library.FontRegular = (okReg and fontReg) or Font.fromEnum(Enum.Font.SourceSansRegular)
            Library.Font = (okFont and newFont) or Font.fromEnum(Enum.Font.SourceSansSemibold)
            Library.FontBold = Library.Font
        end
    end

    Library.Holder = Instances:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        DisplayOrder = 2,
        ResetOnSpawn = false
    })

    Library.UnusedHolder = Instances:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        Enabled = false,
        ResetOnSpawn = false
    })

    Library.NotifHolder = Instances:Create("Frame", {
        Parent = Library.Holder.Instance,
        Name = "\0",
        BackgroundTransparency = 1,
        Size = UDim2New(0, 0, 1, 0),
        BorderColor3 = FromRGB(0, 0, 0),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = FromRGB(255, 255, 255)
    })

    Instances:Create("UIListLayout", {
        Parent = Library.NotifHolder.Instance,
        Name = "\0",
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDimNew(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    Instances:Create("UIPadding", {
        Parent = Library.NotifHolder.Instance,
        Name = "\0",
        PaddingTop = UDimNew(0, 12),
        PaddingBottom = UDimNew(0, 12),
        PaddingRight = UDimNew(0, 12),
        PaddingLeft = UDimNew(0, 12)
    })

    Library.Unload = function(self)
        for Index, Value in self.Connections do 
            pcall(function() Value.Connection:Disconnect() end)
        end

        for Index, Value in self.Threads do 
            pcall(coroutine.close, Value)
        end

        if self.Holder then 
            self.Holder:Clean()
        end

        Library = nil 
        getgenv().Library = nil

        UserInputService.MouseIconEnabled = true
    end

    Library.GetImage = function(self, Image)
        local ImageData = self.Images[Image]

        if not ImageData then 
            return
        end

        return getcustomasset(self.Folders.Assets .. "/" .. ImageData[1])
    end

    Library.Round = function(self, Number, Float)
        local Multiplier = 1 / (Float or 1)
        return MathFloor(Number * Multiplier) / Multiplier
    end

    Library.Thread = function(self, Function)
        local NewThread = coroutine.create(Function)
        
        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        TableInsert(self.Threads, NewThread)
        return NewThread
    end
    
    Library.SafeCall = function(self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, TableUnpack(Arguements))

        if not Success then
            warn(Result)
            return false
        end

        return Success
    end

    Library.Connect = function(self, Event, Callback, Name)
        Name = Name or StringFormat("Connection%s%s", self.UnnamedConnections + 1, HttpService:GenerateGUID(false))

        local NewConnection = {
            Event = Event,
            Callback = Callback,
            Name = Name,
            Connection = nil
        }

        Library:Thread(function()
            NewConnection.Connection = Event:Connect(Callback)
        end)

        TableInsert(self.Connections, NewConnection)
        return NewConnection
    end

    Library.Disconnect = function(self, Name)
        for _, Connection in self.Connections do 
            if Connection.Name == Name then
                Connection.Connection:Disconnect()
                break
            end
        end
    end

    Library.NextFlag = function(self)
        local FlagNumber = self.UnnamedFlags + 1
        return StringFormat("flag_number_%s_%s", FlagNumber, HttpService:GenerateGUID(false))
    end

    Library.AddToTheme = function(self, Item, Properties)
        Item = Item.Instance or Item 

        local ThemeData = {
            Item = Item,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                Item[Property] = self.Theme[Value]
            else
                Item[Property] = Value()
            end
        end

        TableInsert(self.ThemeItems, ThemeData)
        self.ThemeMap[Item] = ThemeData
    end

	Library.ToRich = function(self, Text, Color)
        if not Color then
            return '<font color="rgb(255, 255, 255)">' .. tostring(Text) .. '</font>'
        end

        if not Color.R or not Color.G or not Color.B then
            return '<font color="rgb(255, 255, 255)">' .. tostring(Text) .. '</font>'
        end

		return '<font color="rgb(' .. MathFloor(Color.R * 255) .. ', ' .. MathFloor(Color.G * 255) .. ', ' .. MathFloor(Color.B * 255) .. ')">' .. tostring(Text) .. '</font>'
	end

    Library.GetConfig = function(self)
        local Config = { } 

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do 
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = "#" .. Value.Color, Alpha = Value.Alpha}
                else
                    Config[Index] = Value
                end
            end
        end)

        return HttpService:JSONEncode(Config)
    end

    Library.LoadConfig = function(self, Config)
        local Decoded = HttpService:JSONDecode(Config)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do 
                local SetFunction = Library.SetFlags[Index]

                if SetFunction then
                    if type(Value) == "table" and Value.Key then 
                        SetFunction(Value)
                    elseif type(Value) == "table" and Value.Color then
                        SetFunction(Value.Color, Value.Alpha)
                    else
                        SetFunction(Value)
                    end
                end
            end
        end)

        return Success, Result
    end

      Library.AutoLoadConfig = function(self)
       pcall(function()
        if isfile and readfile and self.Folders and self.Folders.Configs then
            local AutoLoadPath = self.Folders.Configs .. "/autoload_setting.txt"
            if isfile(AutoLoadPath) then
                local TargetConfig = readfile(AutoLoadPath)
                -- ตัด .json ออกก่อนหากในไฟล์บันทึกติดมาด้วย เพื่อป้องกันเบิ้ลนามสกุล
                TargetConfig = TargetConfig:gsub("%.json$", "")
                local ConfigPath = self.Folders.Configs .. "/" .. TargetConfig .. ".json"
                
                if isfile(ConfigPath) then
                    local Success, Result = self:LoadConfig(readfile(ConfigPath))
                    if Success then
                        self:Notification("Auto Load", "Successfully auto-loaded: " .. TargetConfig, 5)
                    else
                        self:Notification("Auto Load Error", "Failed to load: " .. Result, 5)
                    end
                end
            end
        end
    end)
    end


    Library.DeleteConfig = function(self, Config)
        if isfile(Library.Folders.Configs .. "/" .. Config) then 
            delfile(Library.Folders.Configs .. "/" .. Config)
        end
    end

    Library.RefreshConfigsList = function(self, Element)
        local CurrentList = { }
        local List = { }

        local ConfigFolderName = StringGSub(Library.Folders.Configs, Library.Folders.Directory .. "/", "")

        for Index, Value in listfiles(Library.Folders.Configs) do
            local FileName = StringGSub(Value, Library.Folders.Directory .. "\\" .. ConfigFolderName .. "\\", "")
            List[Index] = FileName
        end

        local IsNew = #List ~= CurrentList

        if not IsNew then
            for Index = 1, #List do
                if List[Index] ~= CurrentList[Index] then
                    IsNew = true
                    break
                end
            end
        else
            CurrentList = List
            Element:Refresh(CurrentList)
        end
    end

    Library.ChangeItemTheme = function(self, Item, Properties)
        Item = Item.Instance or Item

        if not self.ThemeMap[Item] then 
            return
        end

        self.ThemeMap[Item].Properties = Properties
        self.ThemeMap[Item] = self.ThemeMap[Item]
    end

    Library.ChangeTheme = function(self, Theme, Color)
        self.Theme[Theme] = Color

        for _, Item in self.ThemeItems do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                elseif type(Value) == "function" then
                    Item.Item[Property] = Value()
                end
            end
        end
    end

    Library.IsMouseOverFrame = function(self, Frame, XOffset, YOffset)
        Frame = Frame.Instance
        XOffset = XOffset or 0 
        YOffset = YOffset or 0

        local MousePosition = Vector2New(Mouse.X + XOffset, Mouse.Y + YOffset)

        return MousePosition.X >= Frame.AbsolutePosition.X and MousePosition.X <= Frame.AbsolutePosition.X + Frame.AbsoluteSize.X 
        and MousePosition.Y >= Frame.AbsolutePosition.Y and MousePosition.Y <= Frame.AbsolutePosition.Y + Frame.AbsoluteSize.Y
    end

    Library.Lerp = function(self, Start, Finish, Time)
        return Start + (Finish - Start) * Time
    end

    -- Components
    local Components = { } do
        Components.Window = function(self, Data)
            local Items = { } do
                Items["Window"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    AnchorPoint = Data.AnchorPoint,
                    Position = Data.Position,
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = Data.Size,
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(14, 17, 15)
                })  Items["Window"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})

                if Data.Draggable then 
                    Items["Window"]:MakeDraggable()
                end

                if Data.Resizeable then 
                    Items["Window"]:MakeResizeable(Vector2New(math.floor(Data.Size.X.Offset * 0.72), math.floor(Data.Size.Y.Offset * 0.72)), Vector2New(9999, 9999))
                end

                Items["UIStroke"] = Items["Window"]:Border("Outline")
                Items["Window"].Instance.ClipsDescendants = true
                Instances:Create("UICorner", {Parent = Items["Window"].Instance, CornerRadius = UDimNew(0, 20)})
            end

            return Items
        end

        Components.AutosizingLabel = function(self, Data)
            local Label = { } 

            local Items = { } do
                Items["Label"] = Instances:Create("TextLabel", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Text,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Label"]:AddToTheme({TextColor3 = "Text"})

                Items["UIStroke"] = Items["Label"]:TextBorder()
            end

            function Label:SetProperty(Property, Value)
                Items["Label"].Instance[Property] = Value
            end

            return Label, Items
        end

        Components.WindowPage = function(self, Data)
            local Page = {
                Active = false,
                SubPages = { },
                Items = { },
                Window = Data.Window,
                ColumnsData = { }
            }

            local Items = { } do
                local PageNameLower = string.lower(tostring(Data.Name or ""))
                local GroupName, PageIcon = "ทั่วไป", "⌂"
                local PageColor = Color3.fromRGB(96, 125, 139)
                if string.find(PageNameLower, "farm") or string.find(PageNameLower, "ฟาร์ม") then
                    GroupName, PageIcon, PageColor = "ฟาร์มอัตโนมัติ", "▥", Color3.fromRGB(52, 120, 246)
                elseif string.find(PageNameLower, "combat") or string.find(PageNameLower, "ต่อสู้") then
                    GroupName, PageIcon, PageColor = "ต่อสู้", "⚔", Color3.fromRGB(46, 184, 114)
                elseif string.find(PageNameLower, "visual") or string.find(PageNameLower, "esp") then
                    GroupName, PageIcon, PageColor = "ภาพ & ESP", "◉", Color3.fromRGB(155, 89, 255)
                elseif string.find(PageNameLower, "misc") or string.find(PageNameLower, "อื่น") then
                    GroupName, PageIcon, PageColor = "อื่นๆ", "⚙", Color3.fromRGB(243, 156, 18)
                elseif string.find(PageNameLower, "survival") or string.find(PageNameLower, "เอาชีวิตรอด") then
                    GroupName, PageIcon, PageColor = "อยู่รอด", "♥", Color3.fromRGB(231, 76, 60)
                elseif string.find(PageNameLower, "player") or string.find(PageNameLower, "ผู้เล่น") then
                    GroupName, PageIcon, PageColor = "ผู้เล่น", "♙", Color3.fromRGB(52, 152, 219)
                elseif string.find(PageNameLower, "setting") or string.find(PageNameLower, "ตั้งค่า") then
                    GroupName, PageIcon, PageColor = "ตั้งค่า", "⚙", Color3.fromRGB(127, 140, 141)
                elseif string.find(PageNameLower, "passs888") then
                    GroupName, PageIcon, PageColor = "PASSS888", "⌂", Color3.fromRGB(112, 116, 255)
                elseif string.find(PageNameLower, "home") or string.find(PageNameLower, "หน้าแรก") then
                    GroupName, PageIcon, PageColor = "ภาพรวม", "⌂", Color3.fromRGB(112, 116, 255)
                end
                if not Data.Window.LastSidebarGroup or Data.Window.LastSidebarGroup ~= GroupName then
                    Data.Window.LastSidebarGroup = GroupName
                    local GroupLabel = Instances:Create("TextLabel", {
                        Parent = Data.Parent.Instance,
                        Name = "P888NavGroup",
                        BackgroundTransparency = 1,
                        Size = UDim2New(1, -8, 0, 16),
                        FontFace = Library.Font,
                        Text = GroupName,
                        TextColor3 = FromRGB(154, 160, 178),
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left
                    })
                    GroupLabel.Instance.LayoutOrder = #Data.Window.Pages * 2 + 1
                end
                Items["Inactive"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 40),
                    BorderSizePixel = 0,
                    TextSize = 14,
                    BackgroundColor3 = FromRGB(38, 40, 52)
                })  Items["Inactive"]:AddToTheme({BackgroundColor3 = "Page Background", BorderColor3 = "Border"})
                Items["Inactive"].Instance.LayoutOrder = #Data.Window.Pages * 2 + 2

                Instances:Create("UICorner", {Parent = Items["Inactive"].Instance, CornerRadius = UDimNew(0, 12)})
                Items["ButtonBorder"] = Instances:Create("UIStroke", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    Color = FromRGB(61, 60, 65),
                    Transparency = 1,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })  Items["ButtonBorder"]:AddToTheme({Color = "Outline"})

                Items["Liner"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(25, 30, 26)
                })  Items["Liner"]:AddToTheme({BackgroundColor3 = "Accent"})

                -- PASSS888: ไอคอนเป็นแผ่นสี่เหลี่ยมมนสีแบบ Xenon
                Items["Icon"] = Instances:Create("TextLabel", {
                    Parent = Items["Inactive"].Instance,
                    Name = "P888NavIcon",
                    BackgroundTransparency = 0,
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 8, 0.5, 0),
                    Size = UDim2New(0, 24, 0, 24),
                    FontFace = Library.Font,
                    Text = PageIcon,
                    TextColor3 = FromRGB(255, 255, 255),
                    TextSize = 16,
                    BackgroundColor3 = FromRGB(0, 0, 0),
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center
                })
                Instances:Create("UICorner", {Parent = Items["Icon"].Instance, CornerRadius = UDimNew(0, 10)})
                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(232, 233, 240),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(1, -46, 0, 18),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 38, 0.5, 0),
                    BorderSizePixel = 0,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                Items["TextStroke"] = Items["Text"]:TextBorder()

                Items["Glow"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 20, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(25, 30, 26)
                })  Items["Glow"]:AddToTheme({BackgroundColor3 = "Accent"})

                Items["GlowGradient"] = Instances:Create("UIGradient", {
                    Parent = Items["Glow"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 0), NumSequenceKeypoint(0.193, 0.8687499761581421), NumSequenceKeypoint(0.504, 0.96875), NumSequenceKeypoint(1, 1)}
                })

                Items["Page"] = Instances:Create("Frame", {
                    Parent = Data.ContentHolder.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Visible = false,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["PageHeading"] = Instances:Create("Frame", {
                    Parent = Items["Page"].Instance,
                    Name = "P888PageHeading",
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 48),
                    BorderSizePixel = 0
                })
                Items["PageHeadingIcon"] = Instances:Create("TextLabel", {
                    Parent = Items["PageHeading"].Instance,
                    Name = "P888PageHeadingIcon",
                    BackgroundColor3 = FromRGB(0, 0, 0),
                    Position = UDim2New(0, 2, 0, 5),
                    Size = UDim2New(0, 32, 0, 32),
                    FontFace = Library.Font,
                    Text = PageIcon,
                    TextColor3 = FromRGB(255, 255, 255),
                    TextSize = 19
                })
                Instances:Create("UICorner", {Parent = Items["PageHeadingIcon"].Instance, CornerRadius = UDimNew(0, 12)})
                Items["PageHeadingTitle"] = Instances:Create("TextLabel", {
                    Parent = Items["PageHeading"].Instance,
                    Name = "P888PageHeadingTitle",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 42, 0, 1),
                    Size = UDim2New(1, -46, 0, 22),
                    FontFace = Library.Font,
                    Text = tostring(Data.Name or "Page"),
                    TextColor3 = FromRGB(238, 239, 245),
                    TextSize = 17,
                    TextXAlignment = Enum.TextXAlignment.Left
                })
                Items["PageHeadingSubtitle"] = Instances:Create("TextLabel", {
                    Parent = Items["PageHeading"].Instance,
                    Name = "P888PageHeadingSubtitle",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 42, 0, 24),
                    Size = UDim2New(1, -46, 0, 16),
                    FontFace = Library.Font,
                    Text = "PASSS888  /  " .. tostring(Data.Name or "Page") .. " features",
                    TextColor3 = FromRGB(184, 188, 202),
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left
                })
                if Data.SubPages then
                    Items["SubPages"] = Instances:Create("Frame", {
                        Parent = Items["Page"].Instance,
                        Name = "\0",
                        Position = UDim2New(0, 0, 0, 56),
                        Size = UDim2New(0, 0, 0, 35),
                        BorderColor3 = FromRGB(42, 49, 45),
                        BorderSizePixel = 2,
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = FromRGB(20, 24, 21)
                    })  Items["SubPages"]:AddToTheme({BackgroundColor3 = "Page Background", BorderColor3 = "Outline"})

                    Items["SubPages"]:Border("Border")
                    Instances:Create("UICorner", {Parent = Items["SubPages"].Instance, CornerRadius = UDimNew(1, 0)})

                    Instances:Create("UIPadding", {
                        Parent = Items["SubPages"].Instance,
                        Name = "\0",
                        PaddingRight = UDimNew(0, 7),
                        PaddingLeft = UDimNew(0, 7)
                    })

                    Instances:Create("UIListLayout", {
                        Parent = Items["SubPages"].Instance,
                        Name = "\0",
                        VerticalAlignment = Enum.VerticalAlignment.Center,
                        FillDirection = Enum.FillDirection.Horizontal,
                        Padding = UDimNew(0, 12),
                        SortOrder = Enum.SortOrder.LayoutOrder
                    })

                    Items["Columns"] = Instances:Create("Frame", {
                        Parent = Items["Page"].Instance,
                        Name = "\0",
                        BackgroundTransparency = 1,
                        Position = UDim2New(0, 0, 0, 56),
                        BorderColor3 = FromRGB(42, 49, 45),
                        Size = UDim2New(1, 0, 1, -56),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })
                else
                    for Index = 1, 1 do 
                        local NewColumn = Instances:Create("ScrollingFrame", {
                            Parent = Items["Page"].Instance,
                            Name = "\0",
                            ScrollBarImageColor3 = FromRGB(0, 0, 0),
                            Active = true,
                            AutomaticCanvasSize = Enum.AutomaticSize.Y,
                            ScrollBarThickness = 0,
                            BackgroundTransparency = 1,
                            Position = UDim2New(0, 0, 0, 56),
                            Size = UDim2New(1, 0, 1, -56),
                            BackgroundColor3 = FromRGB(255, 255, 255),
                            BorderColor3 = FromRGB(0, 0, 0),
                            BorderSizePixel = 0,
                            CanvasSize = UDim2New(0, 0, 0, 0)
                        })

                        Instances:Create("UIPadding", {
                            Parent = NewColumn.Instance,
                            Name = "\0",
                            PaddingTop = UDimNew(0, 2),
                            PaddingBottom = UDimNew(0, 2),
                            PaddingRight = UDimNew(0, 2),
                            PaddingLeft = UDimNew(0, 2)
                        })

                        Instances:Create("UIListLayout", {
                            Parent = NewColumn.Instance,
                            Name = "\0",
                            Padding = UDimNew(0, 14),
                            SortOrder = Enum.SortOrder.LayoutOrder
                        })

                        Page.ColumnsData[Index] = NewColumn
                    end
                    Page.ColumnsData[2] = Page.ColumnsData[1]
                end

                Page.Items = Items
            end

            local Debounce = false

            function Page:Turn(Bool)
                if Debounce then 
                    return 
                end

                Page.Active = Bool 
                
                Debounce = true
                Items["Page"].Instance.Visible = Bool 
                Items["Page"].Instance.Parent = Bool and Data.ContentHolder.Instance or Library.UnusedHolder.Instance

                if Page.Active then
                    Items["Inactive"]:Tween(nil, {BackgroundTransparency = 0})
                    Items["ButtonBorder"]:Tween(nil, {Transparency = 1})
                    Items["Glow"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["Liner"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["Text"]:Tween(nil, {Position = UDim2New(0, 38, 0.5, 0)})

                    Library.CurrentPage = Page
                    if Data.Window.Items["Breadcrumb"] then
                        Data.Window.Items["Breadcrumb"].Instance.Text = tostring(Data.Name or "Page")
                    end
                else
                    Items["Inactive"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["ButtonBorder"]:Tween(nil, {Transparency = 1})
                    Items["Glow"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["Liner"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["Text"]:Tween(nil, {Position = UDim2New(0, 38, 0.5, 0)})
                end

                if Library.FastPageSwitch then
                    Debounce = false
                    return
                end

                local AllInstances = Items["Page"].Instance:GetDescendants()
                TableInsert(AllInstances, Items["Page"].Instance)
                
                local NewTween 

                for Index, Value in AllInstances do 
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if TransparencyProperty then 
                        if type(TransparencyProperty) == "table" then 
                            for _, Property in TransparencyProperty do 
                                NewTween = Tween:FadeItem(Value, Property, Bool, Data.Window.FadeTime)
                            end
                        else
                            NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Data.Window.FadeTime)
                        end
                    end
                end

                Library:Connect(NewTween.Tween.Completed, function()
                    Debounce = false
                end)
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Data.Window.Pages do 
                    if Value == Page and Page.Active then
                        return
                    end

                    Value:Turn(Value == Page)
                end
            end)

            Items["Inactive"]:OnHover(function()
                Items["Inactive"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
                Items["Inactive"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
            end)

            Items["Inactive"]:OnHoverLeave(function()
                Items["Inactive"]:ChangeItemTheme({BackgroundColor3 = "Page Background", BorderColor3 = "Border"})
                Items["Inactive"]:Tween(nil, {BackgroundColor3 = Library.Theme["Page Background"]})
            end)

            if #Data.Window.Pages == 0 then 
                Page:Turn(true)
            end

            TableInsert(Data.Window.Pages, Page)
            return Page, Items 
        end

        Components.WindowSubPage = function(self, Data)
            local SubPage = {
                Active = false,
                ColumnsData = { }
            }

            local Items = { } do
                Items["Inactive"] = Instances:Create("TextButton", {
                    Parent = Data.Page.Items["SubPages"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 0, 0, 24),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 14,
                    BackgroundColor3 = FromRGB(25, 30, 26)
                })  Items["Inactive"]:AddToTheme({BackgroundColor3 = "Page Background", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["Inactive"].Instance, CornerRadius = UDimNew(1, 0)})

                Items["ButtonBorder"] = Instances:Create("UIStroke", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    Color = FromRGB(61, 60, 65),
                    Transparency = 1,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                })  Items["ButtonBorder"]:AddToTheme({Color = "Outline"})

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Size = UDim2New(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, -5, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                Items["TextStroke"] = Items["Text"]:TextBorder()

                Instances:Create("UIPadding", {
                    Parent = Items["Text"].Instance,
                    Name = "\0",
                    PaddingRight = UDimNew(0, 8),
                    PaddingLeft = UDimNew(0, 8)
                })

                Instances:Create("UIPadding", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 2),
                    PaddingLeft = UDimNew(0, 18),
                    PaddingRight = UDimNew(0, 12)
                })

                Items["Glow"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, -18, 0, -2),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 20, 1, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(202, 243, 255)
                })  Items["Glow"]:AddToTheme({BackgroundColor3 = "Accent"})

                Instances:Create("UIGradient", {
                    Parent = Items["Glow"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 0), NumSequenceKeypoint(0.193, 0.8687499761581421), NumSequenceKeypoint(0.504, 0.96875), NumSequenceKeypoint(1, 1)}
                })

                Items["Liner"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, -18, 0, -2),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 1, 1, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(202, 243, 255)
                })  Items["Liner"]:AddToTheme({BackgroundColor3 = "Accent"})

                Items["Page"] = Instances:Create("Frame", {
                    Parent = Data.Page.Items["Columns"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, -2, 0, -2),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 2, 1, 0),
                    BorderSizePixel = 0,
                    Visible = false,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["Page"].Instance,
                    Name = "\0",
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDimNew(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                for Index = 1, Data.Columns do 
                    local NewColumn = Instances:Create("ScrollingFrame", {
                        Parent = Items["Page"].Instance,
                        Name = "\0",
                        ScrollBarImageColor3 = FromRGB(0, 0, 0),
                        Active = true,
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        ScrollBarThickness = 0,
                        BackgroundTransparency = 1,
                        Size = UDim2New(1, 0, 1, 0),
                        BackgroundColor3 = FromRGB(255, 255, 255),
                        BorderColor3 = FromRGB(0, 0, 0),
                        BorderSizePixel = 0,
                        CanvasSize = UDim2New(0, 0, 0, 0)
                    })

                    Instances:Create("UIPadding", {
                        Parent = NewColumn.Instance,
                        Name = "\0",
                        PaddingTop = UDimNew(0, 2),
                        PaddingBottom = UDimNew(0, 2),
                        PaddingRight = UDimNew(0, 2),
                        PaddingLeft = UDimNew(0, 2)
                    })

                    Instances:Create("UIListLayout", {
                        Parent = NewColumn.Instance,
                        Name = "\0",
                        Padding = UDimNew(0, 10),
                        SortOrder = Enum.SortOrder.LayoutOrder
                    })

                    SubPage.ColumnsData[Index] = NewColumn
                end
            end

            local Debounce = false

            Library.SearchItems[SubPage] = { }

            function SubPage:Turn(Bool)
                if Debounce then 
                    return 
                end

                SubPage.Active = Bool 
                Debounce = true
                Items["Page"].Instance.Visible = Bool 
                Items["Page"].Instance.Parent = Bool and Data.Page.Items["Columns"].Instance or Library.UnusedHolder.Instance

                if SubPage.Active then
                    Items["Inactive"]:Tween(nil, {BackgroundTransparency = 0})
                    Items["ButtonBorder"]:Tween(nil, {Transparency = 0})
                    Items["Liner"]:Tween(nil, {BackgroundTransparency = 0})
                    Items["Glow"]:Tween(nil, {BackgroundTransparency = 0})
                    Items["Text"]:Tween(nil, {Position = UDim2New(0.5, 0, 0.5, 0)})

                    Library.CurrentPage = SubPage
                else
                    Items["Inactive"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["ButtonBorder"]:Tween(nil, {Transparency = 1})
                    Items["Liner"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["Glow"]:Tween(nil, {BackgroundTransparency = 1})
                    Items["Text"]:Tween(nil, {Position = UDim2New(0.5, -5, 0.5, 0)})
                end

                if Library.FastPageSwitch then
                    Debounce = false
                    return
                end

                local AllInstances = Items["Page"].Instance:GetDescendants()
                TableInsert(AllInstances, Items["Page"].Instance)

                local NewTween 

                for Index, Value in AllInstances do 
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if TransparencyProperty then 
                        if type(TransparencyProperty) == "table" then 
                            for _, Property in TransparencyProperty do 
                                NewTween = Tween:FadeItem(Value, Property, Bool, Data.Window.FadeTime)
                            end
                        else
                            NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Data.Window.FadeTime)
                        end
                    end
                end

                Library:Connect(NewTween.Tween.Completed, function()
                    Debounce = false
                end)
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Data.Page.SubPages do 
                    if Value == SubPage and SubPage.Active then
                        return
                    end

                    Value:Turn(Value == SubPage)
                end
            end)

            if #Data.Page.SubPages == 0 then 
                SubPage:Turn(true)
            end

            TableInsert(Data.Page.SubPages, SubPage)
            return SubPage
        end

        Components.Toggle = function(self, Data)
            local Toggle = {
                Value = false,
                Flag = Data.Flag
            }
            
            local Items = { } do
                Items["Toggle"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 0, 56),
                    BorderSizePixel = 0,
                    TextSize = 24,
                    BackgroundColor3 = FromRGB(24, 25, 33)
                })  Items["Toggle"]:AddToTheme({BackgroundColor3 = "Element"})
                Instances:Create("UICorner", {Parent = Items["Toggle"].Instance, CornerRadius = UDimNew(0, 14)})

                Items["Indicator"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(1, -46, 0.5, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(0, 34, 0, 18),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(55, 56, 68)
                })  Items["Indicator"]:AddToTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["Indicator"].Instance, CornerRadius = UDimNew(1, 0)})
                Items["Knob"] = Instances:Create("Frame", {
                    Parent = Items["Indicator"].Instance,
                    Name = "P888ToggleKnob",
                    Position = UDim2New(0, 3, 0.5, 0),
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(0, 12, 0, 12),
                    BackgroundColor3 = FromRGB(238, 239, 245),
                    BorderSizePixel = 0
                })
                Instances:Create("UICorner", {Parent = Items["Knob"].Instance, CornerRadius = UDimNew(1, 0)})

                Instances:Create("UIStroke", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Instances:Create("UIGradient", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Items["Check"] = Instances:Create("ImageLabel", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    ImageColor3 = FromRGB(0, 0, 0),
                    ScaleType = Enum.ScaleType.Fit,
                    ImageTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "rbxassetid://108016671469439",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    Size = UDim2New(1, 2, 1, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Toggle"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    Size = UDim2New(0, 0, 0, 18),
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 12, 0, 10),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})
                Items["Description"] = Instances:Create("TextLabel", {
                    Parent = Items["Toggle"].Instance,
                    Name = "P888ToggleDescription",
                    FontFace = Library.Font,
                    Text = Data.Description or ("เปิดหรือปิดการทำงานของ " .. tostring(Data.Name or "ฟีเจอร์")),
                    TextColor3 = FromRGB(190, 194, 208),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 12, 0, 31),
                    Size = UDim2New(1, -76, 0, 16),
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd
                })

                Items["Text"]:TextBorder()

                Items["Check"].Instance.Visible = false
                Items["Divider"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance,
                    Name = "P888ToggleDivider",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(1, 0, 1, 0),
                    Size = UDim2New(1, -12, 0, 1),
                    BackgroundColor3 = FromRGB(49, 50, 59),
                    BackgroundTransparency = 0.35,
                    BorderSizePixel = 0
                })
                Items["SubElements"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, Items["Text"].Instance.TextBounds.X + 30, 0, 0),
                    Size = UDim2New(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["SubElements"].Instance,
                    Name = "\0",
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDimNew(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end
            
            function Toggle:Get()
                return Toggle.Value 
            end

            function Toggle:SetText(Text)
                Text = tostring(Text)
                Items["Text"].Instance.Text = Text
            end

            function Toggle:Set(Value)
                Toggle.Value = Value 
                Library.Flags[Toggle.Flag] = Value 

                if Toggle.Value then
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Accent", BorderColor3 = "Border"})
                    Items["Indicator"]:Tween(TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Library.Theme.Accent})
                    Items["Knob"]:Tween(TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2New(1, -15, 0.5, 0)})
                else
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                    Items["Indicator"]:Tween(TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Library.Theme.Element})
                    Items["Knob"]:Tween(TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2New(0, 3, 0.5, 0)})
                end

                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Toggle.Value)
                end
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool 
            end

            local PageSearchData = Library.SearchItems[Data.Page]

            if PageSearchData then
                local SearchData = {
                    Element = Items["Toggle"],
                    Name = Data.Name,
                }

                TableInsert(PageSearchData, SearchData)
            end

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Toggle:Set(not Toggle.Value)
            end)

            Items["Toggle"]:OnHover(function()
                if Toggle.Value then 
                    return 
                end

                Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
                Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
            end)

            Items["Toggle"]:OnHoverLeave(function()
                if Toggle.Value then 
                    return 
                end

                Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Items["Indicator"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
            end)

            Toggle:Set(Data.Default)

            Library.SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            return Toggle, Items
        end

        Components.Button = function(self, Data)
            local Button = { }

            local Items = { } do
                Items["Button"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["Button"].Instance,
                    Name = "\0",
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDimNew(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function Button:Add(Name, Callback)
                local NewButton = { }

                local SubItems = { } do
                    SubItems["NewButton"] = Instances:Create("TextButton", {
                        Parent = Items["Button"].Instance,
                        Name = "\0",
                        FontFace = Library.Font,
                        TextColor3 = FromRGB(0, 0, 0),
                        BorderColor3 = FromRGB(12, 12, 12),
                        Text = "",
                        AutoButtonColor = false,
                        Size = UDim2New(1, 0, 0, 28),
                        BorderSizePixel = 0,
                        TextSize = 14,
                        BackgroundColor3 = FromRGB(30, 36, 31)
                    })  SubItems["NewButton"]:AddToTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                    Instances:Create("UICorner", {Parent = SubItems["NewButton"].Instance, CornerRadius = UDimNew(1, 0)})

                    Instances:Create("UIGradient", {
                        Parent = SubItems["NewButton"].Instance,
                        Name = "\0",
                        Rotation = -165,
                        Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                    }):AddToTheme({Color = function()
                        return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                    end})

                    Instances:Create("UIStroke", {
                        Parent = SubItems["NewButton"].Instance,
                        Name = "\0",
                        Color = FromRGB(42, 49, 45),
                        LineJoinMode = Enum.LineJoinMode.Miter,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    }):AddToTheme({Color = "Outline"})

                    SubItems["Text"] = Instances:Create("TextLabel", {
                        Parent = SubItems["NewButton"].Instance,
                        Name = "\0",
                        FontFace = Library.Font,
                        TextColor3 = FromRGB(235, 235, 235),
                        BorderColor3 = FromRGB(0, 0, 0),
                        Text = Name,
                        BackgroundTransparency = 1,
                        Size = UDim2New(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        TextSize = 15,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })  SubItems["Text"]:AddToTheme({TextColor3 = "Text"})

                    SubItems["Text"]:TextBorder()
                end

                function NewButton:Press()
                    SubItems["NewButton"]:ChangeItemTheme({BackgroundColor3 = "Accent", BorderColor3 = "Border"})
                    SubItems["NewButton"]:Tween(nil, {BackgroundColor3 = Library.Theme.Accent})

                    Library:SafeCall(Callback)
                    task.wait(0.1)

                    SubItems["NewButton"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                    SubItems["NewButton"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
                end

                function NewButton:SetVisibility(Bool)
                    SubItems["NewButton"].Instance.Visible = Bool
                end

                local PageSearchData = Library.SearchItems[Data.Page]

                if PageSearchData then
                    local SearchData = {
                        Element = SubItems["NewButton"],
                        Name = Name,
                    }

                    TableInsert(PageSearchData, SearchData)
                end

                SubItems["NewButton"]:OnHover(function()
                    SubItems["NewButton"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
                    SubItems["NewButton"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
                end)

                SubItems["NewButton"]:OnHoverLeave(function()
                    SubItems["NewButton"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                    SubItems["NewButton"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
                end)

                SubItems["NewButton"]:Connect("MouseButton1Down", function()
                    NewButton:Press()
                end)

                NewButton.Items = SubItems -- P888: ให้ภายนอกแต่งสีปุ่มได้ (เช่น ปุ่มอันตราย)
                return NewButton 
            end

            function Button:SetVisibility(Bool)
                Items["Button"].Instance.Visible = Bool
            end

            return Button, Items
        end

        Components.Slider = function(self, Data)
            local Slider = {
                Value = 0,
                Flag = Data.Flag,
                Sliding = false
            }

            local Items = { } do
                Items["Slider"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 30),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Slider"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 0, 0, 18),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                Items["Text"]:TextBorder()

                Items["RealSlider"] = Instances:Create("TextButton", {
                    Parent = Items["Slider"].Instance,
                    AutoButtonColor = false,
                    Text = "",
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(1, 0, 0, 10),
                    BorderSizePixel = 3,
                    BackgroundColor3 = FromRGB(30, 36, 31)
                })  Items["RealSlider"]:AddToTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Items["RealSlider"].Instance.ClipsDescendants = true
                Instances:Create("UICorner", {Parent = Items["RealSlider"].Instance, CornerRadius = UDimNew(1, 0)})

                Instances:Create("UIGradient", {
                    Parent = Items["RealSlider"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Instances:Create("UIStroke", {
                    Parent = Items["RealSlider"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Items["Accent"] = Instances:Create("Frame", {
                    Parent = Items["RealSlider"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0.5, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(202, 243, 255)
                })  Items["Accent"]:AddToTheme({BackgroundColor3 = "Accent"})

                Instances:Create("UIGradient", {
                    Parent = Items["Accent"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Items["Dragger"] = Instances:Create("Frame", {
                    Parent = Items["Accent"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(1, 0.5),
                    Position = UDim2New(1, 0, 0.5, 0),
                    BorderColor3 = FromRGB(42, 49, 45),
                    Size = UDim2New(0, 3, 1, 3),
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(14, 17, 15)
                })  Items["Dragger"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Outline"})
                Instances:Create("UICorner", {Parent = Items["Dragger"].Instance, CornerRadius = UDimNew(1, 0)})

                Instances:Create("UIStroke", {
                    Parent = Items["Dragger"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Items["Value"] = Instances:Create("TextLabel", {
                    Parent = Items["Slider"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "50%",
                    AnchorPoint = Vector2New(1, 0),
                    Size = UDim2New(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2New(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Value"]:AddToTheme({TextColor3 = "Text"})

                Items["Value"]:TextBorder()
            end

            function Slider:Get()
                return Slider.Value
            end

            function Slider:SetVisibility(Bool)
                Items["Slider"].Instance.Visible = Bool
            end

            function Slider:Set(Value)
                Slider.Value = Library:Round(MathClamp(Value, Data.Min, Data.Max), Data.Decimals)

                Library.Flags[Slider.Flag] = Slider.Value

                Items["Accent"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2New((Slider.Value - Data.Min) / (Data.Max - Data.Min), 0, 1, 0)})
                Items["Value"].Instance.Text = StringFormat("%s%s", tostring(Slider.Value), Data.Suffix)

                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Slider.Value)
                end
            end

            --[[
            local PageSearchData = Library.SearchItems[Data.Page]

            if PageSearchData then
                local SearchData = {
                    Element = Items["Slider"],
                    Name = Data.Name,
                }

                TableInsert(PageSearchData, SearchData)
            end
            --]]

            local InputChanged

            Items["RealSlider"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Slider.Sliding = true 

                    local SizeX = (Mouse.X - Items["RealSlider"].Instance.AbsolutePosition.X) / Items["RealSlider"].Instance.AbsoluteSize.X
                    local Value = ((Data.Max - Data.Min) * SizeX) + Data.Min

                    Slider:Set(Value)

                    if InputChanged then
                        return
                    end

                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Slider.Sliding = false
                            
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        local SizeX = (Mouse.X - Items["RealSlider"].Instance.AbsolutePosition.X) / Items["RealSlider"].Instance.AbsoluteSize.X
                        local Value = ((Data.Max - Data.Min) * SizeX) + Data.Min

                        Slider:Set(Value)
                    end
                end
            end)

            Items["Slider"]:OnHover(function()
                Items["RealSlider"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
                Items["RealSlider"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
            end)

            Items["Slider"]:OnHoverLeave(function()
                Items["RealSlider"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Items["RealSlider"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
            end)

            if Data.Default then 
                Slider:Set(Data.Default)
            end

            Library.SetFlags[Slider.Flag] = function(Value)
                Slider:Set(Value)
            end

            return Slider, Items
        end

        Components.Label = function(self, Data)
            local Label = { }

            local Items = { } do
                Items["Label"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Label"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    Size = UDim2New(0, 0, 0, 15),
                    AnchorPoint = Vector2New(0, 0.5),
                    Position = UDim2New(0, 0, 0.5, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                Items["Text"]:TextBorder()

                Items["SubElements"] = Instances:Create("Frame", {
                    Parent = Items["Label"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, Items["Text"].Instance.TextBounds.X + 8, 0, 0),
                    Size = UDim2New(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["SubElements"].Instance,
                    Name = "\0",
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDimNew(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function Label:SetText(Text)
                Text = tostring(Text)

                Items["Text"].Instance.Text = Text
            end

            function Label:SetVisibility(Bool)
                Items["Label"].Instance.Visible = Bool
            end

            return Label, Items 
        end

        Components.Dropdown = function(self, Data)
            local Dropdown = {
                Flag = Data.Flag, 
                Value = { },
                Options = { },
                IsOpen = false
            }

            local Items = { } do
                Items["Dropdown"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Dropdown"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                Items["Text"]:TextBorder()

                Items["RealDropdown"] = Instances:Create("TextButton", {
                    Parent = Items["Dropdown"].Instance,
                    AutoButtonColor = false,
                    Text = "",
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(1, 0, 0, 26),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(30, 36, 31)
                })  Items["RealDropdown"]:AddToTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["RealDropdown"].Instance, CornerRadius = UDimNew(1, 0)})

                Instances:Create("UIGradient", {
                    Parent = Items["RealDropdown"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Instances:Create("UIStroke", {
                    Parent = Items["RealDropdown"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Items["Value"] = Instances:Create("TextLabel", {
                    Parent = Items["RealDropdown"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "--",
                    AnchorPoint = Vector2New(0, 0.5),
                    Size = UDim2New(1, -25, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2New(0, 8, 0.5, 0),
                    BorderSizePixel = 0,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Value"]:AddToTheme({TextColor3 = "Text"})

                Items["Value"]:TextBorder()

                Items["Icon"] = Instances:Create("ImageLabel", {
                    Parent = Items["RealDropdown"].Instance,
                    Name = "\0",
                    ImageColor3 = FromRGB(202, 243, 255),
                    ScaleType = Enum.ScaleType.Fit,
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(1, 0.5),
                    Image = "rbxassetid://113229176886493",
                    BackgroundTransparency = 1,
                    Position = UDim2New(1, -2, 0.5, 0),
                    Size = UDim2New(0, 20, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Icon"]:AddToTheme({ImageColor3 = "Accent"})

                Items["OptionHolder"] = Instances:Create("Frame", {
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    Visible = false,
                    BorderColor3 = FromRGB(12, 12, 12),
                    BorderSizePixel = 2,
                    Position = UDim2New(0, 0, 1, 8),
                    Size = UDim2New(1, 0, 0, 25),
                    ZIndex = 5,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = FromRGB(20, 24, 21)
                })  Items["OptionHolder"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["OptionHolder"].Instance, CornerRadius = UDimNew(0, 12)})

                Instances:Create("UIStroke", {
                    Parent = Items["OptionHolder"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Instances:Create("UIPadding", {
                    Parent = Items["OptionHolder"].Instance,
                    Name = "\0",
                    PaddingTop = UDimNew(0, 5),
                    PaddingBottom = UDimNew(0, 5),
                    PaddingRight = UDimNew(0, 5),
                    PaddingLeft = UDimNew(0, 8)
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["OptionHolder"].Instance,
                    Name = "\0",
                    Padding = UDimNew(0, 3),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function Dropdown:Get()
                return Dropdown.Value
            end

            local Debounce = false
            local RenderStepped  

            function Dropdown:SetOpen(Bool)
                if Debounce then 
                    return
                end

                Dropdown.IsOpen = Bool

                Debounce = true 

                if Dropdown.IsOpen then 
                    Items["OptionHolder"].Instance.Visible = true
                    Items["OptionHolder"].Instance.Parent = Library.Holder.Instance
                    Items["Icon"]:Tween(nil, {Rotation = -90})
                    
                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["OptionHolder"].Instance.Position = UDim2New(0, Items["RealDropdown"].Instance.AbsolutePosition.X, 0, Items["RealDropdown"].Instance.AbsolutePosition.Y + Items["RealDropdown"].Instance.AbsoluteSize.Y + 5)
                        Items["OptionHolder"].Instance.Size = UDim2New(0, Items["RealDropdown"].Instance.AbsoluteSize.X, 0, 0)
                    end)

                    if not Debounce then 
                        for Index, Value in Library.OpenFrames do 
                            if Value ~= Dropdown then 
                                Value:SetOpen(false)
                            end
                        end

                        Library.OpenFrames[Dropdown] = Dropdown 
                    end
                else
                    if not Debounce then 
                        if Library.OpenFrames[Dropdown] then 
                            Library.OpenFrames[Dropdown] = nil
                        end
                    end

                    if RenderStepped then 
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end

                    Items["Icon"]:Tween(nil, {Rotation = 0})
                end

                local Descendants = Items["OptionHolder"].Instance:GetDescendants()
                TableInsert(Descendants, Items["OptionHolder"].Instance)

                local NewTween

                for Index, Value in Descendants do 
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if TransparencyProperty then
                        if type(TransparencyProperty) == "table" then 
                            for _, Property in TransparencyProperty do 
                                NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                            end
                        else
                            NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                        end
                    end
                end
                
                NewTween.Tween.Completed:Connect(function()
                    Debounce = false 
                    Items["OptionHolder"].Instance.Visible = Dropdown.IsOpen
                    task.wait(0.2)
                    Items["OptionHolder"].Instance.Parent = not Dropdown.IsOpen and Library.UnusedHolder.Instance or Library.Holder.Instance
                end)
            end

            function Dropdown:SetVisibility(Bool)
                Items["Dropdown"].Instance.Visible = Bool
            end

            function Dropdown:Set(Option)
                if Data.Multi then 
                    if type(Option) ~= "table" then 
                        return
                    end

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Option do
                        local OptionData = Dropdown.Options[Value]
                        
                        if OptionData then
                            OptionData.Selected = true 
                            OptionData:Toggle("Active")
                        end
                    end

                    Items["Value"].Instance.Text = TableConcat(Option, ", ")
                else
                    if not Dropdown.Options[Option] then
                        return
                    end

                    local OptionData = Dropdown.Options[Option]

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.Selected = false 
                            Value:Toggle("Inactive")
                        else
                            Value.Selected = true 
                            Value:Toggle("Active")
                        end
                    end

                    Items["Value"].Instance.Text = Option
                end

                if Data.Callback then   
                    Library:SafeCall(Data.Callback, Dropdown.Value)
                end
            end

            function Dropdown:Add(Option)
                local OptionButton = Instances:Create("TextButton", {
                    Parent = Items["OptionHolder"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Option,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2New(1, 0, 0, 15),
                    ZIndex = 5,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  OptionButton:AddToTheme({TextColor3 = "Text"})

                local OptionData = {
                    Button = OptionButton,
                    Name = Option,
                    Selected = false
                }

                function OptionData:Toggle(Status)
                    if Status == "Active" then 
                        OptionData.Button:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionData.Button:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    else
                        OptionData.Button:ChangeItemTheme({TextColor3 = "Text"}) 
                        OptionData.Button:Tween(nil, {TextColor3 = Library.Theme.Text})
                    end
                end

                function OptionData:Set()
                    OptionData.Selected = not OptionData.Selected

                    if Data.Multi then 
                        local Index = TableFind(Dropdown.Value, OptionData.Name)

                        if Index then 
                            TableRemove(Dropdown.Value, Index)
                        else
                            TableInsert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:Toggle(Index and "Inactive" or "Active")

                        Library.Flags[Dropdown.Flag] = Dropdown.Value

                        local TextFormat = #Dropdown.Value > 0 and TableConcat(Dropdown.Value, ", ") or "--"
                        Items["Value"].Instance.Text = TextFormat
                    else
                        if OptionData.Selected then 
                            Dropdown.Value = OptionData.Name
                            Library.Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.Selected = true
                            OptionData:Toggle("Active")

                            for Index, Value in Dropdown.Options do 
                                if Value ~= OptionData then
                                    Value.Selected = false 
                                    Value:Toggle("Inactive")
                                end
                            end

                            Items["Value"].Instance.Text = OptionData.Name
                        else
                            Dropdown.Value = nil
                            Library.Flags[Dropdown.Flag] = nil

                            OptionData.Selected = false
                            OptionData:Toggle("Inactive")

                            Items["Value"].Instance.Text = "--"
                        end
                    end

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Dropdown.Value)
                    end
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if not Dropdown.Options[Option] then
                    return
                end

                Dropdown.Options[Option].Button:Clean()
                Dropdown.Options[Option] = nil
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do 
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do 
                    Dropdown:Add(Value)
                end
            end

            Items["RealDropdown"]:Connect("MouseButton1Down", function()
                Dropdown:SetOpen(not Dropdown.IsOpen)
            end)

            Items["Dropdown"]:OnHover(function()
                Items["RealDropdown"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
                Items["RealDropdown"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
            end)

            Items["Dropdown"]:OnHoverLeave(function()
                Items["RealDropdown"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Items["RealDropdown"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if not Dropdown.IsOpen then
                        return 
                    end

                    if Library:IsMouseOverFrame(Items["OptionHolder"]) then 
                        return
                    end

                    Dropdown:SetOpen(false)
                end
            end)

            for Index, Value in Data.Items do 
                Dropdown:Add(Value)
            end

            if Data.Default then 
                Dropdown:Set(Data.Default)
            end

            Library.SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return Dropdown, Items 
        end

        Components.ColorpickerTab = function(self, Data)
            if not Data.Pages then 
                return
            end

            local NewTab = { 
                Name = Data.Name,
                Active = false
            }

            local Items = { } do
                Items["Inactive"] = Instances:Create("TextButton", {
                    Parent = Data.PageHolder.Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = NewTab.Name,
                    AutoButtonColor = false,
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(20, 24, 21)
                })  Items["Inactive"]:AddToTheme({BackgroundColor3 = "Inline"})

                Items["Inactive"]:TextBorder()

                Items["PageContent"] = Instances:Create("Frame", {
                    Parent = Data.ContentHolder.Instance,
                    Name = "\0",
                    Visible = false,
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
            end

            function NewTab:Turn(Bool)
                NewTab.Active = Bool 

                if NewTab.Active then
                    Items["PageContent"].Instance.Visible = true 
                    Items["PageContent"].Instance.Parent = Data.ContentHolder.Instance 

                    Items["Inactive"]:ChangeItemTheme({BackgroundColor3 = "Background"})
                    Items["Inactive"]:Tween(nil, {BackgroundColor3 = Library.Theme.Background})
                else
                    Items["PageContent"].Instance.Visible = false
                    Items["PageContent"].Instance.Parent = Library.UnusedHolder.Instance 

                    Items["Inactive"]:ChangeItemTheme({BackgroundColor3 = "Inline"})
                    Items["Inactive"]:Tween(nil, {BackgroundColor3 = Library.Theme.Inline})
                end
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Data.Stack do 
                    Value:Turn(Value == NewTab)
                end
            end)

            if #Data.Stack == 0 then 
                NewTab:Turn(true)
            end

            TableInsert(Data.Stack, NewTab)
            return NewTab, Items 
        end

        Components.CreateSubPaletteItems = function(self, Items)
            Items["ColorpickerWindow"].Instance.Size = UDim2New(0, 171, 0, 168)

            Items["Palette"] = Instances:Create("TextButton", {
                Parent = Items["ColorpickerWindow"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(0, 0, 0),
                BorderColor3 = FromRGB(42, 49, 45),
                Text = "",
                AutoButtonColor = false,
                Position = UDim2New(0, 8, 0, 8),
                Size = UDim2New(1, -41, 1, -41),
                BorderSizePixel = 2,
                TextSize = 14,
                BackgroundColor3 = FromRGB(157, 175, 255)
            })  Items["Palette"]:AddToTheme({BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Palette"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["Saturation"] = Instances:Create("ImageLabel", {
                Parent = Items["Palette"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Image = Library:GetImage("Saturation"),
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Value"] = Instances:Create("ImageLabel", {
                Parent = Items["Palette"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 2, 1, 0),
                Image = Library:GetImage("Value"),
                BackgroundTransparency = 1,
                Position = UDim2New(0, -1, 0, 0),
                ZIndex = 3,
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["PaletteDragger"] = Instances:Create("Frame", {
                Parent = Items["Palette"].Instance,
                Name = "\0",
                Position = UDim2New(0, 8, 0, 8),
                ZIndex = 5,
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 2, 0, 2),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["PaletteDragger"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["Hue"] = Instances:Create("Frame", {
                Parent = Items["ColorpickerWindow"].Instance,
                Name = "\0",
                Active = true,
                BorderColor3 = FromRGB(42, 49, 45),
                AnchorPoint = Vector2New(1, 0),
                Position = UDim2New(1, -8, 0, 8),
                Size = UDim2New(0, 15, 1, -16),
                Selectable = true,
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Hue"]:AddToTheme({BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Hue"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["HueInline"] = Instances:Create("TextButton", {
                Parent = Items["Hue"].Instance,
                Text = "",
                AutoButtonColor = false,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIGradient", {
                Parent = Items["HueInline"].Instance,
                Name = "\0",
                Rotation = 90,
                Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 0, 0)), RGBSequenceKeypoint(0.17, FromRGB(255, 255, 0)), RGBSequenceKeypoint(0.33, FromRGB(0, 255, 0)), RGBSequenceKeypoint(0.5, FromRGB(0, 255, 255)), RGBSequenceKeypoint(0.67, FromRGB(0, 0, 255)), RGBSequenceKeypoint(0.83, FromRGB(255, 0, 255)), RGBSequenceKeypoint(1, FromRGB(255, 0, 0))}
            })

            Items["HueDragger"] = Instances:Create("Frame", {
                Parent = Items["Hue"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["HueDragger"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["Alpha"] = Instances:Create("TextButton", {
                Parent = Items["ColorpickerWindow"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(0, 0, 0),
                BorderColor3 = FromRGB(42, 49, 45),
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2New(0, 1),
                Position = UDim2New(0, 8, 1, -8),
                Size = UDim2New(1, -41, 0, 15),
                BorderSizePixel = 2,
                TextSize = 14,
                BackgroundColor3 = FromRGB(157, 175, 255)
            })  Items["Alpha"]:AddToTheme({BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Alpha"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["Checkers"] = Instances:Create("ImageLabel", {
                Parent = Items["Alpha"].Instance,
                Name = "\0",
                ScaleType = Enum.ScaleType.Tile,
                BorderColor3 = FromRGB(0, 0, 0),
                TileSize = UDim2New(0, 6, 0, 6),
                Image = Library:GetImage("Checkers"),
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  

            Instances:Create("UIGradient", {
                Parent = Items["Checkers"].Instance,
                Name = "\0",
                Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(0.37, 0.5), NumSequenceKeypoint(1, 0)}
            })

            Items["AlphaDragger"] = Instances:Create("Frame", {
                Parent = Items["Alpha"].Instance,
                Name = "\0",
                ZIndex = 5,
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 1, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["AlphaDragger"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})
        end

        Components.Colorpicker = function(self, Data) -- poetry warning (╯°□°)╯
            local Colorpicker = {
                IsOpen = false,

                Hue = 0,
                Saturation = 0,
                Value = 0,
                Alpha = 0,

                Color = FromRGB(255, 255, 255),
                HexValue = "#ffffff",

                Pages = Data.Pages and { } or nil,
                Flag = Data.Flag,
            }

            local UpdateSync

            local Items = { } do
                Items["ColorpickerButton"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2New(0, -123, 0, 0),
                    Size = UDim2New(0, 15, 0, 15),
                    BorderSizePixel = 2,
                    TextSize = 14,
                    BackgroundColor3 = FromRGB(157, 175, 255)
                })  Items["ColorpickerButton"]:AddToTheme({BorderColor3 = "Border"})

                Instances:Create("UIStroke", {
                    Parent = Items["ColorpickerButton"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Items["ColorpickerButtonInline"] = Instances:Create("Frame", {
                    Parent = Items["ColorpickerButton"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 1, 0, 1),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(157, 175, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["ColorpickerButtonInline"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Items["ColorpickerWindow"] = Instances:Create("TextButton", {
                    Parent = Library.UnusedHolder.Instance,
                    Text = "",
                    AutoButtonColor = false,
                    Name = "\0",
                    Position = UDim2New(0, 12, 0, 12),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(0, 266, 0, 258),
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(14, 17, 15)
                })  Items["ColorpickerWindow"]:AddToTheme({BorderColor3 = "Border", BackgroundColor3 = "Background"})

                Instances:Create("UIStroke", {
                    Parent = Items["ColorpickerWindow"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                if Data.Pages then 
                    Items["Pages"] = Instances:Create("Frame", {
                        Parent = Items["ColorpickerWindow"].Instance,
                        Name = "\0",
                        BackgroundTransparency = 1,
                        BorderColor3 = FromRGB(0, 0, 0),
                        Size = UDim2New(1, 0, 0, 20),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })

                    Instances:Create("UIListLayout", {
                        Parent = Items["Pages"].Instance,
                        Name = "\0",
                        FillDirection = Enum.FillDirection.Horizontal,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        HorizontalFlex = Enum.UIFlexAlignment.Fill
                    })

                    Items["Content"] = Instances:Create("Frame", {
                        Parent = Items["ColorpickerWindow"].Instance,
                        Name = "\0",
                        BackgroundTransparency = 1,
                        Position = UDim2New(0, 0, 0, 25),
                        BorderColor3 = FromRGB(0, 0, 0),
                        Size = UDim2New(1, 0, 1, -25),
                        BorderSizePixel = 0,
                        BackgroundColor3 = FromRGB(255, 255, 255)
                    })
                else
                    Components:CreateSubPaletteItems(Items)
                end
            end

            local ColorTab, ColorTabItems = Components:ColorpickerTab({
                ContentHolder = Items["Content"],
                Pages = Colorpicker.Pages,
                PageHolder = Items["Pages"],
                Stack = Colorpicker.Pages,
                Name = "Color"
            })

            local AnimationsTab, AnimationsTabItems = Components:ColorpickerTab({
                ContentHolder = Items["Content"],
                Pages = Colorpicker.Pages,
                PageHolder = Items["Pages"],
                Stack = Colorpicker.Pages,
                Name = "Animations"
            })

            local OtherTab, OtherTabItems = Components:ColorpickerTab({
                ContentHolder = Items["Content"],
                Pages = Colorpicker.Pages,
                PageHolder = Items["Pages"],
                Stack = Colorpicker.Pages,
                Name = "Other"
            })

            local OldColor = Colorpicker.Color
            local OldAlpha = Colorpicker.Alpha
            local CurrentAnimation

            local AnimationsDropdown, AnimationsDropdownItems
            local KeyframeOneLabel, KeyframeOneLabelItems
            local KeyframeTwoLabel, KeyframeTwoLabelItems

            local KeyframeOneColorpicker, KeyframeOneColorpickerItems
            local KeyframeTwoColorpicker, KeyframeTwoColorpickerItems

            local AnimationSpeedSlider, AnimationSpeedSliderItems

            if ColorTab then
                Items["Palette"] = Instances:Create("TextButton", {
                    Parent = ColorTabItems["PageContent"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(42, 49, 45),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2New(0, 8, 0, 8),
                    Size = UDim2New(1, -46, 1, -46),
                    BorderSizePixel = 2,
                    TextSize = 14,
                    BackgroundColor3 = FromRGB(157, 175, 255)
                })  Items["Palette"]:AddToTheme({BorderColor3 = "Outline"})

                Instances:Create("UIStroke", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Items["Saturation"] = Instances:Create("ImageLabel", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Image = Library:GetImage("Saturation"),
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Value"] = Instances:Create("ImageLabel", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 2, 1, 0),
                    Image = Library:GetImage("Value"),
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, -1, 0, 0),
                    ZIndex = 3,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["PaletteDragger"] = Instances:Create("Frame", {
                    Parent = Items["Palette"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 8, 0, 8),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 2, 0, 2),
                    BorderSizePixel = 0,
                    ZIndex = 5,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIStroke", {
                    Parent = Items["PaletteDragger"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Items["Hue"] = Instances:Create("Frame", {
                    Parent = ColorTabItems["PageContent"].Instance,
                    Name = "\0",
                    Active = true,
                    BorderColor3 = FromRGB(42, 49, 45),
                    AnchorPoint = Vector2New(1, 0),
                    Position = UDim2New(1, -8, 0, 8),
                    Size = UDim2New(0, 20, 1, -16),
                    Selectable = true,
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Hue"]:AddToTheme({BorderColor3 = "Outline"})

                Instances:Create("UIStroke", {
                    Parent = Items["Hue"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Items["HueInline"] = Instances:Create("TextButton", {
                    Parent = Items["Hue"].Instance,
                    AutoButtonColor = false,
                    Text = "",
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIGradient", {
                    Parent = Items["HueInline"].Instance,
                    Name = "\0",
                    Rotation = 90,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 0, 0)), RGBSequenceKeypoint(0.17, FromRGB(255, 255, 0)), RGBSequenceKeypoint(0.33, FromRGB(0, 255, 0)), RGBSequenceKeypoint(0.5, FromRGB(0, 255, 255)), RGBSequenceKeypoint(0.67, FromRGB(0, 0, 255)), RGBSequenceKeypoint(0.83, FromRGB(255, 0, 255)), RGBSequenceKeypoint(1, FromRGB(255, 0, 0))}
                })

                Items["HueDragger"] = Instances:Create("Frame", {
                    Parent = Items["Hue"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIStroke", {
                    Parent = Items["HueDragger"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Items["Alpha"] = Instances:Create("TextButton", {
                    Parent = ColorTabItems["PageContent"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(42, 49, 45),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 8, 1, -8),
                    Size = UDim2New(1, -46, 0, 20),
                    BorderSizePixel = 2,
                    TextSize = 14,
                    BackgroundColor3 = FromRGB(157, 175, 255)
                })  Items["Alpha"]:AddToTheme({BorderColor3 = "Outline"})

                Instances:Create("UIStroke", {
                    Parent = Items["Alpha"].Instance,   
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Items["Checkers"] = Instances:Create("ImageLabel", {
                    Parent = Items["Alpha"].Instance,
                    Name = "\0",
                    ScaleType = Enum.ScaleType.Tile,
                    BorderColor3 = FromRGB(0, 0, 0),
                    TileSize = UDim2New(0, 6, 0, 6),
                    Image = Library:GetImage("Checkers"),
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  

                Instances:Create("UIGradient", {
                    Parent = Items["Checkers"].Instance,
                    Name = "\0",
                    Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(0.37, 0.5), NumSequenceKeypoint(1, 0)}
                })

                Items["AlphaDragger"] = Instances:Create("Frame", {
                    Parent = Items["Alpha"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(0, 1, 1, 0),
                    ZIndex = 5,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Instances:Create("UIStroke", {
                    Parent = Items["AlphaDragger"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})
            end

            if AnimationsTab then
                AnimationsDropdown, AnimationsDropdownItems = Components:Dropdown({
                    Parent = AnimationsTabItems["PageContent"],
                    Name = "Animations",
                    Items = {"Rainbow", "Fade", "Fade alpha", "Linear"},
                    Default = nil,
                    Flag = Colorpicker.Flag.."Animation",
                    Multi = false,
                    Debounce = Colorpicker,
                    Callback = function(Value)
                        CurrentAnimation = Value
                        if Value == "Rainbow" then 
                            if KeyframeOneLabel and KeyframeTwoLabel and AnimationSpeedSlider then
                                KeyframeOneLabel:SetVisibility(false)
                                KeyframeTwoLabel:SetVisibility(false)

                                AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 45)
                            end

                            OldColor = Colorpicker.Color

                            Library:Thread(function()
                                while task.wait() do 
                                    local RainbowHue = MathAbs(MathSin(tick() * (AnimationSpeedSlider.Value / 25)))
                                    local Color = FromHSV(RainbowHue, 1, 1)

                                    Colorpicker:Set(Color, Colorpicker.Alpha)
                                    UpdateSync(true)

                                    if CurrentAnimation ~= "Rainbow" then
                                        Colorpicker:Set(OldColor, Colorpicker.Alpha)
                                        break
                                    end
                                end
                            end)
                        elseif Value == "Fade" then 
                            if KeyframeOneLabel and KeyframeTwoLabel and AnimationSpeedSlider then
                                KeyframeOneLabel:SetVisibility(true)
                                KeyframeTwoLabel:SetVisibility(false)

                                AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 65)

                                OldColor = Colorpicker.Color
                                
                                Library:Thread(function()
                                    while task.wait() do 
                                        local Speed = MathAbs(MathSin(tick() * (AnimationSpeedSlider.Value / 25)))
                                        Colorpicker:Set(KeyframeOneColorpicker.Color:Lerp(FromRGB(0, 0, 0), Speed), Colorpicker.Alpha)
                                        UpdateSync(true)

                                        if CurrentAnimation ~= "Fade" then
                                            Colorpicker:Set(OldColor, Colorpicker.Alpha)
                                            break
                                        end
                                    end
                                end)
                            end
                        elseif Value == "Fade alpha" then
                            if KeyframeOneLabel and KeyframeTwoLabel then
                                KeyframeOneLabel:SetVisibility(false)
                                KeyframeTwoLabel:SetVisibility(false)

                                AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 45)

                                OldColor = Colorpicker.Alpha
                                
                                Library:Thread(function()
                                    while task.wait() do 
                                        local AlphaValue = MathAbs(MathSin(tick() * (AnimationSpeedSlider.Value / 25)))
                                        Colorpicker:Set(Colorpicker.Color, AlphaValue)
                                        UpdateSync(true)

                                        if CurrentAnimation ~= "Fade alpha" then
                                            Colorpicker:Set(Colorpicker.Color, OldAlpha)
                                            break
                                        end
                                    end
                                end)
                            end
                        elseif Value == "Linear" then
                            if KeyframeOneLabel and KeyframeTwoLabel then
                                KeyframeOneLabel:SetVisibility(true)
                                KeyframeTwoLabel:SetVisibility(true)

                                AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 85)

                                OldColor = Colorpicker.Color
                                
                                Library:Thread(function()
                                    while task.wait() do 
                                        local Speed = MathAbs(MathSin(tick() * (AnimationSpeedSlider.Value / 25)))
                                        Colorpicker:Set(KeyframeOneColorpicker.Color:Lerp(KeyframeTwoColorpicker.Color, Speed), Colorpicker.Alpha)
                                        UpdateSync(true)

                                        if CurrentAnimation ~= "Linear" then
                                            Colorpicker:Set(OldColor, Colorpicker.Alpha)
                                            break
                                        end
                                    end
                                end)
                            end
                        end
                    end
                })

                AnimationsDropdownItems["Dropdown"].Instance.Position = UDim2New(0, 8, 0, 0)
                AnimationsDropdownItems["Dropdown"].Instance.Size = UDim2New(1, -16, 0, 40)

                KeyframeOneLabel, KeyframeOneLabelItems = Components:Label({
                    Parent = AnimationsTabItems["PageContent"],
                    Name = "Keyframe 1",
                })

                KeyframeOneLabelItems["Label"].Instance.Position = UDim2New(0, 8, 0, 45)
                KeyframeOneLabelItems["Label"].Instance.Size = UDim2New(1, -16, 0, 20)

                KeyframeTwoLabel, KeyframeTwoLabelItems = Components:Label({
                    Parent = AnimationsTabItems["PageContent"],
                    Name = "Keyframe 2",
                })

                KeyframeTwoLabelItems["Label"].Instance.Position = UDim2New(0, 8, 0, 65)
                KeyframeTwoLabelItems["Label"].Instance.Size = UDim2New(1, -16, 0, 20)

                KeyframeOneColorpicker, KeyframeOneColorpickerItems = Components:Colorpicker({
                    Parent = KeyframeOneLabelItems["SubElements"],
                    Alpha = 0,
                    Pages = false,
                    Default = Color3.fromRGB(255, 255, 255),
                    Flag = Colorpicker.Flag.."Animation".."Keyframe1",
                    Debounce = Colorpicker,
                })

                KeyframeTwoColorpicker, KeyframeTwoColorpickerItems = Components:Colorpicker({
                    Parent = KeyframeTwoLabelItems["SubElements"],
                    Alpha = 0,
                    Pages = false,
                    Default = Color3.fromRGB(0, 0, 0),
                    Debounce = Colorpicker,
                    Flag = Colorpicker.Flag.."Animation".."Keyframe2",
                })

                AnimationSpeedSlider, AnimationSpeedSliderItems = Components:Slider({
                    Parent = AnimationsTabItems["PageContent"],
                    Name = "Speed",
                    Flag = Colorpicker.Flag .. "AnimationSpeed",
                    Min = 0,
                    Max = 100,
                    Decimals = 0.1,
                    Default = 20,
                    Suffix = "%",
                })

                AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 85)
                AnimationSpeedSliderItems["Slider"].Instance.Size = UDim2New(1, -16, 0, 28)
            end

            local IsSyncToggled

            if OtherTab then
                Items["CurrentColor"] = Instances:Create("Frame", {
                    Parent = OtherTabItems["PageContent"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 8, 0, 8),
                    BorderColor3 = FromRGB(42, 49, 45),
                    Size = UDim2New(1, -16, 0, 50),
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(157, 175, 255)
                })  Items["CurrentColor"]:AddToTheme({BorderColor3 = "Outline"})

                Instances:Create("UIStroke", {
                    Parent = Items["CurrentColor"].Instance,
                    Name = "\0",
                    Color = FromRGB(12, 12, 12),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Border"})

                Instances:Create("UIGradient", {
                    Parent = Items["CurrentColor"].Instance,
                    Name = "\0",
                    Rotation = 82,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(154, 154, 154))}
                })

                Items["RGBColor"] = Instances:Create("TextLabel", {
                    Parent = OtherTabItems["PageContent"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "RGB:",
                    Size = UDim2New(1, -16, 0, 15),
                    Position = UDim2New(0, 8, 0, 65),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    RichText = true,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["HEXColor"] = Instances:Create("TextLabel", {
                    Parent = OtherTabItems["PageContent"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "HEX:",
                    Size = UDim2New(1, -16, 0, 15),
                    Position = UDim2New(0, 8, 0, 85),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    RichText = true,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["HSVColor"] = Instances:Create("TextLabel", {
                    Parent = OtherTabItems["PageContent"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "HSV:",
                    Size = UDim2New(1, -16, 0, 15),
                    Position = UDim2New(0, 8, 0, 105),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    RichText = true,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                local CopyNPasteButton, CopyNPasteButtonItems = Components:Button({
                    Parent = OtherTabItems["PageContent"],
                })

                CopyNPasteButtonItems["Button"].Instance.Position = UDim2New(0, 8, 0, 145)
                CopyNPasteButtonItems["Button"].Instance.Size = UDim2New(1, -16, 0, 20)

                CopyNPasteButton:Add("Copy", function()
                    Library.CopiedColor = Colorpicker.Color
                end)

                CopyNPasteButton:Add("Paste", function()
                    if Library.CopiedColor then
                        Colorpicker:Set(Library.CopiedColor)
                    end
                end)

                local Stash = { }

                IsSyncToggled = false

                local SyncColorpickersToggle, SyncColorpickerToggleItems = Components:Toggle({
                    Parent = OtherTabItems["PageContent"],
                    Flag = "SyncColorpickers"..Colorpicker.Flag,
                    Name = "Sync colorpickers",
                    Default = false,
                    Callback = function(Value)
                        IsSyncToggled = Value
                        if Value then 
                            for Index, Value in Library.Colorpickers do 
                                Stash[Value] = Value.Color
                                Value:Set(Colorpicker.Color)
                            end
                        else
                            for Index, Value in Library.Colorpickers do 
                                if Stash[Value] then
                                    Value:Set(Stash[Value])
                                end
                            end
                        end
                    end
                })

                SyncColorpickerToggleItems["Toggle"].Instance.Position = UDim2New(0, 8, 0, 125)
                SyncColorpickerToggleItems["Toggle"].Instance.Size = UDim2New(1, -16, 0, 12)
            end

            local Debounce = false
            local RenderStepped  

            function Colorpicker:SetOpen(Bool)
                if Debounce then 
                    return
                end

                Colorpicker.IsOpen = Bool

                Debounce = true 

                if Colorpicker.IsOpen then 
                    Items["ColorpickerWindow"].Instance.Visible = true
                    Items["ColorpickerWindow"].Instance.Parent = Library.Holder.Instance
                    
                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["ColorpickerWindow"].Instance.Position = UDim2New(0, Items["ColorpickerButton"].Instance.AbsolutePosition.X, 0, Items["ColorpickerButton"].Instance.AbsolutePosition.Y + Items["ColorpickerButton"].Instance.AbsoluteSize.Y + 5)
                    end)

                    if not Data.Debounce then
                        for Index, Value in Library.OpenFrames do 
                            if Value ~= Colorpicker and Value ~= AnimationsDropdownItems then 
                                Value:SetOpen(false)
                            end
                        end

                        Library.OpenFrames[Colorpicker] = Colorpicker 
                    end
                else
                    if not Data.Debounce then 
                        if Library.OpenFrames[Colorpicker] then 
                            Library.OpenFrames[Colorpicker] = nil
                        end
                    end

                    if RenderStepped then 
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = Items["ColorpickerWindow"].Instance:GetDescendants()
                TableInsert(Descendants, Items["ColorpickerWindow"].Instance)

                local NewTween

                for Index, Value in Descendants do 
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if TransparencyProperty then
                        if type(TransparencyProperty) == "table" then 
                            for _, Property in TransparencyProperty do 
                                NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                            end
                        else
                            NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                        end
                    end
                end
                
                NewTween.Tween.Completed:Connect(function()
                    Debounce = false 
                    Items["ColorpickerWindow"].Instance.Visible = Colorpicker.IsOpen
                    task.wait(0.2)
                    Items["ColorpickerWindow"].Instance.Parent = not Colorpicker.IsOpen and Library.UnusedHolder.Instance or Library.Holder.Instance
                end)
            end

            UpdateSync = function(Bool)
                if IsSyncToggled and Bool then 
                    for Index, Value in Library.Colorpickers do 
                        if Value ~= Colorpicker and not StringFind(Value.Flag, "Theme") then
                            Value:Set(Colorpicker.Color)
                        end
                    end
                end
            end

            function Colorpicker:Update(IsFromAlpha, UpdateSyncc)
                local Hue, Saturation, Value = Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value
                Colorpicker.Color = FromHSV(Hue, Saturation, Value)
                Colorpicker.HexValue = Colorpicker.Color:ToHex()

                Library.Flags[Colorpicker.Flag] = {
                    Alpha = Colorpicker.Alpha,
                    Color = Colorpicker.HexValue
                }

                Items["ColorpickerButton"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})
                Items["ColorpickerButtonInline"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})

                UpdateSync(UpdateSyncc)

                if OtherTab then
                    Items["CurrentColor"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})

                    local Red = MathFloor(Colorpicker.Color.R * 255)
                    local Green = MathFloor(Colorpicker.Color.G * 255)
                    local Blue = MathFloor(Colorpicker.Color.B * 255)
                    local RedGreenBlue = tostring(Red) .. ", " .. tostring(Green) .. ", " .. tostring(Blue)

                    local FloorHue, FloorSat, FloorVal = nil, nil, nil

                    Items["RGBColor"].Instance.Text = "RGB: "..RedGreenBlue
                    Items["HSVColor"].Instance.Text = "HSV: %1, %1, %1"
                    Items["HEXColor"].Instance.Text = "HEX: " .. "#" .. Colorpicker.HexValue
                end

                Items["Palette"]:Tween(nil, {BackgroundColor3 = FromHSV(Hue, 1, 1)})

                if not IsFromAlpha then 
                    Items["Alpha"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})
                end

                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
                end
            end

            function Colorpicker:Set(Color, Alpha)
                if type(Color) == "table" then
                    Color = FromRGB(Color[1], Color[2], Color[3])
                    Alpha = Color[4]
                elseif type(Color) == "string" then
                    Color = FromHex(Color)
                end 

                Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
                Colorpicker.Alpha = Alpha or 0  

                local PaletteValueX = MathClamp(1 - Colorpicker.Saturation, 0, 0.99)
                local PaletteValueY = MathClamp(1 - Colorpicker.Value, 0, 0.99)

                local AlphaPositionX = MathClamp(Colorpicker.Alpha, 0, 0.995)
                    
                local HuePositionY = MathClamp(Colorpicker.Hue, 0, 0.995)

                Items["PaletteDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(PaletteValueX, 0, PaletteValueY, 0)})
                Items["HueDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(0, 0, HuePositionY, 0)})
                Items["AlphaDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(AlphaPositionX, 0, 0, 0)})
                Colorpicker:Update(true, true)
            end

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
                Colorpicker:SetOpen(not Colorpicker.IsOpen)
            end)

            local SlidingPalette = false
            local PaletteChanged
            
            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then
                    return
                end

                local ValueX = MathClamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = MathClamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Saturation = ValueX
                Colorpicker.Value = ValueY

                local SlideX = MathClamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 0.99)
                local SlideY = MathClamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 0.99)

                Items["PaletteDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, SlideY, 0)})
                Colorpicker:Update(false, true)
            end
            
            local SlidingHue = false
            local HueChanged

            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then
                    return
                end
                
                local ValueY = MathClamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Hue = ValueY

                local SlideY = MathClamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 0.995)

                Items["HueDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(0, 0, SlideY, 0)})
                Colorpicker:Update(false, true)
            end

            local SlidingAlpha = false 
            local AlphaChanged

            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then
                    return
                end

                local ValueX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 1)

                Colorpicker.Alpha = ValueX

                local SlideX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 0.995)

                Items["AlphaDragger"]:Tween(TweenInfo.new(Library.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, 0, 0)})
                Colorpicker:Update(true, true)
            end

            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingPalette = true 

                    Colorpicker:SlidePalette(Input)

                    if PaletteChanged then
                        return
                    end

                    PaletteChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false

                            PaletteChanged:Disconnect()
                            PaletteChanged = nil
                        end
                    end)
                end
            end)

            Items["HueInline"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingHue = true 

                    Colorpicker:SlideHue(Input)

                    if HueChanged then
                        return
                    end

                    HueChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false

                            HueChanged:Disconnect()
                            HueChanged = nil
                        end
                    end)
                end
            end)

            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingAlpha = true 

                    Colorpicker:SlideAlpha(Input)

                    if AlphaChanged then
                        return
                    end

                    AlphaChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false

                            AlphaChanged:Disconnect()
                            AlphaChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if SlidingPalette then 
                        Colorpicker:SlidePalette(Input)
                    end

                    if SlidingHue then
                        Colorpicker:SlideHue(Input)
                    end

                    if SlidingAlpha then
                        Colorpicker:SlideAlpha(Input)
                    end
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if not Colorpicker.IsOpen then
                        return
                    end

                    if Library:IsMouseOverFrame(Items["ColorpickerWindow"]) then
                        return
                    end

                    if KeyframeOneLabel and KeyframeTwoLabel then
                        if Library:IsMouseOverFrame(KeyframeOneColorpickerItems["ColorpickerWindow"]) then
                            return
                        end

                        if Library:IsMouseOverFrame(KeyframeTwoColorpickerItems["ColorpickerWindow"]) then
                            return
                        end
                    end

                    Colorpicker:SetOpen(false)
                end
            end)

            if Data.Default then
                Colorpicker:Set(Data.Default, Data.Alpha)
                OldColor = Colorpicker.Color
            end

            Library.Colorpickers[Colorpicker] = Colorpicker

            Library.SetFlags[Colorpicker.Flag] = function(Value, Alpha)
                Colorpicker:Set(Value, Alpha)
            end

            return Colorpicker, Items
        end

        Components.Keybind = function(self, Data)
            local Keybind = { 
                IsOpen = false,

                Key = "",
                Value = "",

                Flag = Data.Flag,

                Mode = "",

                Toggled = false,

                Picking = false
            }

            local KeylistItem

            if Library.KeyList then
                KeylistItem = Library.KeyList:Add("", "", "")
            end

            local Items = { } do
                Items["KeyButton"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    TextTransparency = 0.4000000059604645,
                    Text = "MB2",
                    AutoButtonColor = false,
                    Size = UDim2New(0, 0, 1, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BorderColor3 = FromRGB(0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["KeyButton"]:AddToTheme({TextColor3 = "Text"})
                
                Items["KeyButton"]:TextBorder()
                
                Items["KeybindWindow"] = Instances:Create("Frame", {
                    Parent = Library.UnusedHolder.Instance,
                    Name = "\0",
                    Position = UDim2New(0.007692307699471712, 0, 0.35323384404182434, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(0, 70, 0, 90),
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(14, 17, 15)
                })  Items["KeybindWindow"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["KeybindWindow"].Instance, CornerRadius = UDimNew(0, 14)})

                Items["Toggle"] = Instances:Create("TextButton", {
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "Toggle",
                    AutoButtonColor = false,
                    Position = UDim2New(0, 8, 0, 8),
                    Size = UDim2New(1, -16, 0, 20),
                    BorderSizePixel = 0,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(202, 243, 255)
                })  Items["Toggle"]:AddToTheme({BackgroundColor3 = "Accent", TextColor3 = "Text"})

                Items["Toggle"]:TextBorder()

                Instances:Create("UIStroke", {
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Items["Hold"] = Instances:Create("TextButton", {
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "Hold",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 8, 0, 38),
                    Size = UDim2New(1, -16, 0, 20),
                    BorderSizePixel = 0,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(202, 243, 255)
                })  Items["Hold"]:AddToTheme({BackgroundColor3 = "Accent", TextColor3 = "Text"})

                Items["Hold"]:TextBorder()

                Items["Always"] = Instances:Create("TextButton", {
                    Parent = Items["KeybindWindow"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "Always",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 8, 0, 68),
                    Size = UDim2New(1, -16, 0, 20),
                    BorderSizePixel = 0,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(202, 243, 255)
                })  Items["Always"]:AddToTheme({BackgroundColor3 = "Accent", TextColor3 = "Text"})  

                Items["Always"]:TextBorder()
            end

            local Modes = {
                ["Toggle"] = Items["Toggle"],
                ["Hold"] = Items["Hold"],
                ["Always"] = Items["Always"]
            }

            local Update = function()
                if KeylistItem then
                    KeylistItem:SetText(Keybind.Value, Data.Name, Keybind.Mode)
                    KeylistItem:SetStatus(Keybind.Toggled)
                end
            end

            function Keybind:Get()
                return Keybind.Key, Keybind.Mode, Keybind.Toggled
            end

            function Keybind:Set(Key)
                if StringFind(tostring(Key), "Enum") then 
                    Keybind.Key = tostring(Key)

                    Key = Key.Name == "Backspace" and "None" or Key.Name

                    local KeyString = Keys[Keybind.Key] or StringGSub(Key, "Enum.", "") or "None"
                    local TextToDisplay = StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay

                    Library.Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }

                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif type(Key) == "table" then
                    local RealKey = Key.Key == "Backspace" and "None" or Key.Key
                    Keybind.Key = tostring(Key.Key)

                    if Key.Mode then
                        Keybind.Mode = Key.Mode
                        Keybind:SetMode(Key.Mode)
                    else
                        Keybind.Mode = "Toggle"
                        Keybind:SetMode("Toggle")
                    end

                    local KeyString = Keys[Keybind.Key] or StringGSub(tostring(RealKey), "Enum.", "") or RealKey
                    local TextToDisplay = KeyString and StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"

                    TextToDisplay = StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "")

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay

                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif TableFind({"Toggle", "Hold", "Always"}, Key) then
                    Keybind.Mode = Key
                    Keybind:SetMode(Keybind.Mode)

                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                end

                Keybind.Picking = false
            end

            local Debounce = false
            local RenderStepped  

            function Keybind:SetOpen(Bool)
                if Debounce then 
                    return
                end

                Keybind.IsOpen = Bool

                Debounce = true 

                if Keybind.IsOpen then 
                    Items["KeybindWindow"].Instance.Visible = true
                    Items["KeybindWindow"].Instance.Parent = Library.Holder.Instance
                    
                    RenderStepped = RunService.RenderStepped:Connect(function()
                        Items["KeybindWindow"].Instance.Position = UDim2New(0, Items["KeyButton"].Instance.AbsolutePosition.X, 0, Items["KeyButton"].Instance.AbsolutePosition.Y + Items["KeyButton"].Instance.AbsoluteSize.Y + 5)
                    end)

                    if not Debounce then 
                        for Index, Value in Library.OpenFrames do 
                            if Value ~= Keybind then 
                                Value:SetOpen(false)
                            end
                        end

                        Library.OpenFrames[Keybind] = Keybind 
                    end
                else
                    if not Debounce then 
                        if Library.OpenFrames[Keybind] then 
                            Library.OpenFrames[Keybind] = nil
                        end
                    end

                    if RenderStepped then 
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = Items["KeybindWindow"].Instance:GetDescendants()
                TableInsert(Descendants, Items["KeybindWindow"].Instance)

                local NewTween

                for Index, Value in Descendants do 
                    local TransparencyProperty = Tween:GetProperty(Value)

                    if TransparencyProperty then
                        if type(TransparencyProperty) == "table" then 
                            for _, Property in TransparencyProperty do 
                                NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                            end
                        else
                            NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                        end
                    end
                end
                
                NewTween.Tween.Completed:Connect(function()
                    Debounce = false 
                    Items["KeybindWindow"].Instance.Visible = Keybind.IsOpen
                    task.wait(0.2)
                    Items["KeybindWindow"].Instance.Parent = not Keybind.IsOpen and Library.UnusedHolder.Instance or Library.Holder.Instance
                end)
            end

            function Keybind:SetMode(Mode)
                for Index, Value in Modes do 
                    if Index == Mode then
                        Value:Tween(nil, {BackgroundTransparency = 0})
                    else
                        Value:Tween(nil, {BackgroundTransparency = 1})
                    end
                end

                Library.Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end

            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then 
                    Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then 
                    Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always" then 
                    Keybind.Toggled = true
                end

                Library.Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end

            Items["KeyButton"]:Connect("MouseButton1Click", function()
                Keybind.Picking = true 

                Items["KeyButton"].Instance.Text = "."
                Library:Thread(function()
                    local Count = 1

                    while true do 
                        if not Keybind.Picking then 
                            break
                        end

                        if Count == 4 then
                            Count = 1
                        end

                        Items["KeyButton"].Instance.Text = Count == 1 and "." or Count == 2 and ".." or Count == 3 and "..."
                        Count = Count + 1
                        task.wait(0.5)
                    end
                end)

                local InputBegan
                InputBegan = UserInputService.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then 
                        Keybind:Set(Input.KeyCode)
                    else
                        Keybind:Set(Input.UserInputType)
                    end

                    InputBegan:Disconnect()
                    InputBegan = nil
                end)
            end)

            Items["KeyButton"]:Connect("MouseButton2Down", function()
                Keybind:SetOpen(not Keybind.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Keybind.Value == "None" then
                    return
                end

                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Toggle" then 
                        Keybind:Press()
                    elseif Keybind.Mode == "Hold" then 
                        Keybind:Press(true)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Toggle" then 
                        Keybind:Press()
                    elseif Keybind.Mode == "Hold" then 
                        Keybind:Press(true)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                end

                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if not Keybind.IsOpen then
                        return
                    end

                    if Library:IsMouseOverFrame(Items["KeybindWindow"]) then
                        return
                    end

                    Keybind:SetOpen(false)
                end
            end)

            Library:Connect(UserInputService.InputEnded, function(Input)
                if Keybind.Value == "None" then
                    return
                end

                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Hold" then 
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Hold" then 
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                end
            end)

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Keybind.Mode = "Toggle"
                Keybind:SetMode("Toggle")
            end)

            Items["Hold"]:Connect("MouseButton1Down", function()
                Keybind.Mode = "Hold"
                Keybind:SetMode("Hold")
            end)

            Items["Always"]:Connect("MouseButton1Down", function()
                Keybind.Mode = "Always"
                Keybind:SetMode("Always")
            end)

            if Data.Default then
                Keybind:Set({Key = Data.Default, Mode = Data.Mode or "Toggle"})
            end

            Library.SetFlags[Keybind.Flag] = function(Value)
                Keybind:Set(Value)
            end

            return Keybind, Items 
        end

        Components.Textbox = function(self, Data)
            local Textbox = {
                Flag = Data.Flag,
                Value = ""
            }

            local Items = { } do
                Items["Textbox"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Textbox"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                Items["Text"]:TextBorder()

                Items["Background"] = Instances:Create("Frame", {
                    Parent = Items["Textbox"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(1, 0, 0, 26),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(30, 36, 31)
                })  Items["Background"]:AddToTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["Background"].Instance, CornerRadius = UDimNew(1, 0)})

                Instances:Create("UIGradient", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Instances:Create("UIStroke", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Items["Input"] = Instances:Create("TextBox", {
                    Parent = Items["Background"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    PlaceholderColor3 = FromRGB(185, 185, 185),
                    PlaceholderText = Data.Placeholder,
                    TextSize = 13,
                    Size = UDim2New(1, 0, 1, 0),
                    ClipsDescendants = true,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    TextColor3 = FromRGB(235, 235, 235),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2New(0, 0, 0, 0),
                    ClearTextOnFocus = false,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Input"]:AddToTheme({TextColor3 = "Text", PlaceholderColor3 = "Placeholder Text"})

                Items["Input"]:TextBorder()

                Instances:Create("UIPadding", {
                    Parent = Items["Input"].Instance,
                    Name = "\0",
                    PaddingLeft = UDimNew(0, 8),
                    PaddingRight = UDimNew(0, 8)
                })
            end

            function Textbox:Get()
                return Textbox.Value
            end

            function Textbox:SetVisibility(Bool)
                Items["Textbox"].Instance.Visible = Bool
            end

            function Textbox:Set(Value)
                if Data.Numeric then
                    if (not tonumber(Value)) and StringLen(tostring(Value)) > 0 then
                        Value = Textbox.Value
                    end
                end

                Textbox.Value = Value
                Items["Input"].Instance.Text = Value
                Library.Flags[Textbox.Flag] = Value

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Value)
                end
            end
            
            if Data.Finished then 
                Items["Input"]:Connect("FocusLost", function(PressedEnterQuestionMark)
                    if PressedEnterQuestionMark then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            else
                Items["Input"].Instance:GetPropertyChangedSignal("Text"):Connect(function()
                    Textbox:Set(Items["Input"].Instance.Text)
                end)
            end

            if Data.Default then
                Textbox:Set(Data.Default)
            end

            Library.SetFlags[Textbox.Flag] = function(Value)
                Textbox:Set(Value)
            end

            return Textbox, Items
        end

        Components.Searchbox = function(self, Data) -- just pasted the entire dropdown fucntion with different instances, i cant be asked to make a whole new functionality
            local Dropdown = {
                Flag = Data.Flag, 
                Value = { },
                Options = { },
                IsOpen = false
            }

            local Items = { } do
                Items["Listbox"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Size = UDim2New(1, 0, 0, 185),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

            Items["Search"] = Instances:Create("Frame", {
                    Parent = Items["Listbox"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 0.4000000059604645,
                    Size = UDim2New(0, 0, 0, 20),
                    BorderColor3 = FromRGB(12, 12, 12),
                    BorderSizePixel = 2,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = FromRGB(14, 17, 15)
                })  Items["Search"]:AddToTheme({BorderColor3 = "Border", BackgroundColor3 = "Background"})
                Instances:Create("UICorner", {Parent = Items["Search"].Instance, CornerRadius = UDimNew(1, 0)})

                Instances:Create("UIStroke", {
                    Parent = Items["Search"].Instance,
                    Name = "\0",
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Transparency = 0.4000000059604645,
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter
                }):AddToTheme({Color = "Outline"})

                Items["Icon"] = Instances:Create("ImageLabel", {
                    Parent = Items["Search"].Instance,
                    Name = "\0",
                    ScaleType = Enum.ScaleType.Fit,
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(0, 0.5),
                    Image = "rbxassetid://71197946135150",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 0, 0.5, 0),
                    Size = UDim2New(0, 16, 0, 16),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Icon"]:AddToTheme({ImageColor3 = "Text"})

                Items["Input"] = Instances:Create("TextBox", {
                    Parent = Items["Search"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    Size = UDim2New(0, 0, 1, 0),
                    Position = UDim2New(0, 22, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    PlaceholderColor3 = FromRGB(185, 185, 185),
                    AutomaticSize = Enum.AutomaticSize.X,
                    PlaceholderText = "search..",
                    TextSize = 15,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["Input"]:AddToTheme({TextColor3 = "Text", PlaceholderColor3 = "Placeholder Text"})

                Items["Input"]:TextBorder()

                Instances:Create("UIPadding", {
                    Parent = Items["Search"].Instance,
                    Name = "\0",
                    PaddingRight = UDimNew(0, 5),
                    PaddingLeft = UDimNew(0, 3)
                })

                Items["RealListbox"] = Instances:Create("Frame", {
                    Parent = Items["Listbox"].Instance,
                    Name = "\0",
                    ClipsDescendants = true,
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(1, 0, 1, -28),
                    SelectionGroup = true,
                    Position = UDim2New(0, 0, 0, 28),
                    Selectable = true,
                    Active = true,
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(30, 36, 31)
                })  Items["RealListbox"]:AddToTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Instances:Create("UICorner", {Parent = Items["RealListbox"].Instance, CornerRadius = UDimNew(0, 12)})

                Instances:Create("UIStroke", {
                    Parent = Items["RealListbox"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                Instances:Create("UIGradient", {
                    Parent = Items["RealListbox"].Instance,
                    Name = "\0",
                    Rotation = -165,
                    Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(208, 208, 208))}
                }):AddToTheme({Color = function()
                    return RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, Library.Theme.Gradient)}
                end})

                Items["List"] = Instances:Create("ScrollingFrame", {
                    Parent = Items["RealListbox"].Instance,
                    Name = "\0",
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2New(0, 0, 0, 0),
                    ScrollBarImageColor3 = FromRGB(202, 243, 255),
                    MidImage = "rbxassetid://136419474381965",
                    BorderColor3 = FromRGB(0, 0, 0),
                    ScrollBarThickness = 2,
                    Size = UDim2New(1, -12, 1, -10),
                    Position = UDim2New(0, 3, 0, 5),
                    TopImage = "rbxassetid://136419474381965",
                    CanvasPosition = Vector2New(0, 57),
                    BottomImage = "rbxassetid://136419474381965",
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  Items["List"]:AddToTheme({ScrollBarImageColor3 = "Accent"})

                Instances:Create("UIListLayout", {
                    Parent = Items["List"].Instance,
                    Name = "\0",
                    Padding = UDimNew(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Instances:Create("UIPadding", {
                    Parent = Items["List"].Instance,
                    Name = "\0",
                    PaddingBottom = UDimNew(0, 8),
                    PaddingLeft = UDimNew(0, 5),
                })
            end

            function Dropdown:Get()
                return Dropdown.Value
            end

            function Dropdown:SetVisibility(Bool)
                Items["Listbox"].Instance.Visible = Bool
            end

            function Dropdown:Set(Option)
                if Data.Multi then 
                    if type(Option) ~= "table" then 
                        return
                    end

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Option do
                        local OptionData = Dropdown.Options[Value]
                        
                        if OptionData then
                            OptionData.Selected = true 
                            OptionData:Toggle("Active")
                        end
                    end
                else
                    if not Dropdown.Options[Option] then
                        return
                    end

                    local OptionData = Dropdown.Options[Option]

                    Dropdown.Value = Option
                    Library.Flags[Dropdown.Flag] = Option

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.Selected = false 
                            Value:Toggle("Inactive")
                        else
                            Value.Selected = true 
                            Value:Toggle("Active")
                        end
                    end
                end

                if Data.Callback then   
                    Library:SafeCall(Data.Callback, Dropdown.Value)
                end
            end

            function Dropdown:Add(Option)
                local OptionButton = Instances:Create("TextButton", {
                    Parent = Items["List"].Instance,
                    Name = "\0",
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(235, 235, 235),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Option,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2New(1, 0, 0, 20),
                    ZIndex = 1,
                    TextSize = 9,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  OptionButton:AddToTheme({TextColor3 = "Text"})

                OptionButton:TextBorder()

                local OptionData = {
                    Button = OptionButton,
                    Name = Option,
                    Selected = false
                }

                function OptionData:Toggle(Status)
                    if Status == "Active" then 
                        OptionData.Button:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionData.Button:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    else
                        OptionData.Button:ChangeItemTheme({TextColor3 = "Text"}) 
                        OptionData.Button:Tween(nil, {TextColor3 = Library.Theme.Text})
                    end
                end

                function OptionData:Set()
                    OptionData.Selected = not OptionData.Selected

                    if Data.Multi then 
                        local Index = TableFind(Dropdown.Value, OptionData.Name)

                        if Index then 
                            TableRemove(Dropdown.Value, Index)
                        else
                            TableInsert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:Toggle(Index and "Inactive" or "Active")

                        Library.Flags[Dropdown.Flag] = Dropdown.Value
                    else
                        if OptionData.Selected then 
                            Dropdown.Value = OptionData.Name
                            Library.Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.Selected = true
                            OptionData:Toggle("Active")

                            for Index, Value in Dropdown.Options do 
                                if Value ~= OptionData then
                                    Value.Selected = false 
                                    Value:Toggle("Inactive")
                                end
                            end
                        else
                            Dropdown.Value = nil
                            Library.Flags[Dropdown.Flag] = nil

                            OptionData.Selected = false
                            OptionData:Toggle("Inactive")
                        end
                    end

                    if Data.Callback then
                        Library:SafeCall(Data.Callback, Dropdown.Value)
                    end
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if not Dropdown.Options[Option] then
                    return
                end

                Dropdown.Options[Option].Button:Clean()
                Dropdown.Options[Option] = nil
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do 
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do 
                    Dropdown:Add(Value)
                end
            end

            Items["Listbox"]:OnHover(function()
                Items["Listbox"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
                Items["Listbox"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
            end)

            Items["Listbox"]:OnHoverLeave(function()
                Items["Listbox"]:ChangeItemTheme({BackgroundColor3 = "Element", BorderColor3 = "Border"})
                Items["Listbox"]:Tween(nil, {BackgroundColor3 = Library.Theme["Element"]})
            end)

            local SearchStepped

            Items["Input"]:Connect("Focused", function()
                SearchStepped = RunService.RenderStepped:Connect(function()
                    for Index, Value in Dropdown.Options do
                        if Items["Input"].Instance.Text ~= "" then
                            if StringFind(StringLower(Value.Name), StringLower(Items["Input"].Instance.Text)) then
                                Value.Button.Instance.Visible = true
                            else
                                _G._FarmTargetPos = nil
                                Value.Button.Instance.Visible = false
                            end
                        else
                            Value.Button.Instance.Visible = true
                        end
                    end
                end)
            end)

            Items["Input"]:Connect("FocusLost", function()
                if SearchStepped then
                    SearchStepped:Disconnect()
                    SearchStepped = nil
                end
            end)

            for Index, Value in Data.Items do 
                Dropdown:Add(Value)
            end

            if Data.Default then 
                Dropdown:Set(Data.Default)
            end

            Library.SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return Dropdown, Items 
        end
    end

    -- Library components
    Library.Watermark = function(self, Name)
        local Watermark = { }

        local Items = { } do 
            Items["Watermark"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "\0",
                AnchorPoint = Vector2New(0.5, 1),
                Position = UDim2New(0.5, 0, 1, -12),
                BorderColor3 = FromRGB(12, 12, 12),
                BorderSizePixel = 2,
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundColor3 = FromRGB(14, 17, 15)
            })  Items["Watermark"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})

            Items["Watermark"]:MakeDraggable()

            Instances:Create("UIStroke", {
                Parent = Items["Watermark"].Instance,
                Name = "\0",
                Color = FromRGB(42, 49, 45),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Outline"})

            Instances:Create("UIPadding", {
                Parent = Items["Watermark"].Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 5),
                PaddingBottom = UDimNew(0, 7),
                PaddingRight = UDimNew(0, 5),
                PaddingLeft = UDimNew(0, 5)
            })

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Watermark"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Name,
                Position = UDim2New(0, 0, 0, 2),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.XY,
                TextSize = 15,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

            Items["Text"]:TextBorder()

            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["Watermark"].Instance,
                Name = "\0",
                Position = UDim2New(0, -5, 0, -5),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 10, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(202, 243, 255)
            })  Items["Liner"]:AddToTheme({BackgroundColor3 = "Accent"})
        end

        function Watermark:SetVisibility(Bool)
            Items["Watermark"].Instance.Visible = Bool
        end

        return Watermark
    end

    Library.KeybindList = function(self)
        local KeybindList = { }
        Library.KeyList = KeybindList

        local Items = { } do
            Items["KeybindList"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "\0",
                AnchorPoint = Vector2New(0, 0.5),
                Position = UDim2New(1, -150, 0.5, 55),
                BorderColor3 = FromRGB(12, 12, 12),
                Size = UDim2New(0, 116, 0, 32),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(14, 17, 15)
            })  Items["KeybindList"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})

            Items["KeybindList"]:MakeDraggable()

            Instances:Create("UIStroke", {
                Parent = Items["KeybindList"].Instance,
                Name = "\0",
                Color = FromRGB(42, 49, 45),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Outline"})

            Items["Title"] = Instances:Create("TextLabel", {
                Parent = Items["KeybindList"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Keybinds",
                Size = UDim2New(0, 0, 0, 20),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, -4),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 15,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Title"]:AddToTheme({TextColor3 = "Text"})

            Items["Title"]:TextBorder()

            Instances:Create("UIPadding", {
                Parent = Items["KeybindList"].Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 8),
                PaddingBottom = UDimNew(0, 8),
                PaddingRight = UDimNew(0, 8),
                PaddingLeft = UDimNew(0, 8)
            })

            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["KeybindList"].Instance,
                Name = "\0",
                Position = UDim2New(0, 0, 0, 15),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(202, 243, 255)
            })  Items["Liner"]:AddToTheme({BackgroundColor3 = "Accent"})

            Items["Content"] = Instances:Create("Frame", {
                Parent = Items["KeybindList"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 32),
                Size = UDim2New(1, 0, 0, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIListLayout", {
                Parent = Items["Content"].Instance,
                Name = "\0",
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        end

        function KeybindList:Add(Key, Name, Mode)
            local NewKey = Instances:Create("TextLabel", {
                Parent = Items["Content"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "" ..Key .." - " ..Name .. " ("..Mode..")",
                BackgroundTransparency = 1,
                Size = UDim2New(0, 0, 0, 15),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextTransparency = 1,
                Visible = false,
                TextSize = 19,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  NewKey:AddToTheme({TextColor3 = "Text"})

            NewKey:TextBorder()

            function NewKey:SetText(Key, Name, Mode)
                NewKey.Instance.Text = "" ..Key .." - " ..Name .. " ("..Mode..")"
            end

            function NewKey:SetStatus(Bool)
                if Bool then
                    NewKey.Instance.Visible = true
                    NewKey:Tween(nil, {TextTransparency = 0})
                else
                    NewKey:Tween(nil, {TextTransparency = 1}).Tween.Completed:Connect(function()
                        NewKey.Instance.Visible = false
                    end)
                end
            end

            return NewKey
        end

        function KeybindList:SetVisibility(Bool)
            Items["KeybindList"].Instance.Visible = Bool
        end

        return KeybindList
    end

    Library.Notification = function(self, Title, Description, Duration)
        local Items = { } do 
            Items["Notification"] = Instances:Create("Frame", {
                Parent = Library.NotifHolder.Instance,
                Name = "\0",
                Size = UDim2New(0, 0, 0, 25),
                BorderColor3 = FromRGB(12, 12, 12),
                BorderSizePixel = 2,
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundColor3 = FromRGB(14, 17, 15)
            })  Items["Notification"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})

            Items["UIStroke1"] = Instances:Create("UIStroke", {
                Parent = Items["Notification"].Instance,
                Name = "\0",
                Color = FromRGB(42, 49, 45),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            })  Items["UIStroke1"]:AddToTheme({Color = "Outline"})

            Instances:Create("UIPadding", {
                Parent = Items["Notification"].Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 5),
                PaddingBottom = UDimNew(0, 12),
                PaddingRight = UDimNew(0, 5),
                PaddingLeft = UDimNew(0, 5)
            })

            Items["Title"] = Instances:Create("TextLabel", {
                Parent = Items["Notification"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Title,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.XY,
                TextSize = 9,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Title"]:AddToTheme({TextColor3 = "Text"})

           Items["UIStroke2"] =  Items["Title"]:TextBorder()

            Items["Description"] = Instances:Create("TextLabel", {
                Parent = Items["Notification"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                TextTransparency = 0.4000000059604645,
                Text = Description,
                Position = UDim2New(0, 0, 0, 15),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderColor3 = FromRGB(0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                TextSize = 15,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Description"]:AddToTheme({TextColor3 = "Text"})

            Items["UIStroke3"] = Items["Description"]:TextBorder()

            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["Notification"].Instance,
                Name = "\0",
                Position = UDim2New(0, 0, 1, 8),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(202, 243, 255)
            })  Items["Liner"]:AddToTheme({BackgroundColor3 = "Accent"})
        end

        local Size = Items["Notification"].Instance.AbsoluteSize

        for Index, Value in Items do 
            if Value.Instance:IsA("Frame") then
                Value.Instance.BackgroundTransparency = 1
            elseif Value.Instance:IsA("TextLabel") then 
                Value.Instance.TextTransparency = 1
            elseif Value.Instance:IsA("UIStroke") then
                Value.Instance.Transparency = 1
            end
        end 

        Items["Notification"].Instance.AutomaticSize = Enum.AutomaticSize.Y

        Library:Thread(function()
            for Index, Value in Items do 
                if Value.Instance:IsA("Frame") then
                    Value:Tween(nil, {BackgroundTransparency = 0})
                elseif Value.Instance:IsA("TextLabel") and Index ~= "Description" then 
                    Value:Tween(nil, {TextTransparency = 0})
                elseif Value.Instance:IsA("TextLabel") and Index == "Description" then 
                    Value:Tween(nil, {TextTransparency = 0.4})
                elseif Value.Instance:IsA("UIStroke") then
                    Value:Tween(nil, {Transparency = 0})
                end
            end

            Items["Notification"]:Tween(nil, {Size = UDim2New(0, Size.X, 0, 0)})
            Items["Liner"]:Tween(TweenInfo.new(Duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2New(0, 0, 0, 1)})
            
            task.delay(Duration + 0.1, function()
                for Index, Value in Items do 
                    if Value.Instance:IsA("Frame") then
                        Value:Tween(nil, {BackgroundTransparency = 1})
                    elseif Value.Instance:IsA("TextLabel") then 
                        Value:Tween(nil, {TextTransparency = 1})
                    elseif Value.Instance:IsA("UIStroke") then
                        Value:Tween(nil, {Transparency = 1})
                    end
                end

                Items["Notification"]:Tween(nil, {Size = UDim2New(0, 0, 0, 0)})
                task.wait(0.5)
                Items["Notification"]:Clean()
            end)
        end)
    end

    Library.InventoryViewer = function(self)
        local Viewer = { }
        Viewer.Items = { } 

        local Items = { } do
            Items["InventoryViewer"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "\0",
                Position = UDim2New(0.007766990456730127, 0, 0.11442785710096359, 0),
                BorderColor3 = FromRGB(12, 12, 12),
                Size = UDim2New(0, 325, 0, 277),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(14, 17, 15)
            })  Items["InventoryViewer"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})

            Instances:Create("UIStroke", {
                Parent = Items["InventoryViewer"].Instance,
                Name = "\0",
                Color = FromRGB(42, 49, 45),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Outline"})

            Items["Title"] = Instances:Create("TextLabel", {
                Parent = Items["InventoryViewer"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Inventory",
                Size = UDim2New(0, 0, 0, 15),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 8, 0, 4),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 9,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Title"]:AddToTheme({TextColor3 = "Text"})

            Items["Tools"] = Instances:Create("Frame", {
                Parent = Items["InventoryViewer"].Instance,
                Name = "\0",
                Position = UDim2New(0, 8, 0, 27),
                BorderColor3 = FromRGB(42, 49, 45),
                Size = UDim2New(1, -16, 1, -108),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(20, 24, 21)
            })  Items["Tools"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Tools"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["Holder"] = Instances:Create("ScrollingFrame", {
                Parent = Items["Tools"].Instance,
                Name = "\0",
                Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BorderSizePixel = 0,
                CanvasSize = UDim2New(0, 0, 0, 0),
                ScrollBarImageColor3 = FromRGB(202, 243, 255),
                MidImage = "rbxassetid://123708228368098",
                BorderColor3 = FromRGB(0, 0, 0),
                ScrollBarThickness = 2,
                Size = UDim2New(1, -4, 1, -8),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 4),
                BottomImage = "rbxassetid://123708228368098",
                TopImage = "rbxassetid://123708228368098",
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Holder"]:AddToTheme({ScrollBarImageColor3 = "Accent"})

            Instances:Create("UIGridLayout", {
                Parent = Items["Holder"].Instance,
                Name = "\0",
                SortOrder = Enum.SortOrder.LayoutOrder,
                CellSize = UDim2New(0, 65, 0, 65)
            })

            Instances:Create("UIPadding", {
                Parent = Items["Holder"].Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 4),
                PaddingLeft = UDimNew(0, 8)
            })

            Items["PlayerAvatar"] = Instances:Create("ImageLabel", {
                Parent = Items["InventoryViewer"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(42, 49, 45),
                AnchorPoint = Vector2New(0, 1),
                Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
                Position = UDim2New(0, 8, 1, -8),
                Size = UDim2New(0, 60, 0, 60),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(14, 17, 15)
            })  Items["PlayerAvatar"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["PlayerAvatar"].Instance,
                Name = "\0",
                Color = FromRGB(12, 12, 12),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Outline"})
            
            Items["PlayerHealth"] = Instances:Create("TextLabel", {
                Parent = Items["InventoryViewer"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Health: ",
                AnchorPoint = Vector2New(0, 1),
                Size = UDim2New(0, 0, 0, 15),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 75, 1, -55),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 20,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["PlayerHealth"]:AddToTheme({TextColor3 = "Text"})

            Items["PlayerDistance"] = Instances:Create("TextLabel", {
                Parent = Items["InventoryViewer"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Distance:  studs",
                AnchorPoint = Vector2New(0, 1),
                Size = UDim2New(0, 0, 0, 15),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 75, 1, -35),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 9,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["PlayerDistance"]:AddToTheme({TextColor3 = "Text"})
        end

        function Viewer:SetPlayerHealth(Value)
            Items["PlayerHealth"].Instance.Text = tostring(Value)
        end

        function Viewer:SetPlayerDistance(Value)
            Items["PlayerDistance"].Instance.Text = "Distance: "..tostring(Value).." studs"
        end

        function Viewer:SetPlayer(Value)
            local PlayerAvatar, _ = Players:GetUserThumbnailAsync(Value.UserId)
            Items["PlayerAvatar"].Instance.Image = PlayerAvatar
            Items["Title"].Instance.Text = Value.Name .. "'s Inventory"
        end

        function Viewer:AddTool(Name, Image)
            local NewItem = { }

            local SubItems = { } do
                SubItems["Item"] = Instances:Create("Frame", {
                    Parent = Items["Holder"].Instance,
                    Name = "\0",
                    BorderColor3 = FromRGB(12, 12, 12),
                    Size = UDim2New(0, 100, 0, 100),
                    BorderSizePixel = 2,
                    BackgroundColor3 = FromRGB(20, 24, 21)
                })  SubItems["Item"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Border"})

                Instances:Create("UIStroke", {
                    Parent = SubItems["Item"].Instance,
                    Name = "\0",
                    Color = FromRGB(42, 49, 45),
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                }):AddToTheme({Color = "Outline"})

                SubItems["Image"] = Instances:Create("ImageLabel", {
                    Parent = SubItems["Item"].Instance,
                    Name = "\0",
                    ImageColor3 = FromRGB(202, 243, 255),
                    ScaleType = Enum.ScaleType.Fit,
                    BorderColor3 = FromRGB(0, 0, 0),
                    AnchorPoint = Vector2New(0.5, 0.5),
                    Image = "rbxassetid://"..Image,
                    BackgroundTransparency = 1,
                    Position = UDim2New(0.5, 0, 0.5, 0),
                    Size = UDim2New(0, 45, 0, 45),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  SubItems["Image"]:AddToTheme({ImageColor3 = "Accent"})
            end

            function NewItem:Remove()
                Viewer.Items[Name] = nil
                SubItems["Item"]:Clean()
            end

            Viewer.Items[Name] = NewItem
            return NewItem
        end

        function Viewer:RemoveAllTools()
            for Index, Value in Viewer.Items do 
                Value:Remove()
            end
        end

        return Viewer
    end

    Library.Window = function(self, Data)
        Data = Data or { }

        local Window = { 
            Logo = Data.Logo or Data.logo or "",
            FadeTime = Data.FadeTime or Data.fadetime or 0.4,
            Size = Data.Size or Data.size or UDim2New(0, 900, 0, 600),

            Pages = { },
            Items = { },

            IsOpen = false,
        }

        -- PASSS888: ย่อขนาดหน้าต่างทั้งหลังให้เล็กลง (0.85 เท่า) โดยเลย์เอาต์ภายในไม่เพี้ยน
        local P888WindowScale = 0.85

        local Items = Components:Window({
            Parent = Library.Holder,
            Draggable = true,
            Resizeable = true,
            AnchorPoint = Vector2New(0, 0),
            Position = UDim2New(0.5, -(Window.Size.X.Offset * P888WindowScale) / 2, 0.5, -(Window.Size.Y.Offset * P888WindowScale) / 2),
            Size = Window.Size
        }) do
            Instances:Create("UIScale", {
                Parent = Items["Window"].Instance,
                Name = "P888WindowScale",
                Scale = P888WindowScale
            })
            Items["Side"] = Instances:Create("Frame", {
                Parent = Items["Window"].Instance,
                Name = "\0",
                Position = UDim2New(0, 8, 0, 8),
                BorderColor3 = FromRGB(43, 44, 56),
                Size = UDim2New(0, 210, 1, -16),
                BorderSizePixel = 1,
                ClipsDescendants = true,
                BackgroundColor3 = FromRGB(17, 18, 24)
            })  Items["Side"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Outline"})
            
            Items["Side"]:Border("Border")
            Instances:Create("UICorner", {Parent = Items["Side"].Instance, CornerRadius = UDimNew(0, 16)})

            Items["Window"].Instance.Visible = false

            Items["Logo"] = Instances:Create("ImageLabel", {
                Parent = Items["Side"].Instance,
                Name = "\0",
                ImageColor3 = FromRGB(0, 0, 0),
                ScaleType = Enum.ScaleType.Fit,
                BorderColor3 = FromRGB(0, 0, 0),
                AnchorPoint = Vector2New(0, 0),
                Image = "rbxassetid://90504431196991" ,
                BackgroundTransparency = 1,
                Position = UDim2New(0, 8, 0, 8),
                Size = UDim2New(0, 34, 0, 34),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Logo"]:AddToTheme({ImageColor3 = "Accent"})

            Items["BrandTitle"] = Instances:Create("TextLabel", {
                Parent = Items["Side"].Instance,
                Name = "P888BrandTitle",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 48, 0, 7),
                Size = UDim2New(1, -54, 0, 19),
                FontFace = Library.Font,
                Text = "PASSS888 HUB",
                TextColor3 = FromRGB(240, 241, 247),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left
            })
            Items["BrandTitle"]:AddToTheme({TextColor3 = "Text"})
            Items["BrandSubtitle"] = Instances:Create("TextLabel", {
                Parent = Items["Side"].Instance,
                Name = "P888BrandSubtitle",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 48, 0, 26),
                Size = UDim2New(1, -54, 0, 15),
                FontFace = Library.Font,
                Text = "ROBLOX  /  UTILITY",
                TextColor3 = FromRGB(178, 182, 196),
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left
            })

            Items["Search"] = Instances:Create("Frame", {
                Parent = Items["Side"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(12, 12, 12),
                AnchorPoint = Vector2New(0, 1),
                BackgroundTransparency = 0.4000000059604645,
                Position = UDim2New(0, 6, 1, -6),
                Size = UDim2New(0, 0, 0, 24),
                BorderSizePixel = 2,
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = FromRGB(14, 17, 15)
            })  Items["Search"]:AddToTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})

            Items["SearchStroke"] = Items["Search"]:Border("Outline")
            Instances:Create("UICorner", {Parent = Items["Search"].Instance, CornerRadius = UDimNew(1, 0)})

            Items["Icon"] = Instances:Create("ImageLabel", {
                Parent = Items["Search"].Instance,
                Name = "\0",
                ScaleType = Enum.ScaleType.Fit,
                BorderColor3 = FromRGB(0, 0, 0),
                AnchorPoint = Vector2New(0, 0.5),
                Image = "rbxassetid://71197946135150",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0.5, 0),
                Size = UDim2New(0, 16, 0, 16),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Input"] = Instances:Create("TextBox", {
                Parent = Items["Search"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                CursorPosition = -1,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                Size = UDim2New(0, 0, 1, 0),
                Position = UDim2New(0, 22, 0, 0),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                PlaceholderColor3 = FromRGB(185, 185, 185),
                AutomaticSize = Enum.AutomaticSize.X,
                PlaceholderText = "..",
                TextSize = 14,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Input"]:AddToTheme({TextColor3 = "Text", PlaceholderColor3 = "Placeholder Text"})

            Items["Input"]:TextBorder()

            Instances:Create("UIPadding", {
                Parent = Items["Search"].Instance,
                Name = "\0",
                PaddingRight = UDimNew(0, 5),
                PaddingLeft = UDimNew(0, 3)
            })

            Items["Pages"] = Instances:Create("ScrollingFrame", {
                Parent = Items["Side"].Instance,
                Name = "P888SidebarPages",
                Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2New(0, 0, 0, 0),
                ScrollBarThickness = 2,
                ScrollBarImageColor3 = FromRGB(112, 116, 255),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 64),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 1, -134),
                BorderSizePixel = 0,
                ClipsDescendants = true,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIPadding", {
                Parent = Items["Pages"].Instance,
                Name = "\0",
                PaddingTop = UDimNew(0, 2),
                PaddingBottom = UDimNew(0, 6),
                PaddingRight = UDimNew(0, 6),
                PaddingLeft = UDimNew(0, 6)
            })

            Instances:Create("UIListLayout", {
                Parent = Items["Pages"].Instance,
                Name = "\0",
                Padding = UDimNew(0, 5),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            local Content, _ = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)

            Items["Avatar"] = Instances:Create("ImageLabel", {
                Parent = Items["Side"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                AnchorPoint = Vector2New(1, 1),
                Image = Content,
                BackgroundTransparency = 1,
                Position = UDim2New(1, -6, 1, -6),
                Size = UDim2New(0, 22, 0, 22),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Avatar"]:Border("Outline").Instance.LineJoinMode = Enum.LineJoinMode.Round

            Instances:Create("UICorner", {
                Parent = Items["Avatar"].Instance,
                Name = "\0",
                CornerRadius = UDimNew(1, 0)
            })

            Items["Content"] = Instances:Create("Frame", {
                Parent = Items["Window"].Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 224, 0, 52),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, -236, 1, -62),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["TopBar"] = Instances:Create("Frame", {
                Parent = Items["Window"].Instance,
                Name = "P888TopBar",
                Position = UDim2New(0, 224, 0, 8),
                Size = UDim2New(1, -236, 0, 38),
                BackgroundColor3 = FromRGB(17, 18, 24),
                BorderSizePixel = 0
            })
            Items["TopBar"]:AddToTheme({BackgroundColor3 = "Inline"})
            Items["Breadcrumb"] = Instances:Create("TextLabel", {
                Parent = Items["TopBar"].Instance,
                Name = "P888Breadcrumb",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 10, 0, 0),
                Size = UDim2New(1, -20, 1, 0),
                FontFace = Library.Font,
                Text = "Home",
                TextColor3 = FromRGB(205, 207, 220),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left
            })
            Items["Breadcrumb"]:AddToTheme({TextColor3 = "Text"})
            Instances:Create("UICorner", {Parent = Items["TopBar"].Instance, CornerRadius = UDimNew(0, 14)})
            for Index, Color in ipairs({FromRGB(239, 83, 92), FromRGB(255, 190, 65), FromRGB(56, 201, 105)}) do
                local Dot = Instances:Create("Frame", {
                    Parent = Items["TopBar"].Instance,
                    Name = "P888WindowDot" .. Index,
                    AnchorPoint = Vector2New(1, 0.5),
                    Position = UDim2New(1, -((4 - Index) * 20 + 10), 0.5, 0),
                    Size = UDim2New(0, 12, 0, 12),
                    BackgroundColor3 = Color,
                    BorderSizePixel = 0
                })
                Instances:Create("UICorner", {Parent = Dot.Instance, CornerRadius = UDimNew(1, 0)})
            end

            Items["MouseBackground"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 16, 0, 16),
                BorderSizePixel = 0,
                ZIndex = 9999,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["MouseImage"] = Instances:Create("ImageLabel", {
                Parent = Items["MouseBackground"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Image = "rbxassetid://76631660114196",
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                ZIndex = 9999,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["MouseImage"]:AddToTheme({ImageColor3 = "Accent"})

            Instances:Create("UIGradient", {
                Parent = Items["MouseImage"].Instance,
                Name = "\0",
                Rotation = 90,
                Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(99, 108, 117))}
            })

            UserInputService.MouseIconEnabled = false

            Window.Items = Items
        end

        local Debounce = false

        Items["Input"]:Connect("Focused", function()
            Items["Search"]:Tween(nil, {BackgroundTransparency = 0})
            Items["SearchStroke"]:Tween(nil, {Transparency = 0})
        end)

        Items["Input"]:Connect("FocusLost", function()
            Items["Search"]:Tween(nil, {BackgroundTransparency = 0.4})
            Items["SearchStroke"]:Tween(nil, {Transparency = 0.4})
        end)

        Items["Input"]:OnHover(function()
            Items["Search"]:ChangeItemTheme({BackgroundColor3 = "Hovered Element", BorderColor3 = "Border"})
            Items["Search"]:Tween(nil, {BackgroundColor3 = Library.Theme["Hovered Element"]})
        end)

        Items["Input"]:OnHoverLeave(function()
            Items["Search"]:ChangeItemTheme({BackgroundColor3 = "Background", BorderColor3 = "Border"})
            Items["Search"]:Tween(nil, {BackgroundColor3 = Library.Theme.Background})
        end)

        Library:Connect(RunService.RenderStepped, function()
            local MouseLocation = UserInputService:GetMouseLocation() 
            Items["MouseBackground"].Instance.Position = UDim2New(0, MouseLocation.X - 1, 0, MouseLocation.Y - 56)           
        end)

        local OldSizes = { }

        function Window:AddToOldSizes(Item, Size)
            if not OldSizes[Item] then
                OldSizes[Item] = Size
            end
        end

        function Window:GetOldSize(Item)
            if OldSizes[Item] then
                return OldSizes[Item]
            end
        end

        function Window:SetOpen(Bool)
            if Debounce then 
                return
            end

            Window.IsOpen = Bool

            Debounce = true 

            if Window.IsOpen then 
                Items["Window"].Instance.Visible = true 
            end

            local Descendants = Items["Window"].Instance:GetDescendants()
            TableInsert(Descendants, Items["Window"].Instance)

            local NewTween

            for Index, Value in Descendants do 
                local TransparencyProperty = Tween:GetProperty(Value)

                if TransparencyProperty then
                    if type(TransparencyProperty) == "table" then 
                        for _, Property in TransparencyProperty do 
                            NewTween = Tween:FadeItem(Value, Property, Bool, Library.FadeSpeed)
                        end
                    else
                        NewTween = Tween:FadeItem(Value, TransparencyProperty, Bool, Library.FadeSpeed)
                    end
                end
            end
            
            NewTween.Tween.Completed:Connect(function()
                Debounce = false 
                Items["Window"].Instance.Visible = Window.IsOpen
                if Window.IsOpen then
                    Items["MouseBackground"].Instance.Visible = true
                    UserInputService.MouseIconEnabled = false
                else
                    Items["MouseBackground"].Instance.Visible = false
                    UserInputService.MouseIconEnabled = true
                end
            end)
        end

        Library:Connect(UserInputService.InputBegan, function(Input)
            if tostring(Input.KeyCode) == Library.MenuKeybind or tostring(Input.UserInputType) == Library.MenuKeybind then
                Window:SetOpen(not Window.IsOpen)
            end
        end)

        local SearchStepped

        Items["Input"]:Connect("Focused", function()
            local PageSearchData = Library.SearchItems[Library.CurrentPage]

            if not PageSearchData then
                return 
            end

            SearchStepped = RunService.RenderStepped:Connect(function()
                for Index, Value in PageSearchData do 
                    local Name = Value.Name
                    local Element = Value.Element

                    if StringFind(StringLower(Name), StringLower(Items["Input"].Instance.Text)) then
                        if Items["Input"].Instance.Text ~= "" then 
                            Element.Instance.Visible  = true 
                            Element:Tween(TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Window:GetOldSize(Element)})
                        else
                            Element.Instance.Visible  = true 
                            Element:Tween(TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = Window:GetOldSize(Element)})
                        end
                    else
                        Window:AddToOldSizes(Element, Element.Instance.Size)
                        Element:Tween(TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2New(Window:GetOldSize(Element).X.Scale, Window:GetOldSize(Element).X.Offset, 0, 0)})
                        task.wait(0.1)
                        Element.Instance.Visible = false
                    end
                end
            end)
        end)

        Items["Input"]:Connect("FocusLost", function()
            if SearchStepped then 
                SearchStepped:Disconnect()
                SearchStepped = nil
            end
        end)

        -- PASSS888: keep window hidden until all pages are built, then open once
        return setmetatable(Window, self)
    end

    Library.Page = function(self, Data)
        Data = Data or { }

        local Page = {
            Window = self,

            Name = Data.Name or Data.name or "Page",
            Columns = Data.Columns or Data.columns or 2,
            SubPages = Data.SubPages or Data.subpages or false,
        }

        Library.SearchItems[Page] = { }

        local NewPage, Items = Components:WindowPage({
            Name = Page.Name,
            ContentHolder = Page.Window.Items["Content"],
            Stack = Page.Window.Pages,
            Parent = Page.Window.Items["Pages"],
            Columns = Page.Columns,
            SubPages = Page.SubPages,
            FadeTime = Page.Window.FadeTime,
            Window = Page.Window
        })

        return setmetatable(NewPage, Library.Pages)
    end

    Library.Pages.SubPage = function(self, Data)
        Data = Data or { }

        local SubPage = {
            Window = self.Window,
            Page = self,

            Name = Data.Name or Data.name or "SubPage",
            Columns = Data.Columns or Data.columns or 2,
        }

        Library.SearchItems[SubPage] = { }

        local NewSubPage, Items = Components:WindowSubPage({
            Page = SubPage.Page,
            Name = SubPage.Name,
            Columns = SubPage.Columns,
            Window = SubPage.Page.Window
        })

        return setmetatable(NewSubPage, Library.Pages)
    end

    Library.Pages.Section = function(self, Data)
        Data = Data or { }

        local Section = {
            Window = self.Window,
            Page = self,

            Name = Data.Name or Data.name or "Section",
            Side = Data.Side or Data.side or 1,

            Items = { }
        }

        local Items = { } do
            Items["Section"] = Instances:Create("Frame", {
                Parent = Section.Page.ColumnsData[Section.Side].Instance,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 34),
                BorderColor3 = FromRGB(43, 44, 56),
                BorderSizePixel = 1,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = FromRGB(22, 23, 30)
            })  Items["Section"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Outline"})

            Items["Section"]:Border("Border")
            Instances:Create("UICorner", {Parent = Items["Section"].Instance, CornerRadius = UDimNew(0, 16)})

            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["Section"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(202, 243, 255)
            })  Items["Liner"]:AddToTheme({BackgroundColor3  = "Accent"})

            Items["Glow"] = Instances:Create("Frame", {
                Parent = Items["Section"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 15),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(202, 243, 255)
            })  Items["Glow"]:AddToTheme({BackgroundColor3  = "Accent"})

            Instances:Create("UIGradient", {
                Parent = Items["Glow"].Instance,
                Name = "\0",
                Rotation = 90,
                Transparency = NumSequence{NumSequenceKeypoint(0, 0), NumSequenceKeypoint(0.193, 0.8687499761581421), NumSequenceKeypoint(0.504, 0.96875), NumSequenceKeypoint(1, 1)}
            })
            Items["Glow"].Instance.Visible = false
            Items["Liner"].Instance.Visible = false

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Section"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Section.Name,
                Size = UDim2New(0, 0, 0, 18),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 12, 0, 7),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 15,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

            Items["Text"]:TextBorder()

            Instances:Create("UIPadding", {
                Parent = Items["Section"].Instance,
                Name = "\0",
                PaddingBottom = UDimNew(0, 12)
            })

            Items["Content"] = Instances:Create("Frame", {
                Parent = Items["Section"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 10, 0, 30),
                Size = UDim2New(1, -24, 0, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIListLayout", {
                Parent = Items["Content"].Instance,
                Name = "\0",
                Padding = UDimNew(0, 9),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Section.Items = Items
        end

        return setmetatable(Section, Library.Sections)
    end
    
    Library.Sections.Toggle = function(self, Data)
        Data = Data or { }

        local Toggle = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Toggle",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Default = Data.Default or Data.default or false,
            Callback = Data.Callback or Data.callback or function() end
        }

        local NewToggle, ToggleItems = Components:Toggle({
            Name = Toggle.Name,
            Description = Data.Description,
            Parent = Toggle.Section.Items["Content"],
            Flag = Toggle.Flag,
            Default = Toggle.Default,
            Page = Toggle.Page,
            Callback = Toggle.Callback
        })

        function NewToggle:Colorpicker(Data)
            local Colorpicker = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                Callback = Data.Callback or Data.callback or function() end,
                Alpha = Data.Alpha or Data.alpha or 0,
            }

            local NewColorpicker, ColorpickerItems = Components:Colorpicker({
                Name = Colorpicker.Name,
                Parent = ToggleItems["SubElements"],
                Pages = true,
                Page = Colorpicker.Page,
                Flag = Colorpicker.Flag,
                Default = Colorpicker.Default,
                Alpha = Colorpicker.Alpha,
                Callback = Colorpicker.Callback,
            })

            return NewColorpicker
        end

        function NewToggle:Keybind(Data)
            Data = Data or { }

            local Keybind = {
                Window = self.Window,
                Page = self.Page,
                Section = self.Section,

                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or Enum.KeyCode.RightShift,
                Callback = Data.Callback or Data.callback or function() end,
                Mode = Data.Mode or Data.mode or "Toggle",
            }

            local NewKeybind, KeybindItems = Components:Keybind({
                Name = Toggle.Name,
                Parent = ToggleItems["SubElements"],
                Page = Keybind.Page,
                Flag = Keybind.Flag,
                Default = Keybind.Default,
                Mode = Keybind.Mode,
                Callback = Keybind.Callback
            })

            return NewKeybind
        end

        return NewToggle
    end

    Library.Sections.Button = function(self)
        local Button = {
            Window = self.Window,
            Page = self.Page,
            Section = self
        }

        local NewButton, ButtonItems = Components:Button({
            Parent = Button.Section.Items["Content"],
            Page = Button.Page
        })

        return NewButton
    end

    Library.Sections.Slider = function(self, Data)
        Data = Data or { }
        
        local Slider = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Slider",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Min = Data.Min or Data.min or 0,
            Decimals = Data.Decimals or Data.decimals or 1,
            Suffix = Data.Suffix or Data.suffix or "",
            Max = Data.Max or Data.max or 100,
            Default = Data.Default or Data.Default or 0,
            Callback = Data.Callback or Data.callback or function() end,
        }

        local NewSlider, SliderItems = Components:Slider({
            Name = Slider.Name,
            Parent = Slider.Section.Items["Content"],
            Flag = Slider.Flag,
            Min = Slider.Min,
            Page = Slider.Page,
            Decimals = Slider.Decimals,
            Suffix = Slider.Suffix,
            Max = Slider.Max,
            Default = Slider.Default,
            Callback = Slider.Callback,
        })

        local PageSearchData = Library.SearchItems[Slider.Page]

        if PageSearchData then
            local SearchData = {
                Element = SliderItems["Slider"],
                Name = Slider.Name,
            }

            TableInsert(PageSearchData, SearchData)
        end

        return NewSlider 
    end

    Library.Sections.Dropdown = function(self, Data)
        Data = Data or { }

        local Dropdown = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Dropdown",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Items = Data.Items or Data.items or { },
            Default = Data.Default or Data.default or nil,
            Multi = Data.Multi or Data.multi or false,
            Callback = Data.Callback or Data.callback or function() end            
        }

        local NewDropdown, DropdownItems = Components:Dropdown({
            Name = Dropdown.Name,
            Parent = Dropdown.Section.Items["Content"],
            Flag = Dropdown.Flag,
            Items = Dropdown.Items,
            Page = Dropdown.Page,
            Default = Dropdown.Default,
            Multi = Dropdown.Multi,
            Callback = Dropdown.Callback,
        })

        local PageSearchData = Library.SearchItems[Dropdown.Page]

        if PageSearchData then
            local SearchData = {
                Element = DropdownItems["Dropdown"],
                Name = Dropdown.Name,
            }

            TableInsert(PageSearchData, SearchData)
        end

        return NewDropdown 
    end

    Library.Sections.Label = function(self, Name)
        local Label = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Name or "Label"
        }

        local NewLabel, LabelItems = Components:Label({
            Name = Label.Name,
            Parent = Label.Section.Items["Content"],
            Page = Label.Page,
        })

        function NewLabel:Colorpicker(Data)
            Data = Data or { }

            local Colorpicker = {
                Window = self.Window,
                Page = self.Page,
                Section = self.Section,

                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                Callback = Data.Callback or Data.callback or function() end,
                Alpha = Data.Alpha or Data.alpha or 0,
            }

            local NewColorpicker, ColorpickerItems = Components:Colorpicker({
                Name = Colorpicker.Name,
                Parent = LabelItems["SubElements"],
                Pages = true,
                Page = Colorpicker.Page,
                Flag = Colorpicker.Flag,
                Default = Colorpicker.Default,
                Alpha = Colorpicker.Alpha,
                Callback = Colorpicker.Callback,
            })

            return NewColorpicker
        end

        function NewLabel:Keybind(Data)
            Data = Data or { }

            local Keybind = {
                Window = self.Window,
                Page = self.Page,
                Section = self.Section,

                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or Enum.KeyCode.RightShift,
                Callback = Data.Callback or Data.callback or function() end,
                Mode = Data.Mode or Data.mode or "Toggle",
            }

            local NewKeybind, KeybindItems = Components:Keybind({
                Name = Label.Name,
                Parent = LabelItems["SubElements"],
                Page = Keybind.Page,
                Flag = Keybind.Flag,
                Default = Keybind.Default,
                Mode = Keybind.Mode,
                Callback = Keybind.Callback
            })

            return NewKeybind
        end

        local PageSearchData = Library.SearchItems[Label.Page]

        if PageSearchData then
            local SearchData = {
                Element = LabelItems["Label"],
                Name = Label.Name,
            }

            TableInsert(PageSearchData, SearchData)
        end

        return NewLabel
    end

    Library.Sections.Textbox = function(self, Data)
        Data = Data or { }

        local Textbox = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Textbox",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Default = Data.Default or Data.default or "",
            Numeric = Data.Numeric or Data.numeric or false,
            Finished = Data.Finished or Data.finished or false,
            Placeholder = Data.Placeholder or Data.placeholder or "...",
            Callback = Data.Callback or Data.callback or function() end,
        }

        local NewTextbox, TextboxItems = Components:Textbox({
            Name = Textbox.Name,
            Placeholder = Textbox.Placeholder,
            Parent = Textbox.Section.Items["Content"],
            Flag = Textbox.Flag,
            Page = Textbox.Page,
            Default = Textbox.Default,
            Numeric = Textbox.Numeric,
            Finished = Textbox.Finished,
            Callback = Textbox.Callback,
        })

        local PageSearchData = Library.SearchItems[Textbox.Page]

        if PageSearchData then
            local SearchData = {
                Element = TextboxItems["Textbox"],
                Name = Textbox.Name,
            }

            TableInsert(PageSearchData, SearchData)
        end

        return NewTextbox
    end

    Library.Sections.Searchbox = function(self, Data)
        Data = Data or { }

        local Searchbox = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Searchbox",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Items = Data.Items or Data.items or { },
            Default = Data.Default or Data.default or nil,
            Multi = Data.Multi or Data.multi or false,
            Callback = Data.Callback or Data.callback or function() end            
        }

        local NewSearchbox, SearchboxItems = Components:Searchbox({
            Parent = Searchbox.Section.Items["Content"],
            Flag = Searchbox.Flag,
            Items = Searchbox.Items,
            Page = Searchbox.Page,
            Default = Searchbox.Default,
            Multi = Searchbox.Multi,
            Callback = Searchbox.Callback,
        })

        local PageSearchData = Library.SearchItems[Searchbox.Page]

        if PageSearchData then
            local SearchData = {
                Element = SearchboxItems["Listbox"],
                Name = Searchbox.Name,
            }

            TableInsert(PageSearchData, SearchData)
        end

        return NewSearchbox 
    end

    Library.BlankElement = function(self, Data)
        local BlankElement = {
            Name = Data.Name or Data.name or "Blank",
            Size = Data.Size or Data.size or 18
        }

        local Items = { } do
            Items["BlankElement"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, BlankElement.Size),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Label"].Instance,
                Name = "\0",
                FontFace = Library.Font,
                TextColor3 = FromRGB(235, 235, 235),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = BlankElement.Name,
                Size = UDim2New(0, 0, 0, 15),
                AnchorPoint = Vector2New(0, 0.5),
                Position = UDim2New(0, 0, 0.5, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 15,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

            Items["Text"]:TextBorder()
        end

        return BlankElement, Items
    end

    Library.CreateSettingsPage = function(self, Window, Watermark, KeybindList)
        local SettingsPage = Window:Page({Name = "Settings", SubPages = true}) do 
            local ThemingSubPage = SettingsPage:SubPage({Name = "Theming", Columns = 2}) do 
                local ThemesSection = ThemingSubPage:Section({Name = "Themes", Side = 1}) do
                    for Index, Value in Library.Theme do 
                        ThemesSection:Label(Index):Colorpicker({
                            Name = Index,
                            Flag = Index.."Theme",
                            Default = Value,
                            Callback = function(Value)
                                Library.Theme[Index] = Value
                                Library:ChangeTheme(Index, Value)
                            end
                        })
                    end
                end
            end

            local ConfigsSubPage = SettingsPage:SubPage({Name = "Configs", Columns = 2}) do 
                local ConfigsSection = ConfigsSubPage:Section({Name = "Configs", Side = 1}) do
                    local ConfigName
                    local ConfigSelected

                    local ConfigsSearchbox = ConfigsSection:Searchbox({
                        Name = "SearchboxConfigs",
                        Flag = "ConfigsSearchobx",
                        Items = { },
                        Multi = false,
                        Callback = function(Value)
                            ConfigSelected = Value
                        end
                    })

                    ConfigsSection:Textbox({
                        Name = "Config name", 
                        Default = "", 
                        Flag = "ConfigName", 
                        Placeholder = "Enter text", 
                        Callback = function(Value)
                            ConfigName = Value
                        end
                    })

                    local CreateAndDeleteButton = ConfigsSection:Button()

                    CreateAndDeleteButton:Add("Create", function()
                        if ConfigName and ConfigName ~= "" then
                            if not isfile(Library.Folders.Configs .. "/" .. ConfigName .. ".json") then
                                writefile(Library.Folders.Configs .. "/" .. ConfigName .. ".json", Library:GetConfig())
                                Library:Notification("Success", "Created config "..ConfigName .. " succesfully", 5)
                                Library:RefreshConfigsList(ConfigsSearchbox)
                            else
                                _G._FarmTargetPos = nil
                                Library:Notification("Error", "Config with the name "..ConfigName .. " already exists", 5)
                                return
                            end
                        end
                    end)

                    CreateAndDeleteButton:Add("Delete", function()
                        if ConfigSelected then
                            Library:DeleteConfig(ConfigSelected)
                            Library:Notification("Success", "Deleted config "..ConfigSelected .. " succesfully", 5)
                            Library:RefreshConfigsList(ConfigsSearchbox)
                        end
                    end)

                    local LoadAndSaveButton = ConfigsSection:Button()    

                    LoadAndSaveButton:Add("Load", function()
                        if ConfigSelected then
                            local Success, Result = Library:LoadConfig(readfile(Library.Folders.Configs .. "/" .. ConfigSelected))

                            if Success then 
                                Library:Notification("Success", "Loaded config "..ConfigSelected .. " succesfully", 5)
                            else
                                _G._FarmTargetPos = nil
                                Library:Notification("Error", "Failed to load config "..ConfigSelected .. " report this to the devs:\n"..Result, 5)
                            end
                        end
                    end)
                    local isAutoLoadEnabled = false

   local autoLoadFilePath = Library.Folders.Configs .. "/autoload_setting.txt"
    local isAutoLoadEnabled = isfile(autoLoadFilePath) -- เช็คสถานะเริ่มต้นจากไฟล์ที่มีอยู่จริง

    LoadAndSaveButton:Add("Auto Load", function()
        if ConfigSelected then
            isAutoLoadEnabled = not isAutoLoadEnabled
            
            if isAutoLoadEnabled then
                -- บันทึกชื่อคอนฟิกสำหรับเปิดใช้งาน Auto Load
                writefile(autoLoadFilePath, ConfigSelected)
                Library:Notification("Success", "Auto Load Enabled for: " .. ConfigSelected, 5)
            else
                -- ลบไฟล์ตั้งค่าออกเมื่อปิดใช้งาน
                if isfile(autoLoadFilePath) then
                    delfile(autoLoadFilePath)
                end
                Library:Notification("Success", "Auto Load Disabled", 5)
            end
        else
            Library:Notification("Error", "Please select a config from the searchbox first!", 5)
        end
    end)

                    LoadAndSaveButton:Add("Save", function()
                        if ConfigName and ConfigName ~= "" then
                            writefile(Library.Folders.Configs .. "/" .. ConfigName .. ".json", Library:GetConfig())
                            Library:Notification("Success", "Saved config "..ConfigName .. " succesfully", 5)
                            Library:RefreshConfigsList(ConfigsSearchbox)
                        end
                    end)

                    Library:RefreshConfigsList(ConfigsSearchbox)
                end
            end

            local SettingsSubPage = SettingsPage:SubPage({Name = "Settings", Columns = 2}) do 
                local SettingsSection = SettingsSubPage:Section({Name = "Settings", Side = 1}) do
                    SettingsSection:Toggle({
                        Name = "Watermark",
                        Flag = "Watermark",
                        Default = true,
                        Callback = function(Value)
                            Watermark:SetVisibility(Value)
                        end
                    })

                    SettingsSection:Toggle({
                        Name = "Keybind list",
                        Flag = "Keybind list",
                        Default = false,
                        Callback = function(Value)
                            KeybindList:SetVisibility(Value)
                        end
                    })

                    SettingsSection:Slider({
                        Name = "Fade time",
                        Flag = "FadeTime",
                        Default = Library.FadeSpeed,
                        Min = 0,
                        Max = 1,
                        Decimals = 0.01,
                        Callback = function(Value)
                            Library.FadeSpeed = Value
                        end
                    })

                    SettingsSection:Slider({
                        Name = "Tween time",
                        Flag = "TweenTime",
                        Default = Library.Tween.Time,
                        Min = 0,
                        Max = 1,
                        Decimals = 0.01,
                        Callback = function(Value)
                            Library.Tween.Time = Value
                        end
                    })

                    SettingsSection:Dropdown({
                        Name = "Tween style",
                        Flag = "Tween style",
                        Items = { "Linear", "Quad", "Quart", "Back", "Bounce", "Circular", "Cubic", "Elastic", "Exponential", "Sine", "Quint" },
                        Default = "Cubic",
                        Callback = function(Value)
                            Library.Tween.Style = Enum.EasingStyle[Value]
                        end
                    })

                    SettingsSection:Dropdown({
                        Name = "Tween direction",
                        Flag = "Tween direction",
                        Items = { "In", "Out", "InOut" },
                        Default = "Out",
                        Callback = function(Value)
                            Library.Tween.Direction = Enum.EasingDirection[Value]
                        end
                    })

                    SettingsSection:Button():Add("Unload", function()
                        Library:Unload()
                    end)

                    SettingsSection:Label("UI Keybind"):Keybind({
                        Name = "Menu keybind",
                        Flag = "UIKeybind",
                        Default = Library.MenuKeybind,
                        Mode = "Toggle",
                        Callback = function()
                            Library.MenuKeybind = Library.Flags["UIKeybind"].Key
                        end
                    })
                end
            end
        end
        
        return SettingsPage 
    end
    
   
end

local Window = Library:Window({
    Logo = "77218680285262",
    Size = UDim2.new(0, 900, 0, 600),
    FadeTime = 0.2,
})
local KeybindList = Library:KeybindList()

-- [[ ⚙️ CONFIGURATION & STATES ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local lp = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ContentProvider = game:GetService("ContentProvider")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")
local StatsService = game:GetService("Stats")
local ProximityPromptService = game:GetService("ProximityPromptService")
local PathfindingService = game:GetService("PathfindingService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local scriptStartTime = os.clock()

-- PASSS888 loading overlay: shown while the whole UI builds, removed when ready
local p888LoadingGui = Instance.new("ScreenGui")
do
    p888LoadingGui.Name = "P888LoadingGui"
    p888LoadingGui.ResetOnSpawn = false
    p888LoadingGui.DisplayOrder = 20000
    pcall(function() p888LoadingGui.Parent = lp:FindFirstChild("PlayerGui") end)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 360, 0, 84)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.BackgroundColor3 = Color3.fromRGB(16, 20, 18)
    frame.BorderSizePixel = 0
    frame.Parent = p888LoadingGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -24, 1, -24)
    label.Position = UDim2.new(0, 12, 0, 12)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = Color3.fromRGB(220, 255, 240)
    label.Text = "กำลังโหลด PASSS888 HUB... / Loading..."
    label.TextWrapped = true
    label.Parent = frame
end


local _G = {
    Fly = false,
    Noclip = false,
    Speed = false,
    BypassPopup = false,
    FlySpeed = 0.,
    TweenSpeed = 65,
    tpDistance = 0.05,
    ESP = false,
    ItemESP = false,
    BoxESP = false,
    BoxESPColor = Color3.fromRGB(147, 230, 237),
    GlowESP = false,
    GlowESPColor = Color3.fromRGB(147, 230, 237),
    GlowESPTransparency = 0.35,
    FriendESPOnly = false,
    FriendESPColor = Color3.fromRGB(80, 255, 140),
    PlayerStatuses = {},
    NightVision = false,
    NightVisionBrightness = 60,
    WorldBrightness = false,
    WorldBrightnessValue = 1.0,
    NoFog = false,
    NoCamShake = false,
    WideFOV = false,
    WideFOVValue = 90,
    LockZoom = false,
    LowGraphics = false,
    MapTransparency = false,
    MapTransparencyValue = 0.5,

    -- Home / Server / Admin Check
    AntiAFK = false,
    AutoRejoin = false,
    AdminAlert = false,
    AdminCloseScript = false,
    AdminLeaveGame = false,
    PlayerJoinAlert = false,

    -- Survival / Player
    InstantE = false,
    AutoSprint = false,
    SprintResumeStamina = 100,
    InfiniteStamina = false,
    SpeedBoost = false,
    SpeedBoostPercent = 10,
    AutoMinigame = false,
    AutoEat = false,
    EatBelowHunger = 45,
    EatRawMeat = false,
    EatBurntMeat = false,
    AutoGrillMeat = false,
    SelectedGrillMeat = "All",
    AutoStartGrillNearCampfire = false,
    AutoDigChest = false,
    HideLowSanity = false,
    NoStun = false,
    NoKnockback = false,
    AutoBandage = false,
    AutoQTE = true,
    BandageBelowHP = 30,
    AutoBuyBandage = false,
    BandageBuyBelow = 5,
    BandageBuyQty = 1,

    -- Farm
    ReturnHomeBeforeDark = false,
    SleepAtTreehouseBed = false,
    AutoSleep6PM = false,
    AutoFarm = false,
    FarmWalkSpeed = 16,
    AutoEquipShovel = true,
    FarmTarget = "ขุดหีบ",
    FarmAnimals = {"หมูป่า"},
    HuntWeapon = "ปืน",
    HuntWeapons = {"ปืน"},
    WoodToolMode = "ขวาน",
    StoneToolMode = "พิกแอกซ์",
    ChestWarpFarm = false,
    SafeWarp = false,
    SafeWarpRadius = 60,
    SafeWarpDist = 220,
    SafeWarpCd = 6,
    AutoCookFull = false,
    GrillMeats = {"ทั้งหมด"},
    AutoLantern = true,
    AutoGunPick = "อัตโนมัติ (เก่งสุด)",
    GunFastReload = false,
    HackSpeedMult = 1.5,
    NoGunAnim = false,
    SilentGun = false,
    AutoHitNodes = false,
    AutoHitRange = 10,
    AutoBossFarm = false,
    BossKeepDist = 45,
    BossKiteSpeed = 70,
    BossOrbitRadius = 80,
    AnimalShootRange = 40,
    FarmSafeHP = 36,
    FarmResumeHP = 60,
    AvoidTiger = false,
    TigerSafeDistance = 150,
    WhenTigerApproaches = "ถอยหนี",
    AutoReviveFree = false,
    AutoLeaveAtDay = false,
    LeaveTargetDay = 5,
    AlternateFarmTasks = false,
    HitsPerNode = 15,
    FarmSearchRadius = 643,
    SprintWhenFar = false,
    HumanLikeMove = false,
    SmoothPathing = false,
    AutoUnstuck = false,

    -- Combat
    KillAura = false,
    KillAuraTargets = {"ผี", "บอส", "เสือ", "โจร", "สัตว์"},
    AutoReequipLast = true,
    GunAura = false,
    GunCamLock = false,
    GunAuraTargets = {"ผี", "บอส", "เสือ", "โจร"},
    GunAnimals = {"หมูป่า"},
    GunTargetMode = "ใกล้ตัวที่สุด",
    GunOnlyInFOV = false,
    ShowFOV = false,
    FOVRadius = 160,
    PrioritizeBoss = false,
    GunRange = 800,
    GunVisibleCheck = false,
    AutoEquipGun = true,
    AutoReload = true,
    ShowBulletTracer = false,
    AutoDodgeTiger = false,
    AutoSkill = false,
    SkillMode = "หลายอาวุธ",
    SkillWeapons = {"ทั้งหมด"},
    SkillAlways = false,
    SkillRange = 25,
    LockCamBoss = false,
    LockCamBossTypes = {"กระสือ", "กระหัง", "เปรต", "เสือสมิง", "Ghoul", "นาเดีย"},

    -- Entity ESP & Alerts
    ESPHighlightBody = true,
    ESPShowDistance = true,
    ESPShowHP = true,
    ESPUnlimitedRange = true,
    ESPMaxDistance = 1000,
    ESPPlayers = false,
    ESPGhost = false,
    ESPBoss = false,
    ESPTiger = false,
    ESPBandit = false,
    ESPMonk = false,
    ESPSomsri = false,
    ESPJayry = false,
    ESPAnimals = false,
    ESPAnimalTypes = {"หมูป่า", "ทั้งหมด"},
    ESPBuriedChest = false,
    ESPBaseTreehouse = false,
    ESPShrine = false,
    TigerCenterWarning = false,
    TigerWarningDistance = 160,
    NotifyMonkSpawn = false,
    NotifySomsriSpawn = false,

    -- Codes & Lobby
    AutoRedeemCodes = false,
    CustomCodeInput = "",
    AutoLobby = false,
    LobbyMode = "EASY",

    WalkFling = false,
    TargetPlayer = nil,
    SelectedPlayerMenu = nil,
    CarryTween = false,
    CarryOffsetY = 3.5,
    CarryOffsetX = 0,
    CarryOffsetZ = 0,
    CarryRotX = 0,
    CarryRotY = 0,
    CarryRotZ = 0,
    ElectronSpin = false,
    OrbitRadius = 15,
    ElectronSpeed = 2.0,
    JumpDelay = 0.5,
    FlyAnimEnabled = true,
    SelectedFlyAnim = "Flying Helicopter",
    PlayerAnimEnabled = false,
    SelectedPlayerAnim = "Animation 1",
    AnimSpeed = 1,
    Gappo = false
}

local activeTween = nil
local function tweenTo(pos)
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or not pos then return end
    if activeTween then activeTween:Cancel() end
    local dist = (root.Position - pos).Magnitude
    activeTween = TweenService:Create(root, TweenInfo.new(dist / _G.TweenSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)})
    activeTween:Play()
end

-- ==========================================
-- ☁️ GEPPO (AIR WALK) SYSTEM
-- ==========================================
-- ==========================================
-- ☁️ GEPPO (AIR WALK) SYSTEM
-- ==========================================
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

local fixedY = nil
local platform = nil

if getgenv().GeppoLoopConnection then getgenv().GeppoLoopConnection:Disconnect() end
if getgenv().GeppoJumpConnection then getgenv().GeppoJumpConnection:Disconnect() end
if getgenv().GeppoCharConnection then getgenv().GeppoCharConnection:Disconnect() end

local function createPlatform()
    if platform then platform:Destroy() end
    platform = Instance.new("Part")
    platform.Size = Vector3.new(6, 1, 6)
    platform.Anchored = true
    platform.CanCollide = true
    platform.Transparency = 1
    platform.Material = Enum.Material.SmoothPlastic
    platform.Name = "GeppoPlatformExecutor"
    platform.Parent = workspace
end

local function destroyPlatform()
    if platform then
        platform:Destroy()
        platform = nil
    end
end

local function setupJumping(hum, root)
    if getgenv().GeppoJumpConnection then getgenv().GeppoJumpConnection:Disconnect() end
    getgenv().GeppoJumpConnection = hum.Jumping:Connect(function()
        if _G.Gappo then
            destroyPlatform()
            task.wait(0.15)
            if _G.Gappo and Character and root then
                fixedY = root.Position.Y - 3.1
                createPlatform()
            end
        end
    end)
end

getgenv().GeppoCharConnection = LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = Character:WaitForChild("Humanoid")
    RootPart = Character:WaitForChild("HumanoidRootPart")
    setupJumping(Humanoid, RootPart)
end)
setupJumping(Humanoid, RootPart)

getgenv().GeppoLoopConnection = RunService.Heartbeat:Connect(function()
    if not _G.Gappo or not Character or not RootPart or Humanoid.Health <= 0 then
        destroyPlatform()
        fixedY = nil
        return
    end

    if not fixedY then
        fixedY = RootPart.Position.Y - 3.5
    end

    if not platform then
        createPlatform()
    end
    platform.CFrame = CFrame.new(RootPart.Position.X, fixedY, RootPart.Position.Z)
end)

getgenv().ToggleGeppo = function(Value)
    _G.Gappo = Value
    if Value then
        fixedY = nil
        _G.WalkFling = false
        -- Library:SetFlag("WalkFlingToggle", false)
    else
        destroyPlatform()
        fixedY = nil
    end
end

-- ==========================================
-- 🌐 ฟังก์ชัน Teleport แยกออกมาอยู่นอกสคริปต์หลัก
-- ==========================================
_G.TeleportToPlayer = function(targetPlayer)
    if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        tweenTo(targetPlayer.Character.HumanoidRootPart.Position)
    end
end

-- โค้ดสร้างหน้า Players Page
local createHighlight
local SelectedPlayerInfoLabel = nil
Library.CreatePlayersPage = function(self, Window)
    local PlayersPage = Window:Page({Name = "Players", Columns = 1}) do
        local PlayerListSection = PlayersPage:Section({Name = "Player Manager", Side = 1}) do
            local playerItemsList = {}
            for _, p in ipairs(Players:GetPlayers()) do
                table.insert(playerItemsList, p.DisplayName .. " (@" .. p.Name .. ")")
            end
            local ConfigsSearchbox = PlayerListSection:Searchbox({
                Name = "Search players...",
                Flag = "PlayersSearchbox",
                Items = playerItemsList,
                Multi = false,
                Callback = function(Value)
                    for _, p in pairs(Players:GetPlayers()) do
                        if Value:find(p.Name) or Value:find(p.DisplayName) then
                            _G.SelectedPlayerMenu = p
                            _G.TargetPlayer = p
                         
                            if SelectedPlayerInfoLabel and SelectedPlayerInfoLabel.SetText then
                                SelectedPlayerInfoLabel:SetText(p.DisplayName .. " - " .. p.UserId .. "\nAccount Age: " .. (p.AccountAge or 0) .. " days")
                            end
                            break
                        end
                    end
                end
            })

            task.spawn(function()
                local gen, lastSig = getgenv().__P888_GEN, nil
                while task.wait(1) and getgenv().__P888_GEN == gen do
                    local CurrentPlayers = {}
                    for _, player in ipairs(Players:GetPlayers()) do
                        table.insert(CurrentPlayers, player.DisplayName .. " (@" .. player.Name .. ")")
                    end
                    local sig = table.concat(CurrentPlayers, "\n")
                    if sig ~= lastSig then
                        lastSig = sig
                        if ConfigsSearchbox and ConfigsSearchbox.Refresh then
                            ConfigsSearchbox:Refresh(CurrentPlayers, false)
                        end
                    end
                end
            end)

            PlayerListSection:Dropdown({
                Name = "Status Selection",
                Items = {"Neutral", "Friend", "Enemy", "Ignore"},
                Flag = "PlayerStatusDropdown",
                Default = "Neutral",
                Multi = false,
                Callback = function(Value)
                    if _G.SelectedPlayerMenu then
                        _G.PlayerStatuses[_G.SelectedPlayerMenu.UserId] = Value
                        if createHighlight then
                            createHighlight(_G.SelectedPlayerMenu)
                        end
                    end
                end,
            })

            local ActionButton = PlayerListSection:Button()
            ActionButton:Add("Teleport", function()
                -- เรียกใช้ฟังก์ชันนอกสคริปต์ผ่าน _G
                _G.TeleportToPlayer(_G.SelectedPlayerMenu)
            end)
            ActionButton:Add("Spectate", function()
                if _G.SelectedPlayerMenu and _G.SelectedPlayerMenu.Character and _G.SelectedPlayerMenu.Character:FindFirstChildOfClass("Humanoid") then
                    Camera.CameraSubject = _G.SelectedPlayerMenu.Character:FindFirstChildOfClass("Humanoid")
                end
            end)
            ActionButton:Add("Select as Target", function()
                if _G.SelectedPlayerMenu then
                    _G.TargetPlayer = _G.SelectedPlayerMenu
                end
            end)
            ActionButton:Add("Highlight", function()
                if _G.SelectedPlayerMenu then
                    createHighlight(_G.SelectedPlayerMenu)
                end
            end)
            ActionButton:Add("Cancel", function()
                _G.SelectedPlayerMenu = nil
                _G.TargetPlayer = nil
                Camera.CameraSubject = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            end)
        end

        local InfoSection = PlayersPage:Section({Name = "Player Info", Side = 1}) do
            SelectedPlayerInfoLabel = InfoSection:Label("Select a player to view profile")
        end

        local NameSection = PlayersPage:Section({Name = "Name Display", Side = 1}) do
            NameSection:Toggle({
                Name = "แสดงชื่อผู้เล่น (ESP NameTag)",
                Flag = "ESPShowNamesToggle",
                Default = true,
                Callback = function(Value)
                    _G.ESPShowNames = Value
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= lp and p.Character then pcall(createHighlight, p) end
                    end
                end,
            })
            NameSection:Toggle({
                Name = "ซ่อนชื่อในแท็บเกม Roblox",
                Flag = "HideRobloxTabNamesToggle",
                Default = false,
                Callback = function(Value)
                    pcall(function()
                        local sg = game:GetService("StarterGui")
                        sg:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not Value)
                    end)
                end,
            })
            NameSection:Toggle({
                Name = "ซ่อนชื่อเหนือหัวผู้เล่น",
                Flag = "HideHeadNamesToggle",
                Default = false,
                Callback = function(Value)
                    _G.HideHeadNames = Value
                    local function apply(p)
                        pcall(function()
                            if p.Character then
                                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                                if hum then
                                    hum.DisplayDistanceType = Value and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
                                end
                            end
                        end)
                    end
                    for _, p in ipairs(Players:GetPlayers()) do apply(p) end
                end,
            })
        end
    end  
    return PlayersPage
end

local flyAnims = {
  
}

local playerAnims = {

}

local currentPlayerTrack = nil
local currentPlayerAnimId = nil
local currentFlyTrack = nil
local currentAnimId = nil

local ANIM_ID = "rbxassetid://79053275717483"
local anim = Instance.new("Animation")
anim.AnimationId = ANIM_ID
local animTrack = nil
local currentOrbitCFrame = CFrame.new()
local currentTime = 0
local electronAngle = 0

local function getNearbyPlayers()
    local nearbyList = {}
    local myChar = lp.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nearbyList end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local targetRoot = p.Character.HumanoidRootPart
            local dist = (myRoot.Position - targetRoot.Position).Magnitude
            table.insert(nearbyList, {Player = p, Distance = dist})
        end
    end
    table.sort(nearbyList, function(a, b)
        return a.Distance < b.Distance
    end)
    return nearbyList
end

local Lighting = game:GetService("Lighting")

local friendCache = {}
local function isFriendPlayer(targetPlayer)
    if not targetPlayer then return false end
    local status = _G.PlayerStatuses[targetPlayer.UserId]
    if status == "Friend" then
        return true
    elseif status == "Enemy" or status == "Ignore" then
        return false
    end

    if friendCache[targetPlayer.UserId] == nil then
        local ok, result = pcall(function()
            return lp:IsFriendsWith(targetPlayer.UserId)
        end)
        friendCache[targetPlayer.UserId] = ok and result or false
    end
    return friendCache[targetPlayer.UserId]
end

local function shouldShowESP(targetPlayer)
    if not targetPlayer or targetPlayer == lp then return false end
    if _G.PlayerStatuses[targetPlayer.UserId] == "Ignore" then
        return false
    end
    if _G.FriendESPOnly then
        return isFriendPlayer(targetPlayer)
    end
    return true
end

-- ==========================================
-- 🌙 NIGHT VISION (NO-FLICKER), BRIGHTNESS, NO FOG & LOW GRAPHICS
-- ==========================================
local savedLightingState = nil
local applyingLightingGuard = false

local oldNvCC = Lighting:FindFirstChild("AyaNightVisionCC")
if oldNvCC then oldNvCC:Destroy() end
local nvColorCorrection = Instance.new("ColorCorrectionEffect")
nvColorCorrection.Name = "AyaNightVisionCC"
nvColorCorrection.Enabled = false
nvColorCorrection.Parent = Lighting

local function captureLightingState()
    if not savedLightingState then
        savedLightingState = {
            Brightness = Lighting.Brightness,
            GlobalShadows = Lighting.GlobalShadows,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
        }
    end
end

local function applyLightingOverrides()
    if applyingLightingGuard then return end
    applyingLightingGuard = true

    local nvOn = _G.NightVision
    local wbOn = _G.WorldBrightness
    local lowGfx = _G.LowGraphics

    if nvOn or wbOn or lowGfx then
        captureLightingState()

        local nvRatio = math.clamp((_G.NightVisionBrightness or 60) / 100, 0, 1)
        local wbMult = wbOn and (_G.WorldBrightnessValue or 1) or 1

        if nvOn then
            local ambVal = math.floor(135 + nvRatio * 120)
            Lighting.Ambient = Color3.fromRGB(ambVal, ambVal, ambVal)
            Lighting.OutdoorAmbient = Color3.fromRGB(math.min(255, ambVal + 20), math.min(255, ambVal + 20), math.min(255, ambVal + 20))
            Lighting.Brightness = (1.2 + nvRatio * 2.3) * wbMult
            Lighting.GlobalShadows = false
            nvColorCorrection.Brightness = 0.04 + nvRatio * 0.22
            nvColorCorrection.Contrast = 0.04
            nvColorCorrection.Enabled = true
        else
            nvColorCorrection.Enabled = false
            if savedLightingState then
                Lighting.Ambient = savedLightingState.Ambient
                Lighting.OutdoorAmbient = savedLightingState.OutdoorAmbient
                Lighting.Brightness = wbOn and (savedLightingState.Brightness * wbMult) or savedLightingState.Brightness
                Lighting.GlobalShadows = lowGfx and false or savedLightingState.GlobalShadows
            end
        end
    else
        nvColorCorrection.Enabled = false
        if savedLightingState then
            Lighting.Brightness = savedLightingState.Brightness
            Lighting.GlobalShadows = savedLightingState.GlobalShadows
            Lighting.Ambient = savedLightingState.Ambient
            Lighting.OutdoorAmbient = savedLightingState.OutdoorAmbient
            savedLightingState = nil
        end
    end

    applyingLightingGuard = false
end

local function applyNightVision(enabled)
    _G.NightVision = enabled
    applyLightingOverrides()
end

local savedFogState = nil
local savedAtmospheres = {}
local function clearAtmosphereFog(inst)
    if inst:IsA("Atmosphere") then
        if not savedAtmospheres[inst] then
            savedAtmospheres[inst] = {
                Density = inst.Density,
                Offset = inst.Offset,
                Glare = inst.Glare,
                Haze = inst.Haze,
            }
        end
        inst.Density = 0
        inst.Offset = 0
        inst.Glare = 0
        inst.Haze = 0
    end
end

local function applyNoFog(enabled, skipScan)
    if applyingLightingGuard then return end
    applyingLightingGuard = true
    if enabled then
        if not savedFogState then
            savedFogState = {
                FogStart = Lighting.FogStart,
                FogEnd = Lighting.FogEnd,
            }
        end
        Lighting.FogStart = 100000
        Lighting.FogEnd = 100000
        if not skipScan then
            for _, desc in ipairs(Lighting:GetDescendants()) do
                clearAtmosphereFog(desc)
            end
        else
            for inst, _ in pairs(savedAtmospheres) do
                if inst and inst.Parent then
                    inst.Density = 0
                    inst.Offset = 0
                    inst.Glare = 0
                    inst.Haze = 0
                end
            end
        end
    else
        if savedFogState then
            Lighting.FogStart = savedFogState.FogStart
            Lighting.FogEnd = savedFogState.FogEnd
            savedFogState = nil
        end
        for inst, orig in pairs(savedAtmospheres) do
            if inst and inst.Parent then
                inst.Density = orig.Density
                inst.Offset = orig.Offset
                inst.Glare = orig.Glare
                inst.Haze = orig.Haze
            end
        end
        table.clear(savedAtmospheres)
    end
    applyingLightingGuard = false
end

for _, prop in ipairs({"Brightness", "Ambient", "OutdoorAmbient", "GlobalShadows"}) do
    Library:Connect(Lighting:GetPropertyChangedSignal(prop), function()
        if not applyingLightingGuard and (_G.NightVision or _G.WorldBrightness or _G.LowGraphics) then
            applyLightingOverrides()
        end
    end)
end

for _, prop in ipairs({"FogStart", "FogEnd"}) do
    Library:Connect(Lighting:GetPropertyChangedSignal(prop), function()
        if not applyingLightingGuard and _G.NoFog then
            applyNoFog(true, true)
        end
    end)
end

Library:Connect(Lighting.DescendantAdded, function(desc)
    if _G.NoFog then
        clearAtmosphereFog(desc)
    end
end)

local savedLowGfxProps = {}
local function applyLowGraphics(enabled)
    if enabled then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                if savedLowGfxProps[obj] == nil then
                    savedLowGfxProps[obj] = obj.Enabled
                end
                obj.Enabled = false
            elseif obj:IsA("BasePart") and not obj:IsA("Terrain") then
                if savedLowGfxProps[obj] == nil then
                    savedLowGfxProps[obj] = { Material = obj.Material, CastShadow = obj.CastShadow }
                end
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
            end
        end
        for _, eff in ipairs(Lighting:GetChildren()) do
            if (eff:IsA("BloomEffect") or eff:IsA("SunRaysEffect") or eff:IsA("DepthOfFieldEffect")) and eff.Name ~= "AyaNightVisionCC" then
                if savedLowGfxProps[eff] == nil then
                    savedLowGfxProps[eff] = eff.Enabled
                end
                eff.Enabled = false
            end
        end
    else
        for obj, orig in pairs(savedLowGfxProps) do
            if obj and obj.Parent then
                if type(orig) == "boolean" then
                    obj.Enabled = orig
                elseif type(orig) == "table" then
                    obj.Material = orig.Material
                    obj.CastShadow = orig.CastShadow
                end
            end
        end
        table.clear(savedLowGfxProps)
    end
    applyLightingOverrides()
end

local savedPartTransparencies = {}
local function buildCharacterSet()
    local charSet = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            charSet[p.Character] = true
        end
    end
    return charSet
end

local function isPartExcludedFromTransparency(part, charSet)
    if not part:IsA("BasePart") or part:IsA("Terrain") then
        return true
    end
    if part.Name == "FlyPlatform" or part.Name == "GeppoPlatformExecutor" then
        return true
    end
    local anc = part
    while anc and anc ~= workspace do
        if charSet[anc] then
            return true
        end
        anc = anc.Parent
    end
    return false
end

local function setPartTransparency(part, targetAlpha, charSet)
    if isPartExcludedFromTransparency(part, charSet) then return end
    if savedPartTransparencies[part] == nil then
        if part.Transparency >= 1 then return end
        savedPartTransparencies[part] = part.Transparency
    end
    part.Transparency = math.max(savedPartTransparencies[part], targetAlpha)
end

local function applyMapTransparency(enabled)
    if enabled then
        local charSet = buildCharacterSet()
        local targetAlpha = _G.MapTransparencyValue or 0.5
        for _, desc in ipairs(workspace:GetDescendants()) do
            setPartTransparency(desc, targetAlpha, charSet)
        end
    else
        for part, orig in pairs(savedPartTransparencies) do
            if part and part.Parent then
                part.Transparency = orig
            end
        end
        table.clear(savedPartTransparencies)
    end
end

local function refreshMapTransparencyValue()
    if not _G.MapTransparency then return end
    local targetAlpha = _G.MapTransparencyValue or 0.5
    for part, orig in pairs(savedPartTransparencies) do
        if part and part.Parent then
            part.Transparency = math.max(orig, targetAlpha)
        else
            savedPartTransparencies[part] = nil
        end
    end
end

Library:Connect(workspace.DescendantAdded, function(desc)
    if _G.MapTransparency then
        local charSet = buildCharacterSet()
        setPartTransparency(desc, _G.MapTransparencyValue or 0.5, charSet)
    end
end)

-- ==========================================
-- 📦 2D BOX ESP OVERLAY (กรอบผู้เล่น)
-- ==========================================
local espGuiParent = gethui and gethui() or CoreGui
local oldEspOverlay = espGuiParent:FindFirstChild("AyaESP_Overlay")
if oldEspOverlay then oldEspOverlay:Destroy() end

local espOverlay = Instance.new("ScreenGui")
espOverlay.Name = "AyaESP_Overlay"
espOverlay.IgnoreGuiInset = true
espOverlay.ResetOnSpawn = false
espOverlay.DisplayOrder = 5
espOverlay.Parent = espGuiParent

local espBoxes = {}

local function getOrCreateBox(targetPlayer)
    local entry = espBoxes[targetPlayer]
    if entry and entry.Frame and entry.Frame.Parent then
        return entry
    end

    local frame = Instance.new("Frame")
    frame.Name = "Box_" .. targetPlayer.Name
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = espOverlay

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.8
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = _G.BoxESPColor or Color3.fromRGB(147, 230, 237)
    stroke.Parent = frame

    entry = { Frame = frame, Stroke = stroke }
    espBoxes[targetPlayer] = entry
    return entry
end

local function removeBoxESP(targetPlayer)
    local entry = espBoxes[targetPlayer]
    if entry then
        if entry.Frame then entry.Frame:Destroy() end
        espBoxes[targetPlayer] = nil
    end
end

local function hideAllBoxESP()
    for _, entry in pairs(espBoxes) do
        if entry.Frame then
            entry.Frame.Visible = false
        end
    end
end

local function updateBoxESP()
    if not _G.BoxESP then
        hideAllBoxESP()
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then
        hideAllBoxESP()
        return
    end

    local viewport = cam.ViewportSize
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 and shouldShowESP(p) then
                local cf, size = char:GetBoundingBox()
                local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
                local minX, minY = math.huge, math.huge
                local maxX, maxY = -math.huge, -math.huge
                local anyInFront = false

                for sx = -1, 1, 2 do
                    for sy = -1, 1, 2 do
                        for sz = -1, 1, 2 do
                            local worldPos = cf * Vector3.new(hx * sx, hy * sy, hz * sz)
                            local screenPos = cam:WorldToViewportPoint(worldPos)
                            if screenPos.Z > 0 then
                                anyInFront = true
                                if screenPos.X < minX then minX = screenPos.X end
                                if screenPos.Y < minY then minY = screenPos.Y end
                                if screenPos.X > maxX then maxX = screenPos.X end
                                if screenPos.Y > maxY then maxY = screenPos.Y end
                            end
                        end
                    end
                end

                local entry = getOrCreateBox(p)
                if anyInFront and maxX > 0 and minX < viewport.X and maxY > 0 and minY < viewport.Y then
                    entry.Frame.Position = UDim2.fromOffset(minX, minY)
                    entry.Frame.Size = UDim2.fromOffset(math.max(4, maxX - minX), math.max(4, maxY - minY))
                    entry.Stroke.Color = isFriendPlayer(p) and _G.FriendESPColor or _G.BoxESPColor
                    entry.Frame.Visible = true
                else
                    entry.Frame.Visible = false
                end
            else
                local entry = espBoxes[p]
                if entry and entry.Frame then
                    entry.Frame.Visible = false
                end
            end
        end
    end
end

Library:Connect(Players.PlayerRemoving, function(p)
    removeBoxESP(p)
end)

createHighlight = function(targetPlayer)
    local char = targetPlayer.Character
    if not char then return end

    local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local targetRoot = char:FindFirstChild("HumanoidRootPart")
    local dist = (myRoot and targetRoot) and (myRoot.Position - targetRoot.Position).Magnitude or 0
    local inRange = _G.ESPUnlimitedRange or (dist <= (_G.ESPMaxDistance or 1000))

    local playerEspOn = _G.ESP or _G.ESPPlayers
    local show = shouldShowESP(targetPlayer) and inRange
    local isFriend = isFriendPlayer(targetPlayer)
    local activeColor = isFriend and _G.FriendESPColor or (_G.GlowESP and _G.GlowESPColor or Color3.fromRGB(90, 175, 255))

    local highlight = char:FindFirstChild("AyaESP") or Instance.new("Highlight")
    highlight.Name = "AyaESP"
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = activeColor
    highlight.FillTransparency = _G.GlowESP and (_G.GlowESPTransparency or 0.35) or 0.8
    highlight.OutlineColor = _G.GlowESP and activeColor:Lerp(Color3.new(1, 1, 1), 0.45) or Color3.fromRGB(255, 255, 255)
    highlight.OutlineTransparency = 0
    highlight.Adornee = char
    highlight.Parent = char
    highlight.Enabled = show and ((playerEspOn and _G.ESPHighlightBody) or _G.GlowESP)

    local lightHost = targetRoot or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if lightHost then
        local glowLight = lightHost:FindFirstChild("AyaGlowLight")
        if show and _G.GlowESP then
            if not glowLight then
                glowLight = Instance.new("PointLight")
                glowLight.Name = "AyaGlowLight"
                glowLight.Shadows = false
                glowLight.Parent = lightHost
            end
            glowLight.Color = activeColor
            glowLight.Brightness = 2.5
            glowLight.Range = 16
            glowLight.Enabled = true
        elseif glowLight then
            glowLight.Enabled = false
        end
    end

    local billboard = char:FindFirstChild("NameTag") or Instance.new("BillboardGui")
    if not char:FindFirstChild("NameTag") then
        billboard.Name = "NameTag"
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 3.2, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = char
        local nameLabel = Instance.new("TextLabel", billboard)
        nameLabel.Name = "InfoLabel"
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.TextColor3 = Color3.fromRGB(147, 230, 237)
        nameLabel.Font = Enum.Font.SourceSansBold
        nameLabel.TextSize = 14
        nameLabel.TextStrokeTransparency = 0
    end

    local label = billboard:FindFirstChild("InfoLabel")
    if label then
        local prefix = isFriend and "[Friend] " or ""
        local textParts = { prefix .. targetPlayer.DisplayName .. " (@" .. targetPlayer.Name .. ")" }
        if _G.ESPShowDistance and targetRoot and myRoot then
            table.insert(textParts, string.format("[%dm]", math.floor(dist)))
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if _G.ESPShowHP and hum then
            table.insert(textParts, string.format("HP:%d/%d", math.floor(hum.Health), math.floor(hum.MaxHealth)))
        end
        label.Text = table.concat(textParts, " ")
        label.TextColor3 = isFriend and _G.FriendESPColor or Color3.fromRGB(147, 230, 237)
    end
    billboard.Enabled = show and playerEspOn and (_G.ESPShowNames ~= false)

    local rootPart = char:FindFirstChild("HumanoidRootPart")
    local itemBillboard = char:FindFirstChild("ItemESP_Tag")

    if show and _G.ItemESP and rootPart then
        if not itemBillboard then
            itemBillboard = Instance.new("BillboardGui")
            itemBillboard.Name = "ItemESP_Tag"
            itemBillboard.Size = UDim2.new(0, 200, 0, 80)
            itemBillboard.StudsOffset = Vector3.new(0, -3.5, 0)
            itemBillboard.AlwaysOnTop = true
            itemBillboard.Parent = char

            local imgIcon = Instance.new("ImageLabel", itemBillboard)
            imgIcon.Name = "ItemIcon"
            imgIcon.Size = UDim2.new(0, 35, 0, 35)
            imgIcon.Position = UDim2.new(0.5, -17, 0, 0)
            imgIcon.BackgroundTransparency = 1
            imgIcon.Image = ""

            local itemLabel = Instance.new("TextLabel", itemBillboard)
            itemLabel.Name = "ItemText"
            itemLabel.Size = UDim2.new(1, 0, 0, 40)
            itemLabel.Position = UDim2.new(0, 0, 0, 35)
            itemLabel.BackgroundTransparency = 1
            itemLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
            itemLabel.Font = Enum.Font.SourceSansBold
            itemLabel.TextSize = 13
            itemLabel.TextWrapped = true
            itemLabel.TextStrokeTransparency = 0
        end

        local itemsList = {}
        local foundImage = ""
        
        for _, item in pairs(char:GetChildren()) do
            if item:IsA("Tool") then
                table.insert(itemsList, item.Name)
                if item.TextureId ~= "" then
                    foundImage = item.TextureId
                end
            end
        end
        
        local backpack = targetPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, item in pairs(backpack:GetChildren()) do
                if item:IsA("Tool") then
                    table.insert(itemsList, item.Name)
                    if foundImage == "" and item.TextureId ~= "" then
                        foundImage = item.TextureId
                    end
                end
            end
        end

        local icon = itemBillboard:FindFirstChild("ItemIcon")
        local txt = itemBillboard:FindFirstChild("ItemText")
        
        if icon and txt then
            if #itemsList > 0 then
                txt.Text = "[" .. table.concat(itemsList, ", ") .. "]"
                if foundImage ~= "" and foundImage:find("rbxasset") then
                    icon.Image = foundImage
                    icon.Visible = true
                else
                    icon.Visible = false
                end
                itemBillboard.Enabled = true
            else
                txt.Text = "No Items"
                icon.Visible = false
                itemBillboard.Enabled = true
            end
        end
    else
        if itemBillboard then
            itemBillboard.Enabled = false
        end
    end
end

local walkFlingConn = nil
local walkFlingNoclipConn = nil

task.spawn(function()
    local gen = getgenv().__P888_GEN
    local wfParts, wfChar, wfAt = {}, nil, 0
    while getgenv().__P888_GEN == gen do
        task.wait(0.2)
        if _G.WalkFling and not walkFlingConn then
            walkFlingNoclipConn = P888_Bind(RunService.Stepped, function()
                local char = lp.Character
                if char and _G.WalkFling then
                    local now = os.clock()
                    if char ~= wfChar or now - wfAt > 1 then
                        wfChar, wfAt = char, now
                        wfParts = {}
                        for _, part in ipairs(char:GetDescendants()) do
                            if part:IsA("BasePart") then wfParts[#wfParts + 1] = part end
                        end
                    end
                    for i = 1, #wfParts do
                        local part = wfParts[i]
                        if part.Parent and part.CanCollide then part.CanCollide = false end
                    end
                end
            end)

            walkFlingConn = task.spawn(function()
                while _G.WalkFling and getgenv().__P888_GEN == gen do
                    RunService.Heartbeat:Wait()
                    local character = lp.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local vel, movel = nil, 0.1

                    while _G.WalkFling and not (character and character.Parent and root and root.Parent) do
                        RunService.Heartbeat:Wait()
                        character = lp.Character
                        root = character and character:FindFirstChild("HumanoidRootPart")
                    end

                    if not _G.WalkFling then break end

                    vel = root.Velocity
                    root.Velocity = vel * 15000 + Vector3.new(0, 10000, 0)

                    RunService.RenderStepped:Wait()
                    if _G.WalkFling and character and character.Parent and root and root.Parent then
                        root.Velocity = vel
                    end

                    RunService.Stepped:Wait()
                    if _G.WalkFling and character and character.Parent and root and root.Parent then
                        root.Velocity = vel + Vector3.new(0, movel, 0)
                        movel = movel * -1
                    end
                end
            end)
        elseif not _G.WalkFling and walkFlingConn then
            if walkFlingNoclipConn then
                walkFlingNoclipConn:Disconnect()
                walkFlingNoclipConn = nil
            end
            walkFlingConn = nil

            local char = lp.Character
            if char then
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    rootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    rootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                end

                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end
    end
end)

local activeTween = nil
local function tweenTo(pos)
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or not pos then return end
    if activeTween then activeTween:Cancel() end
    local dist = (root.Position - pos).Magnitude
    activeTween = TweenService:Create(root, TweenInfo.new(dist / _G.TweenSpeed, Enum.EasingStyle.Linear), {CFrame = CFrame.new(pos)})
    activeTween:Play()
end

local function setNextOrbit(targetHrp)
    if not targetHrp then return end
    local upDirection = Vector3.new(0, 1, 0)
    local randomDirection = Vector3.new(math.random()-0.5, math.random()-0.5, math.random()-0.5).Unit
    currentOrbitCFrame = CFrame.lookAt(targetHrp.Position, targetHrp.Position + randomDirection, upDirection)
end

-- ==========================================
-- 🛠️ CORE HELPERS, SCANNER, SERVER & ADMIN
-- ==========================================
local function safeNotify(title, msg, duration)
    pcall(function()
        if Library and Library.Notification then
            Library:Notification(title, msg, duration or 4)
        end
    end)
end

local function matchesAnyKeyword(str, keywords)
    if not str or str == "" then return false end
    local lower = string.lower(str)
    for _, kw in ipairs(keywords) do
        if string.find(lower, string.lower(kw), 1, true) then
            return true
        end
    end
    return false
end

local function tryFirePrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    if fireproximityprompt then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
    end
    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.05)
        prompt:InputHoldEnd()
    end)
    return ok
end

local function getModelPivotPos(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then
        return inst.Position
    elseif inst:IsA("Model") then
        local root = inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
        if root then return root.Position end
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok and cf then return cf.Position end
    end
    return nil
end

local ANIMAL_KEY_ALIAS = {
    ["หมูป่า"] = {"boar"},
    ["กวาง"] = {"deer"},
    ["กระต่าย"] = {"rabbit"},
    ["หมาป่า"] = {"wolf"},
    ["ไก่"] = {"rooster", "chicken"},
    ["ทั้งหมด"] = {"__all__"},
    ["สัตว์ทั้งหมด"] = {"__all__"},
}

local function getBandageCount()
    for _, cont in ipairs({lp, lp.Character}) do
        if cont then
            local ok, attrs = pcall(function() return cont:GetAttributes() end)
            if ok and type(attrs) == "table" then
                for k, v in pairs(attrs) do
                    if type(v) == "number" and matchesAnyKeyword(k, {"bandage", "bandages"}) then
                        return v
                    end
                end
            end
        end
    end
    return nil
end

local function toolHasStock(item)
    local c = item:GetAttribute("Count")
    if type(c) == "number" then return c > 0 end
    if item:GetAttribute("Consumable") ~= nil then
        local cn = tostring(item:GetAttribute("Consumable") or "") .. " " .. tostring(item.Name or "")
        if matchesAnyKeyword(cn, {"bandage", "ผ้าพันแผล", "พันแผล"}) then
            local bc = getBandageCount()
            if type(bc) == "number" then return bc > 0 end
        end
    end
    return true
end

local function findToolByKeywords(keywords, excludeKeywords, skipNoAttack)
    local containers = {}
    if lp.Character then table.insert(containers, lp.Character) end
    local backpack = lp:FindFirstChild("Backpack")
    if backpack then table.insert(containers, backpack) end
    for _, container in ipairs(containers) do
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and matchesAnyKeyword(item.Name, keywords) and toolHasStock(item) then
                local ok = true
                if excludeKeywords and matchesAnyKeyword(item.Name, excludeKeywords) then ok = false end
                if skipNoAttack and item:GetAttribute("NoAttack") == true then ok = false end
                if ok then
                    return item, (container == lp.Character)
                end
            end
        end
    end
    return nil, false
end

local function equipToolNow(tool)
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or not tool then return false end
    if tool.Parent == char then return true end
    if tool.Parent == nil then return false end
    pcall(function() hum:EquipTool(tool) end)
    task.wait(0.12)
    return tool.Parent == char
end

local function equipAndUseTool(keywords, excludeKeywords, skipNoAttack)
    local tool, equipped = findToolByKeywords(keywords, excludeKeywords, skipNoAttack)
    if not tool then return false end
    if not equipped and not equipToolNow(tool) then return false end
    pcall(function() tool:Activate() end)
    return true
end

-- ===== PASSS888 shared tool helpers (guns / hunt weapons) =====
-- Kept inside a do-block and exported through ONE table to save main-chunk locals.
local P888H = {}
do
local P888_GUN_KW = {"rifle", "pistol", "shotgun", "double barrel", "duogun", "duo gun", "barrel", "gun", "musket", "bow", "revolver", "sniper", "smg", "uzi", "carbine", "flintlock", "blunderbuss", "machinegun", "machine gun", "ak47", "m4", "ปืน", "ธนู"}
local P888_NOTGUN_KW = {"ammo", "shells", "bullet", "กระสุน"}
local function p888IsGunTool(t)
    if not t or not t:IsA("Tool") then return false end
    if matchesAnyKeyword(t.Name, P888_NOTGUN_KW) then return false end
    if matchesAnyKeyword(t.Name, P888_GUN_KW) then return true end
    -- Real guns can have an Ammo attribute; do not reject them because of it.
    if t:GetAttribute("Mag") ~= nil or t:GetAttribute("GunReloadDuration") ~= nil then return true end
    local okAttr, attrs = pcall(function() return t:GetAttributes() end)
    if okAttr and type(attrs) == "table" then
        for k in pairs(attrs) do
            local kl = string.lower(tostring(k))
            if string.find(kl, "mag", 1, true) or string.find(kl, "ammo", 1, true) or string.find(kl, "reload", 1, true) then
                return true
            end
        end
    end
    local wt = t:GetAttribute("WeaponType") or t:GetAttribute("Type")
    if type(wt) == "string" and matchesAnyKeyword(wt, {"gun", "rifle", "pistol", "shotgun", "bow"}) then return true end
    return false
end
local function p888AllGunTools()
    local out, seen = {}, {}
    for _, cont in ipairs({lp.Character, lp:FindFirstChild("Backpack")}) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if p888IsGunTool(t) and not seen[t] then
                    seen[t] = true
                    out[#out + 1] = t
                end
            end
        end
    end
    return out
end
local function p888GunChoices()
    local names, seen = {"อัตโนมัติ (เก่งสุด)"}, {["อัตโนมัติ (เก่งสุด)"] = true}
    for _, t in ipairs(p888AllGunTools()) do
        if not seen[t.Name] then seen[t.Name] = true names[#names + 1] = t.Name end
    end
    return names
end
local function p888PickGunTool()
    local guns = p888AllGunTools()
    if #guns == 0 then return nil end
    local want = _G.AutoGunPick
    if type(want) == "string" and want ~= "" and not matchesAnyKeyword(want, {"อัตโนมัติ", "เก่งสุด", "auto", "best"}) then
        for _, g in ipairs(guns) do
            if string.find(string.lower(g.Name), string.lower(want), 1, true) then return g end
        end
    end
    table.sort(guns, function(a, b)
        local ae = tonumber(a:GetAttribute("EnhanceLevel")) or 0
        local be = tonumber(b:GetAttribute("EnhanceLevel")) or 0
        if ae ~= be then return ae > be end
        return #a.Name > #b.Name
    end)
    return guns[1]
end

-- Aim at the torso center and lead moving targets so shots land.
local function p888GunAimPoint(part, myRoot)
    if not part or not part.Parent then return nil end
    local pos = part.Position
    local dist = myRoot and (pos - myRoot.Position).Magnitude or 0
    local v = part.AssemblyLinearVelocity
    if v and v.Magnitude > 120 then v = v.Unit * 120 end
    local lead = math.clamp(dist / 1200, 0.02, 0.18)
    return pos + v * lead
end

-- Stop gun shoot/reload animations and mute gun sounds (for NoGunAnim / SilentGun)
local P888_GUN_FX_KW = {"gun", "shoot", "shot", "fire", "reload", "rifle", "pistol", "shotgun", "bang", "shell", "aim", "ปืน", "ยิง"}
local P888_LOCO_KW = {"run", "walk", "idle", "fall", "jump", "climb", "swim", "sit", "sleep", "toolnone", "equip", "unequip", "วิ่ง", "เดิน", "ยืน"}
local P888_GUN_ANIM_KW = {"gun", "shoot", "shot", "fire", "reload", "rifle", "pistol", "shotgun", "double barrel", "duogun", "barrel", "musket", "aim", "ปืน", "ยิง"}
local function p888StopGunAnim(hum)
    if not hum then return end
    pcall(function()
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then return end
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
            local nm = string.lower(tostring(tr.Name or "")) .. " " .. string.lower(tostring(tr.Animation and tr.Animation.AnimationId or ""))
            local isGunAnim = matchesAnyKeyword(nm, P888_GUN_ANIM_KW)
            local isLoco = false
            for _, kw in ipairs(P888_LOCO_KW) do
                if string.find(nm, kw, 1, true) then isLoco = true break end
            end
            -- Gun tracks named like "PistolIdle" or "RifleEquip" still count as gun animations.
            if isGunAnim or (_G.NoGunAnim and not isLoco) then
                pcall(function() tr:Stop(0) end)
            end
        end
    end)
end
local function p888SilenceGun(c, hum, gunTool)
    if _G.NoGunAnim then
        _G._p888GunSilenceUntil = os.clock() + 0.8
        p888StopGunAnim(hum)
        task.defer(function() p888StopGunAnim(hum) end)
    end
    if _G.SilentGun then
        local function mute(inst)
            if not inst then return end
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("Sound") then
                    local nm = string.lower(tostring(d.Name)) .. " " .. string.lower(tostring(d.SoundId or ""))
                    if matchesAnyKeyword(nm, P888_GUN_FX_KW) then
                        pcall(function() d.Volume = 0 end)
                        pcall(function() d.Playing = false end)
                    end
                end
            end
        end
        mute(gunTool)
        mute(c)
        pcall(function() mute(game:GetService("SoundService")) end)
    end
end

local P888_HUNT_KW = {
    ["ปืน"] = {"gun", "rifle", "pistol", "shotgun", "double barrel", "duogun", "barrel", "musket", "ปืน"},
    ["ดาบ"] = {"sword", "dagger", "knife", "machete", "katana", "khmer", "yantra", "ดาบ", "มีด"},
    ["ขวาน"] = {"axe", "khmer", "yantra", "ขวาน"},
    ["มีด"] = {"knife", "dagger", "machete", "มีด"},
    ["ธนู"] = {"bow", "crossbow", "ธนู"},
}
local function p888HuntSelection()
    local sel = _G.HuntWeapons
    if type(sel) == "table" and #sel > 0 then return sel end
    local single = _G.HuntWeapon
    if type(single) == "table" and #single > 0 then return single end
    if type(single) == "string" and single ~= "" and single ~= "อัตโนมัติ" then return { single } end
    return {"ปืน", "ดาบ"}
end
local function p888HuntKeywords()
    local kws = {}
    local seen = {}
    for _, s in ipairs(p888HuntSelection()) do
        local map = P888_HUNT_KW[s]
        if s == "ทั้งหมด" or s == "อัตโนมัติ" then
            map = {"sword", "dagger", "knife", "machete", "axe", "gun", "rifle", "pistol", "shotgun", "barrel", "bow", "khmer", "yantra", "ดาบ", "มีด", "ขวาน", "ปืน", "ธนู"}
        end
        if map then
            for _, kw in ipairs(map) do
                if not seen[kw] then seen[kw] = true kws[#kws + 1] = kw end
            end
        elseif not seen[s] then
            seen[s] = true kws[#kws + 1] = s
        end
    end
    return kws
end
-- ===== Fake body detector (Saming clone etc.) =====
local P888_FAKE_KW = {"clone", "fake", "decoy", "illusion", "afterimage", "mirage", "dummy", "copy", "specter", "phantasm", "illusion", "ร่างปลอม", "ปลอม", "จำลอง", "เงา", "ตัวแทน"}
local function p888NameLooksFake(name)
    local n = string.lower(tostring(name or ""))
    if n == "" then return false end
    for _, kw in ipairs(P888_FAKE_KW) do
        if string.find(n, kw, 1, true) then return true end
    end
    return false
end
local function p888AttrsLookFake(inst)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return false end
    for k, v in pairs(attrs) do
        local kl = string.lower(tostring(k))
        local fakeKey = string.find(kl, "fake", 1, true) or string.find(kl, "clone", 1, true) or string.find(kl, "decoy", 1, true) or string.find(kl, "illusion", 1, true)
        if fakeKey then
            if v == true or (type(v) == "number" and v ~= 0) or (type(v) == "string" and v ~= "" and string.lower(v) ~= "false") then
                return true
            end
        end
        if type(v) == "string" then
            local vl = string.lower(v)
            if string.find(vl, "fake", 1, true) or string.find(vl, "clone", 1, true) or string.find(vl, "decoy", 1, true) or string.find(vl, "ปลอม", 1, true) then
                return true
            end
        end
        if type(v) == "boolean" then
            local isRealKey = (kl == "real" or kl == "isreal" or kl == "isrealbody" or kl == "original" or kl == "isoriginal")
            if isRealKey and v == false then return true end
        end
    end
    return false
end
local function p888IsFakeEntity(inst)
    if not inst then return false end
    local m = inst
    if m:IsA("BasePart") then m = m:FindFirstAncestorOfClass("Model") or m end
    if p888NameLooksFake(m.Name) then return true end
    if p888AttrsLookFake(m) then return true end
    local hum = m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") or nil
    if hum then
        if hum.Health <= 0 then return true end
        if p888AttrsLookFake(hum) then return true end
    end
    local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
    if root and p888AttrsLookFake(root) then return true end
    if m:IsA("Model") then
        for _, d in ipairs(m:GetChildren()) do
            if (d:IsA("Model") or d:IsA("Folder")) and p888NameLooksFake(d.Name) then return true end
        end
    end
    return false
end
P888H.IsFakeEntity = p888IsFakeEntity

-- ===== Ground / underground check =====
local p888GroundYCache, p888GroundYAt = nil, 0
local function p888GroundY()
    local now = os.clock()
    if p888GroundYCache and now - p888GroundYAt < 5 then return p888GroundYCache end
    p888GroundYAt = now
    local minY = nil
    for _, name in ipairs({"SpawnLocation", "LadderPromptBase", "CraftTableAnchor", "HunterCamp", "SleepSpot"}) do
        local o = workspace:FindFirstChild(name)
        if o then
            local p = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
            if p then
                -- Use the lowest anchor as ground level (some anchors sit in the treehouse).
                if not minY or p.Position.Y < minY then minY = p.Position.Y end
            end
        end
    end
    p888GroundYCache = minY
    return minY
end
local P888_UNDER_KW = {"underground", "burrowed", "burrow", "under_ground", "submerged", "digging", "ใต้ดิน"}
local function p888HasActiveAttr(inst, kws)
    if not inst then return false end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return false end
    for k, v in pairs(attrs) do
        local kl = string.lower(tostring(k))
        if matchesAnyKeyword(kl, kws) and not string.find(kl, "immune", 1, true) and not string.find(kl, "cooldown", 1, true) then
            if v == true then return true end
            if type(v) == "number" and v > 0 then
                if v <= 1 then return true end
                local now = (v > 1e9) and workspace:GetServerTimeNow() or os.clock()
                if v > now then return true end
            end
        end
    end
    return false
end
local function p888IsUnderground(inst)
    if not inst then return false end
    local m = inst
    if m:IsA("BasePart") then m = m:FindFirstAncestorOfClass("Model") or m end
    if m:IsA("Model") then
        if p888HasActiveAttr(m, P888_UNDER_KW) then return true end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if hum and p888HasActiveAttr(hum, P888_UNDER_KW) then return true end
        local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("RootPart")
        if root and p888HasActiveAttr(root, P888_UNDER_KW) then return true end
        for _, d in ipairs(m:GetDescendants()) do
            if (d:IsA("Humanoid") or d:IsA("BasePart")) and p888HasActiveAttr(d, P888_UNDER_KW) then
                return true
            end
        end
    end
    local pos = getModelPivotPos(m)
    if pos then
        -- Real terrain check: if the ground above the target is higher than the target, it is buried.
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            local ok, ty = pcall(function() return terrain:GetHeightAtWorldPosition(pos.X, pos.Y + 500, pos.Z) end)
            if ok and type(ty) == "number" and ty > -1000 and pos.Y < ty - 8 then return true end
        end
        -- Fallback for part-built maps: only very far below the lowest ground anchor counts.
        local gy = p888GroundY()
        if gy and pos.Y < gy - 30 then return true end
    end
    return false
end
P888H.IsUnderground = p888IsUnderground

P888H.IsGun = p888IsGunTool
P888H.AimPoint = p888GunAimPoint
P888H.GunChoices = p888GunChoices
P888H.PickGun = p888PickGunTool
P888H.SilenceGun = p888SilenceGun
P888H.StopGunAnim = p888StopGunAnim
P888H.HuntKeywords = p888HuntKeywords
end
P888_Bind(game:GetService("RunService").RenderStepped, function(dt)
    local nowRs = os.clock()
    if (_G.NoGunAnim or _G.GunAura) and _G._p888GunSilenceUntil and nowRs < _G._p888GunSilenceUntil then
        local ch = lp.Character
        local hu = ch and ch:FindFirstChildOfClass("Humanoid")
        if hu then P888H.StopGunAnim(hu) end
    end
end)
-- Camera lock runs after the default camera update so the lock is not overwritten.
do
    local RS = game:GetService("RunService")
    pcall(function() RS:UnbindFromRenderStep("P888_AimCamLock") end)
    RS:BindToRenderStep("P888_AimCamLock", Enum.RenderPriority.Camera.Value + 1, function(dt)
        local active = _G.GunCamLock and (_G.GunAura or _G.AutoBossFarm)
        local part = _G._p888GunAimPart
        if not active or not (part and part.Parent) or os.clock() - (_G._p888GunAimAt or 0) > 0.6 then
            if _G._p888AimCamActive then
                _G._p888AimCamActive = false
                pcall(function()
                    local cam = workspace.CurrentCamera
                    if cam and cam.CameraType == Enum.CameraType.Scriptable then
                        cam.CameraType = Enum.CameraType.Custom
                    end
                end)
            end
            return
        end
        local ch = lp.Character
        local myRoot = ch and ch:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not (myRoot and cam) then return end
        local aimPos = P888H.AimPoint(part, myRoot) or part.Position
        pcall(function()
            if cam.CameraType ~= Enum.CameraType.Scriptable then
                cam.CameraType = Enum.CameraType.Scriptable
            end
            _G._p888AimCamActive = true
            local goal = CFrame.lookAt(cam.CFrame.Position, aimPos)
            cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(dt * 12, 0, 1))
        end)
    end)
end

-- ==========================================
-- P888: กันสั่นจอ (No Camera Shake) + ปรับความกว้างมุมมอง (FOV)
-- ==========================================
do
    pcall(function() RunService:UnbindFromRenderStep("P888_CamTools") end)
    local fovGuard = false
    local camBound = nil
    local camConn = nil
    pcall(function()
        if _G._p888CamFovConn then _G._p888CamFovConn:Disconnect() end
    end)
    -- ดัก FOV ทันทีที่เกมเขียนค่า (กันซูมเข้าออกตอนยิงปืน/โดนสกิลผี)
    local function bindCam()
        local c = workspace.CurrentCamera
        if c == camBound then return end
        if camConn then pcall(function() camConn:Disconnect() end) end
        camConn = nil
        camBound = c
        if c then
            camConn = c:GetPropertyChangedSignal("FieldOfView"):Connect(function()
                if fovGuard then return end
                if _G.WideFOV or _G.LockZoom then
                    local t = math.clamp(tonumber(_G.WideFOVValue) or 90, 60, 120)
                    if math.abs(c.FieldOfView - t) > 0.02 then
                        fovGuard = true
                        pcall(function() c.FieldOfView = t end)
                        fovGuard = false
                    end
                end
            end)
        end
        _G._p888CamFovConn = camConn
    end
    local lastCF = nil            -- เฟรมอ้างอิงของกล้อง (มุมที่ใช้แสดง)
    local lastP, lastY, lastR = 0, 0, 0  -- ทิศการหมุนที่รับล่าสุด
    local lockN = 0               -- จำนวนเฟรมที่ล็อกติดกัน
    local prevReal = nil          -- CFrame จริงของเกมเฟรมก่อนหน้า
    local stableN = 0             -- จำนวนเฟรมที่กล้องจริงนิ่ง
    local boundHum = nil
    local offsetConn = nil
    -- กันสั่นผ่าน Humanoid.CameraOffset: รีเซ็ตทันทีที่เกมเขียนค่า (ไม่รอรอบเฟรม)
    local function bindHum()
        local ch = lp.Character
        local hu = ch and ch:FindFirstChildOfClass("Humanoid")
        if hu == boundHum then return end
        if offsetConn then pcall(function() offsetConn:Disconnect() end) end
        offsetConn = nil
        boundHum = hu
        if hu then
            offsetConn = hu:GetPropertyChangedSignal("CameraOffset"):Connect(function()
                if _G.NoCamShake then pcall(function() hu.CameraOffset = Vector3.zero end) end
            end)
        end
    end
    -- รันเป็นลำดับสุดท้ายก่อนวาดภาพ เพื่อให้ทับค่าที่สคริปต์กล้องของเกมเขียนไว้
    RunService:BindToRenderStep("P888_CamTools", Enum.RenderPriority.Last.Value, function(dt)
        bindCam()
        local cam = workspace.CurrentCamera
        if not cam then return end
        -- ปรับ FOV กว้างขึ้น / ล็อก FOV กันเกมซูม
        if _G.WideFOV or _G.LockZoom then
            if _G._p888CamSavedFov == nil then _G._p888CamSavedFov = cam.FieldOfView end
            local target = math.clamp(tonumber(_G.WideFOVValue) or 90, 60, 120)
            if math.abs(cam.FieldOfView - target) > 0.05 then
                fovGuard = true
                pcall(function() cam.FieldOfView = target end)
                fovGuard = false
            end
        elseif _G._p888CamSavedFov ~= nil then
            local oldFov = _G._p888CamSavedFov
            _G._p888CamSavedFov = nil
            pcall(function() cam.FieldOfView = oldFov end)
        end
        -- ล็อกระยะกล้อง (กันซูมเข้า/ออกจากระยะกล้อง)
        if _G.LockZoom and not _G._p888AimCamActive then
            local chz = lp.Character
            local root = chz and (chz:FindFirstChild("HumanoidRootPart") or chz:FindFirstChild("Head"))
            local ctz = cam.CameraType
            if root and (ctz == Enum.CameraType.Custom or ctz == Enum.CameraType.Scriptable) then
                local cz = cam.CFrame
                local vec = cz.Position - root.Position
                local dist = vec.Magnitude
                if dist > 0.05 then
                    if _G._p888ZoomRoot ~= root or _G._p888ZoomBase == nil then
                        _G._p888ZoomRoot = root
                        _G._p888ZoomBase = dist
                    end
                    local base = _G._p888ZoomBase
                    if math.abs(dist - base) > 0.02 then
                        local newPos = root.Position + vec.Unit * base
                        pcall(function() cam.CFrame = CFrame.new(newPos) * cz.Rotation end)
                    end
                end
            end
        else
            _G._p888ZoomBase = nil
            _G._p888ZoomRoot = nil
        end
        -- กันสั่นจอ
        if _G.NoCamShake then
            if not offsetConn then bindHum() end
            local ch = lp.Character
            local hu = ch and ch:FindFirstChildOfClass("Humanoid")
            if hu then
                local okOff, off = pcall(function() return hu.CameraOffset end)
                if okOff and off and off.Magnitude > 0 then
                    pcall(function() hu.CameraOffset = Vector3.zero end)
                end
            end
            local ct = cam.CameraType
            if (ct == Enum.CameraType.Custom or ct == Enum.CameraType.Scriptable) and not _G._p888AimCamActive then
                local cf = cam.CFrame
                -- ตรวจว่ากล้องจริงของเกมนิ่งแล้วหรือยัง
                if prevReal then
                    local d = prevReal:ToObjectSpace(cf)
                    local dx, dy, dz = d:ToOrientation()
                    local moved = d.Position.Magnitude + math.abs(dx) + math.abs(dy) + math.abs(dz)
                    if moved < 1e-5 then stableN = stableN + 1 else stableN = 0 end
                end
                prevReal = cf
                if lastCF then
                    local rel = lastCF:ToObjectSpace(cf)
                    local rx, ry, rz = rel:ToOrientation()
                    local lim = math.rad(8)
                    local rev = (lastP ~= 0 and rx * lastP < -1e-9 and math.abs(rx) < lim)
                             or (lastY ~= 0 and ry * lastY < -1e-9 and math.abs(ry) < lim)
                             or (lastR ~= 0 and rz * lastR < -1e-9 and math.abs(rz) < lim)
                    if rev then
                        -- สั่นกลับไปกลับมา: ล็อกมุมกล้องไว้ที่เฟรมอ้างอิง (ตำแหน่งยังตามกล้องจริง)
                        pcall(function() cam.CFrame = CFrame.new(cf.Position) * lastCF.Rotation end)
                        lockN = lockN + 1
                        -- ปล่อยเมื่อค้างนานเกินไป หรือกล้องจริงหยุดสั่นแล้ว
                        if lockN > 10 or stableN >= 3 then
                            lastCF = cf
                            lastP, lastY, lastR = 0, 0, 0
                            lockN = 0
                        end
                    else
                        lastCF = cf
                        if math.abs(rx) > 1e-5 then lastP = rx end
                        if math.abs(ry) > 1e-5 then lastY = ry end
                        if math.abs(rz) > 1e-5 then lastR = rz end
                        lockN = 0
                    end
                else
                    lastCF = cf
                    lastP, lastY, lastR = 0, 0, 0
                    lockN = 0
                end
            else
                lastCF = nil
                lastP, lastY, lastR = 0, 0, 0
                lockN = 0
                prevReal = nil
                stableN = 0
            end
        else
            lastCF = nil
            lastP, lastY, lastR = 0, 0, 0
            lockN = 0
            prevReal = nil
            stableN = 0
        end
    end)
end

local function getStatValue(keywords)
    for _, container in ipairs({lp, lp.Character, lp:FindFirstChild("leaderstats")}) do
        if container then
            local ok, attrs = pcall(function() return container:GetAttributes() end)
            if ok and type(attrs) == "table" then
                for k, v in pairs(attrs) do
                    if type(v) == "number" and matchesAnyKeyword(k, keywords) then
                        return v
                    end
                end
            end
            for _, child in ipairs(container:GetChildren()) do
                if (child:IsA("NumberValue") or child:IsA("IntValue")) and matchesAnyKeyword(child.Name, keywords) then
                    return child.Value
                end
            end
        end
    end
    return nil
end

-- Real game data (The Pran): food tools carry Meat / Cooked / Burnt attributes.
local function classifyFoodTool(item)
    if not item:IsA("Tool") then return nil end
    if item:GetAttribute("Consumable") ~= nil then return nil end
    local cooked = item:GetAttribute("Cooked")
    local meat = item:GetAttribute("Meat")
    if type(cooked) == "string" then return "cooked" end
    if matchesAnyKeyword(item.Name, {"burnt", "ไหม้"}) or item:GetAttribute("Burnt") ~= nil then return "burnt" end
    if type(meat) == "string" then return "raw" end
    if matchesAnyKeyword(item.Name, {"meat", "เนื้อ", "food", "อาหาร"}) then return "cooked" end
    return nil
end

local function findFoodTool(kind)
    local containers = {}
    if lp.Character then table.insert(containers, lp.Character) end
    local backpack = lp:FindFirstChild("Backpack")
    if backpack then table.insert(containers, backpack) end
    for _, container in ipairs(containers) do
        for _, item in ipairs(container:GetChildren()) do
            if classifyFoodTool(item) == kind and toolHasStock(item) then
                return item, (container == lp.Character)
            end
        end
    end
    return nil, false
end

local function eatFoodNow()
    local order = { "cooked" }
    if _G.EatBurntMeat then table.insert(order, "burnt") end
    if _G.EatRawMeat then table.insert(order, "raw") end
    for _, kind in ipairs(order) do
        local tool, equipped = findFoodTool(kind)
        if tool then
            if not equipped and not equipToolNow(tool) then return false end
            pcall(function() tool:Activate() end)
            return true
        end
    end
    return false
end

local function findBandageTool()
    local containers = {}
    if lp.Character then table.insert(containers, lp.Character) end
    local backpack = lp:FindFirstChild("Backpack")
    if backpack then table.insert(containers, backpack) end
    for _, container in ipairs(containers) do
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and (item:GetAttribute("Consumable") == "Bandage" or matchesAnyKeyword(item.Name, {"bandage", "ผ้าพันแผล", "พันแผล"})) and toolHasStock(item) then
                return item, (container == lp.Character)
            end
        end
    end
    return nil, false
end

-- ===== Bandage: เปิดกระเป๋า (Inventory) -> คลิกผ้าพันแผล -> กดปุ่ม "รักษา" =====
-- เก็บทุกอย่างเป็น field ของ P888H เพื่อไม่ให้ main chunk เพิ่ม local เกิน 200 ตัว
-- (เกิน limite 200 locals แล้ว mru main chunk error -> หน้า PASSS888 หายทั้งหน้า)
do
P888H.BANDAGE_KW = {"bandage", "bandages", "09_bandage", "ผ้าพันแผล", "พันแผล"}
P888H.HEAL_KW = {"รักษา", "รักษาตัว", "ปฐมพยาบาล", "heal", "selfheal", "self heal", "healself", "apply bandage", "use bandage"}
P888H.USE_HEAL_KW = {"ใช้", "use", "apply", "treat", "ใช้ผ้าพันแผล", "ใช้ยา"}
P888H.HEAL_SKIP = {"buy", "ซื้อ", "sell", "ขาย", "shop", "ร้าน", "close", "ปิด", "drop", "ทิ้ง", "discard", "scrap", "throw", "cancel", "ยกเลิก", "back", "กลับ", "teleport", "วาร์ป", "filter", "ตัวกรอง", "equip", "สวม", "unequip", "ถอด", "upgrade", "อัปเกรด", "health", "maxhealth", "เลือด", "stat", "perk", "level", "เลเวล", "damage", "dmg", "spy", "replay", "spam"}
P888H.BAG_SKIP_GUI = {["P888LogGui"] = true, ["P888MapGui"] = true, ["P888LoadingGui"] = true, ["Hotbar"] = true, ["SkillBarHUD"] = true, ["GunSkillHUD"] = true}

function P888H.hubGuiContains(d)
    local ok, holder = pcall(function() return Library and Library.Holder and Library.Holder.Instance end)
    if not (ok and holder) then return false end
    local cur = d
    while cur do
        if cur == holder then return true end
        cur = cur.Parent
    end
    return false
end

function P888H.guiNodeVisible(d)
    if not d or not d.Parent then return false end
    local ok, vis = pcall(function()
        local cur = d
        while cur and not cur:IsA("ScreenGui") do
            if cur:IsA("GuiObject") and not cur.Visible then return false end
            cur = cur.Parent
        end
        if cur and cur:IsA("ScreenGui") then return cur.Enabled ~= false end
        return true
    end)
    return ok and vis == true
end

function P888H.guiNodeSize(d)
    local ok, s = pcall(function() return d.AbsoluteSize end)
    if ok and s then return s.X, s.Y end
    return 0, 0
end

function P888H.guiClick(d)
    if not d then return false end
    if d:IsA("GuiButton") then
        pcall(function() d.Activate() end)
        pcall(function() d.MouseButton1Click:Fire() end)
    end
    pcall(function()
        local vim = VirtualInputManager or game:GetService("VirtualInputManager")
        local p = d.AbsolutePosition
        local w, h = P888H.guiNodeSize(d)
        local x, y = p.X + w * 0.5, p.Y + h * 0.5
        vim:SendMouseButtonEvent(x, y, 0, true, 1, game)
        task.delay(0.06, function() pcall(function() vim:SendMouseButtonEvent(x, y, 0, false, 1, game) end) end)
    end)
    return true
end

function P888H.guiTextOf(d)
    local t = ""
    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
        t = tostring(d.Text or "")
    end
    return t .. " " .. tostring(d.Name or "")
end

function P888H.guiItemText(d)
    local t = P888H.guiTextOf(d)
    local ok, kids = pcall(function() return d:GetDescendants() end)
    if ok and kids then
        local n = 0
        for _, k in ipairs(kids) do
            if n >= 12 then break end
            if k:IsA("TextLabel") or k:IsA("TextButton") then
                local s = tostring(k.Text or "")
                if s ~= "" then
                    t = t .. " " .. s .. " " .. tostring(k.Name or "")
                    n = n + 1
                end
            end
        end
    end
    return t
end

function P888H.findBandageItem(root)
    if not root then return nil end
    local ok, list = pcall(function() return root:GetDescendants() end)
    if not (ok and list) then return nil end
    local best, bestArea = nil, nil
    for _, d in ipairs(list) do
        if (d:IsA("GuiButton") or d:IsA("Frame") or d:IsA("ImageLabel")) and P888H.guiNodeVisible(d) and not P888H.hubGuiContains(d) then
            local w, h = P888H.guiNodeSize(d)
            local area = w * h
            if w >= 16 and h >= 16 and w <= 420 and h <= 420 then
                local txt = P888H.guiItemText(d)
                if matchesAnyKeyword(txt, P888H.BANDAGE_KW) and not matchesAnyKeyword(txt, P888H.HEAL_SKIP) then
                    if not bestArea or area < bestArea then
                        best, bestArea = d, area
                    end
                end
            end
        end
    end
    return best
end

function P888H.findHealButton(root, allowLabels, allowUseWords)
    if not root then return nil end
    local ok, list = pcall(function() return root:GetDescendants() end)
    if not (ok and list) then return nil end
    local best, bestScore = nil, nil
    for _, d in ipairs(list) do
        local isBtn = d:IsA("GuiButton")
        local isLbl = d:IsA("TextLabel")
        if (isBtn or (allowLabels and isLbl)) and P888H.guiNodeVisible(d) and not P888H.hubGuiContains(d) then
            local w, h = P888H.guiNodeSize(d)
            if w >= 16 and h >= 12 and w <= 500 and h <= 200 then
                local txt = P888H.guiTextOf(d)
                local matchHeal = matchesAnyKeyword(txt, P888H.HEAL_KW)
                local matchUse = allowUseWords and matchesAnyKeyword(txt, P888H.USE_HEAL_KW)
                    and (string.find(string.lower(txt), "bandage", 1, true) or string.find(txt, "พันแผล", 1, true) or string.find(txt, "ยา", 1, true))
                if (matchHeal or matchUse) and not matchesAnyKeyword(txt, P888H.HEAL_SKIP) then
                    local isItemOnly = matchesAnyKeyword(txt, P888H.BANDAGE_KW) and not matchHeal
                    if not isItemOnly then
                        local score = w * h + (isBtn and 0 or 1000000)
                        if not bestScore or score < bestScore then
                            best, bestScore = d, score
                        end
                    end
                end
            end
        end
    end
    return best
end

function P888H.inventoryKeyCode()
    local code = Enum.KeyCode.M
    local pg = lp:FindFirstChild("PlayerGui")
    local inv = pg and pg:FindFirstChild("Inventory")
    if inv then
        local a = inv:GetAttribute("ActionButton")
        if type(a) == "string" and a ~= "" then
            local k = Enum.KeyCode[string.upper(string.gsub(a, "%s+", ""))]
            if k then code = k end
        else
            local ok, lab = pcall(function() return inv:FindFirstChild("ActionButton", true) end)
            if ok and lab and lab:IsA("TextLabel") then
                local t = string.upper(string.gsub(tostring(lab.Text or ""), "%s+", ""))
                if t ~= "" and Enum.KeyCode[t] then code = Enum.KeyCode[t] end
            end
        end
    end
    return code
end

function P888H.sendKeyCode(code)
    pcall(function()
        local vim = VirtualInputManager or game:GetService("VirtualInputManager")
        vim:SendKeyEvent(true, code, false, game)
        task.delay(0.06, function() pcall(function() vim:SendKeyEvent(false, code, false, game) end) end)
    end)
end

function P888H.inventoryOpen()
    local pg = lp:FindFirstChild("PlayerGui")
    local inv = pg and pg:FindFirstChild("Inventory")
    if not inv then return false end
    local ok, kids = pcall(function() return inv:GetChildren() end)
    if not (ok and kids) then return false end
    for _, d in ipairs(kids) do
        if d:IsA("GuiObject") and P888H.guiNodeVisible(d) then
            local w, h = P888H.guiNodeSize(d)
            if w >= 180 and h >= 140 then return true end
        end
    end
    return false
end

function P888H.findInventoryToggle(pg)
    if not pg then return nil end
    local ok, list = pcall(function() return pg:GetDescendants() end)
    if not (ok and list) then return nil end
    local best, bestArea = nil, nil
    for _, d in ipairs(list) do
        if d:IsA("GuiButton") and P888H.guiNodeVisible(d) and not P888H.hubGuiContains(d) then
            local w, h = P888H.guiNodeSize(d)
            if w >= 20 and h >= 20 and w <= 300 and h <= 300 then
                local txt = string.lower(P888H.guiTextOf(d))
                if (string.find(txt, "backpack", 1, true) or string.find(txt, "inventory", 1, true) or string.find(txt, "กระเป๋า", 1, true) or string.find(txt, "actionbutton", 1, true) or string.find(txt, "เปิดกระเป๋า", 1, true))
                    and not (string.find(txt, "close", 1, true) or string.find(txt, "ปิด", 1, true) or string.find(txt, "inventorydrop", 1, true) or string.find(txt, "viewer", 1, true)) then
                    local area = w * h
                    if not bestArea or area < bestArea then
                        best, bestArea = d, area
                    end
                end
            end
        end
    end
    return best
end

function P888H.clickBandageGui()
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return false end
    local ok, list = pcall(function() return pg:GetDescendants() end)
    if not (ok and list) then return false end
    local best, bestArea = nil, nil
    for _, d in ipairs(list) do
        if d:IsA("GuiButton") and P888H.guiNodeVisible(d) and not P888H.hubGuiContains(d) then
            local sg = d
            while sg and not sg:IsA("ScreenGui") do sg = sg.Parent end
            if not (sg and P888H.BAG_SKIP_GUI[tostring(sg.Name or "")]) then
                local txt = P888H.guiTextOf(d)
                if matchesAnyKeyword(txt, P888H.BANDAGE_KW) and not matchesAnyKeyword(txt, P888H.HEAL_SKIP) then
                    local w, h = P888H.guiNodeSize(d)
                    local area = w * h
                    if not bestArea or area < bestArea then
                        best, bestArea = d, area
                    end
                end
            end
        end
    end
    if best then return P888H.guiClick(best) end
    return false
end

P888H.hold = {down = false, x = 0, y = 0, ui = nil}
P888H.busy = false

function P888H.findRemote(name)
    local ok, r = pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local systems = rs:FindFirstChild("Systems")
        local items = systems and systems:FindFirstChild("Items")
        return items and items:FindFirstChild(name)
    end)
    if ok then return r end
    return nil
end

function P888H.fireRemote(name)
    local ok, fired = pcall(function()
        local r = P888H.findRemote(name)
        if r and (r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent")) then
            r:FireServer()
            return true
        elseif r and r:IsA("RemoteFunction") then
            r:InvokeServer()
            return true
        end
        return false
    end)
    return ok and fired == true
end

function P888H.trySelfBandageRemote()
    return P888H.fireRemote("BandageSelfHeal")
end

function P888H.humanoidOfChar()
    local ok, ch = pcall(function() return lp.Character end)
    if not (ok and ch) then return nil end
    local okh, hum = pcall(function() return ch:FindFirstChildOfClass("Humanoid") end)
    if okh then return hum end
    return nil
end

-- BandageHoldUI: Panel > Frame > Fill (แถบความคืบหน้า) เกมต้อง "กดค้าง" ไม่ใช่คลิกครั้งเดียว
function P888H.findHoldUI()
    local pg = lp and lp:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local ok, ui = pcall(function() return pg:FindFirstChild("BandageHoldUI") end)
    if not (ok and ui) then return nil end
    if ui:IsA("ScreenGui") and not ui.Enabled then return nil end
    local ok2, list = pcall(function() return ui:GetDescendants() end)
    if ok2 and list then
        for _, d in ipairs(list) do
            if d:IsA("GuiObject") and P888H.guiNodeVisible(d) then
                local w, h = P888H.guiNodeSize(d)
                if w >= 4 and h >= 4 then return ui end
            end
        end
    end
    return nil
end

function P888H.holdVim()
    local ok, vim = pcall(function() return VirtualInputManager or game:GetService("VirtualInputManager") end)
    if ok then return vim end
    return nil
end

function P888H.holdRelease()
    local h = P888H.hold
    if h.down then
        local vim = P888H.holdVim()
        if vim then
            pcall(function() vim:SendMouseButtonEvent(h.x, h.y, 0, false, 1, game) end)
        end
        h.down = false
    end
    h.ui = nil
    h.x, h.y = 0, 0
end

function P888H.holdAt(x, y)
    local h = P888H.hold
    if h.down and (h.x ~= x or h.y ~= y) then P888H.holdRelease() end
    if not h.down then
        local vim = P888H.holdVim()
        if not vim then return false end
        pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, 1, game) end)
        h.down = true
        h.x, h.y = x, y
    end
    return true
end

-- กดเมาส์ค้างที่ปุ่ม (ถ้าไม่ใช่ GuiButton จะกดกลางจอ)
function P888H.holdClickButton(btn)
    if not btn then
        local cam = workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        P888H.holdAt(vp.X * 0.5, vp.Y * 0.5)
        return
    end
    local ok, p = pcall(function() return btn.AbsolutePosition end)
    if not (ok and p) then return end
    local w, h = P888H.guiNodeSize(btn)
    P888H.holdAt(p.X + w * 0.5, p.Y + h * 0.5)
end

-- รอผลการรักษา: ถ้าแถบ BandageHoldUI ขึ้น ให้กดค้างอัตโนมัติจนแถบหาย/เลือดเพิ่ม
-- return healed, sawUI
function P888H.settleHeal(hp0, waitAppear, maxHold)
    waitAppear = waitAppear or 0.5
    maxHold = maxHold or 6
    local hum = P888H.humanoidOfChar()
    local t0 = os.clock()
    local sawUI = false
    local holdStart = nil
    local goneAt = nil
    while true do
        local now = os.clock()
        local ui = P888H.findHoldUI()
        if ui then
            sawUI = true
            goneAt = nil
            holdStart = holdStart or now
            P888H.hold.ui = ui
            if not P888H.hold.down then
                local pg = lp and lp:FindFirstChild("PlayerGui")
                local hb = pg and P888H.findHealButton(pg, true, true)
                P888H.holdClickButton(hb)
            end
        else
            if sawUI then
                goneAt = goneAt or now
                if now - goneAt >= 0.15 then break end
            end
        end
        if hum and hum.Parent and hum.Health > hp0 + 0.01 then
            P888H.holdRelease()
            return true, true
        end
        if not sawUI and now - t0 >= waitAppear then break end
        if holdStart and now - holdStart >= maxHold then break end
        task.wait(0.04)
    end
    P888H.holdRelease()
    hum = P888H.humanoidOfChar()
    return (hum ~= nil and hum.Parent ~= nil and hum.Health > hp0 + 0.01), sawUI
end

-- รักษาแบบไม่ต้องเปิดกระเป๋า: ยิง remote ตรง (ถ้าเกมขึ้นแถบ hold จะกดค้างให้)
function P888H.directHeal()
    local hum = P888H.humanoidOfChar()
    if not hum then return false end
    local hp0 = hum.Health
    if hum.MaxHealth > 0 and hp0 >= hum.MaxHealth - 0.01 then return false end

    local fired = P888H.trySelfBandageRemote()
    local healed, sawUI = P888H.settleHeal(hp0, fired and 0.45 or 0.05)
    if healed then return true end

    -- ยังไม่ขึ้นแถบ hold: ลองสั่ง BandageHold ตรงๆ (เปิดแถบ hold โดยไม่ต้องเปิดกระเป๋า)
    if not sawUI then
        if P888H.fireRemote("BandageHold") then
            healed, sawUI = P888H.settleHeal(hp0, 0.5)
            if healed then return true end
        end
    end
    -- ถ้าแถบ hold ค้างอยู่ (ยังไม่จบ) กดค้างต่อให้จบแล้วรอเลือดเพิ่ม
    if P888H.findHoldUI() then
        healed = P888H.settleHeal(hp0, 0.5, 7)
        if healed then return true end
    end
    -- hold จบแล้วแต่เลือดยังไม่ขึ้น: ยิง BandageSelfHeal ปิดท้าย
    if sawUI then
        P888H.trySelfBandageRemote()
        healed = P888H.settleHeal(hp0, 0.5)
        if healed then return true end
    end
    return false
end

-- ใช้ผ้าพันแผลจากกระเป๋า: เปิดกระเป๋า -> คลิกไอเทมผ้าพันแผล -> กดค้างที่ปุ่ม "รักษา" จนแถบ hold เต็ม
function P888H.healFromBackpack()
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return false end
    local inv = pg:FindFirstChild("Inventory")

    local function findItem()
        local it = P888H.findBandageItem(inv)
        if not it then it = P888H.findBandageItem(pg) end
        return it
    end
    local function findHeal(strict)
        local hb = P888H.findHealButton(inv, true, not strict)
        if not hb then hb = P888H.findHealButton(pg, false, false) end
        return hb
    end
    -- กดค้างที่ปุ่ม "รักษา" แล้วรอแถบ BandageHoldUI จนจบ
    local function pressHeal(hb)
        local hum = P888H.humanoidOfChar()
        local hp0 = hum and hum.Health or 0
        P888H.holdClickButton(hb)
        local healed, sawUI = P888H.settleHeal(hp0, 0.7, 8)
        if healed then return true end
        if sawUI then
            P888H.trySelfBandageRemote()
            healed = P888H.settleHeal(hp0, 0.5)
            if healed then return true end
        end
        if not sawUI then
            -- ไม่มีแถบ hold: คลิกปกติเป็นทางสำรอง
            P888H.guiClick(hb)
            healed = P888H.settleHeal(hp0, 0.6)
            if healed then return true end
        end
        return sawUI
    end
    -- return clickedItem, healed
    local function tryOnce()
        local item = findItem()
        if item then
            P888H.guiClick(item)
            for _ = 1, 8 do
                task.wait(0.1)
                local hb = findHeal(false)
                if hb then
                    return true, pressHeal(hb)
                end
            end
            return true, false
        end
        local hb = findHeal(true)
        if hb then
            return true, pressHeal(hb)
        end
        return false, false
    end

    local clicked, healed = tryOnce()
    if healed then return true end

    local keyCode = P888H.inventoryKeyCode()
    local didOpen = false
    if not clicked then
        P888H.sendKeyCode(keyCode)
        didOpen = true
        task.wait(0.35)
        clicked, healed = tryOnce()
    end
    if not healed then
        local tb = P888H.findInventoryToggle(pg)
        if tb then
            P888H.guiClick(tb)
            didOpen = true
            task.wait(0.35)
            clicked, healed = tryOnce()
        end
    end
    if healed then
        if didOpen then
            task.wait(0.2)
            if P888H.inventoryOpen() then P888H.sendKeyCode(keyCode) end
        end
        return true
    end
    return false
end

function P888H.useNow()
    if P888H.busy then return false end
    P888H.busy = true
    local ok, res = pcall(function()
        -- 1) ไม่ต้องเปิดกระเป๋า: ยิง remote รักษาตรง + กดค้างแถบ hold ให้อัตโนมัติ
        if P888H.directHeal() then return true end
        -- 2) สำรอง: เปิดกระเป๋า -> ผ้าพันแผล -> กดค้าง "รักษา" จนแถบ hold เต็ม
        if P888H.healFromBackpack() then return true end
        -- 3) เผื่อมีปุ่ม Bandage บนหน้าจออยู่แล้ว
        if P888H.clickBandageGui() then return true end
        -- 4) เผื่อ Bandage เป็น Tool ในกระเป๋า: ถือแล้วกดใช้
        local tool, equipped = findBandageTool()
        if tool then
            if not equipped and not equipToolNow(tool) then return false end
            pcall(function() tool:Activate() end)
            return true
        end
        return false
    end)
    P888H.busy = false
    return ok and res == true
end

-- ซื้อผ้าพันแผลจากพ่อค้าแบบระยะไกล (Systems.Merchant.Buy RemoteFunction)
P888H.lastBuyTick = 0

function P888H.merchantBuyRemote()
    local ok, r = pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        local sys = rs:FindFirstChild("Systems")
        local mer = sys and sys:FindFirstChild("Merchant")
        return mer and mer:FindFirstChild("Buy")
    end)
    if ok then return r end
    return nil
end

function P888H.bandageCount()
    local ok, attrs = pcall(function() return lp:GetAttributes() end)
    if ok and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if type(v) == "number" and string.find(string.lower(tostring(k)), "bandage", 1, true) then
                return v
            end
        end
    end
    local ok2, v = pcall(function() return lp:GetAttribute("Bandage_Count") end)
    if ok2 and type(v) == "number" then return v end
    return nil
end

function P888H.buyBandage(qty)
    qty = math.max(1, math.floor(tonumber(qty) or 1))
    local rf = P888H.merchantBuyRemote()
    if not rf or not rf:IsA("RemoteFunction") then return false, "no remote" end
    local before = P888H.bandageCount()
    local tries = {
        {"Bandage", qty},
        {"bandage", qty},
        {"ผ้าพันแผล", qty},
        {"Bandage", qty, "Buy"},
        {qty, "Bandage"},
        {1, qty},
    }
    local lastRes = nil
    for _, args in ipairs(tries) do
        local ok, res = pcall(function() return rf:InvokeServer(table.unpack(args)) end)
        if ok then lastRes = res end
        task.wait(0.2)
        local after = P888H.bandageCount()
        print("[PASSS888] Merchant.Buy(" .. tostring(args[1]) .. "," .. tostring(args[2]) .. ") ok=" .. tostring(ok) .. " res=" .. tostring(res) .. " bandage=" .. tostring(before) .. "->" .. tostring(after))
        if ok then
            if before and after and after > before then return true, res end
            if res == true then return true, res end
            if type(res) == "table" then
                if res.ok == true or res.success == true or res.bought == true then return true, res end
                local s = tostring(res.message or res.msg or res.text or res.error or "")
                if string.find(s, "ซื้อ", 1, true) and not string.find(s, "ไม่", 1, true) then return true, res end
            elseif type(res) == "string" then
                if string.find(res, "ซื้อ", 1, true) and not string.find(res, "ไม่", 1, true) then return true, res end
            end
        end
    end
    return false, lastRes
end
end
local function findRoastMeatTool()
    local list = _G.GrillMeats
    local useAll = true
    local speciesList = {}
    if type(list) == "table" and #list > 0 then
        useAll = false
        for _, s in ipairs(list) do
            if s == "ทั้งหมด" or s == "All" then useAll = true end
            speciesList[#speciesList + 1] = string.gsub(tostring(s), "Meat$", "")
        end
    else
        local sel = _G.SelectedGrillMeat or "All"
        if sel ~= "All" and sel ~= "RawMeat" and sel ~= "ทั้งหมด" then
            useAll = false
            speciesList[1] = string.gsub(sel, "Meat$", "")
        end
    end
    local containers = {}
    if lp.Character then table.insert(containers, lp.Character) end
    local backpack = lp:FindFirstChild("Backpack")
    if backpack then table.insert(containers, backpack) end
    for _, container in ipairs(containers) do
        for _, item in ipairs(container:GetChildren()) do
            if classifyFoodTool(item) == "raw" and toolHasStock(item) then
                if useAll then return item, (container == lp.Character) end
                for _, species in ipairs(speciesList) do
                    if species == "RawMeat" then
                        return item, (container == lp.Character)
                    end
                    if matchesAnyKeyword(item.Name, {species}) then
                        return item, (container == lp.Character)
                    end
                end
            end
        end
    end
    return nil, false
end

local function getPromptPosition(prompt)
    if not prompt then return nil end
    local part = prompt.Parent
    if part and part:IsA("BasePart") then return part.Position end
    return getModelPivotPos(prompt.Parent)
end

local function getPromptRange(prompt)
    local bd = prompt:GetAttribute("BaseDistance")
    if type(bd) == "number" and bd > 0 then return bd end
    return prompt.MaxActivationDistance or 8
end

local promptCache = {}
local promptCacheAt = 0
local function getPromptList()
    local now = os.clock()
    if now - promptCacheAt > 2 or #promptCache == 0 then
        promptCacheAt = now
        local list = {}
        local n = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then n = n + 1 list[n] = d end
        end
        promptCache = list
    end
    return promptCache
end

-- Active boss check (only the real bosses: Krasue, Krahang, Preta, Saming, Ghoul, Nadia)
do
local P888_REAL_BOSS_KW = {"krasue", "krahang", "preta", "saming", "ghoul", "goon", "pop_goon", "gul", "กูล", "nadia", "nadea", "nadee", "นาเดีย", "กระสือ", "กระหัง", "เปรต", "เสือสมิง"}
local function hasActiveBoss()
    local function checkModel(m)
        if not m or not m:IsA("Model") then return false end
        if P888H.IsFakeEntity(m) or P888H.IsUnderground(m) then return false end
        local n = string.lower(m.Name)
        local hit = false
        for _, kw in ipairs(P888_REAL_BOSS_KW) do
            if string.find(n, string.lower(kw), 1, true) then hit = true break end
        end
        -- Ghoul boss model is named "Pop"; detect via attribute
        if not hit then
            local bb = m:GetAttribute("BossBar")
            if type(bb) == "string" and string.lower(bb) == "ghoul" then hit = true end
        end
        if not hit then
            local nbp = m:GetAttribute("NightBossPop")
            if type(nbp) == "string" and string.lower(nbp) == "pop" then hit = true end
        end
        if not hit then return false end
        local hum = m:FindFirstChildOfClass("Humanoid")
        return hum ~= nil and hum.Health > 0
    end
    local function scan(cont, depth)
        if not cont or depth > 3 then return false end
        for _, ch in ipairs(cont:GetChildren()) do
            if ch:IsA("Model") and checkModel(ch) then return true end
            if ch:IsA("Folder") and scan(ch, depth + 1) then return true end
        end
        return false
    end
    local ghosts = workspace:FindFirstChild("Ghosts")
    if scan(ghosts, 0) then return true end
    local preta = workspace:FindFirstChild("Preta")
    if preta and checkModel(preta) then return true end
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") and checkModel(m) then return true end
    end
    return false
end
P888H.hasActiveBoss = hasActiveBoss
end

local function tryLeaveRun()
    local fired = false
    -- 1) Press the game's own ExitVote GUI button (same as the player tapping it)
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        local ev = pg:FindFirstChild("ExitVote")
        if ev then
            for _, d in ipairs(ev:GetDescendants()) do
                if d:IsA("TextButton") then
                    pcall(function() d:Activate() end)
                    pcall(function()
                        d.MouseButton1Click:Fire()
                    end)
                    pcall(function()
                        local vim = game:GetService("VirtualInputManager")
                        local pos, size = d.AbsolutePosition, d.AbsoluteSize
                        local x, y = pos.X + size.X / 2, pos.Y + size.Y / 2
                        vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
                        task.wait(0.05)
                        vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
                    end)
                    fired = true
                end
            end
        end
    end
    -- 2) Fire the real exit remote: Systems.World.ExitVote
    local rs = game:GetService("ReplicatedStorage")
    local systems = rs:FindFirstChild("Systems")
    local world = systems and systems:FindFirstChild("World")
    local exitVote = world and world:FindFirstChild("ExitVote")
    if exitVote and exitVote:IsA("RemoteEvent") then
        pcall(function() exitVote:FireServer() end)
        fired = true
    end
    -- 3) Fallback: any remote whose name looks like an exit
    for _, obj in ipairs(rs:GetDescendants()) do
        if obj:IsA("RemoteEvent") and obj ~= exitVote and matchesAnyKeyword(obj.Name, {"exitrun", "leaverun", "exitforest", "leaveforest", "returnlobby", "exittolobby", "leaveround", "exitvote"}) then
            local ok = pcall(function() obj:FireServer() end)
            if ok then fired = true end
        end
    end
    return fired
end

-- Server Actions
local function rejoinServer()
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
    end)
end

local function serverHop()
    task.spawn(function()
        local ok, res = pcall(function()
            local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
            return HttpService:JSONDecode(request({Url = url, Method = "GET"}).Body)
        end)
        if ok and res and res.data then
            for _, srv in ipairs(res.data) do
                if srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 999) then
                    safeNotify("Server Hop", "กำลังย้ายเซิร์ฟ...", 3)
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, lp)
                    return
                end
            end
        end
        safeNotify("Server Hop", "ไม่พบเซิร์ฟอื่นที่ว่าง", 3)
    end)
end

local function leaveGame()
    local now = os.clock()
    if not _G._LeaveConfirmAt or (now - _G._LeaveConfirmAt) > 5 then
        _G._LeaveConfirmAt = now
        pcall(function() Library:Notification("ยืนยันการออกจากเกม", "กดปุ่ม 'ออกจากเกม' อีกครั้งภายใน 5 วินาทีเพื่อยืนยัน", 5) end)
        return
    end
    _G._LeaveConfirmAt = nil
    pcall(function() game:Shutdown() end)
    pcall(function() lp:Kick("ออกจากเกมผ่าน PASSS888 HUB") end)
end

-- Anti-AFK & Auto-Rejoin
Library:Connect(lp.Idled, function()
    if _G.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

task.spawn(function()
    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
    if promptGui then
        local overlay = promptGui:FindFirstChild("promptOverlay")
        if overlay then
            Library:Connect(overlay.ChildAdded, function(child)
                if _G.AutoRejoin and child.Name == "ErrorPrompt" then
                    task.wait(1.5)
                    rejoinServer()
                end
            end)
        end
    end
end)

Library:Connect(GuiService.ErrorMessageChanged, function()
    if _G.AutoRejoin and GuiService:GetErrorMessage() ~= "" then
        task.wait(1.5)
        rejoinServer()
    end
end)

-- Admin Check
local adminCache = {}
local disabledByAdmin = {}
local function isPlayerAdmin(p)
    if not p or p == lp then return false end
    if adminCache[p.UserId] ~= nil then return adminCache[p.UserId] end
    local isAdm = false
    if p.UserId == game.CreatorId then
        isAdm = true
    elseif game.CreatorType == Enum.CreatorType.Group then
        local okRank, rank = pcall(function() return p:GetRankInGroup(game.CreatorId) end)
        if okRank and rank >= 200 then
            isAdm = true
        else
            local okRole, role = pcall(function() return p:GetRoleInGroup(game.CreatorId) end)
            if okRole and matchesAnyKeyword(role, {"admin", "mod", "owner", "dev", "staff", "creator"}) then
                isAdm = true
            end
        end
    end
    adminCache[p.UserId] = isAdm
    return isAdm
end

local function disableCheatsForAdmin()
    local flagsToPause = {"Fly", "Speed", "Noclip", "WalkFling", "AutoFarm", "KillAura", "GunAura", "SpeedBoost", "InfiniteStamina"}
    for _, key in ipairs(flagsToPause) do
        if _G[key] then
            disabledByAdmin[key] = true
            _G[key] = false
        end
    end
end

local function restoreAdminDisabledFeatures()
    local count = 0
    for key, wasOn in pairs(disabledByAdmin) do
        if wasOn then
            _G[key] = true
            count = count + 1
        end
    end
    table.clear(disabledByAdmin)
    safeNotify("กู้คืนฟังก์ชัน", "เปิดกลับแล้ว " .. count .. " รายการ", 3)
end

Library:Connect(Players.PlayerAdded, function(p)
    if _G.PlayerJoinAlert and p ~= lp then
        safeNotify("มีคนเข้าเซิร์ฟ", p.DisplayName .. " (@" .. p.Name .. ")", 4)
    end
    if isPlayerAdmin(p) then
        if _G.AdminAlert then
            safeNotify("⚠ พบแอดมิน!", p.DisplayName .. " (@" .. p.Name .. ")", 6)
        end
        if _G.AdminCloseScript then
            disableCheatsForAdmin()
        end
        if _G.AdminLeaveGame then
            leaveGame()
        end
    end
end)

-- ==========================================
-- 🔎 ENTITY CLASSIFIER, ENTITY ESP & ALERTS
-- ==========================================
local ENTITY_CATEGORIES = {
    Boss = {
        Label = "บอส",
        Color = Color3.fromRGB(255, 65, 65),
        Keywords = {"krahang", "krasue", "preta", "saming", "ghoul", "goon", "pop_goon", "gul", "กูล", "nadia", "nadea", "nadee", "นาเดีย", "boss", "กระหัง", "กระสือ", "เปรต", "เสือสมิง", "บอส"},
        Flag = "ESPBoss",
    },
    Ghost = {
        Label = "ผี",
        Color = Color3.fromRGB(175, 95, 255),
        Keywords = {"ghost", "spirit", "phantom", "wraith", "ผี", "วิญญาณ", "สปีริส"},
        Flag = "ESPGhost",
    },
    Tiger = {
        Label = "เสือ",
        Color = Color3.fromRGB(255, 150, 40),
        Keywords = {"tiger", "เสือ"},
        Flag = "ESPTiger",
    },
    Bandit = {
        Label = "โจร",
        Color = Color3.fromRGB(255, 105, 180),
        Keywords = {"bandit", "thief", "robber", "raider", "โจร"},
        Flag = "ESPBandit",
    },
    Monk = {
        Label = "พระ",
        Color = Color3.fromRGB(255, 255, 255),
        Keywords = {"monk", "priest", "พระ", "อาคม"},
        Flag = "ESPMonk",
    },
    Somsri = {
        Label = "สมศรี",
        Color = Color3.fromRGB(255, 120, 200),
        Keywords = {"somsri", "สมศรี"},
        Flag = "ESPSomsri",
    },
    Jayry = {
        Label = "Jayry",
        Color = Color3.fromRGB(60, 220, 255),
        Keywords = {"jayry", "merchant", "trader", "พ่อค้า"},
        Flag = "ESPJayry",
    },
    Animal = {
        Label = "สัตว์",
        Color = Color3.fromRGB(140, 255, 120),
        Keywords = {"boar", "deer", "rabbit", "wolf", "chicken", "pig", "animal", "หมูป่า", "กวาง", "กระต่าย", "หมาป่า", "ไก่", "สัตว์"},
        Flag = "ESPAnimals",
    },
    Chest = {
        Label = "หีบฝังดิน",
        Color = Color3.fromRGB(255, 225, 60),
        Keywords = {"chest", "buried", "treasure", "หีบ", "สมบัติ"},
        Flag = "ESPBuriedChest",
    },
    Base = {
        Label = "ฐาน",
        Color = Color3.fromRGB(110, 255, 195),
        Keywords = {"treehouse", "base", "บ้านต้นไม้", "ฐาน"},
        Flag = "ESPBaseTreehouse",
    },
    Shrine = {
        Label = "จุดเกิด",
        Color = Color3.fromRGB(255, 170, 60),
        Keywords = {"shrine", "takhian", "spirit shrine", "ศาล", "จุดเกิด"},
        Flag = "ESPShrine",
    },
    Wood = {
        Label = "ต้นไม้",
        Color = Color3.fromRGB(210, 255, 130),
        Keywords = {"foresttree", "normaltree", "ต้นไม้"},
        Flag = "__farmnode",
    },
    Ore = {
        Label = "แร่",
        Color = Color3.fromRGB(170, 200, 255),
        Keywords = {"ironrock", "ore", "ironnode", "หิน", "boulder", "rock"},
        Flag = "__farmnode",
    },
}

local CATEGORY_ORDER = {"Boss", "Ghost", "Tiger", "Bandit", "Monk", "Somsri", "Jayry", "Animal", "Chest", "Base"}
local scannedEntities = {} -- [Model/Part] = { Category = key, Name = str, Humanoid = hum }
local notifiedMonks = setmetatable({}, {__mode = "k"})
local notifiedSomsris = setmetatable({}, {__mode = "k"})

local function classifyInstance(obj, charSet)
    if not obj or charSet[obj] then return nil end
    local name = obj.Name
    for _, catKey in ipairs(CATEGORY_ORDER) do
        local info = ENTITY_CATEGORIES[catKey]
        if matchesAnyKeyword(name, info.Keywords) then
            if catKey == "Chest" or catKey == "Base" then
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    return catKey
                end
            elseif obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
                return catKey
            end
        end
    end
    return nil
end

local function isAnimalAllowed(name, allowedList)
    if not allowedList or #allowedList == 0 then return true end
    for _, item in ipairs(allowedList) do
        if item == "ทั้งหมด" or item == "สัตว์ทั้งหมด" or item == "__all__" or matchesAnyKeyword(name, {item}) then
            return true
        end
        local alias = ANIMAL_KEY_ALIAS[item]
        if alias then
            for _, kw in ipairs(alias) do
                if kw == "__all__" or matchesAnyKeyword(name, {kw}) then return true end
            end
        end
    end
    return false
end

-- Tiger Center Screen Alert GUI
local oldTigerAlert = espGuiParent:FindFirstChild("AyaTigerAlertGui")
if oldTigerAlert then oldTigerAlert:Destroy() end
local tigerAlertGui = Instance.new("ScreenGui")
tigerAlertGui.Name = "AyaTigerAlertGui"
tigerAlertGui.IgnoreGuiInset = true
tigerAlertGui.ResetOnSpawn = false
tigerAlertGui.DisplayOrder = 8
tigerAlertGui.Parent = espGuiParent

local tigerAlertLabel = Instance.new("TextLabel")
tigerAlertLabel.Size = UDim2.new(0, 420, 0, 42)
tigerAlertLabel.Position = UDim2.new(0.5, -210, 0.16, 0)
tigerAlertLabel.BackgroundColor3 = Color3.fromRGB(150, 20, 20)
tigerAlertLabel.BackgroundTransparency = 0.25
tigerAlertLabel.TextColor3 = Color3.fromRGB(255, 235, 150)
tigerAlertLabel.Font = Enum.Font.GothamBold
tigerAlertLabel.TextSize = 18
tigerAlertLabel.Text = ""
tigerAlertLabel.Visible = false
tigerAlertLabel.Parent = tigerAlertGui
Instance.new("UICorner", tigerAlertLabel).CornerRadius = UDim.new(0, 8)
local tigerStroke = Instance.new("UIStroke", tigerAlertLabel)
tigerStroke.Color = Color3.fromRGB(255, 80, 80)
tigerStroke.Thickness = 2

local function updateEntityESPAndAlerts()
    local charSet = buildCharacterSet()
    local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local realSaming = nil
    pcall(function() realSaming = p888FindBossOfType("เสือสมิง") end)

    local anyEntityEspOn = _G.ESPGhost or _G.ESPBoss or _G.ESPTiger or _G.ESPBandit or _G.ESPMonk or _G.ESPSomsri or _G.ESPJayry or _G.ESPAnimals or _G.ESPBuriedChest or _G.ESPBaseTreehouse or _G.ESPShrine
    local needScan = anyEntityEspOn or _G.TigerCenterWarning or _G.NotifyMonkSpawn or _G.NotifySomsriSpawn or _G.KillAura or _G.GunAura or _G.AutoFarm or _G.AvoidTiger or _G.AutoDodgeTiger or _G.AutoDigChest or _G.AutoHitNodes or (_G.P888 and _G.P888.PickaxeAura) or (_G.P888 and _G.P888.MeleeAura)

    if not needScan then
        tigerAlertLabel.Visible = false
        for inst, _ in pairs(scannedEntities) do
            if inst and inst.Parent then
                local h = inst:FindFirstChild("AyaEntityESP")
                if h then h.Enabled = false end
                local tag = inst:FindFirstChild("AyaEntityTag")
                if tag then tag.Enabled = false end
            end
        end
        return
    end

    local activeFound = {}
    local closestTigerDist = math.huge

    local function registerEntity(obj, catKey)
        if not obj or charSet[obj] then return end
        if P888H.IsFakeEntity(obj) then return end
        activeFound[obj] = true
        local hum = obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") or nil
        scannedEntities[obj] = { Category = catKey, Name = obj.Name, Humanoid = hum }

        local isSaming = matchesAnyKeyword(obj.Name, {"saming", "เสือสมิง"})
        local samingTag = ""
        local samingColor = nil
        if isSaming and realSaming then
            if obj == realSaming then
                samingTag = " (จริง)"
            else
                samingTag = " (ปลอม)"
                samingColor = Color3.fromRGB(120, 120, 120)
            end
        end

        if catKey == "Monk" and _G.NotifyMonkSpawn and not notifiedMonks[obj] then
            notifiedMonks[obj] = true
            safeNotify("พระโผล่แล้ว!", obj.Name .. " ปรากฏในแมพ", 5)
        elseif catKey == "Somsri" and _G.NotifySomsriSpawn and not notifiedSomsris[obj] then
            notifiedSomsris[obj] = true
            safeNotify("สมศรีโผล่แล้ว!", obj.Name .. " ปรากฏในแมพ", 5)
        end

        local pos = getModelPivotPos(obj)
        local dist = (myRoot and pos) and (myRoot.Position - pos).Magnitude or 0
        if catKey == "Tiger" and hum and hum.Health > 0 and pos and myRoot then
            if dist < closestTigerDist then
                closestTigerDist = dist
            end
        end

        local info = ENTITY_CATEGORIES[catKey]
        local enabled = _G[info.Flag]
        if enabled and catKey == "Animal" then
            enabled = isAnimalAllowed(obj.Name, _G.ESPAnimalTypes)
        end
        if enabled and not _G.ESPUnlimitedRange and dist > (_G.ESPMaxDistance or 1000) then
            enabled = false
        end
        if hum and hum.Health <= 0 then
            enabled = false
        end

        local hl = obj:FindFirstChild("AyaEntityESP")
        if enabled and _G.ESPHighlightBody then
            if not hl then
                hl = Instance.new("Highlight")
                hl.Name = "AyaEntityESP"
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Adornee = obj
                hl.Parent = obj
            end
            hl.FillColor = samingColor or info.Color
            hl.OutlineColor = Color3.new(1, 1, 1)
            hl.FillTransparency = 0.6
            hl.OutlineTransparency = 0
            hl.Enabled = true
        elseif hl then
            hl.Enabled = false
        end

        local tag = obj:FindFirstChild("AyaEntityTag")
        if enabled then
            local adorneePart = obj:IsA("BasePart") and obj or (obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true))
            if not tag then
                tag = Instance.new("BillboardGui")
                tag.Name = "AyaEntityTag"
                tag.Size = UDim2.new(0, 200, 0, 40)
                tag.StudsOffset = Vector3.new(0, 3, 0)
                tag.AlwaysOnTop = true
                tag.Parent = obj
                local lbl = Instance.new("TextLabel", tag)
                lbl.Name = "InfoLabel"
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.SourceSansBold
                lbl.TextSize = 14
                lbl.TextStrokeTransparency = 0
            end
            if adorneePart then
                tag.Adornee = adorneePart
            end
            local lbl = tag:FindFirstChild("InfoLabel")
            if lbl then
                local parts = { "[" .. info.Label .. "] " .. obj.Name .. samingTag }
                if _G.ESPShowDistance and myRoot and pos then
                    table.insert(parts, string.format("[%dm]", math.floor(dist)))
                end
                if _G.ESPShowHP and hum then
                    table.insert(parts, string.format("HP:%d/%d", math.floor(hum.Health), math.floor(hum.MaxHealth)))
                end
                lbl.Text = table.concat(parts, " ")
                lbl.TextColor3 = samingColor or info.Color
            end
            tag.Enabled = true
        elseif tag then
            tag.Enabled = false
        end
    end

    local folderMap = {
        { Folder = workspace:FindFirstChild("Ghosts"), DefaultCat = "Ghost", CheckBoss = true },
        { Folder = workspace:FindFirstChild("Beasts"), DefaultCat = "Tiger" },
        { Folder = workspace:FindFirstChild("Bandits"), DefaultCat = "Bandit" },
        { Folder = workspace:FindFirstChild("Animals"), DefaultCat = "Animal" },
    }

    -- Ghosts folder holds Boss / Normal subfolders in The Pran, so scan folders recursively.
    local function scanEntityFolder(folder, defaultCat, checkBoss, depth)
        depth = depth or 0
        if depth > 3 then return end
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Folder") then
                local subBoss = checkBoss or matchesAnyKeyword(child.Name, {"boss", "บอส"})
                scanEntityFolder(child, defaultCat, subBoss, depth + 1)
            elseif child:IsA("Model") then
                local hasHum = child:FindFirstChildOfClass("Humanoid") ~= nil
                if hasHum or defaultCat == "Tiger" or defaultCat == "Bandit" or defaultCat == "Animal" then
                    local cat = defaultCat
                    -- Boss only by name keyword. Spirit in Ghosts/Boss is NOT a boss.
                    if matchesAnyKeyword(child.Name, ENTITY_CATEGORIES.Boss.Keywords) then
                        cat = "Boss"
                    end
                    registerEntity(child, cat)
                end
            end
        end
    end

    for _, entry in ipairs(folderMap) do
        if entry.Folder then
            scanEntityFolder(entry.Folder, entry.DefaultCat, entry.CheckBoss, 0)
        end
    end

    if _G.ESPBuriedChest or _G.AutoDigChest or _G.AutoFarm then
        local digSites = workspace:FindFirstChild("DigSites")
        if digSites then
            for _, child in ipairs(digSites:GetChildren()) do
                if child:IsA("Model") or child:IsA("BasePart") then
                    registerEntity(child, "Chest")
                end
            end
        end
        for _, child in ipairs(workspace:GetChildren()) do
            if child.Name == "DigSite" and (child:IsA("Model") or child:IsA("BasePart")) then
                registerEntity(child, "Chest")
            end
        end
    end

    if _G.AutoFarm or _G.AutoHitNodes or (_G.P888 and _G.P888.PickaxeAura) then
        local mapForest = workspace:FindFirstChild("Map_Forest")
        local jungle = mapForest and mapForest:FindFirstChild("JungleForest")
        if jungle then
            local wantWood = _G.AutoHitNodes or _G.FarmTarget == "ตัดไม้" or _G.FarmTarget == "ทั้งหมด"
            local wantOre = _G.AutoHitNodes or _G.FarmTarget == "ขุดหิน" or _G.FarmTarget == "ทั้งหมด" or (_G.P888 and _G.P888.PickaxeAura)
            if wantWood or wantOre then
                local count = 0
                for _, child in ipairs(jungle:GetChildren()) do
                    if child:IsA("Model") then
                        if wantWood and matchesAnyKeyword(child.Name, {"foresttree", "normaltree", "tree_"}) then
                            registerEntity(child, "Wood")
                            count = count + 1
                        elseif wantOre and matchesAnyKeyword(child.Name, {"ironrock", "ore", "ironnode", "stone", "boulder", "rock"}) then
                            registerEntity(child, "Ore")
                            count = count + 1
                        end
                        if count > 400 then break end
                    end
                end
            end
        end
        -- Scan rock/boulder nodes (mining targets) outside JungleForest
        local rocksDesign = workspace:FindFirstChild("RocksDesign")
        local boulderFolder = rocksDesign and rocksDesign:FindFirstChild("Boulders")
        local _wantOre = _G.AutoHitNodes or _G.FarmTarget == "ขุดหิน" or _G.FarmTarget == "ทั้งหมด" or (_G.P888 and _G.P888.PickaxeAura)
        if boulderFolder and _wantOre then
            local bcount = 0
            for _, child in ipairs(boulderFolder:GetChildren()) do
                if child:IsA("Model") then
                    if matchesAnyKeyword(child.Name, {"boulder", "rock", "stone", "ore"}) then
                        registerEntity(child, "Ore")
                        bcount = bcount + 1
                    end
                    if bcount > 400 then break end
                end
            end
        end
        -- Also scan top-level rock/boulder models
        if _wantOre then
            for _, child in ipairs(workspace:GetChildren()) do
                if child:IsA("Model") and matchesAnyKeyword(child.Name, {"boulder", "rocknode", "orenode", "stonenode"}) then
                    registerEntity(child, "Ore")
                end
            end
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and not charSet[obj] then
            if obj:FindFirstChildOfClass("Humanoid") then
                if matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Boss.Keywords) then
                    registerEntity(obj, "Boss")
                elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Tiger.Keywords) then
                    registerEntity(obj, "Tiger")
                elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Bandit.Keywords) then
                    registerEntity(obj, "Bandit")
                elseif matchesAnyKeyword(obj.Name, {"spirit", "zombie", "ghost", "ผี", "สปีริส"}) then
                    registerEntity(obj, "Ghost")
                elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Monk.Keywords) then
                    registerEntity(obj, "Monk")
                elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Somsri.Keywords) then
                    registerEntity(obj, "Somsri")
                elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Jayry.Keywords) then
                    registerEntity(obj, "Jayry")
                elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Animal.Keywords) then
                    registerEntity(obj, "Animal")
                end
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Monk.Keywords) then
                registerEntity(obj, "Monk")
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Somsri.Keywords) then
                registerEntity(obj, "Somsri")
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Jayry.Keywords) then
                registerEntity(obj, "Jayry")
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Animal.Keywords) then
                registerEntity(obj, "Animal")
            end
        end
    end

    if _G.ESPBuriedChest or _G.AutoDigChest then
        for _, desc in ipairs(getPromptList()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled and desc.Parent then
                local pText = (desc.ActionText or "") .. " " .. (desc.ObjectText or "") .. " " .. desc.Parent.Name
                if matchesAnyKeyword(pText, {"chest", "dig", "buried", "treasure", "หีบ", "ขุด"}) then
                    local target = desc.Parent:IsA("Model") and desc.Parent or (desc.Parent:FindFirstAncestorOfClass("Model") or desc.Parent)
                    registerEntity(target, "Chest")
                end
            end
        end
    end

    local upTree = workspace:FindFirstChild("UpTree")
    if upTree then
        registerEntity(upTree, "Base")
    end

    -- จุดเกิด (ศาลเจ้าที่สุ่มเกิดในแมพ): "Summon a spirit" / TakhianSite
    if _G.ESPShrine then
        for _, desc in ipairs(getPromptList()) do
            if desc:IsA("ProximityPrompt") and desc.Parent then
                local pText = (desc.ActionText or "") .. " " .. (desc.ObjectText or "") .. " " .. desc.Name .. " " .. desc.Parent.Name
                if matchesAnyKeyword(pText, {"summon a spirit", "summon spirit", "spirit shrine", "shrine", "จุดเกิด", "ศาล"}) then
                    local target = desc.Parent:FindFirstAncestorOfClass("Model") or desc.Parent
                    registerEntity(target, "Shrine")
                end
            end
        end
        for _, child in ipairs(workspace:GetChildren()) do
            if child:IsA("Model") and matchesAnyKeyword(child.Name, {"takhian", "shrine"}) then
                registerEntity(child, "Shrine")
            end
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and not charSet[obj] then
            if matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Boss.Keywords) then
                registerEntity(obj, "Boss")
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Monk.Keywords) then
                registerEntity(obj, "Monk")
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Somsri.Keywords) then
                registerEntity(obj, "Somsri")
            elseif matchesAnyKeyword(obj.Name, ENTITY_CATEGORIES.Jayry.Keywords) then
                registerEntity(obj, "Jayry")
            end
        end
    end

    for inst, _ in pairs(scannedEntities) do
        if not activeFound[inst] or not inst.Parent then
            scannedEntities[inst] = nil
        end
    end

    if _G.TigerCenterWarning and closestTigerDist <= (_G.TigerWarningDistance or 160) then
        tigerAlertLabel.Text = string.format("⚠ เสือเข้าใกล้! ระยะ %d สตัด", math.floor(closestTigerDist))
        tigerAlertLabel.Visible = true
    else
        tigerAlertLabel.Visible = false
    end
end

-- ==========================================
-- 🎯 FOV CIRCLE & COMBAT HELPERS (KILL / GUN / DODGE)
-- ==========================================
local oldFovGui = espGuiParent:FindFirstChild("AyaFOVGui")
if oldFovGui then oldFovGui:Destroy() end
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "AyaFOVGui"
fovGui.IgnoreGuiInset = true
fovGui.ResetOnSpawn = false
fovGui.DisplayOrder = 4
fovGui.Parent = espGuiParent

local fovFrame = Instance.new("Frame")
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
fovFrame.Parent = fovGui
Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovFrame)
fovStroke.Color = Color3.fromRGB(255, 70, 70)
fovStroke.Thickness = 1.5

local function updateFOVCircle()
    if _G.ShowFOV then
        local r = _G.FOVRadius or 160
        fovFrame.Size = UDim2.fromOffset(r * 2, r * 2)
        fovFrame.Visible = true
    else
        fovFrame.Visible = false
    end
end

local categoryThaiToKey = {
    ["ผี"] = "Ghost",
    ["บอส"] = "Boss",
    ["เสือ"] = "Tiger",
    ["โจร"] = "Bandit",
    ["สัตว์"] = "Animal",
}

local function isTargetCategorySelected(catKey, selectedList, animalFilter)
    if not selectedList then return false end
    for _, label in ipairs(selectedList) do
        if categoryThaiToKey[label] == catKey then
            if catKey == "Animal" and animalFilter then
                return true
            end
            return true
        end
    end
    return false
end

local function spawnBulletTracer(fromPos, toPos)
    if not _G.ShowBulletTracer then return end
    task.spawn(function()
        local dist = (toPos - fromPos).Magnitude
        local beamPart = Instance.new("Part")
        beamPart.Anchored = true
        beamPart.CanCollide = false
        beamPart.CanQuery = false
        beamPart.Material = Enum.Material.Neon
        beamPart.Color = Color3.fromRGB(255, 220, 80)
        beamPart.Size = Vector3.new(0.12, 0.12, dist)
        beamPart.CFrame = CFrame.lookAt(fromPos, toPos) * CFrame.new(0, 0, -dist * 0.5)
        beamPart.Parent = workspace
        task.wait(0.08)
        if beamPart then beamPart:Destroy() end
    end)
end

local function selectBestCombatTarget(targetList, maxRange, mode, checkFOV, checkVisible, prioritizeBoss, animalFilter)
    local char = lp.Character
    local myRoot = char and char:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if not myRoot or not cam then return nil end

    local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    local bestTarget, bestScore, bestIsBoss = nil, math.huge, false

    for obj, data in pairs(scannedEntities) do
        local alive = false
        if obj and obj.Parent then
            if data.Humanoid then
                alive = data.Humanoid.Health > 0
            else
                local hpAttr = obj:GetAttribute("Health") or obj:GetAttribute("HP")
                alive = not (type(hpAttr) == "number" and hpAttr <= 0) and obj:GetAttribute("Alive") ~= false
            end
        end
        if alive and not P888H.IsFakeEntity(obj) and not P888H.IsUnderground(obj) then
            if isTargetCategorySelected(data.Category, targetList) then
                if data.Category ~= "Animal" or isAnimalAllowed(data.Name, animalFilter) then
                    local tRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
                    if tRoot then
                        local dist = (myRoot.Position - tRoot.Position).Magnitude
                        if dist <= maxRange then
                            local screenPos, onScreen = cam:WorldToViewportPoint(tRoot.Position)
                            local mouseDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            local fovOk = (not checkFOV) or (onScreen and screenPos.Z > 0 and mouseDist <= (_G.FOVRadius or 160))

                            local visOk = true
                            if checkVisible then
                                local params = RaycastParams.new()
                                params.FilterType = Enum.RaycastFilterType.Exclude
                                params.FilterDescendantsInstances = {char, obj}
                                local ray = workspace:Raycast(cam.CFrame.Position, tRoot.Position - cam.CFrame.Position, params)
                                visOk = (ray == nil)
                            end

                            if fovOk and visOk then
                                local isBoss = (data.Category == "Boss")
                                local score = dist
                                if mode == "เลือดน้อยที่สุด" then
                                    score = data.Humanoid and data.Humanoid.Health or 0
                                elseif mode == "ใกล้เมาส์ที่สุด" then
                                    score = mouseDist
                                end

                                if prioritizeBoss then
                                    if (isBoss and not bestIsBoss) or (isBoss == bestIsBoss and score < bestScore) then
                                        bestTarget, bestScore, bestIsBoss = obj, score, isBoss
                                    end
                                elseif score < bestScore then
                                    bestTarget, bestScore = obj, score
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestTarget
end

-- ==========================================
-- 🏃 INSTANT E, SANITY, STUN & SURVIVAL HELPERS
-- ==========================================
local savedPromptDurations = {}
local promptFireDebounce = {}
local function applyInstantE(enabled)
    if enabled then
        promptCacheAt = 0
        for _, desc in ipairs(getPromptList()) do
            if desc:IsA("ProximityPrompt") then
                if savedPromptDurations[desc] == nil then
                    savedPromptDurations[desc] = desc.HoldDuration
                end
                desc.HoldDuration = 0
            end
        end
    else
        for prompt, orig in pairs(savedPromptDurations) do
            if prompt and prompt.Parent then
                prompt.HoldDuration = orig
            end
        end
        table.clear(savedPromptDurations)
        table.clear(promptFireDebounce)
    end
end

local function autoPressPrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then return end
    if savedPromptDurations[prompt] == nil then
        savedPromptDurations[prompt] = prompt.HoldDuration
    end
    prompt.HoldDuration = 0
    local now = os.clock()
    if promptFireDebounce[prompt] and now - promptFireDebounce[prompt] < 0.3 then return end
    promptFireDebounce[prompt] = now
    task.defer(tryFirePrompt, prompt)
end

Library:Connect(ProximityPromptService.PromptShown, function(prompt)
    if not prompt:IsA("ProximityPrompt") then return end
    if _G.InstantE then
        autoPressPrompt(prompt)
    elseif _G.AutoMinigame then
        local txt = (prompt.ActionText or "") .. " " .. (prompt.ObjectText or "")
        if matchesAnyKeyword(txt, {"dig", "chest", "roast", "set up", "light the fire", "add wood", "sleep", "climb", "craft", "revive", "ขุด", "หีบ", "ย่าง", "นอน"}) then
            autoPressPrompt(prompt)
        end
    end
end)

local function suppressLowSanityEffects()
    if not _G.HideLowSanity then return end
    for _, eff in ipairs(Lighting:GetChildren()) do
        if eff.Name ~= "AyaNightVisionCC" and (eff:IsA("BlurEffect") or eff:IsA("ColorCorrectionEffect")) then
            if matchesAnyKeyword(eff.Name, {"sanity", "low", "dark", "horror", "fear", "madness", "blur"}) then
                eff.Enabled = false
            end
        end
    end
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and matchesAnyKeyword(gui.Name, {"sanity", "vignette", "hallucination", "fear"}) then
                gui.Enabled = false
            end
        end
    end
end

local function scanMapAndRemotes()
    local rs = game:GetService("ReplicatedStorage")
    local remotes = {}
    for _, obj in ipairs(rs:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            table.insert(remotes, obj:GetFullName())
        end
    end
    local npcs = {}
    for obj, data in pairs(scannedEntities) do
        table.insert(npcs, "[" .. data.Category .. "] " .. obj:GetFullName())
    end
    local summary = "=== Remotes (" .. #remotes .. ") ===\n" .. table.concat(remotes, "\n") .. "\n\n=== Detected Entities (" .. #npcs .. ") ===\n" .. table.concat(npcs, "\n")
    print(summary)
    if setclipboard then
        pcall(setclipboard, summary)
        safeNotify("สแกนสำเร็จ", "คัดลอกรายชื่อ Remotes & Entities ลง Clipboard และ F9 แล้ว", 5)
    else
        safeNotify("สแกนสำเร็จ", "พิมพ์รายชื่อลงคอนโซล F9 แล้ว (" .. #remotes .. " Remotes)", 5)
    end
end

local function redeemCodeAttempt(code)
    if not code or code == "" then return end
    local rs = game:GetService("ReplicatedStorage")
    local fired = 0
    for _, obj in ipairs(rs:GetDescendants()) do
        if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) and matchesAnyKeyword(obj.Name, {"code", "redeem", "promo", "โค้ด"}) then
            fired = fired + 1
            pcall(function()
                if obj:IsA("RemoteEvent") then
                    obj:FireServer(code)
                else
                    obj:InvokeServer(code)
                end
            end)
        end
    end
    if fired > 0 then
        safeNotify("ใส่โค้ด", "ส่งโค้ด '" .. code .. "' แล้ว", 3)
    else
        safeNotify("ใส่โค้ด", "ไม่พบ Remote สำหรับใส่โค้ดอัตโนมัติในแมพนี้", 4)
    end
end

-- Top-level helpers needed by CombatPage before p888Main runs
local P888_SWORD_KW = {"sword", "dagger", "knife", "machete", "katana", "axe", "khmer", "yantra", "ดาบ", "มีด", "ขวาน", "saber", "blade"}
-- ของที่ไม่ใช่ดาบ (เช่น พิกแอกซ์ที่มีคำว่า axe อยู่ในชื่อ) ห้ามนับเป็นอาวุธ
local P888_NOT_WEAPON_KW = {"pickaxe", "pick axe", "pick-axe", "shovel", "hoe", "จอบ", "พลั่ว", "อีเต้อ", "พิกแอกซ์"}
local function isRealWeaponName(nm)
    if not nm then return false end
    if matchesAnyKeyword(nm, P888_NOT_WEAPON_KW) then return false end
    return matchesAnyKeyword(nm, P888_SWORD_KW)
end
local P888X = {}
function P888X.swordChoices()
    local names, seen = {"ทั้งหมด"}, {["ทั้งหมด"] = true}
    local function addCont(cont)
        if not cont then return end
        for _, t in ipairs(cont:GetChildren()) do
            if t:IsA("Tool") and isRealWeaponName(t.Name) and not seen[t.Name] then
                seen[t.Name] = true
                names[#names + 1] = t.Name
            end
        end
    end
    addCont(lp.Character)
    addCont(lp:FindFirstChild("Backpack"))
    return names
end
function P888X.findSelectedSword()
    local sel = _G.SelectedSword
    local useAll = (not sel) or sel == "ทั้งหมด" or sel == "All"
    for _, cont in ipairs({ lp.Character, lp:FindFirstChild("Backpack") }) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") and isRealWeaponName(t.Name) then
                    if useAll or string.find(string.lower(t.Name), string.lower(tostring(sel)), 1, true) then
                        return t, (cont == lp.Character)
                    end
                end
            end
        end
    end
    return nil, false
end

-- [[ UI PAGES SETUP ]]
do 
    local HomePage = Window:Page({Name = "หน้าแรก", Columns = 2})
    local SurvivalPage = Window:Page({Name = "เอาชีวิตรอด", Columns = 2})
    local FarmPage = Window:Page({Name = "ฟาร์ม", Columns = 2})
    local CombatPage = Window:Page({Name = "ต่อสู้", Columns = 2})
    local VisualsPage = Window:Page({Name = "ภาพ & ESP", SubPages = true})
    local MiscPage = Window:Page({Name = "อื่น ๆ", Columns = 2})
    local PlayersPage = Library:CreatePlayersPage(Window)
    -- หน้า "Settings" เก่าถูกลบแล้ว (ใช้หน้า "ตั้งค่า" ใหม่แทน)

    -- Shared NightVision / NoFog sync helpers
    local NightVisionToggleSurvival, NightVisionToggleWorld
    local NoFogToggleWorld, NoFogToggleMisc
    local function syncNightVision(val)
        _G.NightVision = val
        applyNightVision(val)
        if NightVisionToggleSurvival and NightVisionToggleSurvival:Get() ~= val then
            NightVisionToggleSurvival:Set(val)
        end
        if NightVisionToggleWorld and NightVisionToggleWorld:Get() ~= val then
            NightVisionToggleWorld:Set(val)
        end
    end

    local function syncNoFog(val)
        _G.NoFog = val
        applyNoFog(val)
        if NoFogToggleWorld and NoFogToggleWorld:Get() ~= val then
            NoFogToggleWorld:Set(val)
        end
        if NoFogToggleMisc and NoFogToggleMisc:Get() ~= val then
            NoFogToggleMisc:Set(val)
        end
    end


-- ============================================================
-- P888: การ์ดสถิติ (stat card) ใช้กับหน้า Home
-- ใช้ SetText("ป้าย: ค่า | ป้าย: ค่า") ได้เหมือน Label เดิม ลอจิกอัปเดตเดิมไม่ต้องแก้
-- ============================================================
local function p888StatRow(section, n, h, opt)
    opt = opt or {}
    local T = Library.Theme
    local row = Instance.new("Frame")
    row.Name = "P888StatRow"; row.BackgroundTransparency = 1; row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, h)
    row.Parent = section.Items["Content"].Instance
    local grid = Instance.new("UIGridLayout")
    grid.CellPadding = UDim2.fromOffset(8, 0)
    grid.CellSize = UDim2.new(1 / n, -math.ceil(8 * (n - 1) / n), 1, 0)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = row
    local capSize, valSize = opt.capSize or 15, opt.valSize or 19
    local cells = {}
    for i = 1, n do
        local cell = Instance.new("Frame")
        cell.Name = "P888StatCell"; cell.LayoutOrder = i; cell.BorderSizePixel = 0
        cell.BackgroundColor3 = T["Page Background"]
        Instance.new("UICorner", cell).CornerRadius = UDim.new(0, 12)
        local capH = capSize + 4
        local cap = Instance.new("TextLabel")
        cap.Name = "P888StatCap"; cap.BackgroundTransparency = 1
        cap.Position = UDim2.new(0, 12, 0, opt.padTop or 8); cap.Size = UDim2.new(1, -24, 0, capH)
        cap.FontFace = Library.Font; cap.TextSize = capSize; cap.TextColor3 = T["Placeholder Text"]
        cap.TextXAlignment = Enum.TextXAlignment.Left; cap.TextTruncate = Enum.TextTruncate.AtEnd
        cap.Text = ""; cap:SetAttribute("P888Sized", true); cap.Parent = cell
        local val = Instance.new("TextLabel")
        val.Name = "P888StatVal"; val.BackgroundTransparency = 1
        val.Position = UDim2.new(0, 12, 0, (opt.padTop or 8) + capH + 1); val.Size = UDim2.new(1, -24, 0, valSize + 6)
        val.FontFace = Library.FontBold or Library.Font; val.TextSize = valSize
        val.TextXAlignment = Enum.TextXAlignment.Left; val.TextTruncate = Enum.TextTruncate.AtEnd
        val.Text = "--"; val:SetAttribute("P888Sized", true)
        local acc = opt.accents and opt.accents[i]
        if acc then val.TextColor3 = acc; val:SetAttribute("P888Accent", true)
        elseif opt.dim then val.TextColor3 = T["Placeholder Text"]; val:SetAttribute("P888Dim", true)
        else val.TextColor3 = T.Text end
        val.Parent = cell
        cell.Parent = row
        cells[i] = {cap = cap, val = val, cell = cell}
    end
    local api = {}
    function api:Bind(first, count, text)
        local obj = {}
        local last = {}
        function obj:SetText(t)
            t = tostring(t or "")
            if last.t == t then return end
            last.t = t
            local idx = 0
            for seg in string.gmatch(t, "[^|]+") do
                seg = string.match(seg, "^%s*(.-)%s*$")
                if seg ~= "" and idx < count then
                    idx = idx + 1
                    local c = cells[first + idx - 1]
                    if c then
                        local cap, val = string.match(seg, "^(.-):%s*(.*)$")
                        if not cap then cap, val = "", seg end
                        c.cap.Text = cap; c.val.Text = val
                        c.cell.Visible = true
                    end
                end
            end
            for j = idx + 1, count do
                local c = cells[first + j - 1]
                if c then c.cell.Visible = false end
            end
        end
        function obj:SetVisibility(b)
            for j = 0, count - 1 do
                local c = cells[first + j]
                if c then c.cell.Visible = b end
            end
        end
        if text then obj:SetText(text) end
        return obj
    end
    return api
end

    -- [[ 1. HOME PAGE ]]
    local HomePlaytimeLabel, HomePlayersLabel, HomePerfLabel, HomeMapLabel, HomeUptimeLabel
    local HomeRoundLabel, HomeHealthLabel, HomeSanityLabel, HomeStatsLabel, AdminStatusLabel
    do
        local ServerSection = HomePage:Section({Name = "เซิร์ฟเวอร์ & ข้อมูล", Side = 1}) do
            -- ข้อมูลหลักเป็นการ์ดใหญ่ ข้อมูลรอง (FPS/Ping/Uptime) เล็กและจางกว่า
            local rMap = p888StatRow(ServerSection, 1, 60, {valSize = 18})
            HomeMapLabel = rMap:Bind(1, 1, "แมพ: กำลังโหลด...")
            local rTime = p888StatRow(ServerSection, 2, 62, {valSize = 18})
            HomePlaytimeLabel = rTime:Bind(1, 1, "เวลาเล่น: 00:00:00")
            HomePlayersLabel = rTime:Bind(2, 1, "ผู้เล่น: 1 / 8")
            local rPerf = p888StatRow(ServerSection, 3, 52, {capSize = 14, valSize = 16, padTop = 6, dim = true})
            HomePerfLabel = rPerf:Bind(1, 2, "FPS: -- | Ping: -- ms")
            HomeUptimeLabel = rPerf:Bind(3, 1, "Uptime: --")

            local ServerBtns = ServerSection:Button()
            ServerBtns:Add("เข้าใหม่", rejoinServer)
            ServerBtns:Add("ย้ายเซิร์ฟ", serverHop)
            local leaveBtn = ServerBtns:Add("ออกจากเกม", leaveGame)
            -- ปุ่มอันตราย: ตัวหนังสือและขอบสีแดง
            pcall(function()
                local red = Color3.fromRGB(255, 99, 91)
                local it = leaveBtn.Items
                it["Text"]:ChangeItemTheme({TextColor3 = function() return red end})
                it["Text"].Instance.TextColor3 = red
                local st = it["NewButton"].Instance:FindFirstChildOfClass("UIStroke")
                if st then st.Color = Color3.fromRGB(200, 60, 55) end
            end)
        end

        local ShortcutSection = HomePage:Section({Name = "ปุ่มลัด", Side = 1}) do
            ShortcutSection:Toggle({
                Name = "กัน AFK",
                Flag = "AntiAFKToggle",
                Default = false,
                Callback = function(Value) _G.AntiAFK = Value end,
            })
            ShortcutSection:Toggle({
                Name = "เข้าเกมใหม่เมื่อหลุด",
                Flag = "AutoRejoinToggle",
                Default = false,
                Callback = function(Value) _G.AutoRejoin = Value end,
            })
        end

        local RoundSection = HomePage:Section({Name = "รอบปัจจุบัน & สถานะ", Side = 2}) do
            local rRound = p888StatRow(RoundSection, 1, 58, {valSize = 17})
            HomeRoundLabel = rRound:Bind(1, 1, "⏱ เวลาในแมพ: --")
            -- ค่าสำคัญ (เลือด / สติ / หิว) ใหญ่และมีสีเด่น
            local rHp = p888StatRow(RoundSection, 1, 66, {valSize = 26, accents = {Color3.fromRGB(255, 99, 91)}})
            HomeHealthLabel = rHp:Bind(1, 1, "❤️ เลือด: -- / --")
            local rSan = p888StatRow(RoundSection, 2, 66, {valSize = 26, accents = {Color3.fromRGB(196, 120, 255), Color3.fromRGB(255, 176, 60)}})
            HomeSanityLabel = rSan:Bind(1, 2, "🧠 สติ: -- | 🍖 หิว: --")
            local rSt = p888StatRow(RoundSection, 3, 62, {valSize = 18, capSize = 14, accents = {Color3.fromRGB(110, 215, 255), Color3.fromRGB(255, 214, 10), Color3.fromRGB(190, 160, 255)}})
            HomeStatsLabel = rSt:Bind(1, 3, "📅 วัน: -- | 🪙 เหรียญ: -- | 🔮 ลูกแก้ว: --")
        end

        local AdminSection = HomePage:Section({Name = "เช็คแอดมิน", Side = 2}) do
            local rAdm = p888StatRow(AdminSection, 2, 60, {valSize = 17})
            AdminStatusLabel = rAdm:Bind(1, 2, "🛡️ แอดมิน: ไม่พบ")
            AdminSection:Toggle({
                Name = "เตือนเมื่อมีแอดมินในเซิร์ฟ",
                Flag = "AdminAlertToggle",
                Default = false,
                Callback = function(Value) _G.AdminAlert = Value end,
            })
            AdminSection:Toggle({
                Name = "ปิดโปรทันทีเมื่อเจอแอดมิน",
                Flag = "AdminCloseScriptToggle",
                Default = false,
                Callback = function(Value) _G.AdminCloseScript = Value end,
            })
            AdminSection:Toggle({
                Name = "ออกจากเกมทันทีเมื่อเจอแอดมิน",
                Flag = "AdminLeaveGameToggle",
                Default = false,
                Callback = function(Value) _G.AdminLeaveGame = Value end,
            })
            AdminSection:Toggle({
                Name = "เตือนเมื่อมีคนเข้าเซิร์ฟเพิ่ม",
                Flag = "PlayerJoinAlertToggle",
                Default = false,
                Callback = function(Value) _G.PlayerJoinAlert = Value end,
            })
            AdminSection:Button():Add("เปิดกลับสิ่งที่ถูกปิด", restoreAdminDisabledFeatures)
        end
    end

    -- [[ 2. SURVIVAL (PLAYER) PAGE ]]
    do
        local PromptSection = SurvivalPage:Section({Name = "การกดปุ่ม & มินิเกม", Side = 1}) do
            PromptSection:Toggle({
                Name = "กด E ทันที",
                Flag = "InstantEToggle",
                Default = false,
                Callback = function(Value)
                    _G.InstantE = Value
                    applyInstantE(Value)
                end,
            })
            PromptSection:Toggle({
                Name = "กดมินิเกมอัตโนมัติ",
                Flag = "AutoMinigameToggle",
                Default = false,
                Callback = function(Value) _G.AutoMinigame = Value end,
            })
            PromptSection:Toggle({
                Name = "ใช้โคมไฟตอนเริ่มเกม",
                Flag = "AutoLanternToggle",
                Default = true,
                Callback = function(Value) _G.AutoLantern = Value end,
            })
        end

        local FoodSection = SurvivalPage:Section({Name = "อาหาร & ย่างเนื้อ", Side = 1}) do
            FoodSection:Toggle({
                Name = "กินอัตโนมัติ",
                Flag = "AutoEatToggle",
                Default = false,
                Callback = function(Value) _G.AutoEat = Value end,
            })
            FoodSection:Slider({
                Name = "กินเมื่อความหิวต่ำกว่า",
                Flag = "EatBelowHungerSlider",
                Min = 5, Max = 95, Default = 45, Suffix = "%", Decimals = 1,
                Callback = function(Value) _G.EatBelowHunger = Value end,
            })
            FoodSection:Toggle({
                Name = "กินเนื้อดิบด้วย",
                Flag = "EatRawMeatToggle",
                Default = false,
                Callback = function(Value) _G.EatRawMeat = Value end,
            })
            FoodSection:Toggle({
                Name = "กินเนื้อไหม้ด้วย",
                Flag = "EatBurntMeatToggle",
                Default = false,
                Callback = function(Value) _G.EatBurntMeat = Value end,
            })
            FoodSection:Toggle({
                Name = "ย่างเนื้ออัตโนมัติ",
                Flag = "AutoGrillMeatToggle",
                Default = false,
                Callback = function(Value) _G.AutoGrillMeat = Value end,
            })
            FoodSection:Dropdown({
                Name = "เนื้อที่จะย่าง",
                Items = {"ทั้งหมด", "Boar", "Deer", "Rabbit", "Rooster", "Eagle", "Owl", "Peacock", "Songbird"},
                Flag = "GrillMeatDropdown",
                Default = {"ทั้งหมด"},
                Multi = true,
                Callback = function(Value)
                    _G.GrillMeats = Value
                    if type(Value) == "table" and #Value > 0 then
                        _G.SelectedGrillMeat = Value[1]
                    end
                end,
            })
            FoodSection:Toggle({
                Name = "เริ่มย่างเองเมื่อใกล้แท่น",
                Flag = "AutoStartGrillToggle",
                Default = false,
                Callback = function(Value) _G.AutoStartGrillNearCampfire = Value end,
            })
            FoodSection:Toggle({
                Name = "ทำอาหารออโต้ครบวงจร (ตัดไม้/เติมไฟ/ตั้งเตาย่าง/ย่างเนื้อ)",
                Flag = "AutoCookFullToggle",
                Default = false,
                Callback = function(Value) _G.AutoCookFull = Value end,
            })
        end

        local ChestSection = SurvivalPage:Section({Name = "หีบฝังดิน", Side = 1}) do
            ChestSection:Toggle({
                Name = "ขุดและเปิดหีบอัตโนมัติ",
                Flag = "AutoDigChestToggle",
                Default = false,
                Callback = function(Value) _G.AutoDigChest = Value end,
            })
            ChestSection:Toggle({
                Name = "วาปฟามหีบ (ไม่ต้องเดิน)",
                Flag = "ChestWarpFarmToggle",
                Default = false,
                Callback = function(Value) _G.ChestWarpFarm = Value end,
            })
        end

        local MoveProtectSection = SurvivalPage:Section({Name = "การเคลื่อนที่ & ป้องกัน", Side = 2}) do
            MoveProtectSection:Toggle({
                Name = "วิ่งอัตโนมัติ (กด Shift)",
                Flag = "AutoSprintToggle",
                Default = false,
                Callback = function(Value)
                    _G.AutoSprint = Value
                    if not Value then
                        pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
                    end
                end,
            })
            MoveProtectSection:Slider({
                Name = "วิ่งต่อเมื่อสแตมินาฟื้นถึง",
                Flag = "SprintResumeSlider",
                Min = 10, Max = 100, Default = 100, Suffix = "%", Decimals = 5,
                Callback = function(Value) _G.SprintResumeStamina = Value end,
            })
            MoveProtectSection:Toggle({
                Name = "วิ่งยาวไม่หยุด (Stamina)",
                Flag = "InfiniteStaminaToggle",
                Default = false,
                Callback = function(Value) _G.InfiniteStamina = Value end,
            })
            MoveProtectSection:Toggle({
                Name = "เร่งความเร็ว",
                Flag = "SpeedBoostToggle",
                Default = false,
                Callback = function(Value) _G.SpeedBoost = Value end,
            })
            MoveProtectSection:Slider({
                Name = "เร่งเพิ่ม (%)",
                Flag = "SpeedBoostPercentSlider",
                Min = 5, Max = 100, Default = 10, Suffix = "%", Decimals = 5,
                Callback = function(Value) _G.SpeedBoostPercent = Value end,
            })
            MoveProtectSection:Toggle({
                Name = "Geppo (เดินบนอากาศ)",
                Flag = "GeppoNewToggle",
                Default = false,
                Callback = function(Value)
                    if getgenv().ToggleGeppo then
                        getgenv().ToggleGeppo(Value)
                    else
                        _G.Gappo = Value
                    end
                end,
            })
            MoveProtectSection:Toggle({
                Name = "Walk Fling",
                Flag = "WalkFlingNewToggle",
                Default = false,
                Callback = function(Value) _G.WalkFling = Value end,
            })
            MoveProtectSection:Toggle({
                Name = "ซ่อนผล Sanity ต่ำ",
                Flag = "HideLowSanityToggle",
                Default = false,
                Callback = function(Value)
                    _G.HideLowSanity = Value
                    if Value then suppressLowSanityEffects() end
                end,
            })
            MoveProtectSection:Toggle({
                Name = "โนสตั้น (No Stun)",
                Flag = "NoStunToggle",
                Default = false,
                Callback = function(Value) _G.NoStun = Value end,
            })
            MoveProtectSection:Toggle({
                Name = "กันกระเด็น (No Knockback)",
                Flag = "NoKnockbackToggle",
                Default = false,
                Callback = function(Value) _G.NoKnockback = Value end,
            })
        end

        local NVHealSection = SurvivalPage:Section({Name = "กลางคืน & รักษาตัว", Side = 2}) do
            NightVisionToggleSurvival = NVHealSection:Toggle({
                Name = "มองเห็นกลางคืน",
                Flag = "SurvivalNightVisionToggle",
                Default = false,
                Callback = function(Value)
                    if _G.NightVision ~= Value then
                        syncNightVision(Value)
                    end
                end,
            })
            NVHealSection:Slider({
                Name = "ความสว่างตอนกลางคืน",
                Flag = "NightVisionPercentSlider",
                Min = 10, Max = 100, Default = 60, Suffix = "%", Decimals = 5,
                Callback = function(Value)
                    _G.NightVisionBrightness = Value
                    if _G.NightVision then applyLightingOverrides() end
                end,
            })
            NVHealSection:Toggle({
                Name = "พันแผลอัตโนมัติ",
                Flag = "AutoBandageToggle",
                Default = false,
                Callback = function(Value) _G.AutoBandage = Value end,
            })
            NVHealSection:Slider({
                Name = "พันแผลเมื่อเลือดต่ำกว่า",
                Flag = "BandageBelowHPSlider",
                Min = 5, Max = 95, Default = 30, Suffix = "%", Decimals = 5,
                Callback = function(Value) _G.BandageBelowHP = Value end,
            })
            local HealNowBtn = NVHealSection:Button()
            HealNowBtn:Add("ใช้ยา/พันแผลทันที", function()
                if not P888H.useNow() then
                    safeNotify("พันแผล", "ไม่พบ Bandage ในกระเป๋า", 3)
                end
            end)
            local HealBackpackBtn = NVHealSection:Button()
            HealBackpackBtn:Add("ใช้ Heal จากกระเป๋า", function()
                if not P888H.healFromBackpack() then
                    safeNotify("พันแผล", "ไม่พบปุ่ม Heal ในกระเป๋า", 3)
                end
            end)
            NVHealSection:Toggle({
                Name = "ซื้อผ้าพันแผลอัตโนมัติ (พ่อค้าไกล)",
                Flag = "AutoBuyBandageToggle",
                Default = false,
                Callback = function(Value) _G.AutoBuyBandage = Value end,
            })
            NVHealSection:Slider({
                Name = "ซื้อเมื่อผ้าพันแผลเหลือน้อยกว่า (ชิ้น)",
                Flag = "BandageBuyBelowSlider",
                Min = 0, Max = 50, Default = 5, Suffix = " ชิ้น", Decimals = 1,
                Callback = function(Value) _G.BandageBuyBelow = Value end,
            })
            NVHealSection:Slider({
                Name = "จำนวนที่ซื้อต่อครั้ง",
                Flag = "BandageBuyQtySlider",
                Min = 1, Max = 10, Default = 1, Suffix = " ชิ้น", Decimals = 1,
                Callback = function(Value) _G.BandageBuyQty = Value end,
            })
            local BuyBandageBtn = NVHealSection:Button()
            BuyBandageBtn:Add("ซื้อผ้าพันแผลทันที (ไม่ต้องใกล้พ่อค้า)", function()
                task.spawn(function()
                    local ok, res = pcall(P888H.buyBandage, _G.BandageBuyQty or 1)
                    if ok and res == true then
                        safeNotify("พ่อค้า", "ซื้อผ้าพันแผลแล้ว", 3)
                    else
                        safeNotify("พ่อค้า", "ซื้อไม่สำเร็จ: " .. tostring(res), 5)
                        print("[PASSS888] buyBandage: " .. tostring(res))
                    end
                end)
            end)
        end
    end

    -- [[ 3. FARM PAGE ]]
    local FarmStatusLabel
    do
        local NightFarmSection = FarmPage:Section({Name = "สถานะ & กลางคืน", Side = 1}) do
            FarmStatusLabel = NightFarmSection:Label("ฟาร์ม: ปิด")
            NightFarmSection:Toggle({
                Name = "กลับบ้านก่อนมืด",
                Flag = "ReturnHomeDarkToggle",
                Default = false,
                Callback = function(Value) _G.ReturnHomeBeforeDark = Value end,
            })
            NightFarmSection:Toggle({
                Name = "นอนข้ามคืนที่เตียงบ้านต้นไม้",
                Flag = "SleepTreehouseToggle",
                Default = false,
                Callback = function(Value) _G.SleepAtTreehouseBed = Value end,
            })
            NightFarmSection:Toggle({
                Name = "นอนออโต้ตอน 6 โมงเย็น (วาร์ปไปที่นอน)",
                Flag = "AutoSleep6PMToggle",
                Default = false,
                Callback = function(Value)
                    _G.AutoSleep6PM = Value
                    -- ปิดสวิตช์แล้วต้องหยุดทันที (ไม่วาร์ปไปนอนต่อ)
                    _G._finishSleepNight = nil
                    _G._sleepPressedAt = nil
                    _G._sleepWarpAt = nil
                end,
            })
        end

        local SafetyFarmSection = FarmPage:Section({Name = "ความปลอดภัย & ออกจากป่า", Side = 1}) do
            SafetyFarmSection:Slider({
                Name = "กลับบ้านพักเมื่อเลือดต่ำกว่า",
                Flag = "FarmSafeHPSlider",
                Min = 5, Max = 90, Default = 36, Suffix = "%", Decimals = 1,
                Callback = function(Value) _G.FarmSafeHP = Value end,
            })
            SafetyFarmSection:Slider({
                Name = "ออกไปต่อเมื่อเลือดถึง",
                Flag = "FarmResumeHPSlider",
                Min = 10, Max = 100, Default = 60, Suffix = "%", Decimals = 1,
                Callback = function(Value) _G.FarmResumeHP = Value end,
            })
            SafetyFarmSection:Toggle({
                Name = "เลี่ยงเสือ",
                Flag = "AvoidTigerToggle",
                Default = false,
                Callback = function(Value) _G.AvoidTiger = Value end,
            })
            SafetyFarmSection:Slider({
                Name = "ระยะห่างจากเสือ",
                Flag = "TigerSafeDistSlider",
                Min = 30, Max = 400, Default = 150, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.TigerSafeDistance = Value end,
            })
            SafetyFarmSection:Dropdown({
                Name = "เมื่อเสือเข้ามาหา",
                Items = {"ถอยหนี", "กลับบ้าน", "พุ่งหลบ"},
                Flag = "WhenTigerApproachesDropdown",
                Default = "ถอยหนี",
                Multi = false,
                Callback = function(Value) _G.WhenTigerApproaches = Value end,
            })
            SafetyFarmSection:Toggle({
                Name = "กดฟื้นเอง (เฉพาะตอนฟรี)",
                Flag = "AutoReviveFreeToggle",
                Default = false,
                Callback = function(Value) _G.AutoReviveFree = Value end,
            })
            SafetyFarmSection:Toggle({
                Name = "ออกเองเมื่อถึงวันที่กำหนด",
                Flag = "AutoLeaveDayToggle",
                Default = false,
                Callback = function(Value) _G.AutoLeaveAtDay = Value end,
            })
            SafetyFarmSection:Slider({
                Name = "ออกเมื่อถึงวันที่",
                Flag = "LeaveTargetDaySlider",
                Min = 1, Max = 50, Default = 5, Suffix = "", Decimals = 1,
                Callback = function(Value) _G.LeaveTargetDay = Value end,
            })
            SafetyFarmSection:Toggle({
                Name = "วาปหนีมอน (Safe Warp)",
                Flag = "SafeWarpToggle",
                Default = false,
                Callback = function(Value) _G.SafeWarp = Value end,
            })
            SafetyFarmSection:Slider({
                Name = "ระยะวาปหนีเมื่อมอนใกล้",
                Flag = "SafeWarpRadiusSlider",
                Min = 10, Max = 500, Default = 60, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.SafeWarpRadius = Value end,
            })
            SafetyFarmSection:Slider({
                Name = "วาปหนีไปไกลอย่างน้อย",
                Flag = "SafeWarpDistSlider",
                Min = 80, Max = 1500, Default = 220, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.SafeWarpDist = Value end,
            })
            SafetyFarmSection:Slider({
                Name = "หน่วงวาปหนี (วินาที)",
                Flag = "SafeWarpCdSlider",
                Min = 2, Max = 30, Default = 6, Suffix = " วิ", Decimals = 2,
                Callback = function(Value) _G.SafeWarpCd = Value end,
            })
        end

        local WalkFarmSection = FarmPage:Section({Name = "ฟาร์มแบบเดินเอง", Side = 2}) do
            WalkFarmSection:Toggle({
                Name = "ออโต้ฟาร์ม",
                Flag = "AutoFarmToggle",
                Default = false,
                Callback = function(Value)
                    _G.AutoFarm = Value
                    if not Value then
                        local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                        if h then h.WalkSpeed = 16 end
                    end
                    if FarmStatusLabel then FarmStatusLabel:SetText("ฟาร์ม: " .. (Value and "กำลังทำงาน" or "ปิด")) end
                end,
            })
            WalkFarmSection:Slider({
                Name = "ความเร็วเดินฟาร์ม",
                Flag = "FarmWalkSpeedSlider",
                Min = 16, Max = 28, Default = 16, Suffix = "", Decimals = 2,
                Callback = function(Value) _G.FarmWalkSpeed = Value end,
            })
            WalkFarmSection:Toggle({
                Name = "ใช้พลั่วอัตโนมัติเมื่อขุด",
                Flag = "AutoEquipShovelToggle",
                Default = true,
                Callback = function(Value) _G.AutoEquipShovel = Value end,
            })
            WalkFarmSection:Dropdown({
                Name = "สิ่งที่จะฟาร์ม",
                Items = {"ขุดหีบ", "ตัดไม้", "ขุดหิน", "ล่าสัตว์", "ทั้งหมด"},
                Flag = "FarmTargetDropdown",
                Default = "ขุดหีบ",
                Multi = false,
                Callback = function(Value) _G.FarmTarget = Value end,
            })
            WalkFarmSection:Dropdown({
                Name = "สัตว์ที่จะล่า",
                Items = {"หมูป่า", "กวาง", "กระต่าย", "หมาป่า", "ไก่", "สัตว์ทั้งหมด"},
                Flag = "FarmAnimalsDropdown",
                Default = {"หมูป่า"},
                Multi = true,
                Callback = function(Value) _G.FarmAnimals = Value end,
            })
            WalkFarmSection:Dropdown({
                Name = "ล่าสัตว์ด้วย",
                Items = {"ปืน", "ดาบ", "ขวาน", "มีด", "ธนู", "ทั้งหมด"},
                Flag = "HuntWeaponDropdown",
                Default = {"ปืน"},
                Multi = true,
                Callback = function(Value)
                    _G.HuntWeapons = Value
                    if type(Value) == "table" and #Value > 0 then _G.HuntWeapon = Value[1] end
                end,
            })
            WalkFarmSection:Dropdown({
                Name = "ฟามไม้ด้วย",
                Items = {"ขวาน", "มีด", "อัตโนมัติ"},
                Flag = "WoodToolDropdown",
                Default = "ขวาน",
                Multi = false,
                Callback = function(Value) _G.WoodToolMode = Value end,
            })
            WalkFarmSection:Dropdown({
                Name = "ฟามหินด้วย",
                Items = {"พิกแอกซ์", "อัตโนมัติ"},
                Flag = "StoneToolDropdown",
                Default = "พิกแอกซ์",
                Multi = false,
                Callback = function(Value) _G.StoneToolMode = Value end,
            })
            WalkFarmSection:Slider({
                Name = "ระยะยิงสัตว์",
                Flag = "AnimalShootRangeSlider",
                Min = 10, Max = 300, Default = 40, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.AnimalShootRange = Value end,
            })
            WalkFarmSection:Toggle({
                Name = "สลับงานกัน",
                Flag = "AlternateFarmTasksToggle",
                Default = false,
                Callback = function(Value) _G.AlternateFarmTasks = Value end,
            })
            WalkFarmSection:Slider({
                Name = "จำนวนครั้งที่ฟันต่อต้น/ก้อน",
                Flag = "HitsPerNodeSlider",
                Min = 1, Max = 50, Default = 15, Suffix = "", Decimals = 1,
                Callback = function(Value) _G.HitsPerNode = Value end,
            })
            WalkFarmSection:Slider({
                Name = "ระยะหาเป้า",
                Flag = "FarmSearchRadiusSlider",
                Min = 50, Max = 2000, Default = 643, Suffix = " สตัด", Decimals = 10,
                Callback = function(Value) _G.FarmSearchRadius = Value end,
            })
            WalkFarmSection:Toggle({
                Name = "ตีไม้/หินอัตโนมัติเมื่ออยู่ใกล้",
                Flag = "AutoHitNodesToggle",
                Default = false,
                Callback = function(Value) _G.AutoHitNodes = Value end,
            })
            WalkFarmSection:Slider({
                Name = "ระยะตีไม้/หิน",
                Flag = "AutoHitRangeSlider",
                Min = 4, Max = 60, Default = 10, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.AutoHitRange = Value end,
            })
        end

        local BossFarmSection = FarmPage:Section({Name = "ฟามบอสออโต้ (Auto Boss Farm)", Side = 1}) do
            BossFarmSection:Toggle({
                Name = "ฟามบอสออโต้",
                Flag = "AutoBossFarmToggle",
                Default = false,
                Callback = function(Value) _G.AutoBossFarm = Value end,
            })
            BossFarmSection:Slider({
                Name = "ระยะห่างจากเปรต",
                Flag = "BossKeepDistSlider",
                Min = 15, Max = 200, Default = 45, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.BossKeepDist = Value end,
            })
            BossFarmSection:Slider({
                Name = "ความเร็วเดินตอนฟามบอส",
                Flag = "BossKiteSpeedSlider",
                Min = 16, Max = 200, Default = 70, Suffix = "", Decimals = 1,
                Callback = function(Value) _G.BossKiteSpeed = Value end,
            })
            BossFarmSection:Slider({
                Name = "รัศมีวนรอบฐาน (เปรต)",
                Flag = "BossOrbitRadiusSlider",
                Min = 20, Max = 400, Default = 80, Suffix = " สตัด", Decimals = 5,
                Callback = function(Value) _G.BossOrbitRadius = Value end,
            })
            BossFarmSection:Label("เสือสมิง: ใช้อาวุธตาม 'อาวุธที่ใช้สกิล' ในหน้า PASSS888")
        end

        local FarmMoveSection = FarmPage:Section({Name = "การเดิน", Side = 2}) do
            FarmMoveSection:Toggle({
                Name = "วิ่งเมื่อทางยังไกล",
                Flag = "SprintWhenFarToggle",
                Default = false,
                Callback = function(Value) _G.SprintWhenFar = Value end,
            })
            FarmMoveSection:Toggle({
                Name = "ขยับแบบคนเล่น",
                Flag = "HumanLikeMoveToggle",
                Default = false,
                Callback = function(Value) _G.HumanLikeMove = Value end,
            })
            FarmMoveSection:Toggle({
                Name = "เดินแบบลื่น (ไม่ติด)",
                Flag = "SmoothPathingToggle",
                Default = false,
                Callback = function(Value) _G.SmoothPathing = Value end,
            })
            FarmMoveSection:Toggle({
                Name = "หลุดเองเมื่อติด",
                Flag = "AutoUnstuckToggle",
                Default = false,
                Callback = function(Value) _G.AutoUnstuck = Value end,
            })
        end
    end

    -- [[ 4. COMBAT PAGE ]]
    do
        local GunAuraSection = CombatPage:Section({Name = "ออร่าปืน (Gun Aura)", Side = 1}) do
            GunAuraSection:Toggle({
                Name = "ออร่าปืน",
                Flag = "GunAuraToggle",
                Default = false,
                Callback = function(Value) _G.GunAura = Value end,
            })
            GunAuraSection:Dropdown({
                Name = "เป้าหมาย",
                Items = {"ผี", "บอส", "เสือ", "โจร", "สัตว์"},
                Flag = "GunTargetsDropdown",
                Default = {"ผี", "บอส", "เสือ", "โจร"},
                Multi = true,
                Callback = function(Value) _G.GunAuraTargets = Value end,
            })
            GunAuraSection:Dropdown({
                Name = "สัตว์ที่จะยิง",
                Items = {"หมูป่า", "กวาง", "กระต่าย", "หมาป่า", "ไก่", "สัตว์ทั้งหมด"},
                Flag = "GunAnimalsDropdown",
                Default = {"หมูป่า"},
                Multi = true,
                Callback = function(Value) _G.GunAnimals = Value end,
            })
            GunAuraSection:Dropdown({
                Name = "วิธีเลือกเป้า",
                Items = {"ใกล้ตัวที่สุด", "เลือดน้อยที่สุด", "ใกล้เมาส์ที่สุด"},
                Flag = "GunTargetModeDropdown",
                Default = "ใกล้ตัวที่สุด",
                Multi = false,
                Callback = function(Value) _G.GunTargetMode = Value end,
            })
            GunAuraSection:Toggle({
                Name = "ยิงเฉพาะในวง FOV",
                Flag = "GunOnlyFOVToggle",
                Default = false,
                Callback = function(Value) _G.GunOnlyInFOV = Value end,
            })
            GunAuraSection:Toggle({
                Name = "แสดงวง FOV",
                Flag = "ShowFOVToggle",
                Default = false,
                Callback = function(Value)
                    _G.ShowFOV = Value
                    updateFOVCircle()
                end,
            })
            GunAuraSection:Slider({
                Name = "รัศมีวง FOV",
                Flag = "FOVRadiusSlider",
                Min = 30, Max = 600, Default = 160, Suffix = " px", Decimals = 5,
                Callback = function(Value)
                    _G.FOVRadius = Value
                    updateFOVCircle()
                end,
            })
            GunAuraSection:Toggle({
                Name = "ยิงบอสก่อน",
                Flag = "PrioritizeBossToggle",
                Default = false,
                Callback = function(Value) _G.PrioritizeBoss = Value end,
            })
            GunAuraSection:Slider({
                Name = "ระยะปืน",
                Flag = "GunRangeSlider",
                Min = 50, Max = 2000, Default = 800, Suffix = " stud", Decimals = 10,
                Callback = function(Value) _G.GunRange = Value end,
            })
            GunAuraSection:Toggle({
                Name = "ยิงเฉพาะเป้าที่มองเห็น",
                Flag = "GunVisibleCheckToggle",
                Default = false,
                Callback = function(Value) _G.GunVisibleCheck = Value end,
            })
            GunAuraSection:Toggle({
                Name = "ถือปืนให้อัตโนมัติ",
                Flag = "AutoEquipGunToggle",
                Default = true,
                Callback = function(Value) _G.AutoEquipGun = Value end,
            })
            local AutoGunPickDropdown = GunAuraSection:Dropdown({
                Name = "ปืนที่จะถือ",
                Items = P888H.GunChoices(),
                Flag = "AutoGunPickDropdown",
                Default = "อัตโนมัติ (เก่งสุด)",
                Multi = false,
                Callback = function(Value) _G.AutoGunPick = Value end,
            })
            task.spawn(function()
                local gen = getgenv().__P888_GEN
                local known = {}
                for _, n in ipairs(P888H.GunChoices()) do known[n] = true end
                while Library and getgenv().__P888_GEN == gen do
                    task.wait(2)
                    pcall(function()
                        for _, n in ipairs(P888H.GunChoices()) do
                            if not known[n] then
                                known[n] = true
                                if AutoGunPickDropdown and AutoGunPickDropdown.Add then AutoGunPickDropdown:Add(n) end
                            end
                        end
                    end)
                end
            end)
            GunAuraSection:Toggle({
                Name = "รีโหลดอัตโนมัติ",
                Flag = "AutoReloadToggle",
                Default = true,
                Callback = function(Value) _G.AutoReload = Value end,
            })
            GunAuraSection:Toggle({
                Name = "รีโหลดโกง (เร็วสุด)",
                Flag = "GunFastReloadToggle",
                Default = false,
                Callback = function(Value) _G.GunFastReload = Value end,
            })
            GunAuraSection:Toggle({
                Name = "ปิดอนิเมชันตอนยิง",
                Flag = "NoGunAnimToggle",
                Default = false,
                Callback = function(Value) _G.NoGunAnim = Value end,
            })
            GunAuraSection:Toggle({
                Name = "ยิงแบบ Silent (ปิดเสียง)",
                Flag = "SilentGunToggle",
                Default = false,
                Callback = function(Value) _G.SilentGun = Value end,
            })
            GunAuraSection:Toggle({
                Name = "แสดงการยิง",
                Flag = "ShowBulletTracerToggle",
                Default = false,
                Callback = function(Value) _G.ShowBulletTracer = Value end,
            })
            GunAuraSection:Toggle({
                Name = "ล็อกกล้องตามเป้า (ปิด = คุมเมาส์เอง)",
                Flag = "GunCamLockToggle",
                Default = false,
                Callback = function(Value) _G.GunCamLock = Value end,
            })
        end

        local KillAuraSection = CombatPage:Section({Name = "คิลออร่า (Kill Aura)", Side = 2}) do
            KillAuraSection:Toggle({
                Name = "คิลออร่า",
                Flag = "KillAuraToggle",
                Default = false,
                Callback = function(Value) _G.KillAura = Value end,
            })
            KillAuraSection:Dropdown({
                Name = "เป้าหมาย",
                Items = {"ผี", "บอส", "เสือ", "โจร", "สัตว์"},
                Flag = "KillAuraTargetsDropdown",
                Default = {"ผี", "บอส", "เสือ", "โจร", "สัตว์"},
                Multi = true,
                Callback = function(Value) _G.KillAuraTargets = Value end,
            })
            KillAuraSection:Toggle({
                Name = "ถืออาวุธล่าสุดอัตโนมัติ (เมื่อหลุดมือ)",
                Flag = "AutoReequipLastToggle",
                Default = true,
                Callback = function(Value) _G.AutoReequipLast = Value end,
            })
        end

        local DodgeSection = CombatPage:Section({Name = "หลบเสือ", Side = 2}) do
            DodgeSection:Toggle({
                Name = "พุ่งหลบเสือกระโจนอัตโนมัติ",
                Flag = "AutoDodgeTigerToggle",
                Default = false,
                Callback = function(Value) _G.AutoDodgeTiger = Value end,
            })
        end
    end

    -- [[ 5. ESP & VISUALS SUBPAGES ]]
    do
        local ESPSubPage = VisualsPage:SubPage({Name = "ESP", Columns = 2})
        local WorldSubPage = VisualsPage:SubPage({Name = "World & Visuals", Columns = 2})

        local function refreshAllESP()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= lp and p.Character then
                    createHighlight(p)
                end
            end
        end

        local ESPSection = ESPSubPage:Section({Name = "การแสดงผล ESP", Side = 1}) do
            ESPSection:Toggle({
                Name = "ESP ชื่อผู้เล่น",
                Flag = "ESPToggle",
                Default = false,
                Callback = function(Value)
                    _G.ESP = Value
                    refreshAllESP()
                end,
            })
            ESPSection:Toggle({
                Name = "ไฮไลต์ตัว",
                Flag = "ESPHighlightBodyToggle",
                Default = true,
                Callback = function(Value)
                    _G.ESPHighlightBody = Value
                    refreshAllESP()
                end,
            })
            local BoxESPToggle = ESPSection:Toggle({
                Name = "Box ESP (กรอบ)",
                Flag = "BoxESPToggle",
                Default = false,
                Callback = function(Value)
                    _G.BoxESP = Value
                    if not Value then hideAllBoxESP() end
                end,
            })
            BoxESPToggle:Colorpicker({
                Name = "Box ESP Color",
                Flag = "BoxESPColor",
                Default = _G.BoxESPColor,
                Callback = function(Value) _G.BoxESPColor = Value end,
            })

            local GlowESPToggle = ESPSection:Toggle({
                Name = "Body Glow (ตัวมีแสง)",
                Flag = "GlowESPToggle",
                Default = false,
                Callback = function(Value)
                    _G.GlowESP = Value
                    refreshAllESP()
                end,
            })
            GlowESPToggle:Colorpicker({
                Name = "Glow ESP Color",
                Flag = "GlowESPColor",
                Default = _G.GlowESPColor,
                Callback = function(Value)
                    _G.GlowESPColor = Value
                    refreshAllESP()
                end,
            })
            ESPSection:Slider({
                Name = "Glow Intensity",
                Flag = "GlowIntensitySlider",
                Min = 0.1, Max = 1.0, Default = 0.65, Suffix = "", Decimals = 0.05,
                Callback = function(Value)
                    _G.GlowESPTransparency = 1 - Value
                    refreshAllESP()
                end,
            })

            local FriendESPToggle = ESPSection:Toggle({
                Name = "Friend Only (เพื่อน)",
                Flag = "FriendOnlyESPToggle",
                Default = false,
                Callback = function(Value)
                    _G.FriendESPOnly = Value
                    refreshAllESP()
                end,
            })
            FriendESPToggle:Colorpicker({
                Name = "Friend Color",
                Flag = "FriendESPColor",
                Default = _G.FriendESPColor,
                Callback = function(Value)
                    _G.FriendESPColor = Value
                    refreshAllESP()
                end,
            })

            ESPSection:Toggle({
                Name = "แสดงระยะ",
                Flag = "ESPShowDistanceToggle",
                Default = true,
                Callback = function(Value)
                    _G.ESPShowDistance = Value
                    refreshAllESP()
                end,
            })
            ESPSection:Toggle({
                Name = "แสดงเลือด",
                Flag = "ESPShowHPToggle",
                Default = true,
                Callback = function(Value)
                    _G.ESPShowHP = Value
                    refreshAllESP()
                end,
            })
            ESPSection:Toggle({
                Name = "แสดงทั่วแมพ (ไม่จำกัดระยะ)",
                Flag = "ESPUnlimitedRangeToggle",
                Default = true,
                Callback = function(Value)
                    _G.ESPUnlimitedRange = Value
                    refreshAllESP()
                end,
            })
            ESPSection:Slider({
                Name = "ระยะไกลสุด",
                Flag = "ESPMaxDistanceSlider",
                Min = 50, Max = 3000, Default = 1000, Suffix = " stud", Decimals = 50,
                Callback = function(Value)
                    _G.ESPMaxDistance = Value
                    refreshAllESP()
                end,
            })
            ESPSection:Toggle({
                Name = "Item ESP (Under Feet)",
                Flag = "ItemESPToggle",
                Default = false,
                Callback = function(Value)
                    _G.ItemESP = Value
                    if not Value then
                        for _, p in pairs(Players:GetPlayers()) do
                            if p.Character and p.Character:FindFirstChild("ItemESP_Tag") then
                                p.Character.ItemESP_Tag.Enabled = false
                            end
                        end
                    else
                        refreshAllESP()
                    end
                end,
            })
        end

        local AlertESPSection = ESPSubPage:Section({Name = "แจ้งเตือน (Alerts)", Side = 1}) do
            AlertESPSection:Toggle({
                Name = "แถบเตือนเสือกลางจอ",
                Flag = "TigerCenterWarningToggle",
                Default = false,
                Callback = function(Value)
                    _G.TigerCenterWarning = Value
                    if not Value then tigerAlertLabel.Visible = false end
                end,
            })
            AlertESPSection:Slider({
                Name = "เตือนเมื่อเสือเข้าใกล้กว่า",
                Flag = "TigerWarningDistSlider",
                Min = 30, Max = 500, Default = 160, Suffix = " สตัด", Decimals = 10,
                Callback = function(Value) _G.TigerWarningDistance = Value end,
            })
            AlertESPSection:Toggle({
                Name = "แจ้งเตือนเมื่อพระโผล่",
                Flag = "NotifyMonkSpawnToggle",
                Default = false,
                Callback = function(Value) _G.NotifyMonkSpawn = Value end,
            })
            AlertESPSection:Toggle({
                Name = "แจ้งเตือนเมื่อสมศรีโผล่",
                Flag = "NotifySomsriSpawnToggle",
                Default = false,
                Callback = function(Value) _G.NotifySomsriSpawn = Value end,
            })
        end

        local EntityESPSection = ESPSubPage:Section({Name = "แสดงในแมพ (Entities)", Side = 2}) do
            EntityESPSection:Toggle({
                Name = "ผู้เล่น",
                Flag = "ESPPlayersToggle",
                Default = false,
                Callback = function(Value)
                    _G.ESPPlayers = Value
                    refreshAllESP()
                end,
            })
            EntityESPSection:Toggle({
                Name = "ผี",
                Flag = "ESPGhostToggle",
                Default = false,
                Callback = function(Value) _G.ESPGhost = Value end,
            })
            EntityESPSection:Toggle({
                Name = "บอส (กระหัง/กระสือ/เปรต/เสือสมิง/Ghoul/นาเดีย)",
                Flag = "ESPBossToggle",
                Default = false,
                Callback = function(Value) _G.ESPBoss = Value end,
            })
            EntityESPSection:Toggle({
                Name = "เสือ",
                Flag = "ESPTigerToggle",
                Default = false,
                Callback = function(Value) _G.ESPTiger = Value end,
            })
            EntityESPSection:Toggle({
                Name = "โจร",
                Flag = "ESPBanditToggle",
                Default = false,
                Callback = function(Value) _G.ESPBandit = Value end,
            })
            EntityESPSection:Toggle({
                Name = "พระ (สอนอาคม)",
                Flag = "ESPMonkToggle",
                Default = false,
                Callback = function(Value) _G.ESPMonk = Value end,
            })
            EntityESPSection:Toggle({
                Name = "สมศรี (Somsri)",
                Flag = "ESPSomsriToggle",
                Default = false,
                Callback = function(Value) _G.ESPSomsri = Value end,
            })
            EntityESPSection:Toggle({
                Name = "พ่อค้าเร่ (Jayry)",
                Flag = "ESPJayryToggle",
                Default = false,
                Callback = function(Value) _G.ESPJayry = Value end,
            })
            EntityESPSection:Toggle({
                Name = "สัตว์",
                Flag = "ESPAnimalsToggle",
                Default = false,
                Callback = function(Value) _G.ESPAnimals = Value end,
            })
            EntityESPSection:Dropdown({
                Name = "ชนิดสัตว์ที่แสดง",
                Items = {"ทั้งหมด", "หมูป่า", "กวาง", "กระต่าย", "หมาป่า", "ไก่"},
                Flag = "ESPAnimalTypesDropdown",
                Default = {"ทั้งหมด"},
                Multi = true,
                Callback = function(Value) _G.ESPAnimalTypes = Value end,
            })
            EntityESPSection:Toggle({
                Name = "หีบฝังดิน",
                Flag = "ESPBuriedChestToggle",
                Default = false,
                Callback = function(Value) _G.ESPBuriedChest = Value end,
            })
            EntityESPSection:Toggle({
                Name = "ฐาน (บ้านต้นไม้)",
                Flag = "ESPBaseTreehouseToggle",
                Default = false,
                Callback = function(Value) _G.ESPBaseTreehouse = Value end,
            })
            EntityESPSection:Toggle({
                Name = "จุดเกิด (Spirit Shrine)",
                Flag = "ESPShrineToggle",
                Default = false,
                Callback = function(Value) _G.ESPShrine = Value end,
            })
        end

        local WorldSection = WorldSubPage:Section({Name = "World & Vision", Side = 1}) do
            NightVisionToggleWorld = WorldSection:Toggle({
                Name = "Night Vision",
                Flag = "NightVisionToggle",
                Default = false,
                Callback = function(Value)
                    if _G.NightVision ~= Value then
                        syncNightVision(Value)
                    end
                end,
            })
            NightVisionToggleWorld:Keybind({
                Flag = "NightVisionKeybind",
                Default = Enum.KeyCode.Unknown,
                Callback = function()
                    syncNightVision(not _G.NightVision)
                end,
            })

            WorldSection:Slider({
                Name = "NV Brightness (%)",
                Flag = "NightVisionBrightnessSlider",
                Min = 10, Max = 100, Default = 60, Suffix = "%", Decimals = 5,
                Callback = function(Value)
                    _G.NightVisionBrightness = Value
                    if _G.NightVision then applyLightingOverrides() end
                end,
            })

            NoFogToggleWorld = WorldSection:Toggle({
                Name = "Remove Fog",
                Flag = "NoFogToggle",
                Default = false,
                Callback = function(Value)
                    if _G.NoFog ~= Value then
                        syncNoFog(Value)
                    end
                end,
            })
            NoFogToggleWorld:Keybind({
                Flag = "NoFogKeybind",
                Default = Enum.KeyCode.Unknown,
                Callback = function()
                    syncNoFog(not _G.NoFog)
                end,
            })

            local MapTransparencyToggle = WorldSection:Toggle({
                Name = "Map X-Ray (โปร่งใส)",
                Flag = "MapTransparencyToggle",
                Default = false,
                Callback = function(Value)
                    _G.MapTransparency = Value
                    applyMapTransparency(Value)
                end,
            })
            MapTransparencyToggle:Keybind({
                Flag = "MapTransparencyKeybind",
                Default = Enum.KeyCode.Unknown,
                Callback = function()
                    MapTransparencyToggle:Set(not _G.MapTransparency)
                end,
            })

            WorldSection:Slider({
                Name = "X-Ray Transparency",
                Flag = "MapTransparencySlider",
                Min = 0.1, Max = 0.9, Default = 0.5, Suffix = "", Decimals = 0.05,
                Callback = function(Value)
                    _G.MapTransparencyValue = Value
                    refreshMapTransparencyValue()
                end,
            })
        end

        local CamSection = WorldSubPage:Section({Name = "กล้อง & มุมมอง", Side = 2}) do
            local NoShakeToggle = CamSection:Toggle({
                Name = "กันสั่นจอ",
                Flag = "NoCamShakeToggle",
                Default = false,
                Callback = function(Value)
                    _G.NoCamShake = Value
                    if Value and P888X and P888X.installSpy then
                        pcall(P888X.installSpy)
                    end
                end,
            })
            NoShakeToggle:Keybind({
                Flag = "NoCamShakeKeybind",
                Default = Enum.KeyCode.Unknown,
                Callback = function()
                    local v = not _G.NoCamShake
                    _G.NoCamShake = v
                    pcall(function() Library:SetFlag("NoCamShakeToggle", v) end)
                end,
            })
            CamSection:Toggle({
                Name = "ขยายมุมมอง (FOV)",
                Flag = "WideFOVToggle",
                Default = false,
                Callback = function(Value)
                    _G.WideFOV = Value
                end,
            })
            CamSection:Slider({
                Name = "ความกว้างมุมมอง (FOV)",
                Flag = "WideFOVSlider",
                Min = 70, Max = 120, Default = 90, Suffix = "°", Decimals = 1,
                Callback = function(Value)
                    _G.WideFOVValue = Value
                end,
            })
            local LockZoomToggle = CamSection:Toggle({
                Name = "ล็อกระยะมอง (กันซูม)",
                Flag = "LockZoomToggle",
                Default = false,
                Callback = function(Value)
                    _G.LockZoom = Value
                    _G._p888ZoomBase = nil
                    _G._p888ZoomRoot = nil
                end,
            })
            LockZoomToggle:Keybind({
                Flag = "LockZoomKeybind",
                Default = Enum.KeyCode.Unknown,
                Callback = function()
                    local v = not _G.LockZoom
                    _G.LockZoom = v
                    _G._p888ZoomBase = nil
                    _G._p888ZoomRoot = nil
                    pcall(function() Library:SetFlag("LockZoomToggle", v) end)
                end,
            })
        end
    end

    -- [[ 6. MISC PAGE ]]
    do
        local GfxSection = MiscPage:Section({Name = "กราฟิก & FPS", Side = 1}) do
            NoFogToggleMisc = GfxSection:Toggle({
                Name = "ลบหมอก",
                Flag = "MiscNoFogToggle",
                Default = false,
                Callback = function(Value)
                    if _G.NoFog ~= Value then
                        syncNoFog(Value)
                    end
                end,
            })
            GfxSection:Toggle({
                Name = "ความสว่าง",
                Flag = "WorldBrightnessToggle",
                Default = false,
                Callback = function(Value)
                    _G.WorldBrightness = Value
                    applyLightingOverrides()
                end,
            })
            GfxSection:Slider({
                Name = "ระดับความสว่าง",
                Flag = "WorldBrightnessSlider",
                Min = 0.5, Max = 5.0, Default = 1.0, Suffix = "", Decimals = 0.1,
                Callback = function(Value)
                    _G.WorldBrightnessValue = Value
                    if _G.WorldBrightness then applyLightingOverrides() end
                end,
            })
            GfxSection:Toggle({
                Name = "ภาพต่ำ (Low Graphics)",
                Flag = "LowGraphicsToggle",
                Default = false,
                Callback = function(Value)
                    _G.LowGraphics = Value
                    applyLowGraphics(Value)
                end,
            })
            GfxSection:Button():Add("สแกน Remotes & Entities (Debug)", scanMapAndRemotes)
        end

        local CodesSection = MiscPage:Section({Name = "โค้ด (Codes)", Side = 2}) do
            CodesSection:Textbox({
                Name = "กรอกโค้ด",
                Default = "",
                Flag = "CustomCodeTextbox",
                Placeholder = "ใส่โค้ดที่นี่...",
                Callback = function(Value) _G.CustomCodeInput = Value end,
            })
            CodesSection:Button():Add("ใส่โค้ด", function()
                redeemCodeAttempt(_G.CustomCodeInput)
            end)
            CodesSection:Toggle({
                Name = "ใส่โค้ดอัตโนมัติ",
                Flag = "AutoRedeemCodesToggle",
                Default = false,
                Callback = function(Value) _G.AutoRedeemCodes = Value end,
            })
        end

        local LobbySection = MiscPage:Section({Name = "ล็อบบี้ (Auto Lobby)", Side = 2}) do
            local function startLobbyNow()
                local rs = game:GetService("ReplicatedStorage")
                local remotes = rs:FindFirstChild("Remotes")
                local qr = remotes and remotes:FindFirstChild("QueueRemote")
                if not qr then
                    safeNotify("ล็อบบี้", "ไม่พบ QueueRemote (ต้องอยู่หน้าล็อบบี้)", 3)
                    return
                end
                local char = lp.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local partyPos = nil
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("TextLabel") and matchesAnyKeyword(obj.Text, {"ปาร์ตี้", "สร้างปาร์ตี้", "party"}) then
                            local p = obj:FindFirstAncestorWhichIsA("BasePart") or obj:FindFirstAncestorOfClass("Model")
                            partyPos = getModelPivotPos(p)
                            if partyPos then break end
                        end
                    end
                    if not partyPos then
                        for _, obj in ipairs(workspace:GetDescendants()) do
                            if obj:IsA("BasePart") and matchesAnyKeyword(obj.Name, {"party", "queue", "pad", "zone", "ปาร์ตี้"}) then
                                partyPos = obj.Position
                                break
                            end
                        end
                    end
                    if partyPos and (root.Position - partyPos).Magnitude > 4 then
                        root.CFrame = CFrame.new(partyPos + Vector3.new(0, 3, 0))
                        task.wait(0.9)
                    end
                end
                task.wait(0.5)
                local chosenMode = _G.LobbyMode or "EASY"
                pcall(function() qr:FireServer("SetMode", chosenMode) end)
                task.wait(0.35)
                pcall(function() qr:FireServer("SetMode", chosenMode) end)
                task.wait(0.25)
                pcall(function() qr:FireServer("Play") end)
            end

            LobbySection:Toggle({
                Name = "เข้าปาร์ตี้ & กดเล่นอัตโนมัติ",
                Flag = "AutoLobbyToggle",
                Default = false,
                Callback = function(Value)
                    _G.AutoLobby = Value
                    if Value and not _G._IsLoadingConfig then
                        task.spawn(startLobbyNow)
                    end
                end,
            })
            LobbySection:Dropdown({
                Name = "เลือกโหมด",
                Items = {"EASY", "NORMAL", "HARD", "NIGHTMARE"},
                Flag = "LobbyModeDropdown",
                Default = "EASY",
                Multi = false,
                Callback = function(Value)
                    _G.LobbyMode = Value
                    local rs = game:GetService("ReplicatedStorage")
                    local qr = rs:FindFirstChild("Remotes") and rs.Remotes:FindFirstChild("QueueRemote")
                    if qr then
                        pcall(function() qr:FireServer("SetMode", Value) end)
                    end
                end,
            })
            LobbySection:Button():Add("เริ่มเกมทันที", function()
                task.spawn(startLobbyNow)
            end)
        end
    end

    do -- Movement Subpages

         do -- Main Subpage
            local FlightSection = MiscPage:Section({Name = "Flight & Speed", Side = 1}) do
                local FlyToggle = FlightSection:Toggle({
                    Name = "Fly",
                    Flag = "FlyToggle",
                    Default = false,
                    Callback = function(Value) _G.Fly = Value end,
                })
                FlyToggle:Keybind({
                    Flag = "FlyKeybind",
                    Default = Enum.KeyCode.Unknown,
                    Callback = function()
                        _G.Fly = not _G.Fly
                        Library:SetFlag("FlyToggle", _G.Fly)
                    end,
                })

                FlightSection:Slider({
                    Name = "Fly Speed",
                    Flag = "FlySpeedSlider",
                    Min = 1, Max = 100, Default = 100, Suffix = "", Decimals = 1,
                    Callback = function(Value) _G.FlySpeed = Value end,
                })

                local SpeedToggle = FlightSection:Toggle({
                    Name = "Speed",
                    Flag = "SpeedToggle",
                    Default = false,
                    Callback = function(Value) _G.Speed = Value end,
                })
                SpeedToggle:Keybind({
                    Flag = "SpeedKeybind",
                    Default = Enum.KeyCode.Unknown,
                    Callback = function()
                        _G.Speed = not _G.Speed
                        Library:SetFlag("SpeedToggle", _G.Speed)
                    end,
                })

                FlightSection:Slider({
                    Name = "Speed Power",
                    Flag = "SpeedPowerSlider",
                    Min = 1, Max = 100, Default = 100, Suffix = "", Decimals = 1,
                    Callback = function(Value) _G.tpDistance = Value end,
                })
               
               local GeppoToggle = FlightSection:Toggle({
                    Name = "Geppo (Air Walk)",
                    Flag = "GeppoToggle",
                    Default = false,
                    Callback = function(Value) 
                        ToggleGeppo(Value)
                        if Value == true then
                            _G.WalkFling = false
                        end
                    end,
                })

                GeppoToggle:Keybind({
                    Name = "Geppo Keybind",
                    Flag = "GeppoKeybind",
                    Default = Enum.KeyCode.Unknown,
                         Callback = function()
                        _G.Gappo = not _G.Gappo
                        Library:SetFlag("GeppoToggle", _G.Gappo)
                    end,
                    
                })
            end


            local FSSection = MiscPage:Section({Name = "Anti-Vcban", Side = 2}) do
                -- ปิดปุ่มนี้แล้ว: เดิมโหลดโค้ดจาก GitHub ด้วย loadstring (เสี่ยงโดนแบน)
                local ScriptButton = FSSection:Button()
                ScriptButton:Add("VcBypass (ปิดใช้งาน)", function()
                    safeNotify("PASSS888", "ปุ่มนี้ถูกปิดใช้งานแล้ว: ไม่โหลดโค้ดจากอินเทอร์เน็ต", 4)
                end)
            end

            local MiscMoveSection = MiscPage:Section({Name = "Misc Movement", Side = 2}) do
                local NoclipToggle = MiscMoveSection:Toggle({
                    Name = "Noclip",
                    Flag = "NoclipToggle",
                    Default = false,
                    Callback = function(Value) _G.Noclip = Value end,
                })
                NoclipToggle:Keybind({
                    Flag = "NoclipKeybind",
                    Default = Enum.KeyCode.Unknown,
                    Callback = function()
                        _G.Noclip = not _G.Noclip
                        Library:SetFlag("NoclipToggle", _G.Noclip)
                    end,
                })

                local WalkFlingToggle = MiscMoveSection:Toggle({
                    Name = "WalkFling ",
                    Flag = "WalkFlingToggle",
                    Default = false,
                    Callback = function(Value) _G.WalkFling = Value end,
                })
                WalkFlingToggle:Keybind({
                    Flag = "WalkFlingKeybind",
                    Default = Enum.KeyCode.Unknown,
                    Callback = function()
                        _G.WalkFling = not _G.WalkFling
                        Library:SetFlag("WalkFlingToggle", _G.WalkFling)
                    end,
                })

                MiscMoveSection:Toggle({
                    Name = "ปิดการแจ้งเตือน (Bypass Popup)",
                    Flag = "BypassPopupToggle",
                    Default = false,
                    Callback = function(Value)
                        _G.BypassPopup = Value
                        if Value then
                            for _, desc in pairs(PlayerGui:GetDescendants()) do
                                CheckAndDestroyText(desc)
                            end
                        end
                    end,
                })
            end
        end
    


        do 
         local EmoteSection = MiscPage:Section({Name = "Emotes", Side = 1}) do
            -- ปิดปุ่มนี้แล้ว: เดิมโหลดโค้ดจาก GitHub ด้วย loadstring (เสี่ยงโดนแบน)
            local ScriptButton = EmoteSection:Button()
            ScriptButton:Add("Emote GUI (ปิดใช้งาน)", function()
                safeNotify("PASSS888", "ปุ่มนี้ถูกปิดใช้งานแล้ว: ไม่โหลดโค้ดจากอินเทอร์เน็ต", 4)
            end)
        end
        end
        

        do   -- Animations Subpage
            local FlyAnimSection = MiscPage:Section({Name = "Fly Animation", Side = 1}) do
                FlyAnimSection:Toggle({
                    Name = "Enable Fly Animation",
                    Flag = "FlyAnimEnabled",
                    Default = false,
                    Callback = function(Value)
                        _G.FlyAnimEnabled = Value
                        if not Value and currentFlyTrack then
                            currentFlyTrack:Stop()
                            currentFlyTrack = nil
                            currentAnimId = nil
                        end
                    end,
                })
                FlyAnimSection:Dropdown({
                    Name = "Select Fly Animation",
                    Items = {"Flying Helicopter", "ท่าบิน", "Bug", "Tornado", "I can FLY!! 🐦", "Race Car", "Endless Aura Floating", "Monster", "Worm Floating Endless", "Aim and shoot!   >:( "},
                    Flag = "FlyAnimDropdown",
                    Default = "Flying Helicopter",
                    Multi = false,
                    Callback = function(Value)
                        _G.SelectedFlyAnim = Value
                        if currentFlyTrack then
                            currentFlyTrack:Stop()
                            currentFlyTrack = nil
                            currentAnimId = nil
                        end
                    end,
                })
            end
        end
    end

    -- Expose live label updater for Home loop
    _G._UpdateHomeLabels = function(fps)
        local elapsed = math.floor(os.clock() - scriptStartTime)
        local h, m, s = math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), elapsed % 60
        if HomePlaytimeLabel then
            HomePlaytimeLabel:SetText(string.format("เวลาเล่น: %02d:%02d:%02d", h, m, s))
        end
        if HomePlayersLabel then
            HomePlayersLabel:SetText(string.format("ผู้เล่น: %d / %d", #Players:GetPlayers(), Players.MaxPlayers))
        end
        local pingMs = 0
        pcall(function()
            pingMs = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        if HomePerfLabel then
            HomePerfLabel:SetText(string.format("FPS: %d | Ping: %d ms", math.floor(fps or 60), pingMs))
        end
        local up = math.floor(workspace.DistributedGameTime)
        if HomeUptimeLabel then
            HomeUptimeLabel:SetText(string.format("Uptime: %dm %ds", math.floor(up / 60), up % 60))
        end
        if HomeRoundLabel then
            local clock = Lighting.ClockTime
            local phase = (clock >= 6 and clock < 18) and "กลางวัน" or "กลางคืน"
            HomeRoundLabel:SetText(string.format("เวลาในแมพ: %s (%.1f)", phase, clock))
        end
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if HomeHealthLabel and hum then
            HomeHealthLabel:SetText(string.format("❤️ เลือด: %d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth)))
        end
        if HomeSanityLabel then
            local san = lp:GetAttribute("Sanity") or getStatValue({"sanity", "สติ"})
            local hun = lp:GetAttribute("Hunger") or getStatValue({"hunger", "หิว"})
            HomeSanityLabel:SetText("🧠 สติ: " .. (san and math.floor(san) or "--") .. " | 🍖 หิว: " .. (hun and math.floor(hun) or "--"))
        end
        if HomeStatsLabel then
            local dayVal = lp:GetAttribute("SurvivedDays") or getStatValue({"day", "วัน"})
            local coinVal = lp:GetAttribute("GhoulCoins") or getStatValue({"coin", "เหรียญ", "money", "gold"})
            local orbVal = lp:GetAttribute("SoulOrbs") or 0
            HomeStatsLabel:SetText("📅 วัน: " .. (dayVal or "--") .. " | 🪙 เหรียญ: " .. (coinVal or 0) .. " | 🔮 ลูกแก้ว: " .. orbVal)
        end
    end

    _G._UpdateAdminLabel = function(text)
        if AdminStatusLabel then
            AdminStatusLabel:SetText(text)
        end
    end

    task.spawn(function()
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if HomeMapLabel then
            HomeMapLabel:SetText("แมพ: " .. ((ok and info and info.Name) or tostring(game.PlaceId)))
        end
    end)

    do -- Player Tools Page
        local TargetSection = SurvivalPage:Section({Name = "Target & Selection", Side = 1}) do
            local PlayerDropdown = TargetSection:Dropdown({
                Name = "Select Nearby Player",
                Items = {"Refresh List..."},
                Flag = "TargetPlayerDropdown",
                Default = "Refresh List...",
                Multi = false,
                Callback = function(Value)
                    for _, p in pairs(Players:GetPlayers()) do
                        if Value:find(p.Name) or Value:find(p.DisplayName) then
                            _G.TargetPlayer = p
                            break
                        end
                    end
                end,
            })

            local RefreshBtn = TargetSection:Button()
            RefreshBtn:Add("Refresh Players", function()
                local nearby = getNearbyPlayers()
                local optionsList = {}
                for _, item in ipairs(nearby) do
                    local p = item.Player
                    local distStr = math.floor(item.Distance) .. " studs"
                    table.insert(optionsList, p.DisplayName .. " (@" .. p.Name .. ") [" .. distStr .. "]")
                end
                if #optionsList == 0 then optionsList = {"No Players Nearby"} end
                PlayerDropdown:Refresh(optionsList, true)
            end)
        end

        local CarrySection = SurvivalPage:Section({Name = "Carry / Ride System", Side = 2}) do
            CarrySection:Toggle({
                Name = "Ride Head (Tween Carry)",
                Flag = "CarryTweenToggle",
                Default = false,
                Callback = function(Value) _G.CarryTween = Value end,
            })
            CarrySection:Slider({Name = "Carry Height Offset", Flag = "CarryHeight", Min = -30, Max = 30, Default = 3.5, Suffix = "Studs", Decimals = 0.5, Callback = function(v) _G.CarryOffsetY = v end})
            CarrySection:Slider({Name = "Carry Side Offset (X)", Flag = "CarryOffsetX", Min = -30, Max = 30, Default = 0, Suffix = "Studs", Decimals = 0.5, Callback = function(v) _G.CarryOffsetX = v end})
            CarrySection:Slider({Name = "Carry Side Offset (Z)", Flag = "CarryOffsetZ", Min = -30, Max = 30, Default = 0, Suffix = "Studs", Decimals = 0.5, Callback = function(v) _G.CarryOffsetZ = v end})
            CarrySection:Slider({Name = "Rotate Angle X (Pitch)", Flag = "CarryRotX", Min = -180, Max = 180, Default = 0, Suffix = "Deg", Decimals = 5, Callback = function(v) _G.CarryRotX = v end})
            CarrySection:Slider({Name = "Rotate Angle Y (Yaw)", Flag = "CarryRotY", Min = -180, Max = 180, Default = 0, Suffix = "Deg", Decimals = 5, Callback = function(v) _G.CarryRotY = v end})
            CarrySection:Slider({Name = "Rotate Angle Z (Roll)", Flag = "CarryRotZ", Min = -180, Max = 180, Default = 0, Suffix = "Deg", Decimals = 5, Callback = function(v) _G.CarryRotZ = v end})
        end

        local ElectronSection = SurvivalPage:Section({Name = "Electron Orbit System", Side = 1}) do
            ElectronSection:Toggle({
                Name = "Enable Electron Mode",
                Flag = "ElectronModeToggle",
                Default = false,
                Callback = function(v)
                    _G.ElectronSpin = v
                    local myChar = lp.Character
                    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
                    if v then
                        if myHum then
                            local animator = myHum:FindFirstChildOfClass("Animator") or myHum
                            animTrack = animator:LoadAnimation(anim)
                            animTrack.Priority = Enum.AnimationPriority.Action4
                            animTrack.Looped = true
                            animTrack:Play()
                        end
                        Camera.CameraType = Enum.CameraType.Scriptable
                    else
                        if animTrack then animTrack:Stop() animTrack = nil end
                        Camera.CameraType = Enum.CameraType.Custom
                        if myHum then Camera.CameraSubject = myHum end
                    end
                end,
            })
            ElectronSection:Slider({Name = "Orbit Radius", Flag = "OrbitRadius", Min = 5, Max = 50, Default = 15, Suffix = "Studs", Decimals = 1, Callback = function(v) _G.OrbitRadius = v end})
            ElectronSection:Slider({Name = "Electron Speed", Flag = "ElectronSpeed", Min = 0.5, Max = 100, Default = 2.0, Suffix = "Speed", Decimals = 0.5, Callback = function(v) _G.ElectronSpeed = v end})
            ElectronSection:Slider({Name = "Jump Orbit Delay", Flag = "JumpDelay", Min = 0.001, Max = 3, Default = 0.5, Suffix = "Sec", Decimals = 0.1, Callback = function(v) _G.JumpDelay = v end})
        end

        local CustomAnimSection = SurvivalPage:Section({Name = "Custom Player Animation", Side = 2}) do
            CustomAnimSection:Toggle({
                Name = "Enable Player Animation",
                Flag = "PlayerAnimToggle",
                Default = false,
                Callback = function(v) 
                    _G.PlayerAnimEnabled = v 
                    if not v and currentPlayerTrack then
                        currentPlayerTrack:Stop()
                        currentPlayerTrack = nil
                        currentPlayerAnimId = nil
                    end
                end,
            })
            CustomAnimSection:Dropdown({
                Name = "Select Animation",
                Items = {"Flying Helicopter", "ท่าบิน", "Fly1", "Bug", "Tornado", "I can FLY!! 🐦", "Race Car", "Endless Aura Floating", "Monster", "Worm Floating Endless", "Aim and shoot!   >:)"},
                Flag = "PlayerAnimDropdown",
                Default = "Flying Helicopter",
                Multi = false,
                Callback = function(Option)
                    _G.SelectedPlayerAnim = Option
                    if currentPlayerTrack then
                        currentPlayerTrack:Stop()
                        currentPlayerTrack = nil
                        currentPlayerAnimId = nil
                    end
                end,
            })
        end
    end

   

  
end

-- [[ UI SCROLL FIX: visible scrollbar + mouse wheel scrolling for all settings columns ]]
(function()
    local function p888ColRoots()
        local roots = {}
        local function addRoot(inst)
            if inst then roots[#roots + 1] = inst end
        end
        addRoot(Library and Library.Holder and Library.Holder.Instance)
        addRoot(Library and Library.UnusedHolder and Library.UnusedHolder.Instance)
        addRoot(Window and Window.Items and Window.Items.Window and Window.Items.Window.Instance)
        return roots
    end

    local function p888ColChainVisible(d)
        local ok, vis = pcall(function()
            local cur = d
            while cur and not cur:IsA("ScreenGui") do
                if cur:IsA("GuiObject") and not cur.Visible then return false end
                cur = cur.Parent
            end
            if cur and cur:IsA("ScreenGui") then return cur.Enabled ~= false end
            return true
        end)
        return ok and vis == true
    end

    -- เก็บทุกคอลัมน์ รวมถึงページที่ซ่อนอยู่ใน UnusedHolder
    local function p888Cols()
        local out, seen = {}, {}
        for _, root in ipairs(p888ColRoots()) do
            local ok, list = pcall(function() return root:GetDescendants() end)
            if ok and list then
                for _, d in ipairs(list) do
                    if d:IsA("ScrollingFrame") and not seen[d] then
                        seen[d] = true
                        out[#out + 1] = d
                    end
                end
            end
        end
        return out
    end

    local function p888FixCol(d)
        if not d or not d:IsA("ScrollingFrame") then return end
        pcall(function()
            d.ScrollingEnabled = true
            d.Active = true
            d.ElasticBehavior = Enum.ElasticBehavior.Never
            if d.ScrollBarThickness < 5 then d.ScrollBarThickness = 6 end
            d.ScrollBarImageColor3 = Color3.fromRGB(140, 220, 255)
            -- padding ล่าง 28px ให้ section สุดท้ายไม่โดนตัด
            local pad = d:FindFirstChild("P888ScrollPad")
            if not pad then
                pad = Instance.new("UIPadding")
                pad.Name = "P888ScrollPad"
                pad.Parent = d
            end
            pad.PaddingBottom = UDim.new(0, 28)
        end)
    end

    local function p888FixCols()
        for _, d in ipairs(p888Cols()) do p888FixCol(d) end
    end

    p888FixCols()
    task.delay(1, p888FixCols)
    task.delay(4, p888FixCols)

    -- คอลัมน์ที่ถูกสร้างทีหลัง (เช่น เปิดหน้าครั้งแรก) แก้อัตโนมัติ
    local watched = {}
    local function p888WatchRoot(root)
        if not root or watched[root] then return end
        watched[root] = true
        P888_Bind(root.DescendantAdded, function(inst)
            if inst:IsA("ScrollingFrame") then
                p888FixCol(inst)
                task.defer(function() p888FixCol(inst) end)
            end
        end)
    end
    for _, root in ipairs(p888ColRoots()) do p888WatchRoot(root) end
    local gen = getgenv().__P888_GEN
    task.spawn(function()
        while task.wait(1) and getgenv().__P888_GEN == gen do
            for _, root in ipairs(p888ColRoots()) do
                if root and not watched[root] then
                    p888WatchRoot(root)
                    for _, d in ipairs(p888Cols()) do p888FixCol(d) end
                end
            end
        end
    end)

    -- ล้อเมาส์: เลื่อนเฉพาะคอลัมน์ที่เมาส์ชี้อยู่ (ค่าล้ออยู่ที่ Position.Z ไม่ใช่ Position.Y)
    P888_Bind(UserInputService.InputChanged, function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        if not (Window and Window.IsOpen) then return end
        local wheel = input.Position.Z
        if not wheel or wheel == 0 then return end
        local mx, my = input.Position.X, input.Position.Y
        if not mx or not my or (mx == 0 and my == 0) then
            local ok, ml = pcall(function() return UserInputService:GetMouseLocation() end)
            if ok and ml then mx, my = ml.X, ml.Y end
        end
        if not mx or not my then return end
        local best, bestArea = nil, nil
        for _, d in ipairs(p888Cols()) do
            if p888ColChainVisible(d) then
                local ok, pos, size = pcall(function() return d.AbsolutePosition, d.AbsoluteSize end)
                if ok and pos and size and size.X > 0 and size.Y > 0
                    and mx >= pos.X and mx <= pos.X + size.X
                    and my >= pos.Y and my <= pos.Y + size.Y then
                    local area = size.X * size.Y
                    if not bestArea or area < bestArea then best, bestArea = d, area end
                end
            end
        end
        if not best then return end
        pcall(function()
            local maxY = math.max(0, best.AbsoluteCanvasSize.Y - best.AbsoluteSize.Y)
            if maxY < 2 then return end
            local dy = -wheel * 90
            local cy = math.clamp(best.CanvasPosition.Y + dy, 0, maxY)
            best.CanvasPosition = Vector2.new(best.CanvasPosition.X, cy)
        end)
    end)
end)()

-- [[ LOOPS RUNSERVICE ]]
do -- Noclip: cache ชิ้นส่วนไว้ รีเฟรชทุก 1 วิ หรือเมื่อเปลี่ยนตัวละคร (ไม่เรียก GetDescendants ทุกเฟรม)
    local noclipParts, noclipChar, noclipAt = {}, nil, 0
    P888_Bind(RunService.Stepped, function()
        if not _G.Noclip then return end
        local ch = lp.Character
        if not ch then return end
        local now = os.clock()
        if ch ~= noclipChar or now - noclipAt > 1 then
            noclipChar, noclipAt = ch, now
            noclipParts = {}
            for _, v in ipairs(ch:GetDescendants()) do
                if v:IsA("BasePart") then noclipParts[#noclipParts + 1] = v end
            end
        end
        for i = 1, #noclipParts do
            local p = noclipParts[i]
            if p.Parent and p.CanCollide then p.CanCollide = false end
        end
    end)
end


local platform = nil

local function createPlatform()
    if platform then platform:Destroy() end
    platform = Instance.new("Part")
    platform.Size = Vector3.new(6, 1, 6)
    platform.Anchored = true
    platform.CanCollide = true
    platform.Transparency = 1
    platform.Material = Enum.Material.SmoothPlastic
    platform.Name = "FlyPlatform"
    platform.Parent = workspace
end

local flyY = nil
P888_Bind(RunService.Heartbeat, function(dt)
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not root or not hum then
        flyY = nil
        return
    end

    if _G.PlayerAnimEnabled and _G.SelectedPlayerAnim and playerAnims[_G.SelectedPlayerAnim] then
        local targetAnimId = playerAnims[_G.SelectedPlayerAnim]
        if not currentPlayerTrack or currentPlayerAnimId ~= targetAnimId then
            if currentPlayerTrack then currentPlayerTrack:Stop() end
            local animObj = Instance.new("Animation")
            animObj.AnimationId = targetAnimId
            local animator = hum:FindFirstChildOfClass("Animator") or hum
            currentPlayerTrack = animator:LoadAnimation(animObj)
            currentPlayerAnimId = targetAnimId
        end
        if currentPlayerTrack then
            currentPlayerTrack.Priority = Enum.AnimationPriority.Action4
            if not currentPlayerTrack.IsPlaying then
                currentPlayerTrack:Play(0.5, 1, 2)
            end
        end
    else
        if currentPlayerTrack then
            currentPlayerTrack:Stop()
            currentPlayerTrack = nil
            currentPlayerAnimId = nil
        end
    end

  if _G.Fly then
    if not platform or not platform.Parent then
        createPlatform()
    end
    platform.CFrame = root.CFrame - Vector3.new(0, 3.5, 0)

    local cam = workspace.CurrentCamera.CFrame
    root.CFrame = CFrame.new(root.Position, root.Position + Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z))

    local dir = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end

    -- ตรวจสอบว่าผู้เล่นกำลังกดปุ่มเดินอยู่หรือไม่
    local isMoving = (dir.Magnitude > 0)

    if isMoving then
        -- ถ้ากำลังเดิน: สั่งให้ Humanoid เดินเพื่อให้ Roblox เล่นแอนิเมชันเดินปกติบนแพลตฟอร์ม
        root.AssemblyLinearVelocity = dir.Unit * 16
        hum:Move(Vector3.new(dir.X, 0, dir.Z), true)

        -- หยุดท่าบินชั่วคราวขณะเดิน
        if currentFlyTrack and currentFlyTrack.IsPlaying then
            currentFlyTrack:Stop()
        end
    else
        -- ถ้าหยุดนิ่ง: ล็อคความเร็วเป็นศูนย์และเล่นแอนิเมชันบิน
        root.AssemblyLinearVelocity = Vector3.zero
        hum:Move(Vector3.zero, true)

        if _G.FlyAnimEnabled and _G.SelectedFlyAnim and flyAnims[_G.SelectedFlyAnim] then
            local targetAnimId = flyAnims[_G.SelectedFlyAnim]
            if not currentFlyTrack or currentAnimId ~= targetAnimId then
                if currentFlyTrack then currentFlyTrack:Stop() end
                local animObj = Instance.new("Animation")
                animObj.AnimationId = targetAnimId
                local animator = hum:FindFirstChildOfClass("Animator") or hum
                currentFlyTrack = animator:LoadAnimation(animObj)
                currentAnimId = targetAnimId
            end
            if currentFlyTrack then
                currentFlyTrack.Priority = Enum.AnimationPriority.Action4
                if not currentFlyTrack.IsPlaying then
                    currentFlyTrack:Play(0.1, 1, 1)
                end
            end
        end
    end

    local moveDir = hum.MoveDirection
    if moveDir.Magnitude > 0 and dir.Magnitude == 0 then
        local forwardDot = moveDir:Dot(cam.LookVector)
        local rightDot = moveDir:Dot(cam.RightVector)
        dir = (cam.LookVector * forwardDot) + (cam.RightVector * rightDot)
    end

    if dir.Magnitude > 0 then 
        local flySpeed = _G.FlySpeed or 50
        root.CFrame = root.CFrame + (dir.Unit * flySpeed * dt) 
    end

    local isMovingVertical = UserInputService:IsKeyDown(Enum.KeyCode.Space) 
        or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
        or (dir.Magnitude > 0 and math.abs(cam.LookVector.Y) > 0.1)

    if not isMovingVertical then
        if flyY == nil then flyY = root.Position.Y end
        root.CFrame = CFrame.new(root.Position.X, flyY, root.Position.Z) * root.CFrame.Rotation
    else
        flyY = root.Position.Y
    end
else
    flyY = nil
    if platform then
        platform:Destroy()
        platform = nil
    end
    if currentFlyTrack then
        currentFlyTrack:Stop()
        currentFlyTrack = nil
        currentAnimId = nil
    end
end
if _G.Speed and hum.MoveDirection.Magnitude > 0 then
    -- นำค่าจาก Slider มาคูณสเกลและคูณ dt
    local speed = (_G.tpDistance or 1) * 1 * dt
    root.CFrame = root.CFrame + (hum.MoveDirection * speed)
end

    if _G.CarryTween and _G.TargetPlayer and _G.TargetPlayer.Character then
        local targetRoot = _G.TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            local offsetCFrame = CFrame.new(_G.CarryOffsetX, _G.CarryOffsetY, _G.CarryOffsetZ)
            local rotationCFrame = CFrame.Angles(
                math.rad(_G.CarryRotX),
                math.rad(_G.CarryRotY),
                math.rad(_G.CarryRotZ)
            )
            local targetCFrame = targetRoot.CFrame * offsetCFrame * rotationCFrame
            root.CFrame = root.CFrame:Lerp(targetCFrame, 1)
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    if _G.ElectronSpin and _G.TargetPlayer and _G.TargetPlayer.Character then
        local targetRoot = _G.TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            currentTime = currentTime + dt
            electronAngle = (electronAngle + dt * _G.ElectronSpeed) % (math.pi * 2)

            if currentTime >= _G.JumpDelay or currentOrbitCFrame == CFrame.new() then
                setNextOrbit(targetRoot)
                currentTime = 0
            end

            local orbitBaseCFrame = CFrame.new(targetRoot.Position) * currentOrbitCFrame.Rotation
            local offset = Vector3.new(math.cos(electronAngle) * _G.OrbitRadius, 0, math.sin(electronAngle) * _G.OrbitRadius)
            local relativeCFrame = CFrame.new(offset, Vector3.new(0, 0, 0))
            
            root.CFrame = orbitBaseCFrame * relativeCFrame
            Camera.CameraType = Enum.CameraType.Custom
            if _G.TargetPlayer.Character:FindFirstChildOfClass("Humanoid") then
                Camera.CameraSubject = _G.TargetPlayer.Character:FindFirstChildOfClass("Humanoid")
            end
        end
    end
end)
 

-- BindToRenderStep at Last priority (eliminates Night Vision flicker + updates Box ESP smoothly)
pcall(function() RunService:UnbindFromRenderStep("AyaVisualsRender") end)
local lastFpsSample = 60
RunService:BindToRenderStep("AyaVisualsRender", Enum.RenderPriority.Last.Value, function(dt)
    if dt and dt > 0 then
        lastFpsSample = 1 / dt
    end
    if _G.NightVision or _G.WorldBrightness then
        applyLightingOverrides()
    end
    if _G.NoFog then
        applyNoFog(true, true)
    end
    updateBoxESP()
end)

-- Survival / Combat / Movement Enhancement Heartbeat
local P888_STUN_ATTR_KW = {"stun", "ragdoll", "rooted", "immobil", "frozen", "freeze", "ensnare", "entangle", "webbed", "trapped", "bound", "knockdown", "paralys", "downed", "fallen", "prone", "tripped", "dazed", "unconscious", "knock", "stagger", "tripuntil", "getup", "get_up"}
local function p888StunAttrSkipped(kl)
    return string.find(kl, "immune", 1, true) or string.find(kl, "resist", 1, true) or string.find(kl, "reduction", 1, true)
        or string.find(kl, "chance", 1, true) or string.find(kl, "block", 1, true) or string.find(kl, "prevent", 1, true)
        or string.find(kl, "perk", 1, true) or string.find(kl, "stat_", 1, true) or string.find(kl, "cooldown", 1, true)
        or string.find(kl, "cd", 1, true) or string.find(kl, "duration", 1, true) or string.find(kl, "power", 1, true)
        or string.find(kl, "force", 1, true) or string.find(kl, "damage", 1, true) or string.find(kl, "slow", 1, true)
        or string.find(kl, "immune", 1, true) or string.find(kl, "buff", 1, true) or string.find(kl, "bonus", 1, true)
end
local function p888ClearStunAttributes(inst, clearKnockback)
    if not inst then return end
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return end
    for k, v in pairs(attrs) do
        local kl = string.lower(tostring(k))
        local hit = matchesAnyKeyword(kl, P888_STUN_ATTR_KW)
        if not hit and clearKnockback and (string.find(kl, "knock", 1, true) or string.find(kl, "stagger", 1, true)) then hit = true end
        if hit and not p888StunAttrSkipped(kl) then
            if type(v) == "boolean" and v == true then
                pcall(function() inst:SetAttribute(k, false) end)
            elseif type(v) == "number" and v > 0 then
                pcall(function() inst:SetAttribute(k, 0) end)
            end
        end
    end
end
local P888_STUN_ANIM_KW = {"ragdoll", "stun", "knock", "downed", "prone", "trip", "fallen", "ล้ม", "สตั้น"}
local function p888ApplyAntiStun(char, hum, root, noKnock)
    if not (char and hum) then return end
    pcall(function()
        for _, st in ipairs({Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.PlatformStanding}) do
            hum:SetStateEnabled(st, false)
        end
        for _, st in ipairs({Enum.HumanoidStateType.GettingUp, Enum.HumanoidStateType.Running, Enum.HumanoidStateType.Jumping, Enum.HumanoidStateType.Landed}) do
            pcall(function() hum:SetStateEnabled(st, true) end)
        end
        if hum.PlatformStand then hum.PlatformStand = false end
        if hum.Sit then hum.Sit = false end
        if hum.AutoRotate == false then hum.AutoRotate = true end
        local st = hum:GetState()
        if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.PlatformStanding then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            -- Stop knockdown / ragdoll animation so the body does not stay lying down.
            local animator = hum:FindFirstChildOfClass("Animator")
            if animator then
                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                    local nm = string.lower(tostring(tr.Name or "")) .. " " .. string.lower(tostring(tr.Animation and tr.Animation.AnimationId or ""))
                    if matchesAnyKeyword(nm, P888_STUN_ANIM_KW) then
                        pcall(function() tr:Stop(0) end)
                    end
                end
            end
        end
        -- Game may ragdoll by disabling joints and adding BallSocketConstraints: undo both.
        local hasRagdollJoint = false
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("Motor6D") and not string.find(d.Name, "Aya", 1, true) then
                if not d.Enabled then hasRagdollJoint = true end
            elseif d:IsA("BallSocketConstraint") and not string.find(d.Name, "Aya", 1, true) then
                hasRagdollJoint = true
            end
        end
        if hasRagdollJoint then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("Motor6D") and not string.find(d.Name, "Aya", 1, true) then
                    if not d.Enabled then pcall(function() d.Enabled = true end) end
                elseif d:IsA("BallSocketConstraint") and not string.find(d.Name, "Aya", 1, true) then
                    pcall(function() d:Destroy() end)
                end
            end
            if root then pcall(function() root.Anchored = false end) end
        end
        local imm = char:GetAttribute("KahukRagdollImmune")
        if type(imm) ~= "number" or imm < os.clock() + 5 then
            char:SetAttribute("KahukRagdollImmune", os.clock() + 100000)
        end
        if lp:GetAttribute("KahukRagdollImmune") == nil then pcall(function() lp:SetAttribute("KahukRagdollImmune", os.clock() + 100000) end) end
        p888ClearStunAttributes(char, noKnock)
        p888ClearStunAttributes(lp, noKnock)
        p888ClearStunAttributes(hum, noKnock)
        if root then p888ClearStunAttributes(root, noKnock) end
        for _, partName in ipairs({"HumanoidRootPart", "Torso", "UpperTorso"}) do
            local p = char:FindFirstChild(partName)
            if p and p:IsA("BasePart") and p.Anchored then pcall(function() p.Anchored = false end) end
        end
        local baseWS = 16
        if _G.AutoFarm then baseWS = tonumber(_G.FarmWalkSpeed) or 16 end
        if _G.Speed and tonumber(_G.WalkSpeed) then baseWS = math.max(baseWS, tonumber(_G.WalkSpeed) or baseWS) end
        if hum.WalkSpeed < 1 then hum.WalkSpeed = baseWS end
        if hum.JumpPower < 1 then hum.JumpPower = 50 end
        if hum.UseJumpPower == false and hum.JumpHeight < 1 then hum.JumpHeight = 7.2 end
    end)
end

-- React the same frame the game sets a ragdoll / platform-stand state.
local p888AntiStunHookedChar = nil
local function p888HookAntiStun(char)
    if not char or p888AntiStunHookedChar == char then return end
    p888AntiStunHookedChar = char
    task.spawn(function()
        local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
        local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
        if not hum then return end
        pcall(function()
            P888_Bind(hum.StateChanged, function(_, newState)
                if not (_G.NoStun or _G.NoKnockback) then return end
                if newState == Enum.HumanoidStateType.Ragdoll or newState == Enum.HumanoidStateType.FallingDown or newState == Enum.HumanoidStateType.PlatformStanding then
                    p888ApplyAntiStun(char, hum, char:FindFirstChild("HumanoidRootPart") or root, _G.NoKnockback == true)
                end
            end)
        end)
        pcall(function()
            P888_Bind(hum:GetPropertyChangedSignal("PlatformStand"), function()
                if hum.PlatformStand and (_G.NoStun or _G.NoKnockback) then
                    hum.PlatformStand = false
                    p888ApplyAntiStun(char, hum, char:FindFirstChild("HumanoidRootPart") or root, _G.NoKnockback == true)
                end
            end)
        end)
        pcall(function()
            P888_Bind(hum:GetPropertyChangedSignal("Sit"), function()
                if hum.Sit and (_G.NoStun or _G.NoKnockback) then hum.Sit = false end
            end)
        end)
    end)
end
p888HookAntiStun(lp.Character)
Library:Connect(lp.CharacterAdded, function(c) task.wait(0.1) p888HookAntiStun(c) end)

local lastCombatTick = 0
local lastReloadFire = 0
local lastSurvivalTick = 0
local lastMinigameTick = 0
local lastHealTick = 0
local lastEatTick = 0
local sprintHeld = false
local infStaActive = false
local infStaOrig = {}
Library:Connect(RunService.Heartbeat, function(dt)
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    if _G.SpeedBoost and hum.MoveDirection.Magnitude > 0 then
        local boostRatio = (_G.SpeedBoostPercent or 10) / 100
        root.CFrame = root.CFrame + (hum.MoveDirection * hum.WalkSpeed * boostRatio * dt)
    end


    if (_G.NoStun or _G.NoKnockback) and hum.Health > 0 then
        p888ApplyAntiStun(char, hum, root, _G.NoKnockback == true)
    end

    if _G.NoKnockback then
        for _, child in ipairs(root:GetChildren()) do
            if child:IsA("BodyVelocity") or child:IsA("LinearVelocity") or child:IsA("BodyForce") or child:IsA("VectorForce") or child:IsA("BodyAngularVelocity") then
                if not string.find(child.Name, "Aya", 1, true) then
                    child:Destroy()
                end
            end
        end
        for _, child in ipairs(hum:GetChildren()) do
            if child:IsA("BodyVelocity") or child:IsA("LinearVelocity") or child:IsA("BodyForce") or child:IsA("VectorForce") then
                if not string.find(child.Name, "Aya", 1, true) then
                    child:Destroy()
                end
            end
        end
    end

    if _G.InfiniteStamina then
        -- Only top up live stamina values on the character.
        -- Never write Stat_* / Perk* attributes (they break stat upgrades).
        pcall(function()
            if char then
                for _, obj in ipairs(char:GetDescendants()) do
                    if (obj:IsA("NumberValue") or obj:IsA("IntValue") or obj:IsA("FloatValue")) and matchesAnyKeyword(obj.Name, {"stamina", "stam", "energy", "breath", "vigour", "endurance", "สแตมิน"}) then
                        local nm = string.lower(obj.Name)
                        if not string.find(nm, "perk", 1, true) and not string.find(nm, "stat_", 1, true) then
                            local mx = obj:GetAttribute("Max")
                            if type(mx) == "number" and mx > obj.Value then obj.Value = mx else obj.Value = 100 end
                        end
                    end
                end
                for k, v in pairs(char:GetAttributes()) do
                    local kl = string.lower(k)
                    if type(v) == "number" and (string.find(kl, "stamina", 1, true) or string.find(kl, "stam", 1, true)
                        or string.find(kl, "energy", 1, true) or string.find(kl, "breath", 1, true)
                        or string.find(kl, "vigour", 1, true) or string.find(kl, "endurance", 1, true))
                        and not string.find(kl, "perk", 1, true) and not string.find(kl, "stat_", 1, true)
                        and not string.find(kl, "max", 1, true) and not string.find(kl, "regen", 1, true)
                        and v < 100 then
                        char:SetAttribute(k, 100)
                    end
                end
            end
        end)
        -- The game has no live "Stamina" value; stamina is server-side from stats/perks.
        -- Reduce drain and boost regen/max so stamina effectively does not drop.
        pcall(function()
            if lp:GetAttribute("PerkStaminaDrainMultiplier") ~= nil then lp:SetAttribute("PerkStaminaDrainMultiplier", 0) end
            if lp:GetAttribute("Stat_StaminaRegen") ~= nil then lp:SetAttribute("Stat_StaminaRegen", 999) end
            if lp:GetAttribute("PerkBonus_StaminaRegen") ~= nil then lp:SetAttribute("PerkBonus_StaminaRegen", 999) end
            if lp:GetAttribute("Stat_MaxStamina") ~= nil then lp:SetAttribute("Stat_MaxStamina", 999) end
            if lp:GetAttribute("PerkBonus_MaxStamina") ~= nil then lp:SetAttribute("PerkBonus_MaxStamina", 999) end
        end)
        -- Also try to stop sprint stamina drain at the character level.
        pcall(function()
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root and root:GetAttribute("CanSprint") ~= nil then root:SetAttribute("CanSprint", false) end
        end)
    end

    if _G.HideLowSanity then
        suppressLowSanityEffects()
    end

    -- Fire lighting QTE: auto-hit while the character is in the fire lighting minigame
    if (_G.AutoMinigame or _G.AutoGrillMeat) and char:GetAttribute("InFireLighting") then
        local nowM = os.clock()
        if nowM - lastMinigameTick >= 0.1 then
            lastMinigameTick = nowM
            local fireEv = game:GetService("ReplicatedStorage"):FindFirstChild("FireLightingEvent")
            if fireEv and fireEv:IsA("RemoteEvent") then
                pcall(function() fireEv:FireServer("Hit") end)
            end
        end
    end

    local now = os.clock()
    if now - lastSurvivalTick >= 0.25 then
        lastSurvivalTick = now

        -- Auto Sprint
        if _G.AutoSprint then
            local shouldSprint = hum.MoveDirection.Magnitude > 0
            if shouldSprint and not sprintHeld then
                sprintHeld = true
                pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game) end)
            elseif not shouldSprint and sprintHeld then
                sprintHeld = false
                pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
            end
        elseif sprintHeld then
            sprintHeld = false
            pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game) end)
        end

        -- Auto Bandage: เปิดกระเป๋า -> กดผ้าพันแผล -> กด "รักษา" (Systems.Items.BandageSelfHeal เป็นตัวสำรอง)
        if _G.AutoBandage and hum.MaxHealth > 0 then
            local hpPct = (hum.Health / hum.MaxHealth) * 100
            if hpPct > 0 and hpPct <= (_G.BandageBelowHP or 30) and now - lastHealTick >= 1.5 then
                lastHealTick = now
                task.spawn(function() pcall(P888H.useNow) end)
            end
        end

        -- Auto Buy Bandage: ซื้อจากพ่อค้าทาง remote โดยไม่ต้องไปใกล้พ่อค้า
        if _G.AutoBuyBandage and now - (P888H.lastBuyTick or 0) >= 2 then
            local bc = P888H.bandageCount()
            if type(bc) == "number" and bc <= (_G.BandageBuyBelow or 5) then
                P888H.lastBuyTick = now
                task.spawn(function()
                    pcall(P888H.buyBandage, _G.BandageBuyQty or 1)
                end)
            end
        end

        -- Auto Eat (Hunger attribute; meat tools flagged by Meat / Cooked / Burnt attributes)
        if _G.AutoEat and now - lastEatTick >= 0.9 then
            local hunger = lp:GetAttribute("Hunger") or getStatValue({"hunger", "food", "หิว"})
            if type(hunger) == "number" and hunger <= (_G.EatBelowHunger or 45) then
                lastEatTick = now
                eatFoodNow()
            end
        end

        -- Prompt based actions: Dig chest / Roast meat / Campfire / Minigame
        if _G.AutoDigChest or _G.AutoStartGrillNearCampfire or _G.AutoGrillMeat or _G.AutoMinigame then
            for _, obj in ipairs(getPromptList()) do
                if obj and obj.Parent and obj.Enabled then
                    local pPos = getPromptPosition(obj)
                    if pPos and (root.Position - pPos).Magnitude <= getPromptRange(obj) + 4 then
                        local pText = (obj.ActionText or "") .. " " .. (obj.ObjectText or "") .. " " .. obj.Parent.Name
                        if _G.AutoDigChest and matchesAnyKeyword(pText, {"chest", "dig", "buried", "treasure", "หีบ", "ขุด"}) then
                            tryFirePrompt(obj)
                        end
                        if (_G.AutoStartGrillNearCampfire or _G.AutoGrillMeat) and matchesAnyKeyword(pText, {"roast", "grill", "campfire", "set up", "roasting", "light the fire", "add wood", "ย่าง", "กองไฟ"}) then
                            if matchesAnyKeyword((obj.ActionText or "") .. " " .. obj.Parent.Name, {"roast"}) and not matchesAnyKeyword(obj.ActionText or "", {"set up"}) then
                                local meat, equipped = findRoastMeatTool()
                                if meat and not equipped then equipToolNow(meat) end
                            end
                            tryFirePrompt(obj)
                        end
                        if _G.AutoMinigame and matchesAnyKeyword(pText, {"minigame", "repair", "craft", "dig", "chest", "roast", "fire"}) then
                            tryFirePrompt(obj)
                        end
                    end
                end
            end
        end

        if _G.AutoReviveFree and hum.Health <= 0 then
            local rs = game:GetService("ReplicatedStorage")
            for _, obj in ipairs(rs:GetDescendants()) do
                if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) and matchesAnyKeyword(obj.Name, {"revive", "respawn", "ฟื้น"}) then
                    pcall(function()
                        if obj:IsA("RemoteEvent") then obj:FireServer("Free") else obj:InvokeServer("Free") end
                    end)
                end
            end
            local pg = lp:FindFirstChild("PlayerGui")
            if pg then
                for _, d in ipairs(pg:GetDescendants()) do
                    if d:IsA("TextButton") and d.Visible then
                        local txt = (d.Text or "") .. " " .. d.Name
                        if matchesAnyKeyword(txt, {"ฟรี", "free"}) and not matchesAnyKeyword(txt, {"robux", "ซื้อ", "buy"}) then
                            pcall(function() d:Activate() end)
                        end
                    end
                end
            end
        end

        -- Auto Dodge Tiger
        if _G.AutoDodgeTiger then
            for obj, data in pairs(scannedEntities) do
                if data.Category == "Tiger" and data.Humanoid and data.Humanoid.Health > 0 then
                    local tPos = getModelPivotPos(obj)
                    if tPos then
                        local diff = root.Position - tPos
                        if diff.Magnitude <= 22 then
                            local lateral = diff.Unit:Cross(Vector3.new(0, 1, 0))
                            root.AssemblyLinearVelocity = (lateral + diff.Unit).Unit * 55 + Vector3.new(0, 14, 0)
                            break
                        end
                    end
                end
            end
        end
    end

    if now - lastCombatTick >= (_G.GunAura and 0.04 or 0.08) then
        lastCombatTick = now
        local combatRemotes = game:GetService("ReplicatedStorage"):FindFirstChild("Systems")
        combatRemotes = combatRemotes and combatRemotes:FindFirstChild("Combat") and combatRemotes.Combat:FindFirstChild("Remotes")

        if _G.KillAura then
            local target = selectBestCombatTarget(_G.KillAuraTargets, 18, "ใกล้ตัวที่สุด", false, false, false, _G.FarmAnimals)
            if target then
                local tRoot = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("RootPart") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
                if tRoot then
                    local hunger = lp:GetAttribute("Hunger") or getStatValue({"hunger", "food", "หิว"})
                    if type(hunger) == "number" and hunger <= (_G.EatBelowHunger or 45) then
                        -- หิว: กินอาหารก่อน แล้วค่อยกลับมาใช้ดาบ
                        pcall(eatFoodNow)
                    else
                        -- ใช้ดาบอัตโนมัติ
                        local cur = char:FindFirstChildOfClass("Tool")
                        local weaponKw = {"sword", "dagger", "knife", "machete", "katana", "axe", "khmer", "yantra", "ดาบ", "มีด", "ขวาน"}
                        if not (_G.P888 and _G.P888.PickaxeAura) then
                            if not (cur and isRealWeaponName(cur.Name)) then
                                local w = findToolByKeywords(weaponKw, P888_NOT_WEAPON_KW, true)
                                if w then pcall(equipToolNow, w) end
                            end
                        end
                        -- กดสกิลลดดาเมจ (Barrier) อัตโนมัติ
                        pcall(P888X.useBarrier, now)
                        if combatRemotes then
                            local sw = combatRemotes:FindFirstChild("SwordSwing")
                            local sh = combatRemotes:FindFirstChild("SwordHit")
                            local combo = (_G._swordCombo or 0) % 3 + 1
                            _G._swordCombo = combo
                            if sw then pcall(function() sw:FireServer(combo) end) end
                            if sh then
                                -- Real client sends all BaseParts of the target that was hit.
                                local hitParts = {}
                                for _, part in ipairs(target:GetChildren()) do
                                    if part:IsA("BasePart") then table.insert(hitParts, part) end
                                end
                                if #hitParts == 0 then hitParts = { tRoot } end
                                pcall(function() sh:FireServer(combo, hitParts) end)
                            end
                        end
                    end
                end
            end
        end

        if _G.GunAura then
            -- Selecting animals in "สัตว์ที่จะยิง" also counts as target even if "สัตว์" is not ticked.
            local gunTargets = _G.GunAuraTargets or {}
            local hasAnimalSel = false
            for _, t in ipairs(gunTargets) do if t == "สัตว์" then hasAnimalSel = true break end end
            if not hasAnimalSel and type(_G.GunAnimals) == "table" and #_G.GunAnimals > 0 then
                local copy = {}
                for _, t in ipairs(gunTargets) do copy[#copy + 1] = t end
                copy[#copy + 1] = "สัตว์"
                gunTargets = copy
            end
            local target = selectBestCombatTarget(gunTargets, _G.GunRange or 800, _G.GunTargetMode, _G.GunOnlyInFOV, _G.GunVisibleCheck, _G.PrioritizeBoss, _G.GunAnimals)
            if target then
                local tHead = target:FindFirstChild("UpperTorso") or target:FindFirstChild("Torso") or target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart or target:FindFirstChild("Head") or target:FindFirstChildWhichIsA("BasePart", true)
                if tHead then
                    local gunTool = char:FindFirstChildOfClass("Tool")
                    if not P888H.IsGun(gunTool) then gunTool = nil end
                    if not gunTool then
                        local foundGun = P888H.PickGun()
                        if foundGun then
                            pcall(function() hum:EquipTool(foundGun) end)
                            gunTool = nil
                        end
                    elseif gunTool.Parent ~= char then
                        gunTool = nil
                    end
                    if gunTool then
                        local aimPos = P888H.AimPoint(tHead, root) or tHead.Position
                        if now - (_G._p888GunFaceAt or 0) >= 0.1 then
                            _G._p888GunFaceAt = now
                            pcall(function()
                                root.CFrame = CFrame.lookAt(root.Position, Vector3.new(aimPos.X, root.Position.Y, aimPos.Z))
                            end)
                        end
                        _G._p888GunAimPart = tHead
                        _G._p888GunAimAt = now
                        local mag = gunTool:GetAttribute("Mag")
                        local canFire = true
                        if _G.GunFastReload then
                            pcall(function()
                                local dur = lp:GetAttribute("GunReloadDuration")
                                if type(dur) == "number" and dur > 0.05 then lp:SetAttribute("GunReloadDuration", 0.05) end
                                local ends = lp:GetAttribute("GunReloadEndsAt")
                                if type(ends) == "number" and ends > 0 then lp:SetAttribute("GunReloadEndsAt", 0) end
                            end)
                        end
                        _G._p888GunSilenceUntil = os.clock() + 0.6
                        P888H.StopGunAnim(hum)
                        if _G.NoGunAnim or _G.SilentGun then
                            P888H.SilenceGun(char, hum, gunTool)
                        end
                        local baseWS = 16
                        if _G.AutoFarm then baseWS = tonumber(_G.FarmWalkSpeed) or 16 end
                        if _G.Speed and tonumber(_G.WalkSpeed) then baseWS = math.max(baseWS, tonumber(_G.WalkSpeed) or baseWS) end
                        if hum.WalkSpeed < baseWS - 0.5 then hum.WalkSpeed = baseWS end
                        if hum.JumpPower < 1 then hum.JumpPower = 50 end
                        local isDuo = string.find(string.lower(gunTool.Name), "duo") ~= nil
                        local reloading = gunTool:GetAttribute("Reloading") == true
                        if type(mag) == "number" and mag <= 0 and not reloading then
                            canFire = false
                            if os.clock() - lastReloadFire >= (_G.GunFastReload and 0.12 or 2.0) then
                                lastReloadFire = os.clock()
                                local gr = combatRemotes and combatRemotes:FindFirstChild("GunReload")
                                if gr then pcall(function() gr:FireServer(gunTool, 1) end) end
                            end
                        end
                        if canFire and now - (_G._p888GunLastShot or 0) >= 0.1 then
                            _G._p888GunLastShot = now
                            local cam = workspace.CurrentCamera
                            local camPos = cam and cam.CFrame.Position or root.Position
                            if isDuo then
                                local side = _G._p888GunSide or "Left"
                                _G._p888GunSide = (side == "Left") and "Right" or "Left"
                                local ds = combatRemotes and combatRemotes:FindFirstChild("DuoGunsShot")
                                if ds then
                                    pcall(function() ds:FireServer(side, aimPos) end)
                                end
                            else
                                local dir = aimPos - camPos
                                if dir.Magnitude >= 0.05 then
                                    local shotId = math.floor(os.clock() * 1000000) + math.random(1, 9999)
                                    local gf = combatRemotes and combatRemotes:FindFirstChild("GunFire")
                                    if gf then
                                        pcall(function() gf:FireServer(gunTool, dir.Unit, shotId) end)
                                    end
                                end
                            end
                            if _G.GunAimPitch then
                                local ap = combatRemotes and combatRemotes:FindFirstChild("AimPitch")
                                if ap then
                                    local dy = aimPos.Y - camPos.Y
                                    local dist = (aimPos - camPos).Magnitude
                                    if dist > 0.1 then
                                        local p = math.asin(math.max(-1, math.min(1, dy / dist)))
                                        pcall(function() ap:FireServer(p) end)
                                    end
                                end
                            end
                            _G._p888GunSilenceUntil = os.clock() + 0.6
                            task.defer(function()
                                pcall(function() P888H.StopGunAnim(hum) end)
                                if _G.NoGunAnim or _G.SilentGun then pcall(function() P888H.SilenceGun(char, hum, gunTool) end) end
                            end)
                            if _G.ShowBulletTracer then
                                spawnBulletTracer(root.Position + Vector3.new(0, 1.5, 0), aimPos)
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Walk Auto Farm & Safety Loop
task.spawn(function()
    local gen = getgenv().__P888_GEN
    local lastPos = nil
    local stuckCount = 0
    local dugChests = setmetatable({}, {__mode = "k"})
    local activeChest = nil
    local activeChestLastPromptTime = 0
    local activeChestOpenAt = nil
    local skipUntil = setmetatable({}, {__mode = "k"})
    local targetSince, targetSinceObj = 0, nil
    local strafeUntil = 0
    local strafeSign = 1
    local lastSleepPrompt = 0
    local lastChestWarp = 0
    while Library and getgenv().__P888_GEN == gen do
        task.wait(0.25)
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if hum and root then
            -- Auto sleep: at 18:00 warp to the bed and press Sleep once per night.
            -- On nights with a boss, do not warp to bed.
            if _G.AutoSleep6PM then
                local clockNow = Lighting.ClockTime
                if clockNow >= 18 or clockNow < 6 then
                    if not P888H.hasActiveBoss() then
                        local sleepPart = workspace:FindFirstChild("SleepSpot")
                        if sleepPart and sleepPart:IsA("BasePart") then
                            local sPos = sleepPart.Position
                            local nowS = os.clock()
                            if _G._sleepPressedAt and nowS - _G._sleepPressedAt > 30 then _G._sleepPressedAt = nil end
                            if not _G._sleepPressedAt then
                                if (root.Position - sPos).Magnitude > 9 then
                                    if nowS - (_G._sleepWarpAt or 0) > 2 then
                                        _G._sleepWarpAt = nowS
                                        pcall(function() root.CFrame = CFrame.new(sPos + Vector3.new(0, 3, 0)) end)
                                    end
                                else
                                    local sp = sleepPart:FindFirstChildOfClass("ProximityPrompt") or sleepPart:FindFirstChild("ProximityPrompt", true)
                                    if sp and sp.Enabled then
                                        _G._sleepPressedAt = nowS
                                        tryFirePrompt(sp)
                                    end
                                end
                            end
                        end
                    end
                else
                    _G._sleepPressedAt = nil
                    _G._sleepWarpAt = nil
                    _G._finishSleepNight = nil
                end
            end

            if _G.AutoLeaveAtDay then
                local dayVal = lp:GetAttribute("SurvivedDays") or getStatValue({"day", "วัน"})
                if type(dayVal) == "number" then
                    if not _G._leaveDayBase then _G._leaveDayBase = dayVal end
                    if dayVal - _G._leaveDayBase >= (_G.LeaveTargetDay or 5) then
                        if tryLeaveRun() then
                            safeNotify("ออกจากป่า", "ครบ " .. (_G.LeaveTargetDay or 5) .. " วันแล้ว - ส่งคำขอออกจากรอบ", 4)
                        else
                            safeNotify("ออกจากป่า", "ครบ " .. (_G.LeaveTargetDay or 5) .. " วันแล้ว แต่ไม่พบปุ่มออกจากรอบ", 4)
                        end
                        _G.AutoLeaveAtDay = false
                        _G._leaveDayBase = nil
                        pcall(function() Library:SetFlag("AutoLeaveDayToggle", false) end)
                    end
                end
            else
                _G._leaveDayBase = nil
            end

            if _G.AutoFarm and hum.Health > 0 and not (_G._p888EscapingUntil and os.clock() < _G._p888EscapingUntil) then
                if _G.FarmWalkSpeed then
                    hum.WalkSpeed = _G.FarmWalkSpeed
                end
                local hpPct = (hum.Health / math.max(1, hum.MaxHealth)) * 100
                local clock = Lighting.ClockTime
                local isDark = (clock >= 18 or clock < 6)
                local wantSleep = _G.AutoSleep6PM
                local goHome = ((_G.ReturnHomeBeforeDark or wantSleep) and isDark and not (wantSleep and P888H.hasActiveBoss())) or (hpPct <= (_G.FarmSafeHP or 36))

                if goHome then
                    activeChest = nil
                    targetSinceObj = nil
                    strafeUntil = 0
                    _G._FarmTargetPos = nil
                    lastPos = nil
                    stuckCount = 0
                    local sleepPart = workspace:FindFirstChild("SleepSpot")
                    if (_G.SleepAtTreehouseBed or wantSleep) and isDark and sleepPart and sleepPart:IsA("BasePart") then
                        local sPos = sleepPart.Position
                        if (root.Position - sPos).Magnitude > 7 then
                            pcall(function() root.CFrame = CFrame.new(sPos + Vector3.new(0, 3, 0)) end)
                        else
                            local sp = sleepPart:FindFirstChildOfClass("ProximityPrompt") or sleepPart:FindFirstChild("ProximityPrompt", true)
                            if sp and sp.Enabled and os.clock() - lastSleepPrompt >= 6 then
                                lastSleepPrompt = os.clock()
                                tryFirePrompt(sp)
                            end
                        end
                    else
                        for obj, data in pairs(scannedEntities) do
                            if data.Category == "Base" then
                                local bPos = getModelPivotPos(obj)
                                if bPos and (root.Position - bPos).Magnitude > 10 then
                                    hum:MoveTo(bPos)
                                end
                                break
                            end
                        end
                    end
                else
                    local targetObj, targetCat, bestDist = nil, nil, _G.FarmSearchRadius or 643
                    local targetMode = _G.FarmTarget or "ขุดหีบ"

                    if activeChest and activeChest.Parent and not dugChests[activeChest] and not (skipUntil[activeChest] and os.clock() < skipUntil[activeChest]) and (targetMode == "ขุดหีบ" or targetMode == "ทั้งหมด") then
                        targetObj = activeChest
                        targetCat = "Chest"
                    else
                        activeChest = nil
                        for obj, data in pairs(scannedEntities) do
                            if obj and obj.Parent and not dugChests[obj] and not (skipUntil[obj] and os.clock() < skipUntil[obj]) then
                                local aliveOK = true
                                if data.Category == "Animal" or data.Category == "Tiger" then
                                    aliveOK = data.Humanoid ~= nil and data.Humanoid.Health > 0
                                    if not aliveOK then dugChests[obj] = true end
                                end
                                local match = aliveOK and ((targetMode == "ทั้งหมด")
                                    or (targetMode == "ขุดหีบ" and data.Category == "Chest")
                                    or (targetMode == "ล่าสัตว์" and data.Category == "Animal" and isAnimalAllowed(data.Name, _G.FarmAnimals))
                                    or (targetMode == "ตัดไม้" and data.Category == "Wood")
                                    or (targetMode == "ขุดหิน" and data.Category == "Ore"))
                                if match then
                                    local pos = getModelPivotPos(obj)
                                    if pos then
                                        local d = (root.Position - pos).Magnitude
                                        if d < bestDist then
                                            bestDist = d
                                            targetObj = obj
                                            targetCat = data.Category
                                        end
                                    end
                                end
                            end
                        end
                    end

                    if targetObj then
                        if targetCat == "Chest" and activeChest ~= targetObj then
                            activeChest = targetObj
                            activeChestLastPromptTime = os.clock()
                            activeChestOpenAt = nil
                        end
                        if targetSinceObj ~= targetObj then
                            targetSinceObj = targetObj
                            targetSince = os.clock()
                            stuckCount = 0
                            lastPos = nil
                            strafeUntil = 0
                        end
                        local tPos = getModelPivotPos(targetObj)
                        if tPos then
                            local dist = (root.Position - tPos).Magnitude
                            local nowW = os.clock()
                            if targetCat == "Chest" and dist > 12 and nowW - targetSince > 25 then
                                -- Cannot reach this chest in 25s (blocked by a tree or wall). Skip it for a while.
                                skipUntil[targetObj] = nowW + 20
                                if activeChest == targetObj then activeChest = nil end
                                activeChestOpenAt = nil
                                targetSinceObj = nil
                                _G._FarmTargetPos = nil
                                stuckCount = 0
                                lastPos = nil
                                strafeUntil = 0
                            elseif targetCat == "Chest" and _G.ChestWarpFarm ~= false and dist > 7 and not (_G._p888EscapingUntil and os.clock() < _G._p888EscapingUntil) then
                                -- Warp farm for buried chests (no walking)
                                _G._FarmTargetPos = nil
                                activeChestLastPromptTime = os.clock()
                                if os.clock() - lastChestWarp >= 0.4 then
                                    lastChestWarp = os.clock()
                                    pcall(function() root.CFrame = CFrame.new(tPos + Vector3.new(0, 4, 0)) end)
                                end
                            elseif dist > 7 then
                                _G._FarmTargetPos = tPos
                                if targetCat == "Chest" then
                                    activeChestLastPromptTime = nowW
                                end
                                local moveGoal = tPos
                                if nowW < strafeUntil then
                                    -- Walk to the side to get around the obstacle (no teleport)
                                    local toT = Vector3.new(tPos.X - root.Position.X, 0, tPos.Z - root.Position.Z)
                                    local dir = toT.Magnitude > 0.1 and toT.Unit or Vector3.new(1, 0, 0)
                                    local side = Vector3.new(-dir.Z, 0, dir.X) * strafeSign
                                    moveGoal = root.Position + dir * 5 + side * 7
                                end
                                hum:MoveTo(moveGoal)
                                -- Unstuck by walking: jump, then step to the side. No warp.
                                if lastPos and (root.Position - lastPos).Magnitude < 0.6 then
                                    stuckCount = stuckCount + 1
                                    if stuckCount == 2 then
                                        pcall(function() hum.Jump = true end)
                                    elseif stuckCount >= 4 and nowW >= strafeUntil then
                                        strafeSign = -strafeSign
                                        strafeUntil = nowW + 0.7
                                        pcall(function() hum.Jump = true end)
                                    end
                                else
                                    stuckCount = 0
                                end
                                lastPos = root.Position
                            else
                                _G._FarmTargetPos = nil
                                lastPos = nil
                                stuckCount = 0
                                strafeUntil = 0
                                targetSince = os.clock()
                                if targetCat == "Chest" and _G.AutoEquipShovel then
                                    local curTool = char:FindFirstChildOfClass("Tool")
                                    if not (curTool and matchesAnyKeyword(curTool.Name, {"shovel", "spade", "พลั่ว", "พรั่ว"})) then
                                        local shovel = findToolByKeywords({"shovel", "spade", "พลั่ว", "พรั่ว"})
                                        if shovel then
                                            equipToolNow(shovel)
                                            pcall(function() shovel:Activate() end)
                                        end
                                    end
                                end
                                local firedAny = false
                                local sawOpenPrompt = false
                                for _, desc in ipairs(targetObj:GetDescendants()) do
                                    if desc:IsA("ProximityPrompt") and desc.Enabled then
                                        local pp = getPromptPosition(desc)
                                        if not pp or (root.Position - pp).Magnitude <= getPromptRange(desc) + 4 then
                                            firedAny = true
                                            local pTxt = string.lower(tostring(desc.ActionText or "") .. " " .. tostring(desc.ObjectText or ""))
                                            if string.find(pTxt, "open", 1, true) or string.find(pTxt, "key", 1, true) or string.find(pTxt, "เปิด", 1, true) or string.find(pTxt, "กุญแจ", 1, true) then
                                                sawOpenPrompt = true
                                            end
                                            tryFirePrompt(desc)
                                        end
                                    end
                                end
                                if targetCat == "Chest" then
                                    local nowC = os.clock()
                                    if sawOpenPrompt then
                                        -- Site is already dug: try the chest, then move to the next one.
                                        if not activeChestOpenAt then
                                            activeChestOpenAt = nowC
                                        elseif nowC - activeChestOpenAt >= 1.5 then
                                            dugChests[targetObj] = true
                                            activeChest = nil
                                            activeChestOpenAt = nil
                                        end
                                    elseif firedAny then
                                        activeChestOpenAt = nil
                                        activeChestLastPromptTime = nowC
                                    elseif nowC - activeChestLastPromptTime > 2 then
                                        dugChests[targetObj] = true
                                        activeChest = nil
                                        activeChestOpenAt = nil
                                    end
                                elseif targetCat == "Animal" then
                                    local weaponKw = P888H.HuntKeywords()
                                    local curTool = char:FindFirstChildOfClass("Tool")
                                    if not (curTool and matchesAnyKeyword(curTool.Name, weaponKw)) then
                                        local t = findToolByKeywords(weaponKw, nil, true)
                                        if t then curTool = equipToolNow(t) and t or nil end
                                    end
                                    pcall(function()
                                        root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tPos.X, root.Position.Y, tPos.Z))
                                    end)
                                    if curTool then
                                        pcall(function() curTool:Activate() end)
                                        if _G.AutoReload and P888H.IsGun(curTool) then
                                            local mag = curTool:GetAttribute("Mag")
                                            if type(mag) == "number" and mag <= 0 and os.clock() - lastReloadFire >= 0.5 then
                                                lastReloadFire = os.clock()
                                                local sysR = game:GetService("ReplicatedStorage"):FindFirstChild("Systems")
                                                local crR = sysR and sysR:FindFirstChild("Combat") and sysR.Combat:FindFirstChild("Remotes")
                                                local grR = crR and crR:FindFirstChild("GunReload")
                                                if grR then pcall(function() grR:FireServer(curTool) end) end
                                            end
                                        end
                                    end
                                elseif targetCat == "Wood" or targetCat == "Ore" then
                                    local toolKw
                                    if targetCat == "Wood" then
                                        if _G.WoodToolMode == "มีด" then
                                            toolKw = {"knife", "dagger", "machete", "มีด"}
                                        elseif _G.WoodToolMode == "อัตโนมัติ" then
                                            toolKw = {"axe", "ขวาน", "khmer", "yantra", "knife", "dagger", "machete", "มีด"}
                                        else
                                            toolKw = {"axe", "ขวาน", "khmer", "yantra"}
                                        end
                                    else
                                        if _G.StoneToolMode == "อัตโนมัติ" then
                                            toolKw = {"pickaxe", "pick", "steel pickaxe", "พิกแอกซ์", "iron"}
                                        else
                                            toolKw = {"pickaxe", "pick", "steel pickaxe", "พิกแอกซ์"}
                                        end
                                    end
                                    local curTool = char:FindFirstChildOfClass("Tool")
                                    if not (curTool and matchesAnyKeyword(curTool.Name, toolKw)) then
                                        local t = findToolByKeywords(toolKw, {"ammo", "shells", "sword", "gun", "rifle", "pistol"}, true)
                                        if t then curTool = equipToolNow(t) and t or nil end
                                    end
                                    pcall(function()
                                        root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tPos.X, root.Position.Y, tPos.Z))
                                    end)
                                    if curTool then
                                        pcall(function() curTool:Activate() end)
                                        if matchesAnyKeyword(curTool.Name, {"khmer", "yantra", "axe", "ขวาน"}) then
                                            local sys = game:GetService("ReplicatedStorage"):FindFirstChild("Systems")
                                            local cr2 = sys and sys:FindFirstChild("Combat") and sys.Combat:FindFirstChild("Remotes")
                                            local ks = cr2 and cr2:FindFirstChild("KhmerSlash")
                                            if ks then pcall(function() ks:FireServer(1, {targetObj}) end) end
                                        end
                                    end
                                    _G._nodeHits = (_G._nodeHits or 0) + 1
                                    if _G._nodeHits >= (_G.HitsPerNode or 15) then
                                        _G._nodeHits = 0
                                        dugChests[targetObj] = true
                                    end
                                end
                            end
                        end
                    end
                end
            else
                activeChest = nil
                activeChestOpenAt = nil
                targetSinceObj = nil
                strafeUntil = 0
                _G._FarmTargetPos = nil
            end
        end
    end
end)

-- Slow Loop (1s): Player ESP, Entity ESP, Alerts, Home UI Stats, Admin Check
task.spawn(function()
    local gen = getgenv().__P888_GEN
    local tickCount = 0
    while Library and getgenv().__P888_GEN == gen do
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= lp and p.Character then createHighlight(p) end
        end
        updateEntityESPAndAlerts()
        if _G._UpdateHomeLabels then
            _G._UpdateHomeLabels(lastFpsSample)
        end

        tickCount = tickCount + 1
        if tickCount % 2 == 0 then
            local foundAdmin = nil
            for _, p in ipairs(Players:GetPlayers()) do
                if isPlayerAdmin(p) then
                    foundAdmin = p
                    break
                end
            end
            if _G._UpdateAdminLabel then
                _G._UpdateAdminLabel(foundAdmin and ("แอดมิน: พบ! " .. foundAdmin.Name) or ("แอดมิน: ไม่พบ | ผู้เล่น: " .. #Players:GetPlayers()))
            end
            if foundAdmin then
                if _G.AdminCloseScript then disableCheatsForAdmin() end
                if _G.AdminLeaveGame then leaveGame() end
            end
        end
        task.wait(0.3)
    end
end)

local originalUnload = Library.Unload
Library.Unload = function(self)
    _G.NightVision = false
    _G.WorldBrightness = false
    _G.NoFog = false
    _G.NoCamShake = false
    _G.WideFOV = false
    _G.LockZoom = false
    _G._p888ZoomBase = nil
    _G._p888ZoomRoot = nil
    pcall(function()
        if _G._p888CamFovConn then _G._p888CamFovConn:Disconnect() end
        _G._p888CamFovConn = nil
    end)
    pcall(function() RunService:UnbindFromRenderStep("P888_CamTools") end)
    if _G._p888CamSavedFov ~= nil then
        local oldFov = _G._p888CamSavedFov
        _G._p888CamSavedFov = nil
        pcall(function()
            local c = workspace.CurrentCamera
            if c then c.FieldOfView = oldFov end
        end)
    end
    _G.LowGraphics = false
    _G.MapTransparency = false
    _G.BoxESP = false
    _G.GlowESP = false
    _G.ESP = false
    _G.ESPPlayers = false
    _G.ESPShowNames = true
    _G.HideHeadNames = false
    _G.ItemESP = false
    _G.InstantE = false
    _G.ShowFOV = false
    _G.TigerCenterWarning = false
    pcall(function() RunService:UnbindFromRenderStep("AyaVisualsRender") end)
    pcall(function() RunService:UnbindFromRenderStep("P888_AimCamLock") end)
    _G._p888AimCamActive = false
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
    end)
    applyLightingOverrides()
    applyNoFog(false)
    applyLowGraphics(false)
    applyMapTransparency(false)
    applyInstantE(false)
    if nvColorCorrection then nvColorCorrection:Destroy() end
    if espOverlay then espOverlay:Destroy() espOverlay = nil end
    if tigerAlertGui then tigerAlertGui:Destroy() tigerAlertGui = nil end
    if fovGui then fovGui:Destroy() fovGui = nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            for _, name in ipairs({"AyaESP", "NameTag", "ItemESP_Tag"}) do
                local inst = p.Character:FindFirstChild(name)
                if inst then inst:Destroy() end
            end
            for _, d in ipairs(p.Character:GetDescendants()) do
                if d:IsA("PointLight") and d.Name == "AyaGlowLight" then
                    d:Destroy()
                end
            end
        end
    end
    for inst, _ in pairs(scannedEntities) do
        if inst and inst.Parent then
            local h = inst:FindFirstChild("AyaEntityESP")
            if h then h:Destroy() end
            local tag = inst:FindFirstChild("AyaEntityTag")
            if tag then tag:Destroy() end
        end
    end
    if originalUnload then
        originalUnload(self)
    end
end



-- Auto-Save & Auto-Load last enabled features
local autoSavePath = (Library.Folders and Library.Folders.Configs or "scoot/Configs") .. "/aya_autosave.json"
task.spawn(function()
    local gen = getgenv().__P888_GEN
    task.wait(0.5)
    if isfile and readfile and isfile(autoSavePath) then
        _G._IsLoadingConfig = true
        pcall(function()
            Library:LoadConfig(readfile(autoSavePath))
        end)
        _G._IsLoadingConfig = false
        if _G.AutoLobby then
            local rs = game:GetService("ReplicatedStorage")
            local qr = rs:FindFirstChild("Remotes") and rs.Remotes:FindFirstChild("QueueRemote")
            if qr then
                local char = lp.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("TextLabel") and matchesAnyKeyword(obj.Text, {"ปาร์ตี้", "สร้างปาร์ตี้", "party"}) then
                            local p = obj:FindFirstAncestorWhichIsA("BasePart") or obj:FindFirstAncestorOfClass("Model")
                            local partyPos = getModelPivotPos(p)
                            if partyPos and (root.Position - partyPos).Magnitude > 4 then
                                root.CFrame = CFrame.new(partyPos + Vector3.new(0, 3, 0))
                                task.wait(0.9)
                            end
                            break
                        end
                    end
                end
                local chosenMode = _G.LobbyMode or "EASY"
                pcall(function() qr:FireServer("SetMode", chosenMode) end)
                task.wait(0.3)
                pcall(function() qr:FireServer("Play") end)
            end
        end
    end
    while Library and getgenv().__P888_GEN == gen do
        task.wait(3)
        if Library and writefile then
            pcall(function()
                writefile(autoSavePath, Library:GetConfig())
            end)
        end
    end
end)

-- ============================================================
-- PASSS888 HUB additions: TH/EN language, hover tooltips, extra tools
-- ============================================================
-- Wrapped in a function so these locals do NOT use the main chunk's
-- local registers (Luau limit: 200 locals per function).
local function p888Main()
_G.Lang = _G.Lang or "th"
-- ปิดฟีเจอร์เสี่ยงแบนทั้งหมดเป็นค่าเริ่มต้นทุกครั้งที่รัน
_G.P888 = { AttrHack = false, FillItems = false, SanityLock = false, AntiRagdoll = false, MeleeAura = false, PickaxeAura = false, RemoteLab = false, PromptAura = false, AutoLoot = false, AutoReviveCorpse = false, AutoReleaseCorpse = false, AntiGrab = false, MeleeRange = 18, MeleeDelay = 0.08, PickaxeAuraDelay = 0.01, PickaxeAuraRange = 20, MeleeMulti = true, PromptRange = 20, PromptDelay = 0.3, LootRange = 30, NoSkillCD = false }

local P888_RS = game:GetService("ReplicatedStorage")
local P888_UIS = game:GetService("UserInputService")

-- key (original Thai text) -> { english text, thai tooltip, english tooltip }
local XI18N = {
    ["Animations"] = {"Animations", "หน้าต่างตั้งค่าอนิเมชันและอิโมท", "Animation and emote settings"},
    ["Anti-Vcban"] = {"Anti-Vcban", "ป้องกันการตรวจจับ Voice Chat", "Avoid Voice Chat detection bans"},
    ["Body Glow (ตัวมีแสง)"] = {"Body Glow", "เรืองแสงรอบตัวผู้เล่น (Glow ESP)", "Glow around players"},
    ["Box ESP (กรอบ)"] = {"Box ESP (box)", "วาดกรอบรอบตัวผู้เล่นบนจอ", "Draw 2D boxes around players"},
    ["Box ESP Color"] = {"Box ESP Color", "สีกรอบ Box ESP", "Color of the ESP box"},
    ["Carry / Ride System"] = {"Carry / Ride System", "อุ้มหรือขี่ผู้เล่นเป้าหมาย", "Carry or ride the selected player"},
    ["Carry Height Offset"] = {"Carry Height Offset", "ระยะยกสูงตอนอุ้ม", "Vertical carry offset"},
    ["Carry Side Offset (X)"] = {"Carry Side Offset (X)", "ขยับด้านข้างแกน X", "Side offset on X"},
    ["Carry Side Offset (Z)"] = {"Carry Side Offset (Z)", "ขยับด้านข้างแกน Z", "Side offset on Z"},
    ["Custom Player Animation"] = {"Custom Player Animation", "ตั้งอนิเมชันให้ตัวละครผู้เล่น", "Custom animation for the player"},
    ["ESP & Visuals"] = {"ESP & Visuals", "รวม ESP, กลางคืน, สี และกราฟิก", "ESP, night vision, colors and graphics"},
    ["ESP ชื่อผู้เล่น"] = {"Player name ESP", "แสดงชื่อและระยะเหนือหัวผู้เล่น", "Show player name and distance"},
    ["ESP"] = {"Player ESP", "ESP ผู้เล่นทั้งหมด", "ESP for all players"},
    ["Electron Orbit System"] = {"Electron Orbit System", "ให้เป้าหมายโคจรรอบตัวเรา", "Make the target orbit around you"},
    ["Electron Speed"] = {"Electron Speed", "ความเร็วการโคจร", "Orbit speed"},
    ["Emotes"] = {"Emotes", "ปุ่มเล่นอิโมท", "Emote buttons"},
    ["Enable Electron Mode"] = {"Enable Electron Mode", "เปิดโหมดโคจร Electron", "Enable electron orbit"},
    ["Enable Fly Animation"] = {"Enable Fly Animation", "เล่นอนิเมชันตอนบิน", "Play animation while flying"},
    ["Enable Player Animation"] = {"Enable Player Animation", "เปิดอนิเมชันตัวละคร", "Enable player animation"},
    ["Flight & Speed"] = {"Flight & Speed", "บิน ความเร็ว และ WalkSpeed", "Fly, speed and WalkSpeed"},
    ["Fly Animation"] = {"Fly Animation", "เลือกท่าบิน", "Choose fly animation"},
    ["Fly Speed"] = {"Fly Speed", "ความเร็วตอนบิน", "Flying speed"},
    ["Fly"] = {"Fly", "เปิดโหมดบิน", "Toggle flying"},
    ["Friend Color"] = {"Friend Color", "สี ESP ของเพื่อน", "ESP color for friends"},
    ["Friend Only (เพื่อน)"] = {"Friend Only", "ESP เฉพาะเพื่อน", "ESP for friends only"},
    ["Geppo (Air Walk)"] = {"Geppo (Air Walk)", "กระโดดกลางอากาศซ้ำได้", "Jump again in mid-air"},
    ["Geppo Keybind"] = {"Geppo Keybind", "ปุ่มกด Geppo", "Key for Geppo"},
    ["Glow ESP Color"] = {"Glow ESP Color", "สี Glow ESP", "Glow ESP color"},
    ["Glow Intensity"] = {"Glow Intensity", "ความเข้มแสง Glow", "Glow intensity"},
    ["Item ESP (Under Feet)"] = {"Item ESP (Under Feet)", "แสดงไอเทมที่ผู้เล่นถือ", "Show items held under the player"},
    ["Jump Orbit Delay"] = {"Jump Orbit Delay", "หน่วงเวลาการโคจร", "Delay between orbit jumps"},
    ["Map X-Ray (โปร่งใส)"] = {"Map X-Ray", "ทำให้แมพโปร่งใส มองทะลุ", "Make the map transparent"},
    ["Misc Movement"] = {"Misc Movement", "การเคลื่อนที่เบ็ดเตล็ด", "Misc movement tools"},
    ["NV Brightness (%)"] = {"NV Brightness (%)", "ความสว่างโหมดมองกลางคืน", "Night vision brightness"},
    ["Night Vision"] = {"Night Vision", "มองเห็นในที่มืด", "See in the dark"},
    ["Noclip"] = {"Noclip", "เดินทะลุวัตถุ", "Walk through objects"},
    ["Orbit Radius"] = {"Orbit Radius", "ระยะวงโคจร", "Orbit radius"},
    ["Remove Fog"] = {"Remove Fog", "ลบหมอกในเกม", "Remove in-game fog"},
    ["Ride Head (Tween Carry)"] = {"Ride Head (Tween Carry)", "ให้เป้าหมายเกาะหัวเรา", "Target rides on your head"},
    ["Rotate Angle X (Pitch)"] = {"Rotate Angle X (Pitch)", "มุมเอียงตอนอุ้ม (X)", "Carry tilt on X"},
    ["Rotate Angle Y (Yaw)"] = {"Rotate Angle Y (Yaw)", "มุมเอียงตอนอุ้ม (Y)", "Carry tilt on Y"},
    ["Rotate Angle Z (Roll)"] = {"Rotate Angle Z (Roll)", "มุมเอียงตอนอุ้ม (Z)", "Carry tilt on Z"},
    ["Select Animation"] = {"Select Animation", "เลือกอนิเมชันผู้เล่น", "Select player animation"},
    ["Select Fly Animation"] = {"Select Fly Animation", "เลือกอนิเมชันบิน", "Select fly animation"},
    ["Select Nearby Player"] = {"Select Nearby Player", "เลือกผู้เล่นใกล้ตัว", "Pick a nearby player"},
    ["Speed Power"] = {"Speed Power", "ตัวคูณความเร็ว WalkSpeed", "WalkSpeed multiplier"},
    ["Speed"] = {"Speed", "เปิดเพิ่มความเร็วเดิน", "Enable speed boost"},
    ["Target & Selection"] = {"Target & Selection", "เลือกเป้าหมายผู้เล่น", "Target and player selection"},
    ["WalkFling "] = {"WalkFling", "ปั่นผู้เล่นเป้าหมายให้กระเด็น", "Fling the selected player"},
    ["World & Vision"] = {"World & Vision", "แสง หมอก และการมองเห็น", "World light, fog and vision"},
    ["World & Visuals"] = {"World & Visuals", "หน้าต่างตั้งค่าของโลก", "World and visuals page"},
    ["กด E ทันที"] = {"Instant E", "กด ProximityPrompt ทันทีไม่ต้องค้าง", "Trigger prompts instantly"},
    ["กดฟื้นเอง (เฉพาะตอนฟรี)"] = {"Auto revive (free)", "กดฟื้นเองเมื่อตายในรอบฟรี", "Auto revive when dead on free rounds"},
    ["กดมินิเกมอัตโนมัติ"] = {"Auto minigame", "เล่นมินิเกมอัตโนมัติ", "Auto-play minigames"},
    ["กรอกโค้ด"] = {"Code input", "ช่องพิมพ์โค้ด", "Code text box"},
    ["กราฟิก & FPS"] = {"Graphics & FPS", "ตั้งค่ากราฟิกและ FPS", "Graphics and FPS options"},
    ["กลับบ้านก่อนมืด"] = {"Return home before dark", "กลับบ้านก่อนกลางคืน", "Go home before night"},
    ["กลับบ้านพักเมื่อเลือดต่ำกว่า"] = {"Go home below HP", "หนีกลับบ้านเมื่อเลือดต่ำกว่า", "Retreat home when HP is low"},
    ["กลางคืน & รักษาตัว"] = {"Night & Healing", "ตั้งค่ากลางคืนและการรักษา", "Night and healing options"},
    ["กัน AFK"] = {"Anti-AFK", "กันถูกเตะเพราะไม่ขยับ", "Prevent AFK kick"},
    ["กันกระเด็น (No Knockback)"] = {"No Knockback", "กันแรงกระเด็น", "Block knockback"},
    ["การกดปุ่ม & มินิเกม"] = {"Prompts & Minigame", "ตั้งค่าการกดปุ่มและมินิเกม", "Prompt and minigame settings"},
    ["การเคลื่อนที่ & ป้องกัน"] = {"Movement & Protection", "ความเร็วและการป้องกันตัว", "Speed and protection"},
    ["การเดิน"] = {"Walking", "ตั้งค่าการเดินฟาร์ม", "Farm walking settings"},
    ["การแสดงผล ESP"] = {"ESP Display", "ตั้งค่าการแสดงผล ESP", "ESP display settings"},
    ["กินอัตโนมัติ"] = {"Auto Eat", "กินอาหารอัตโนมัติเมื่อหิว", "Eat automatically when hungry"},
    ["กินเนื้อดิบด้วย"] = {"Eat raw meat", "ให้กินเนื้อดิบได้", "Allow eating raw meat"},
    ["กินเนื้อไหม้ด้วย"] = {"Eat burnt meat", "ให้กินเนื้อไหม้ได้", "Allow eating burnt meat"},
    ["กินเมื่อความหิวต่ำกว่า"] = {"Eat when hunger below", "ค่าความหิวที่เริ่มกิน", "Hunger threshold for eating"},
    ["ขยับแบบคนเล่น"] = {"Human-like movement", "เดินแบบสุ่มเหมือนคนเล่น", "Move like a human player"},
    ["ขุดและเปิดหีบอัตโนมัติ"] = {"Auto dig & chest", "ขุดและเปิดหีบอัตโนมัติ", "Dig and open chests automatically"},
    ["ความปลอดภัย & ออกจากป่า"] = {"Safety & Exit", "ตั้งค่าความปลอดภัยและการออกจากป่า", "Safety and exit settings"},
    ["ความสว่าง"] = {"Brightness", "ความสว่างของโลก", "World brightness"},
    ["ความสว่างตอนกลางคืน"] = {"Night brightness", "ความสว่างตอนใช้ Night Vision", "Night vision brightness"},
    ["ความเร็วเดินฟาร์ม"] = {"Farm walk speed", "ความเร็วเดินตอนฟาร์ม", "Walking speed while farming"},
    ["คิลออร่า (Kill Aura)"] = {"Kill Aura", "โจมตีศัตรูใกล้ตัวอัตโนมัติ", "Auto attack nearby enemies"},
    ["คิลออร่า"] = {"Kill Aura", "เปิดคิลออร่า", "Enable kill aura"},
    ["จำนวนครั้งที่ฟันต่อต้น/ก้อน"] = {"Hits per node", "จำนวนครั้งที่ตีต่อต้น/ก้อน", "Hits per tree or rock"},
    ["ชนิดสัตว์ที่แสดง"] = {"Animal filter", "เลือกชนิดสัตว์ที่แสดงบนแมพ", "Animals shown in ESP"},
    ["ซ่อนผล Sanity ต่ำ"] = {"Hide low sanity", "ซ่อนเอฟเฟกต์สติต่ำ", "Hide low sanity effects"},
    ["ฐาน (บ้านต้นไม้)"] = {"Base (treehouse)", "แสดงบ้านต้นไม้บน ESP", "Show treehouse base"},
    ["เอาชีวิตรอด"] = {"Survival", "เมนูอาหาร การรักษา การอยู่รอด", "Survival menu"},
    ["ฟาร์ม"] = {"Farm", "เมนูฟาร์ม", "Farm menu"},
    ["ต่อสู้"] = {"Combat", "เมนูต่อสู้", "Combat menu"},
    ["ภาพ & ESP"] = {"ESP & Visuals", "รวม ESP, กลางคืน, สี และกราฟิก", "ESP, night vision, colors and graphics"},
    ["อื่น ๆ"] = {"Misc", "เมนูเบ็ดเตล็ด", "Misc menu"},
    ["ต่อสู้ (Combat)"] = {"Combat", "เมนูต่อสู้", "Combat menu"},
    ["ถือดาบให้อัตโนมัติ"] = {"Auto equip sword", "ถือดาบให้อัตโนมัติ", "Equip sword automatically"},
    ["ถือปืนให้อัตโนมัติ"] = {"Auto equip gun", "ถือปืนให้อัตโนมัติ", "Equip gun automatically"},
    ["นอนข้ามคืนที่เตียงบ้านต้นไม้"] = {"Sleep at treehouse bed", "นอนที่เตียงบ้านต้นไม้ตอนกลางคืน", "Sleep at the treehouse bed"},
    ["บอส (กระหัง/กระสือ/เปรต/เสือสมิง/Ghoul/นาเดีย)"] = {"Boss", "แสดงบอสบน ESP", "Show bosses in ESP"},
    ["ปิดการแจ้งเตือน (Bypass Popup)"] = {"Bypass popup", "ปิดป๊อปอัปของเกม", "Block game popups"},
    ["ปิดโปรทันทีเมื่อเจอแอดมิน"] = {"Close on admin", "ปิดสคริปต์เมื่อเจอแอดมิน", "Close the script when an admin is found"},
    ["ปุ่มลัด"] = {"Shortcuts", "ปุ่มลัดและตัวเลือกด่วน", "Shortcut buttons"},
    ["ผี"] = {"Ghost", "แสดงผีบน ESP", "Show ghosts in ESP"},
    ["ผู้เล่น"] = {"Survival", "เมนูผู้เล่น/การอยู่รอด", "Player survival menu"},
    ["ผู้เล่น"] = {"Players", "แสดงผู้เล่นบน ESP", "Show players in ESP"},
    ["พระ (สอนอาคม)"] = {"Monk", "แสดงพระบน ESP", "Show the monk in ESP"},
    ["สมศรี (Somsri)"] = {"Somsri", "แสดงสมศรีบน ESP", "Show Somsri in ESP"},
    ["พันแผลอัตโนมัติ"] = {"Auto bandage", "พันแผลอัตโนมัติเมื่อเลือดต่ำ", "Bandage automatically at low HP"},
    ["พันแผลเมื่อเลือดต่ำกว่า"] = {"Bandage below HP", "ค่า HP ที่เริ่มพันแผล", "HP threshold for bandaging"},
    ["พุ่งหลบเสือกระโจนอัตโนมัติ"] = {"Auto dodge tiger", "หลบเมื่อเสือกระโจน", "Dodge when a tiger pounces"},
    ["พ่อค้าเร่ (Jayry)"] = {"Merchant (Jayry)", "แสดงพ่อค้าเร่บน ESP", "Show the merchant in ESP"},
    ["ฟาร์ม (Farm)"] = {"Farm", "เมนูฟาร์ม", "Farm menu"},
    ["ฟาร์มแบบเดินเอง"] = {"Walk farm", "ฟาร์มโดยเดินไปตามเป้าหมาย", "Farm by walking to targets"},
    ["ภาพต่ำ (Low Graphics)"] = {"Low Graphics", "ลดกราฟิกเพื่อเพิ่ม FPS", "Lower graphics for more FPS"},
    ["มองเห็นกลางคืน"] = {"Night Vision", "มองเห็นในที่มืด", "See in the dark"},
    ["ยิงบอสก่อน"] = {"Prioritize boss", "เลือกบอสเป็นเป้าก่อน", "Target bosses first"},
    ["ยิงเฉพาะเป้าที่มองเห็น"] = {"Visible targets only", "ยิงเฉพาะเป้าที่มองเห็น", "Only shoot visible targets"},
    ["ยิงเฉพาะในวง FOV"] = {"FOV targets only", "ยิงเฉพาะเป้าในวง FOV", "Only shoot targets in the FOV circle"},
    ["ย่างเนื้ออัตโนมัติ"] = {"Auto grill meat", "ย่างเนื้ออัตโนมัติ", "Grill meat automatically"},
    ["รอบปัจจุบัน & สถานะ"] = {"Round & Status", "ข้อมูลรอบและสถานะตัวละคร", "Round info and player status"},
    ["ระดับความสว่าง"] = {"Brightness level", "ปรับความสว่างโลก", "Adjust world brightness"},
    ["ระยะปืน"] = {"Gun range", "ระยะหาเป้าของ Gun Aura", "Gun Aura target range"},
    ["ระยะยิงสัตว์"] = {"Animal shoot range", "ระยะยิงสัตว์", "Range for shooting animals"},
    ["ระยะหาเป้า"] = {"Search range", "รัศมีค้นหาเป้าหมาย", "Target search radius"},
    ["ระยะห่างจากเสือ"] = {"Tiger distance", "ระยะที่ถือว่าเสือใกล้", "Distance that counts as near"},
    ["ระยะไกลสุด"] = {"Max distance", "ระยะไกลสุดของ ESP", "Max ESP distance"},
    ["รัศมีวง FOV"] = {"FOV radius", "ขนาดวง FOV บนจอ", "FOV circle radius"},
    ["รีโหลดอัตโนมัติ"] = {"Auto reload", "รีโหลดอัตโนมัติเมื่อกระสุนหมด", "Reload automatically when empty"},
    ["ลบหมอก"] = {"Remove Fog", "ลบหมอกในเกม", "Remove in-game fog"},
    ["ล็อบบี้ (Auto Lobby)"] = {"Auto Lobby", "กลับล็อบบี้และกดเล่นอัตโนมัติ", "Return to lobby and press play"},
    ["ล่าสัตว์ด้วย"] = {"Hunt with", "อาวุธที่ใช้ล่าสัตว์", "Weapon used for hunting"},
    ["วิธีเลือกเป้า"] = {"Target mode", "วิธีเลือกเป้าของ Gun Aura", "How Gun Aura picks a target"},
    ["วิ่งต่อเมื่อสแตมินาฟื้นถึง"] = {"Resume sprint at stamina", "สแตมินาที่จะวิ่งต่อ", "Stamina needed to sprint again"},
    ["วิ่งยาวไม่หยุด (Stamina)"] = {"Infinite sprint stamina", "สแตมินาไม่หมดตอนวิ่ง", "Sprint stamina does not drain"},
    ["วิ่งอัตโนมัติ (กด Shift)"] = {"Auto sprint", "กด Shift ให้อัตโนมัติ", "Hold Shift automatically"},
    ["วิ่งเมื่อทางยังไกล"] = {"Sprint when far", "วิ่งเมื่อเป้าอยู่ไกล", "Sprint when the target is far"},
    ["สถานะ & กลางคืน"] = {"Status & Night", "สถานะฟาร์มและตัวเลือกกลางคืน", "Farm status and night options"},
    ["สลับงานกัน"] = {"Alternate tasks", "สลับงานฟาร์มไปเรื่อย ๆ", "Rotate between farm tasks"},
    ["สัตว์"] = {"Animals", "แสดงสัตว์บน ESP", "Show animals in ESP"},
    ["สัตว์ที่จะยิง"] = {"Animals to shoot", "สัตว์ที่ Gun Aura จะยิง", "Animals Gun Aura will shoot"},
    ["สัตว์ที่จะล่า"] = {"Animals to hunt", "สัตว์ที่ฟาร์มจะล่า", "Animals the farm will hunt"},
    ["สิ่งที่จะฟาร์ม"] = {"Farm target", "งานที่ให้ฟาร์มทำ", "Task for auto farm"},
    ["หน้าแรก"] = {"Home", "หน้าหลัก", "Home page"},
    ["หลบเสือ"] = {"Tiger dodge", "ตั้งค่าการหลบเสือ", "Tiger dodge options"},
    ["หลุดเองเมื่อติด"] = {"Auto unstuck", "หาทางออกเมื่อเดินติด", "Find a way out when stuck"},
    ["หีบฝังดิน"] = {"Buried chest", "ตัวเลือกหีบที่ฝังดิน", "Buried chest options"},
    ["ออกจากเกมทันทีเมื่อเจอแอดมิน"] = {"Leave game on admin", "ออกจากเกมเมื่อเจอแอดมิน", "Leave the game when an admin is found"},
    ["ออกเมื่อถึงวันที่"] = {"Leave on day", "วันที่จะออกจากป่า", "Day to leave the forest"},
    ["ออกเองเมื่อถึงวันที่กำหนด"] = {"Auto leave on day", "ออกจากรอบเมื่อถึงวันที่กำหนด", "Leave the round on the set day"},
    ["ออกไปต่อเมื่อเลือดถึง"] = {"Go out at HP", "เลือดที่ฟื้นแล้วจึงออกไปฟาร์มต่อ", "HP needed to resume farming"},
    ["ออร่าปืน (Gun Aura)"] = {"Gun Aura", "ยิงเป้าอัตโนมัติด้วยปืน", "Auto-shoot targets with a gun"},
    ["ออร่าปืน"] = {"Gun Aura", "เปิด Gun Aura", "Enable Gun Aura"},
    ["ออโต้ฟาร์ม"] = {"Auto Farm", "ฟาร์มขุด/ตัด/ล่าอัตโนมัติ", "Automatic farm"},
    ["อาหาร & ย่างเนื้อ"] = {"Food & Grilling", "ตั้งค่าการกินและย่างเนื้อ", "Food and grilling options"},
    ["อื่น ๆ (Misc)"] = {"Misc", "เมนูเบ็ดเตล็ด", "Misc menu"},
    ["เข้าปาร์ตี้ & กดเล่นอัตโนมัติ"] = {"Auto party & play", "เข้าปาร์ตี้และกดเล่นอัตโนมัติ", "Join party and press play"},
    ["เข้าเกมใหม่เมื่อหลุด"] = {"Auto rejoin", "เข้าเกมใหม่เมื่อหลุด", "Rejoin when disconnected"},
    ["เช็คแอดมิน"] = {"Admin Check", "ตรวจหาแอดมินในเซิร์ฟ", "Detect admins in the server"},
    ["เซิร์ฟเวอร์ & ข้อมูล"] = {"Server & Info", "ข้อมูลเซิร์ฟเวอร์และเวลา", "Server info and time"},
    ["เดินแบบลื่น (ไม่ติด)"] = {"Smooth pathing", "เดินลื่นไม่ติดสิ่งกีดขวาง", "Smooth movement without getting stuck"},
    ["เตือนเมื่อมีคนเข้าเซิร์ฟเพิ่ม"] = {"Player join alert", "แจ้งเตือนเมื่อมีคนเข้าเซิร์ฟ", "Alert when a player joins"},
    ["เตือนเมื่อมีแอดมินในเซิร์ฟ"] = {"Admin alert", "แจ้งเตือนเมื่อมีแอดมิน", "Alert when an admin joins"},
    ["เตือนเมื่อเสือเข้าใกล้กว่า"] = {"Tiger alert distance", "ระยะที่ให้เตือนเสือใกล้", "Distance for the tiger warning"},
    ["เนื้อที่จะย่าง"] = {"Meat to grill", "ชนิดเนื้อที่จะย่าง", "Meat type to grill"},
    ["เป้าหมาย"] = {"Target", "เลือกผู้เล่นเป้าหมาย", "Choose the target player"},
    ["เมื่อเสือเข้ามาหา"] = {"When tiger approaches", "การกระทำเมื่อเสือเข้ามาใกล้", "Action when a tiger gets close"},
    ["เริ่มย่างเองเมื่อใกล้แท่น"] = {"Auto grill near campfire", "เริ่มย่างเมื่ออยู่ใกล้แท่นย่าง", "Start grilling near the grill"},
    ["เร่งความเร็ว"] = {"Speed Boost", "เพิ่มความเร็วเดินเป็นเปอร์เซ็นต์", "Boost walk speed by percent"},
    ["เร่งเพิ่ม (%)"] = {"Speed boost (%)", "เปอร์เซ็นต์ความเร็วที่เพิ่ม", "Speed boost percentage"},
    ["เลี่ยงเสือ"] = {"Avoid tiger", "หลบหนีเมื่อเสืออยู่ใกล้", "Stay away from tigers"},
    ["เลือกโหมด"] = {"Lobby mode", "โหมดเกมที่จะเข้า", "Game mode to join"},
    ["เสือ"] = {"Tiger", "แสดงเสือบน ESP", "Show tigers in ESP"},
    ["แจ้งเตือน (Alerts)"] = {"Alerts", "ตั้งค่าการแจ้งเตือน", "Alert options"},
    ["แจ้งเตือนเมื่อพระโผล่"] = {"Monk spawn alert", "แจ้งเตือนเมื่อพระเกิด", "Alert when the monk spawns"},
    ["แจ้งเตือนเมื่อสมศรีโผล่"] = {"Somsri spawn alert", "แจ้งเตือนเมื่อสมศรีเกิด", "Alert when Somsri spawns"},
    ["แถบเตือนเสือกลางจอ"] = {"Tiger warning on screen", "แสดงแถบเตือนเสือกลางจอ", "Show tiger warning in the center"},
    ["แสดงการยิง"] = {"Bullet tracer", "แสดงเส้นกระสุน", "Show bullet tracer lines"},
    ["แสดงทั่วแมพ (ไม่จำกัดระยะ)"] = {"Unlimited ESP range", "ESP แสดงทุกที่ ไม่จำกัดระยะ", "Show ESP at any distance"},
    ["แสดงระยะ"] = {"Show distance", "แสดงระยะบน ESP", "Show distance on ESP"},
    ["แสดงวง FOV"] = {"Show FOV circle", "แสดงวง FOV บนจอ", "Draw the FOV circle"},
    ["แสดงเลือด"] = {"Show HP", "แสดงเลือดบน ESP", "Show HP on ESP"},
    ["แสดงในแมพ (Entities)"] = {"Entities ESP", "เลือกสิ่งที่จะแสดงบนแมพ", "Choose entities shown on the map"},
    ["โค้ด (Codes)"] = {"Codes", "ใส่โค้ด/redeem", "Redeem codes"},
    ["โจร"] = {"Bandit", "แสดงโจรบน ESP", "Show bandits in ESP"},
    ["โนสตั้น (No Stun)"] = {"No Stun", "กันสถานะสตั้น", "Prevent stun"},
    ["ใช้พลั่วอัตโนมัติเมื่อขุด"] = {"Auto shovel", "ถือพลั่วอัตโนมัติตอนขุด", "Equip shovel automatically when digging"},
    ["ใส่โค้ดอัตโนมัติ"] = {"Auto redeem codes", "ใส่โค้ดอัตโนมัติ", "Redeem codes automatically"},
    ["ไฮไลต์ตัว"] = {"Highlight body", "ไฮไลต์ตัวผู้เล่น", "Highlight the player body"},
    -- dropdown options
    ["ทั้งหมด"] = {"All", "เลือกทั้งหมด", "Select all"},
    ["ขุดหีบ"] = {"Dig chest", "งานฟาร์ม: ขุดหีบ", "Farm task: dig chest"},
    ["ตัดไม้"] = {"Chop wood", "งานฟาร์ม: ตัดไม้", "Farm task: chop wood"},
    ["ขุดหิน"] = {"Mine stone", "งานฟาร์ม: ขุดหิน", "Farm task: mine stone"},
    ["ล่าสัตว์"] = {"Hunt animals", "งานฟาร์ม: ล่าสัตว์", "Farm task: hunt animals"},
    ["ถอยหนี"] = {"Retreat", "ถอยหนีเมื่อเสือเข้ามา", "Retreat when a tiger comes"},
    ["กลับบ้าน"] = {"Go home", "กลับบ้านเมื่อเสือเข้ามา", "Go home when a tiger comes"},
    ["พุ่งหลบ"] = {"Dodge dash", "พุ่งหลบเมื่อเสือเข้ามา", "Dash away when a tiger comes"},
    ["หมูป่า"] = {"Boar", "หมูป่า", "Boar"},
    ["กวาง"] = {"Deer", "กวาง", "Deer"},
    ["กระต่าย"] = {"Rabbit", "กระต่าย", "Rabbit"},
    ["หมาป่า"] = {"Wolf", "หมาป่า", "Wolf"},
    ["ไก่"] = {"Chicken", "ไก่", "Chicken"},
    ["ปืน"] = {"Gun", "ใช้ปืนล่าสัตว์", "Hunt with a gun"},
    ["ดาบ"] = {"Sword", "ใช้ดาบล่าสัตว์", "Hunt with a sword"},
    ["อัตโนมัติ"] = {"Auto", "เลือกอาวุธเองตามสถานการณ์", "Pick the weapon automatically"},
    ["บอส"] = {"Boss", "บอส", "Boss"},
    ["สัตว์ทั้งหมด"] = {"All animals", "สัตว์ทุกชนิด", "Every animal"},
    ["ใกล้ตัวที่สุด"] = {"Nearest", "เลือกเป้าที่ใกล้ตัวที่สุด", "Pick the nearest target"},
    ["เลือดน้อยที่สุด"] = {"Lowest HP", "เลือกเป้าที่เลือดน้อยที่สุด", "Pick the target with the lowest HP"},
    ["ใกล้เมาส์ที่สุด"] = {"Nearest to mouse", "เลือกเป้าที่ใกล้เมาส์ที่สุด", "Pick the target nearest to the mouse"},
    -- new PASSS888 controls
    ["ภาษา / Language"] = {"Language", "เลือกภาษาไทยหรืออังกฤษสำหรับเมนู", "Switch the menu between Thai and English"},
    ["แฮกค่าตัวละคร (Client Attributes)"] = {"Client Stat Hack", "แก้ค่า attribute ฝั่งเครื่อง เช่น Perk และ Freecam", "Edit client attributes such as perks and freecam"},
    ["แฮกค่า Perk / Freecam"] = {"Speed hack / Freecam", "ปรับความเร็วเดินด้วยตัวคูณ (ไม่แตะค่าสถิติ/Perk) และเปิด Freecam", "Adjust walk speed with a multiplier (does not touch stats/perks) and allow freecam"},
    ["เติมไอเทม (กุญแจ/กระสุน/แต้ม)"] = {"Fill items (keys/ammo)", "เติมกุญแจ กระสุน และผ้าพันแผล", "Fill keys, ammo and bandages"},
    ["ล็อกค่า Sanity เต็ม"] = {"Sanity lock", "ล็อกค่าสติไว้ที่ค่าสูงสุดเสมอ", "Keep sanity at max value"},
    ["กัน Ragdoll / ล้ม"] = {"Anti-ragdoll", "กันตัวละครล้มหรือเป็น ragdoll", "Prevent ragdoll and falling down"},
    ["วาร์ปด่วน (Quick Warp)"] = {"Quick Warp", "ปุ่มวาร์ปไปจุดสำคัญในแมพ", "Buttons to teleport to key places"},
    ["ใช้สกิลออโต้ & ล็อกกล้องบอส"] = {"Auto Skill & Boss Camera", "ตั้งค่ากดสกิล Z/X/C อัตโนมัติและล็อกกล้องที่บอส", "Auto press Z/X/C skills and lock camera on bosses"},
    ["ไม่สนคูลดาวน์ (สแปมสกิล)"] = {"No cooldown (spam skills)", "สแปมสกิลโดยไม่รอคูลดาวน์ฝั่งสคริปต์", "Spam skills without the script's cooldown wait"},
    ["ใช้สกิลออโต้ (Z/X/C)"] = {"Auto skill (Z/X/C)", "กดปุ่ม Z X C ให้อัตโนมัติ", "Press Z X C skills automatically"},
    ["โหมดเลือกอาวุธ"] = {"Weapon mode", "หลายอาวุธ = สลับอาวุธเมื่อสกิลหมดคูลดาวน์, อาวุธเดียว = ใช้อาวุธเดียว", "Multi = switch weapons when cooldown ends, Single = one weapon"},
    ["อาวุธที่ใช้สกิล"] = {"Skill weapons", "เลือกอาวุธที่จะใช้สกิลออโต้", "Choose weapons for auto skill"},
    ["หลายอาวุธ"] = {"Multi weapon", "สลับไปใช้อาวุธอื่นเมื่อสกิลหมดคูลดาวน์", "Switch to another weapon when the skill is on cooldown"},
    ["อาวุธเดียว"] = {"Single weapon", "ใช้อาวุธเดียวเท่านั้น", "Use one weapon only"},
    ["กดสกิลอัตโนมัติเสมอ (ไม่ดูระยะ)"] = {"Always press skill", "กดสกิลตลอดเวลาไม่สนระยะมอน", "Press skills always, ignore range"},
    ["ระยะใช้สกิล"] = {"Skill range", "ใช้สกิลเมื่อมอนอยู่ใกล้กว่า", "Use skills when a monster is closer than this"},
    ["ล็อกกล้องที่บอส"] = {"Lock camera on boss", "หมุนกล้องจ้องบอสอัตโนมัติ", "Keep the camera on the boss"},
    ["บอสที่ล็อกกล้อง"] = {"Boss types", "บอสที่จะให้ล็อกกล้อง", "Bosses to lock the camera on"},
    ["กระสือ"] = {"Krasue", "บอสกระสือ", "Krasue boss"},
    ["กระหัง"] = {"Krahang", "บอสกระหัง", "Krahang boss"},
    ["เปรต"] = {"Preta", "บอสเปรต", "Preta boss"},
    ["เสือสมิง"] = {"Saming", "บอสเสือสมิง", "Saming tiger boss"},
    ["Ghoul"] = {"Ghoul", "บอส Ghoul", "Ghoul boss"},
    ["นาเดีย"] = {"Nadia", "บอสนาเดีย", "Nadia boss"},
    ["นอนออโต้ตอน 6 โมงเย็น (วาร์ปไปที่นอน)"] = {"Auto sleep at 6 PM", "พอถึง 18:00 วาร์ปไปที่นอนแล้วกด Sleep", "At 18:00 warp to bed and press Sleep"},
    ["วาร์ป: หลุมขุด (ใกล้สุด)"] = {"Warp: Dig site (nearest)", "วาร์ปไปหลุมขุดที่ใกล้ที่สุด", "Teleport to the nearest dig site"},
    ["วาร์ป: ที่นอน"] = {"Warp: Sleep spot", "วาร์ปไปจุดนอน", "Teleport to the sleep spot"},
    ["วาร์ป: โต๊ะคราฟ"] = {"Warp: Craft table", "วาร์ปไปโต๊ะคราฟ", "Teleport to the craft table"},
    ["วาร์ป: กองไฟ"] = {"Warp: Campfire", "วาร์ปไปกองไฟ", "Teleport to the campfire"},
    ["วาร์ป: ที่ย่างเนื้อ"] = {"Warp: Roast spot", "วาร์ปไปที่ย่างเนื้อ", "Teleport to a roast spot"},
    ["วาร์ป: กำแพงต้นไม้"] = {"Warp: Tree wall", "วาร์ปไปกำแพงต้นไม้จุดแรก", "Teleport to the first tree wall"},
    ["วาร์ป: บันไดล่าง"] = {"Warp: Ladder base", "วาร์ปไปเชิงบันได", "Teleport to the ladder base"},
    ["วาร์ป: บันไดบน"] = {"Warp: Ladder top", "วาร์ปไปบนบันได", "Teleport to the ladder top"},
    ["วาร์ป: แคมป์นักล่า"] = {"Warp: Hunter camp", "วาร์ปไปแคมป์นักล่า", "Teleport to the hunter camp"},
    ["วาร์ป: จุดเกิด"] = {"Warp: Spawn", "วาร์ปไปจุดเกิด", "Teleport to the spawn point"},
    ["ไฟ & ต่อสู้ระยะประชิด"] = {"Fire & Melee", "ตีออร่าดาบและออร่าหิน", "Melee aura and pickaxe aura"},
    ["จุดไฟอัตโนมัติ (attr Fuel/Lit)"] = {"Auto Fire (Fuel/Lit)", "เติมฟืนและจุดกองไฟอัตโนมัติ", "Refill fuel and light the campfire"},
    ["ตีออร่าดาบ (SwordSwing/Hit)"] = {"Melee Aura (SwordSwing/Hit)", "หันไปหาเป้าใกล้ตัวแล้วยิง remote ดาบ", "Face the nearest enemy and send sword remotes"},
    ["ออร่าหิน (พิกแอกซ์)"] = {"Pickaxe Aura", "ถือพิกแอกซ์ฟามหิน/แร่ใกล้ตัวรัวๆ", "Hold pickaxe and rapidly mine nearby stone/ore"},
    ["Remote Lab (ทดสอบ Remote)"] = {"Remote Lab (test remotes)", "กดเพื่อลองยิง remote ของเกม ดูผลใน F9", "Try game remotes and read the result in F9"},
    ["StatUpgrade"] = {"StatUpgrade", "ลองเรียก remote StatUpgrade โดยไม่ส่งค่า", "Try StatUpgrade with no arguments"},
    ["StatReset"] = {"StatReset", "ลองเรียก remote StatReset", "Try StatReset"},
    ["Gacha.Roll"] = {"Gacha.Roll", "ลองสุ่ม perks Gacha", "Try the perk gacha roll"},
    ["Perks.Request"] = {"Perks.Request", "ลองขอข้อมูล perks", "Try requesting perk data"},
    ["Perks.State"] = {"Perks.State", "ลองขอ state ของ perks", "Try requesting perk state"},
    ["Enhance.Request"] = {"Enhance.Request", "ลองส่งคำขอ Enhance", "Try an Enhance request"},
    ["Shop"] = {"Shop", "ลองเปิดร้านค้า", "Try the shop remote"},
    ["Merchant.Buy"] = {"Merchant.Buy", "ลองซื้อของพ่อค้า", "Try buying from the merchant"},
    ["Craft"] = {"Craft", "ลองคราฟของ", "Try crafting"},
    ["TableCraft"] = {"TableCraft", "ลองคราฟที่โต๊ะ", "Try table crafting"},
    ["RankRemote"] = {"RankRemote", "ลอง remote ยศ/แรงก์", "Try the rank remote"},
    ["AkomSkillRequest"] = {"AkomSkillRequest", "ลอง remote อาคม", "Try the Akom skill remote"},
    ["VoidSpinShot"] = {"VoidSpinShot", "ลอง remote Void Spin", "Try Void Spin shot"},
    ["ExitVote"] = {"ExitVote", "ลองโหวตออกจากรอบ", "Try the exit vote"},
    ["InventoryDrop"] = {"InventoryDrop", "ลองทิ้งของในกระเป๋า", "Try dropping inventory"},
    ["AdminGive"] = {"AdminGive", "ลอง remote แจกของ (น่าจะโดนเช็ก)", "Try the admin give remote (may be checked)"},
    ["Admin.Announce"] = {"Admin.Announce", "ลองประกาศข้อความ", "Try sending an announcement"},
    ["ReviveCorpse"] = {"ReviveCorpse", "ลอง revive", "Try revive"},
    ["ReleaseCorpse"] = {"ReleaseCorpse", "ลองปล่อยร่าง", "Try releasing the corpse"},
    ["BandageSelfHeal"] = {"BandageSelfHeal", "ลองใช้ผ้าพันแผล", "Try self bandage"},
    -- new PASSS888 controls (round 2)
    ["วาปหนีมอน (Safe Warp)"] = {"Safe Warp (escape)", "เมื่อมอน/ผี/บอสเข้ามาใกล้ จะวาปไปจุดที่ปลอดภัย", "Warp to a safe spot when a monster comes near"},
    ["ระยะวาปหนีเมื่อมอนใกล้"] = {"Safe warp distance", "ระยะที่มอนต้องเข้ามาใกล้ก่อนวาปหนี", "Monster distance that triggers the safe warp"},
    ["วาปหนีไปไกลอย่างน้อย"] = {"Safe warp distance (min)", "วาปไปไกลจากจุดอันตรายอย่างน้อย", "Minimum warp distance from danger"},
    ["หน่วงวาปหนี (วินาที)"] = {"Safe warp cooldown", "หน่วงเวลาวาปหนี", "Seconds between safe warps"},
    ["ฟามไม้ด้วย"] = {"Wood tool", "เลือกขวานหรือมีดสำหรับฟามไม้", "Pick axe or knife for wood farm"},
    ["ฟามหินด้วย"] = {"Stone tool", "เลือกพิกแอกซ์สำหรับฟามหิน", "Pick pickaxe for stone farm"},
    ["วาปฟามหีบ (ไม่ต้องเดิน)"] = {"Chest warp farm", "วาปไปหีบอัตโนมัติเมื่อฟามขุดหีบ", "Warp to chests during chest farm"},
    ["ขวาน"] = {"Axe", "ใช้ขวาน", "Use an axe"},
    ["มีด"] = {"Knife", "ใช้มีด", "Use a knife"},
    ["พิกแอกซ์"] = {"Pickaxe", "ใช้พิกแอกซ์", "Use a pickaxe"},
    ["ธนู"] = {"Bow", "ใช้ธนู", "Use a bow"},
    ["ปืนที่จะถือ"] = {"Gun to equip", "เลือกปืนที่จะถืออัตโนมัติ หรือให้เลือกกระบอกที่เก่งสุด", "Choose which gun to auto-equip, or let it pick the best"},
    ["อัตโนมัติ (เก่งสุด)"] = {"Auto (best)", "เลือกกระบอกที่ Enhance สูงสุด", "Pick the gun with the highest enhance level"},
    ["รีโหลดโกง (เร็วสุด)"] = {"Fast reload (cheat)", "บังคับเวลารีโหลดให้สั้นที่สุดและรีโหลดทันที", "Force reload time to be tiny and reload instantly"},
    ["ทำอาหารออโต้ครบวงจร (ตัดไม้/เติมไฟ/ตั้งเตาย่าง/ย่างเนื้อ)"] = {"Full auto cook", "ตัดไม้ เติมฟืน จุดไฟ ตั้งเตาย่างหนึ่งตัว แล้วย่างเนื้อที่เลือก", "Chop wood, fuel and light the fire, set up one stand, then roast selected meat"},
    ["ใช้โคมไฟตอนเริ่มเกม"] = {"Use lantern at start", "กดใช้โคมไฟอัตโนมัติเมื่อเริ่มรอบและตอนกลางคืน", "Use the lantern on round start and at night"},
    ["ความเร็วแฮก (ตัวคูณ)"] = {"Hack speed multiplier", "ปรับความเร็วเดินของแฮก", "Walk speed multiplier for the hack"},
    -- round 3: boss farm / silent gun / auto hit nodes
    ["ฟามบอสออโต้ (Auto Boss Farm)"] = {"Auto Boss Farm", "ฟามบอสทั้ง 4 ตัวอัตโนมัติ", "Automatic farming for the 4 bosses"},
    ["ฟามบอสออโต้"] = {"Auto Boss Farm", "เจอบอสตัวไหนก็จัดการตามวิธีของตัวนั้น", "Handle whichever boss appears"},
    ["ระยะห่างจากเปรต"] = {"Distance from Preta", "ระยะที่พยายามรักษาจากเปรต", "Distance to keep from Preta"},
    ["ความเร็วเดินตอนฟามบอส"] = {"Boss farm move speed", "ความเร็วเดินตอนวนหนีเปรต", "Move speed while kiting Preta"},
    ["รัศมีวนรอบฐาน (เปรต)"] = {"Orbit radius around base", "ระยะวนรอบฐานไม่ให้เกิน", "Maximum orbit radius around the base"},
    ["เสือสมิง: ใช้อาวุธตาม 'อาวุธที่ใช้สกิล' ในหน้า PASSS888"] = {"Saming: uses the skill weapons from the PASSS888 page", "เลือกอาวุธที่จะใช้กับเสือสมิงได้ที่หน้า PASSS888", "Pick Saming weapons on the PASSS888 page"},
    ["ปิดอนิเมชันตอนยิง"] = {"No gun shot animation", "หยุดแอนิเมชันตอนยิงปืน", "Stop gun shot animations"},
    ["ยิงแบบ Silent (ปิดเสียง)"] = {"Silent gun (mute)", "ปิดเสียงปืนตอนยิง", "Mute gun sounds while shooting"},
    ["ตีไม้/หินอัตโนมัติเมื่ออยู่ใกล้"] = {"Auto hit wood/stone", "พออยู่ใกล้ต้นไม้หรือหินจะตีให้อัตโนมัติ", "Auto hit nearby trees or rocks"},
    ["ระยะตีไม้/หิน"] = {"Wood/stone hit range", "ระยะที่เริ่มตีไม้หรือหินอัตโนมัติ", "Range for auto hitting wood or stone"},
}
local XRev = {}
for k, v in pairs(XI18N) do
    if XRev[v[1]] == nil then XRev[v[1]] = k end
end

local function p888TipText(key)
    local e = XI18N[key]
    if not e then return "" end
    if _G.Lang == "en" then return e[3] or e[2] or "" end
    return e[2] or e[3] or ""
end

local tipBox, tipLabel, tipScale, tipKey, tipSeq = nil, nil, nil, nil, 0
local TipTween = game:GetService("TweenService")
local function ensureTipBox()
    if tipBox and tipBox.Parent then return end
    local holder = Library.Holder and Library.Holder.Instance
    if not holder then return end
    -- Liquid Glass: กระจกมืดโปร่งแสง + ขอบแก้วสะท้อนแสง + เงาไล่ระดับ
    tipBox = Instance.new("Frame")
    tipBox.Name = "P888Tooltip"
    tipBox.BackgroundColor3 = Color3.fromRGB(26, 26, 30)
    tipBox.BackgroundTransparency = 0.22
    tipBox.BorderSizePixel = 0
    tipBox.ZIndex = 20000
    tipBox.Visible = false
    tipBox.AutomaticSize = Enum.AutomaticSize.XY
    tipBox.Parent = holder
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 14)
    c.Parent = tipBox
    local s = Instance.new("UIStroke")
    s.Color = Color3.new(1, 1, 1)
    s.Transparency = 0.6
    s.Thickness = 1
    s.LineJoinMode = Enum.LineJoinMode.Round
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = tipBox
    local g = Instance.new("UIGradient")
    g.Rotation = 90
    g.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 180))
    g.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.45, 0.75), NumberSequenceKeypoint.new(1, 0.9)})
    g.Parent = tipBox
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = tipBox
    tipLabel = Instance.new("TextLabel")
    tipLabel.BackgroundTransparency = 1
    local okF, ff = pcall(function() return Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Medium) end)
    tipLabel.FontFace = (okF and ff) or Library.Font or Font.fromEnum(Enum.Font.SourceSansSemibold)
    tipLabel.TextSize = 14
    tipLabel.TextColor3 = Color3.fromRGB(245, 245, 247)
    tipLabel.TextXAlignment = Enum.TextXAlignment.Left
    tipLabel.TextWrapped = true
    tipLabel.Size = UDim2.new(0, 180, 0, 0)
    tipLabel.AutomaticSize = Enum.AutomaticSize.Y
    tipLabel.ZIndex = 20001
    tipLabel.Text = ""
    tipLabel.Parent = tipBox
    tipScale = Instance.new("UIScale")
    tipScale.Scale = 1
    tipScale.Parent = tipBox
end

local function showTip(key)
    if not key or not XI18N[key] then return end
    ensureTipBox()
    if not tipBox then return end
    tipSeq = tipSeq + 1
    tipKey = key
    tipLabel.Text = p888TipText(key)
    local wasVisible = tipBox.Visible
    tipBox.Visible = true
    pcall(function()
        if tipScale then
            if not wasVisible then
                tipScale.Scale = 0.92
                TipTween:Create(tipScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
            end
            TipTween:Create(tipBox, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.22}):Play()
        end
    end)
end

local function hideTipSoon()
    tipSeq = tipSeq + 1
    local my = tipSeq
    task.delay(0.08, function()
        if tipSeq == my and tipBox then
            tipKey = nil
            pcall(function()
                if tipScale then
                    TipTween:Create(tipBox, TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {BackgroundTransparency = 0.6}):Play()
                end
            end)
            task.delay(0.14, function()
                if tipSeq == my and tipBox then tipBox.Visible = false end
            end)
        end
    end)
end

P888_Bind(RunService.RenderStepped, function()
    if not tipBox or not tipBox.Visible then return end
    local mp = P888_UIS:GetMouseLocation()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local w = tipBox.AbsoluteSize.X
    local h = tipBox.AbsoluteSize.Y
    local x = math.min(mp.X + 18, vp.X - w - 8)
    local y = math.min(mp.Y + 22, vp.Y - h - 8)
    tipBox.Position = UDim2.fromOffset(math.max(0, x), math.max(0, y))
end)

local tipHooked = setmetatable({}, { __mode = "k" })
local function hookTip(obj, key)
    if tipHooked[obj] then return end
    tipHooked[obj] = true
    pcall(function()
        obj.MouseEnter:Connect(function() showTip(key) end)
        obj.MouseLeave:Connect(function() hideTipSoon() end)
    end)
end

local function translateText(t)
    if type(t) ~= "string" then return nil end
    if _G.Lang == "en" then
        local e = XI18N[t]
        if e then return e[1] end
    else
        local k = XRev[t]
        if k then return k end
    end
    return nil
end

local function walkI18N()
    ensureTipBox()
    local holder = Library.Holder and Library.Holder.Instance
    if not holder then return end
    for _, d in ipairs(holder:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local t = d.Text
            local nt = translateText(t)
            if nt and nt ~= t then d.Text = nt end
            local key = XI18N[t] and t or (XRev[t] and XRev[t]) or nil
            if key and XI18N[key] and XI18N[key][2] and XI18N[key][2] ~= "" then
                local p = d.Parent
                if p and p ~= holder and (p:IsA("Frame") or p:IsA("TextButton")) then
                    hookTip(p, key)
                end
                hookTip(d, key)
            end
        elseif d:IsA("TextBox") then
            local t = d.PlaceholderText
            local nt = translateText(t)
            if nt and nt ~= t then d.PlaceholderText = nt end
        end
    end
end
_G.P888_WalkI18N = walkI18N

task.spawn(function()
    local gen = getgenv().__P888_GEN
    local lastLang = nil
    while task.wait(1) and getgenv().__P888_GEN == gen do
        if tipKey and tipBox and tipBox.Visible and _G.Lang then
            local nt = p888TipText(tipKey)
            if nt ~= tipLabel.Text then tipLabel.Text = nt end
        end
        -- Only re-walk all UI texts when the language changes (saves lag on page switches)
        if _G.Lang ~= lastLang then
            lastLang = _G.Lang
            pcall(walkI18N)
        end
    end
end)

-- ============================================================
-- PASSS888 feature helpers
-- ============================================================
local function p888Char()
    local c = lp.Character
    if not c then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    return c, h, r
end

local function p888FirstPart(inst)
    if not inst then return nil end
    if inst:IsA("BasePart") then return inst end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") then return d end
    end
    return nil
end

local function p888PartOfPrompt(p)
    local cur = p
    for _ = 1, 4 do
        cur = cur.Parent
        if not cur then return nil end
        if cur:IsA("BasePart") then return cur end
    end
    return nil
end

local function p888Warp(pos)
    local c, h, r = p888Char()
    if not r or not pos then return false end
    local ok = pcall(function() r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end)
    if ok then
        safeNotify("PASSS888", "วาร์ปแล้ว / Warped", 2)
    end
    return ok
end

local function p888WarpDigSite()
    local _, _, r = p888Char()
    local pos = r and r.Position or Vector3.new(0, 0, 0)
    local best, bestD = nil, 1e12
    for _, ch in ipairs(workspace:GetChildren()) do
        if ch.Name == "DigSite" or ch.Name == "DigSites" then
            for _, d in ipairs(ch:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    local txt = string.lower(tostring(d.ActionText or ""))
                    if string.find(txt, "dig", 1, true) or string.find(txt, "chest", 1, true) or string.find(txt, "ขุด", 1, true) then
                        local part = p888PartOfPrompt(d)
                        if part then
                            local dist = (part.Position - pos).Magnitude
                            if dist < bestD then bestD = dist; best = part end
                        end
                    end
                end
            end
        end
    end
    if best then return best.Position end
    return nil
end

local p888RemoteIdx = nil
local function p888FindRemoteByName(name)
    if not p888RemoteIdx then
        p888RemoteIdx = {}
        for _, d in ipairs(P888_RS:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
                local n = string.lower(d.Name)
                if not p888RemoteIdx[n] then p888RemoteIdx[n] = d end
            end
        end
    end
    local r = p888RemoteIdx[string.lower(name)]
    if r and r.Parent then return r end
    p888RemoteIdx = nil
    return nil
end

local function p888FindRemoteByPath(path)
    local cur = P888_RS
    for part in string.gmatch(path, "[^%.]+") do
        local nxt = cur:FindFirstChild(part)
        if not nxt then return nil end
        cur = nxt
    end
    if cur:IsA("RemoteEvent") or cur:IsA("RemoteFunction") or cur:IsA("UnreliableRemoteEvent") then
        return cur
    end
    return nil
end

local function p888TryRemote(path)
    local r = p888FindRemoteByPath(path)
    if not r then
        print("[PASSS888] not found: " .. tostring(path))
        safeNotify("PASSS888", "ไม่พบ remote: " .. tostring(path), 3)
        return
    end
    local ok, res = pcall(function()
        if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
            r:FireServer()
            return "fired"
        else
            return r:InvokeServer()
        end
    end)
    print("[PASSS888] " .. tostring(path) .. " -> " .. tostring(ok) .. " | " .. tostring(res))
    safeNotify("PASSS888", tostring(path) .. " -> " .. tostring(res), 4)
end

local function p888Fire(name, ...)
    local r = p888FindRemoteByName(name)
    if not r then return false end
    local args = { ... }
    pcall(function()
        if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
            r:FireServer(table.unpack(args))
        else
            r:InvokeServer(table.unpack(args))
        end
    end)
    return true
end

-- Only walk speed (adjustable) + freecam. Never touch Stat_* / Perk* combat or stat attributes.
local function p888HackMult()
    local v = tonumber(_G.HackSpeedMult) or 1.5
    if v < 0.8 then v = 0.8 end
    if v > 6 then v = 6 end
    return v
end
local P888_HACK = {
    PerkWalkMultiplier = 1.5,
    PerkMoveMultiplier = 1.5,
    FreecamAllowed = true,
}
local P888_RESTORE = {
    PerkWalkMultiplier = 0.8,
    PerkMoveMultiplier = 0.8,
    FreecamAllowed = false,
}
local function p888ApplyHack()
    P888_HACK.PerkWalkMultiplier = p888HackMult()
    P888_HACK.PerkMoveMultiplier = p888HackMult()
    for k, v in pairs(P888_HACK) do
        if lp:GetAttribute(k) ~= v then pcall(function() lp:SetAttribute(k, v) end) end
    end
end
local function p888RestoreHack()
    for k, v in pairs(P888_RESTORE) do
        pcall(function() lp:SetAttribute(k, v) end)
    end
end
local function p888FillItems(silent)
    for _, k in ipairs({ "DigKey_T1", "DigKey_T2", "DigKey_T3", "Ammo_Rifle", "Ammo_Pistol", "Ammo_Shells", "Ammo_Kot_Rifle", "Ammo_Kot_Pistol", "Ammo_Kot_Shells" }) do
        local v = lp:GetAttribute(k)
        if type(v) == "number" and v < 5000 then pcall(function() lp:SetAttribute(k, 5000) end) end
    end
    local bc = lp:GetAttribute("Bandage_Count")
    if type(bc) == "number" and bc < 999 then pcall(function() lp:SetAttribute("Bandage_Count", 999) end) end
    -- Never touch StatPoints or any Stat_* attribute (it breaks stat upgrades)
    if not silent then safeNotify("PASSS888", "เติมไอเทมแล้ว / Items filled", 2) end
end

local P888_BOSS_TYPE_KW = {
    ["กระสือ"] = {"krasue", "กระสือ"},
    ["กระหัง"] = {"krahang", "กระหัง"},
    ["เปรต"] = {"preta", "เปรต"},
    ["เสือสมิง"] = {"saming", "เสือสมิง"},
    ["Ghoul"] = {"ghoul", "goon", "pop_goon", "gul", "กูล"},
    ["นาเดีย"] = {"nadia", "nadea", "nadee", "นาเดีย"},
}
-- Boss = ONLY the real bosses (Krasue, Krahang, Preta, Saming, Ghoul, Nadia).
-- Folder membership alone (e.g. Ghosts/Boss/Giant Spirit) is NOT a boss.
local function p888BossType(m)
    if not m then return nil end
    -- Ghoul boss model is named "Pop" but carries BossBar="Ghoul"
    local bb = m:GetAttribute("BossBar")
    if type(bb) == "string" and string.lower(bb) == "ghoul" then return "Ghoul" end
    local nbp = m:GetAttribute("NightBossPop")
    if type(nbp) == "string" and string.lower(nbp) == "pop" then return "Ghoul" end
    local n = string.lower(tostring(m.Name))
    for th, kws in pairs(P888_BOSS_TYPE_KW) do
        for _, kw in ipairs(kws) do
            if string.find(n, string.lower(kw), 1, true) then return th end
        end
    end
    return nil
end
local function p888BossAllowed(m)
    local t = p888BossType(m)
    if not t then return false end
    local list = _G.LockCamBossTypes
    if not list or #list == 0 then return true end
    for _, item in ipairs(list) do
        if item == t or item == "ทั้งหมด" then return true end
    end
    return false
end

local function p888NearestMonster(pos, maxD, bossOnly)
    local best, bestPart, bestD, bestHP = nil, nil, maxD, -1
    local seen = {}
    local function consider(m)
        if seen[m] then return end
        seen[m] = true
        if bossOnly and not p888BossAllowed(m) then return end
        if P888H.IsFakeEntity(m) then return end
        if P888H.IsUnderground(m) then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("RootPart") or m.PrimaryPart
            if not (p and p:IsA("BasePart")) then
                for _, d in ipairs(m:GetChildren()) do
                    if d:IsA("BasePart") then p = d break end
                end
            end
            if p then
                local d = (p.Position - pos).Magnitude
                local hp = hum.MaxHealth or 0
                local pick = false
                if not best then
                    pick = true
                elseif bestD - d > 25 then
                    pick = true
                elseif math.abs(d - bestD) <= 25 and bossOnly and hp > bestHP then
                    pick = true
                end
                if pick then bestD = d; best = m; bestPart = p; bestHP = hp end
            end
        end
    end
    local function scan(folder)
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Folder") then
                scan(m)
            elseif m:IsA("Model") then
                consider(m)
            end
        end
    end
    for _, fn in ipairs({ "Beasts", "Bandits", "Ghosts" }) do
        local folder = workspace:FindFirstChild(fn)
        if folder then scan(folder) end
    end
    local preta = workspace:FindFirstChild("Preta")
    if preta and preta:IsA("Model") then consider(preta) end
    -- top-level boss models (Preta and the 4 named bosses only)
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") and not seen[m] then
            local t = p888BossType(m)
            if t then consider(m) end
        end
    end
    return best, bestPart
end

-- Any monster near (ghosts, bosses, bandits, beasts) for Safe Warp
local function p888AnyMonsterNear(pos, maxD)
    return p888NearestMonster(pos, maxD, false)
end

-- ===== Auto Skill (Z / X / C) =====
local P888_WEAPON_KW = {"sword", "dagger", "knife", "machete", "katana", "khmer", "yantra", "akom", "duo", "gun", "rifle", "pistol", "shotgun", "barrel", "bow", "musket", "axe", "staff", "spear", "club", "ดาบ", "มีด", "ขวาน", "ปืน", "หอก", "กระบอง"}
local P888_NONWEAPON_KW = {"pickaxe", "pick", "shovel", "spade", "bandage", "key", "meat", "ammo", "horn", "heart", "scale", "lantern", "hammer", "food", "torch", "herb", "potion", "bait", "rope", "cloth", "fuel", "bucket", "water", "map", "compass", "เนื้อ", "กุญแจ", "พลั่ว", "สมุนไพร", "เชือก", "คบไฟ", "ยา"}
local function p888IsWeaponTool(t)
    if not t:IsA("Tool") then return false end
    if matchesAnyKeyword(t.Name, P888_NONWEAPON_KW) then return false end
    if matchesAnyKeyword(t.Name, P888_WEAPON_KW) then return true end
    -- Any other tool that is not food or a consumable counts as a weapon too.
    if t:GetAttribute("Consumable") ~= nil or t:GetAttribute("Meat") ~= nil or t:GetAttribute("Cooked") ~= nil or t:GetAttribute("Burnt") ~= nil then return false end
    return true
end
local function p888AllWeaponTools()
    local out, seen = {}, {}
    local function addCont(cont)
        if not cont then return end
        for _, t in ipairs(cont:GetChildren()) do
            if p888IsWeaponTool(t) and not seen[t] then
                seen[t] = true
                out[#out + 1] = t
            end
        end
    end
    local c = lp.Character
    addCont(c)
    addCont(lp:FindFirstChild("Backpack"))
    return out
end
local function p888WeaponChoices()
    local names, seen = {"ทั้งหมด"}, {["ทั้งหมด"] = true}
    for _, t in ipairs(p888AllWeaponTools()) do
        if not seen[t.Name] then seen[t.Name] = true names[#names + 1] = t.Name end
    end
    return names
end
local function p888SelectedTools()
    local all = p888AllWeaponTools()
    if #all == 0 then return {} end
    local sel = _G.SkillWeapons
    local useAll = (not sel) or #sel == 0
    if not useAll then
        for _, s in ipairs(sel) do if s == "ทั้งหมด" then useAll = true break end end
    end
    local out = {}
    if useAll then
        out = all
    else
        for _, t in ipairs(all) do
            for _, s in ipairs(sel) do
                if string.find(string.lower(t.Name), string.lower(s), 1, true) then out[#out + 1] = t break end
            end
        end
    end
    if _G.SkillMode == "อาวุธเดียว" and #out > 1 then return { out[1] } end
    return out
end
local function p888SkillReady(tool)
    if _G.P888 and _G.P888.NoSkillCD then return true end
    local n = string.lower(tool.Name)
    local prefix = nil
    if string.find(n, "khmer", 1, true) then prefix = "khmer"
    elseif string.find(n, "akom", 1, true) then prefix = "akom"
    elseif string.find(n, "yantra", 1, true) or string.find(n, "axe", 1, true) then prefix = "axe"
    elseif string.find(n, "duo", 1, true) then prefix = "duo"
    elseif string.find(n, "tiger", 1, true) then prefix = "tiger" end
    if not prefix then return true end
    local hasAny, anyReady = false, false
    local okA, attrs = pcall(function() return lp:GetAttributes() end)
    if okA and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if type(v) == "number" then
                local kl = string.lower(k)
                if string.find(kl, prefix, 1, true) and string.find(kl, "readyat", 1, true) then
                    hasAny = true
                    local now = (v > 1e9) and workspace:GetServerTimeNow() or os.clock()
                    if v <= 0 or now >= v then anyReady = true end
                end
            end
        end
    end
    if hasAny and not anyReady then return false end
    return true
end
local function p888PressKey(kc)
    pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
    task.delay(0.14, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
end
local function p888TapSkillKey(kc)
    -- Try both the executor key helper and VirtualInputManager so Z / X / C skills always register.
    local name = kc.Name
    if type(keypress) == "function" then
        pcall(function() keypress(name) end)
    elseif type(keyclick) == "function" then
        pcall(function() keyclick(name) end)
    end
    p888PressKey(kc)
end

local function p888ClickSkillGui(letter)
    local ok, clicked = pcall(function()
        local pg = lp:FindFirstChild("PlayerGui")
        if not pg then return false end
        local target = string.upper(tostring(letter or ""))
        local function norm(s) return string.upper(string.gsub(tostring(s or ""), "%s", "")) end
        local function clickGui(d)
            if not d or not d.Parent then return false end
            if not d:IsA("GuiObject") then return false end
            if not d.Visible then return false end
            local sz = d.AbsoluteSize
            if sz.X < 12 or sz.Y < 12 then return false end
            local vim = VirtualInputManager
            local cx = d.AbsolutePosition.X + sz.X * 0.5
            local cy = d.AbsolutePosition.Y + sz.Y * 0.5
            pcall(function() vim:SendMouseButtonEvent(cx, cy, 0, true, 1, game) end)
            task.delay(0.08, function()
                pcall(function() vim:SendMouseButtonEvent(cx, cy, 0, false, 1, game) end)
            end)
            return true
        end
        -- Only click the skill slot frame shown on screen for this key.
        -- Do not fall back to random buttons in PlayerGui (that caused wrong presses).
        for _, sn in ipairs({"SkillBarHUD", "GunSkillHUD"}) do
            local hud = pg:FindFirstChild(sn)
            if hud then
                for _, d in ipairs(hud:GetDescendants()) do
                    if d:IsA("Frame") and d.Visible then
                        local hasKey = false
                        for _, c in ipairs(d:GetDescendants()) do
                            if (c:IsA("TextLabel") or c:IsA("TextBox")) and norm(c.Text) == target then
                                hasKey = true
                                break
                            end
                        end
                        if hasKey and clickGui(d) then return true end
                    end
                    if d:IsA("GuiButton") and d.Visible and norm(d.Text) == target then
                        if clickGui(d) then return true end
                    end
                end
            end
        end
        return false
    end)
    return ok and clicked
end

local function p888FireSkillRemote(tool, targetPart)
    local rs = game:GetService("ReplicatedStorage")
    local sys = rs and rs:FindFirstChild("Systems")
    if not sys then return false end
    local n = string.lower(tool.Name)
    local fired = false
    local skills = sys:FindFirstChild("Skills")
    if matchesAnyKeyword(n, {"akom", "อาคม"}) then
        for _, rn in ipairs({"AkomSkillRequest", "AkomSkill2Request"}) do
            local ak = skills and skills:FindFirstChild(rn)
            if ak then
                pcall(function()
                    if ak:IsA("RemoteEvent") then ak:FireServer(tool) else ak:InvokeServer(tool) end
                end)
                fired = true
            end
        end
    end
    local combat = sys:FindFirstChild("Combat")
    local remotes = combat and combat:FindFirstChild("Remotes")
    if remotes then
        local function fire(rn)
            local r = remotes:FindFirstChild(rn)
            if r then
                pcall(function()
                    if r:IsA("RemoteEvent") then r:FireServer() else r:InvokeServer() end
                end)
                fired = true
            end
        end
        if matchesAnyKeyword(n, {"khmer", "yantra", "เขมร"}) then
            local dir = Vector3.new(0, 0, 1)
            local root = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if targetPart and targetPart.Parent and root then
                local d = (targetPart.Position - root.Position)
                if d.Magnitude > 0.1 then dir = d.Unit end
            end
            local ks = remotes:FindFirstChild("KhmerSlash")
            if ks then
                pcall(function() ks:FireServer("Cast", dir) end)
                fired = true
            end
            fire("KhmerSkill")
        end
        if matchesAnyKeyword(n, {"void", "spin", "orb"}) then
            fire("VoidSpinShot")
            fire("VoidOrb")
        end
        if matchesAnyKeyword(n, {"sword", "ดาบ", "katana", "saber"}) then
            local ss = remotes:FindFirstChild("SwordSkill")
            if ss then
                pcall(function()
                    if ss:IsA("RemoteEvent") then ss:FireServer(tool) else ss:InvokeServer(tool) end
                end)
                fired = true
            end
        end
        if matchesAnyKeyword(n, {"duo", "คู่", "คู"}) then
            fire("DuoSpin")
            fire("DuoV")
            fire("DuoGunsShot")
        end
        if matchesAnyKeyword(n, {"axe", "ขวาน"}) then
            local ax = remotes:FindFirstChild("AxeThrow")
            if ax then
                local dir = Vector3.new(0, 0, 1)
                local root = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if targetPart and targetPart.Parent and root then
                    local d = (targetPart.Position - root.Position)
                    if d.Magnitude > 0.1 then dir = d.Unit end
                end
                pcall(function() ax:FireServer("Cast") end)
                task.delay(0.05, function() pcall(function() ax:FireServer("Throw", dir) end) end)
                pcall(function() ax:FireServer("SlamCast") end)
                task.delay(0.1, function() pcall(function() ax:FireServer("Slam") end) end)
                fired = true
            end
        end
    end
    return fired
end
local function p888IsStunned(h, c)
    if not h then return false end
    local ok, st = pcall(function() return h:GetState() end)
    if ok then
        if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown
            or st == Enum.HumanoidStateType.PlatformStanding or st == Enum.HumanoidStateType.GettingUp then
            return true
        end
    end
    if h.PlatformStand or h.Sit then return true end
    if c then
        local okA, attrs = pcall(function() return c:GetAttributes() end)
        if okA and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                local kl = string.lower(k)
                -- Ignore immunity / ragdoll-id / ended-at attributes (they are not stun timers).
                if not string.find(kl, "immune", 1, true) and not string.find(kl, "ragdollid", 1, true)
                    and not string.find(kl, "ragdollend", 1, true) and not string.find(kl, "stunresist", 1, true)
                    and not string.find(kl, "knockstamp", 1, true) then
                    if string.find(kl, "stun", 1, true) or string.find(kl, "ragdoll", 1, true) then
                        if type(v) == "boolean" and v then return true end
                        if type(v) == "number" and v > 1 then
                            local now = (v > 1e9) and os.time() or os.clock()
                            if now < v then return true end
                        end
                    end
                end
            end
        end
    end
    return false
end
P888H.skillDiag = function(msg)
    local nowD = os.clock()
    if nowD - (_G._p888SkillDiagAt or 0) >= 3 then
        _G._p888SkillDiagAt = nowD
        safeNotify("PASSS888", "Auto Skill: " .. tostring(msg), 2)
    end
end
local p888SkillCD = {}
local p888SkillKeyIdx = 0
local p888LastSkillAt = 0
local p888LastRotateAt = 0

local function p888VisibleSkillKeys()
    -- Return visible skill keys in a FIXED priority order so rotation Z -> X -> ... is stable.
    local priority = {"Z", "X", "C", "V", "F", "G", "R"}
    local seen = {}
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local hud = pg and pg:FindFirstChild("SkillBarHUD")
    if hud then
        for _, d in ipairs(hud:GetDescendants()) do
            if d:IsA("Frame") and d.Visible then
                for _, c in ipairs(d:GetDescendants()) do
                    if (c:IsA("TextLabel") or c:IsA("TextBox")) then
                        local t = string.upper(string.gsub(tostring(c.Text or ""), "%s", ""))
                        for _, p in ipairs(priority) do
                            if t == p then seen[p] = true end
                        end
                    end
                end
            end
        end
    end
    local out = {}
    for _, p in ipairs(priority) do
        if seen[p] then out[#out + 1] = p end
    end
    -- GunSkillHUD may expose F/G too
    local gud = pg and pg:FindFirstChild("GunSkillHUD")
    if gud then
        for _, p in ipairs(priority) do
            if not seen[p] then
                for _, d in ipairs(gud:GetDescendants()) do
                    if d:IsA("Frame") and d.Visible then
                        for _, c in ipairs(d:GetDescendants()) do
                            if (c:IsA("TextLabel") or c:IsA("TextBox")) then
                                local t = string.upper(string.gsub(tostring(c.Text or ""), "%s", ""))
                                if t == p then seen[p] = true end
                            end
                        end
                    end
                end
                if seen[p] then out[#out + 1] = p end
            end
        end
    end
    if #out == 0 then out = {"Z", "X", "C"} end
    return out
end

local function p888TryUseSkill(tPart, now)
    local c, h, r = p888Char()
    if not (h and r and c and h.Health > 0) then return end
    if p888IsStunned(h, c) then
        for ck in pairs(p888SkillCD) do p888SkillCD[ck] = 0 end
        return
    end
    local tools = p888SelectedTools()
    if #tools == 0 then
        if now - (_G._p888SkillNoToolAt or 0) >= 5 then
            _G._p888SkillNoToolAt = now
            safeNotify("PASSS888", "Auto Skill: ไม่พบอาวุธที่เลือก - ตั้ง \"อาวุธที่ใช้สกิล\" เป็น ทั้งหมด", 2.5)
        end
        return
    end
    local cur = c:FindFirstChildOfClass("Tool")
    local pick
    if _G.SkillMode == "อาวุธเดียว" then
        pick = tools[1]
    else
        for _, t in ipairs(tools) do
            if p888SkillReady(t) then pick = t break end
        end
        pick = pick or tools[1]
    end
    if not pick then return end
    local noCD = _G.P888 and _G.P888.NoSkillCD
    if noCD then
        -- ล้างค่า readyat ฝั่งไคลเอนต์ (เซิร์ฟเวอร์อาจยังมีคูลดาวน์ของมันเอง)
        for _, obj in ipairs({ lp, c }) do
            pcall(function()
                if not obj then return end
                local okA, attrs = pcall(function() return obj:GetAttributes() end)
                if okA and type(attrs) == "table" then
                    for k, v in pairs(attrs) do
                        if type(v) == "number" and string.find(string.lower(k), "readyat", 1, true) then
                            pcall(function() obj:SetAttribute(k, 0) end)
                        end
                    end
                end
            end)
        end
    end
    local busy = (now - p888LastSkillAt) < (noCD and 0.01 or 0.3)
    if cur ~= pick then
        -- do not swap weapons in the middle of a skill animation
        if not busy then pcall(function() h:EquipTool(pick) end) end
        P888H.skillDiag("กำลังถืออาวุธ: " .. tostring(cur and cur.Name or "ไม่มี") .. " → เปลี่ยนเป็น " .. tostring(pick.Name))
        return
    end
    if tPart and tPart.Parent and (now - p888LastRotateAt) >= 0.25 then
        p888LastRotateAt = now
        local dir = tPart.Position - r.Position
        if dir.Magnitude > 1 then
            local flat = Vector3.new(tPart.Position.X, r.Position.Y, tPart.Position.Z)
            local flatDir = flat - r.Position
            if flatDir.Magnitude > 0.5 and r.CFrame.LookVector:Dot(flatDir.Unit) < 0.94 then
                pcall(function() r.CFrame = CFrame.lookAt(r.Position, flat) end)
            end
        end
    end
    if p888SkillReady(pick) then
        local skillKeys = p888VisibleSkillKeys()
        local keyEnums = {}
        for _, k in ipairs(skillKeys) do
            local e = Enum.KeyCode[k]
            if e then keyEnums[#keyEnums + 1] = e end
        end
        if #keyEnums == 0 then keyEnums = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C } end
        -- เริ่มจาก key ถัดไปจากที่กดล่าสุด เพื่อให้กด Z แล้วตามด้วย X แน่นอน
        local startIdx = p888SkillKeyIdx
        local pressed = false
        for i = 1, #keyEnums do
            local ki = (startIdx + i) % #keyEnums
            if ki == 0 then ki = #keyEnums end
            local kc = keyEnums[ki]
            local ck = pick.Name .. "_" .. kc.Name
            if now >= (p888SkillCD[ck] or 0) then
                p888SkillKeyIdx = ki
                p888SkillCD[ck] = now + (noCD and 0.05 or 0.45)
                p888LastSkillAt = now
                p888TapSkillKey(kc)
                pcall(p888ClickSkillGui, kc.Name)
                pcall(p888FireSkillRemote, pick, tPart)
                if now - (_G._p888SkillNotifyAt or 0) >= 2.5 then
                    _G._p888SkillNotifyAt = now
                    safeNotify("PASSS888", "กดสกิล " .. tostring(kc.Name) .. " (" .. tostring(pick.Name) .. ")", 1.5)
                end
                pressed = true
                break
            end
        end
        if not pressed then
            -- ทุก key ยังคูลดาวน์: รีเซ็ต CD เล็กน้อยเพื่อไม่ให้ค้าง
            for _, kc in ipairs(keyEnums) do
                local ck = pick.Name .. "_" .. kc.Name
                if (p888SkillCD[ck] or 0) - now < 0.15 then p888SkillCD[ck] = now end
            end
        end
    else
        P888H.skillDiag("สกิล " .. tostring(pick.Name) .. " ยังไม่พร้อม (คูลดาวน์)")
    end
end

task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.08) and getgenv().__P888_GEN == gen do
        if _G.AutoSkill then
            if _G.AutoBossFarm then
                P888H.skillDiag("AutoBossFarm เปิดอยู่ - สกิลจะกดตอนตีบอส")
            else
            pcall(function()
                local c, h, r = p888Char()
                if not (h and r and c and h.Health > 0) then
                    P888H.skillDiag("ไม่พบตัวละคร หรือตัวละครตาย")
                    return
                end
                if true then
                    local now = os.clock()
                    if p888IsStunned(h, c) then
                        for ck in pairs(p888SkillCD) do p888SkillCD[ck] = 0 end
                        P888H.skillDiag("ตัวละครติดสตัน/ragdoll อยู่")
                        return
                    end
                    local useNow = _G.SkillAlways
                    local target, tPart
                    if _G.LockCamBoss then
                        target, tPart = p888NearestMonster(r.Position, 5000, true)
                        -- Boss lock on: always press the skill while the boss is targetable.
                        if target then useNow = true end
                    end
                    local mob, mobPart = p888NearestMonster(r.Position, _G.SkillRange or 25, false)
                    if not mob then
                        -- Also check every entity the scanner found (animals and other folders).
                        local bestD = tonumber(_G.SkillRange) or 25
                        for obj, data in pairs(scannedEntities) do
                            if obj and obj.Parent and not P888H.IsFakeEntity(obj) and not P888H.IsUnderground(obj) then
                                local hum = data.Humanoid or obj:FindFirstChildOfClass("Humanoid")
                                local alive = false
                                if hum then alive = hum.Health > 0 else alive = (tonumber(obj:GetAttribute("Health")) or 1) > 0 end
                                if alive then
                                    local p = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj.PrimaryPart
                                    if p then
                                        local d = (p.Position - r.Position).Magnitude
                                        if d <= bestD then
                                            bestD = d
                                            mob, mobPart = obj, p
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if mob then
                        useNow = true
                        if not tPart then target, tPart = mob, mobPart end
                    elseif useNow and not tPart then
                        local farMob, farPart = p888NearestMonster(r.Position, 5000, false)
                        if farMob then target, tPart = farMob, farPart end
                    end
                    if useNow then
                        p888TryUseSkill(tPart, now)
                    else
                        P888H.skillDiag("ไม่มีมอนในระยะ " .. tostring(_G.SkillRange or 25) .. " สตัด (เพิ่มระยะ หรือเปิด 'ไม่ดูระยะ')")
                    end
                end
            end)
            end
        end
    end
end)

-- ===== Auto Boss Farm =====
local p888BossReloadAt = 0
local function p888BaseCenter()
    for _, name in ipairs({"LadderPromptBase", "HunterCamp", "CraftTableAnchor", "UpTree"}) do
        local p = p888FirstPart(workspace:FindFirstChild(name))
        if p then return p.Position end
    end
    return nil
end
local function p888GroundSpot()
    local p = p888FirstPart(workspace:FindFirstChild("LadderPromptBase"))
    if p then return p.Position end
    p = p888FirstPart(workspace:FindFirstChild("CraftTableAnchor"))
    if p then return p.Position end
    p = p888FirstPart(workspace:FindFirstChild("SpawnLocation"))
    if p then return p.Position end
    return nil
end
local function p888FindBossOfType(th)
    local bestM, bestP, bestD = nil, nil, math.huge
    local _, _, r = p888Char()
    local pos = r and r.Position or Vector3.new(0, 0, 0)
    local bestScore = -1
    local function check(m)
        if not m or not m:IsA("Model") then return end
        if p888BossType(m) ~= th then return end
        if P888H.IsFakeEntity(m) or P888H.IsUnderground(m) then return end
        local hum = m:FindFirstChildOfClass("Humanoid")
        if not (hum and hum.Health > 0) then return end
        local p = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("RootPart") or m.PrimaryPart
        if not (p and p:IsA("BasePart")) then p = p888FirstPart(m) end
        if p then
            local d = (p.Position - pos).Magnitude
            local parts = 0
            for _, g in ipairs(m:GetDescendants()) do if g:IsA("BasePart") then parts = parts + 1 end end
            -- Real Saming body has more max HP and parts than its fake copy.
            local score = (hum.MaxHealth or 0) * 1000 + parts
            local preferScore = (th == "เสือสมิง")
            if preferScore then
                if not bestM or score > bestScore then
                    bestScore = score; bestD = d; bestM = m; bestP = p
                end
            elseif not bestM or d < bestD - 25 then
                bestD = d; bestScore = score; bestM = m; bestP = p
            elseif d <= bestD + 25 and score > bestScore then
                bestScore = score; bestM = m; bestP = p
            end
        end
    end
    local function scan(cont, depth)
        if not cont or depth > 3 then return end
        for _, ch in ipairs(cont:GetChildren()) do
            if ch:IsA("Folder") then scan(ch, depth + 1)
            elseif ch:IsA("Model") then check(ch) end
        end
    end
    local ghosts = workspace:FindFirstChild("Ghosts")
    if ghosts then scan(ghosts, 0) end
    local preta = workspace:FindFirstChild("Preta")
    if preta then check(preta) end
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") then check(m) end
    end
    return bestM, bestP
end
local function p888GoGround(r)
    local gp = p888GroundSpot()
    if gp and (r.Position - gp).Magnitude > 35 then
        pcall(function() r.CFrame = CFrame.new(gp + Vector3.new(0, 4, 0)) end)
        return true
    end
    return false
end
local function p888MoveForGun(h, r, tPart)
    if not (tPart and tPart.Parent) then return end
    local gunRange = tonumber(_G.GunRange) or 800
    local dist = (tPart.Position - r.Position).Magnitude
    if dist > gunRange then
        pcall(function() h:MoveTo(tPart.Position) end)
    else
        pcall(function() h:Move(Vector3.zero, false) end)
    end
end
local function p888BossShootGun(tPart, now)
    local c, h, r = p888Char()
    if not (c and h and r and tPart and tPart.Parent) then return end
    local gun = c:FindFirstChildOfClass("Tool")
    if not P888H.IsGun(gun) then
        gun = P888H.PickGun()
        if gun then
            equipToolNow(gun)
            gun = c:FindFirstChildOfClass("Tool")
        end
    end
    if not P888H.IsGun(gun) then return end
    local gunRange = tonumber(_G.GunRange) or 800
    if (tPart.Position - r.Position).Magnitude > gunRange then return end
    local aimPos = P888H.AimPoint(tPart, r) or tPart.Position
    _G._p888GunAimPart = tPart
    _G._p888GunAimAt = now
    pcall(function()
        r.CFrame = CFrame.lookAt(r.Position, Vector3.new(aimPos.X, r.Position.Y, aimPos.Z))
    end)
    if _G.GunFastReload then
        pcall(function()
            local dur = lp:GetAttribute("GunReloadDuration")
            if type(dur) == "number" and dur > 0.05 then lp:SetAttribute("GunReloadDuration", 0.05) end
            local ends = lp:GetAttribute("GunReloadEndsAt")
            if type(ends) == "number" and ends > 0 then lp:SetAttribute("GunReloadEndsAt", 0) end
        end)
    end
    _G._p888GunSilenceUntil = os.clock() + 0.6
    P888H.StopGunAnim(h)
    if _G.NoGunAnim or _G.SilentGun then
        P888H.SilenceGun(c, h, gun)
    end
    local mag = gun:GetAttribute("Mag")
    if type(mag) == "number" and mag <= 0 and (_G.AutoReload or _G.GunFastReload) then
        if now - p888BossReloadAt >= (_G.GunFastReload and 0.25 or 0.8) then
            p888BossReloadAt = now
            local gr = p888FindRemoteByPath("Systems.Combat.Remotes.GunReload")
            if gr then pcall(function() gr:FireServer(gun) end) end
            pcall(function() VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game) end)
            task.delay(0.04, function()
                pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game) end)
            end)
        end
        return
    end
    if _G.GunCamLock then
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aimPos) end
        end)
    end
    pcall(function() gun:Activate() end)
    task.defer(function() pcall(function() P888H.StopGunAnim(h) end) end)
    if _G.NoGunAnim or _G.SilentGun then
        task.defer(function() pcall(function() P888H.SilenceGun(c, h, gun) end) end)
    end
end

task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.12) and getgenv().__P888_GEN == gen do
        if _G.AutoBossFarm then
            pcall(function()
                local c, h, r = p888Char()
                if not (h and r and c and h.Health > 0) then return end
                local now = os.clock()
                local bType, bModel, bPart
                for _, th in ipairs({"กระสือ", "กระหัง", "เปรต", "เสือสมิง", "Ghoul", "นาเดีย"}) do
                    local m, p = p888FindBossOfType(th)
                    if m then bType = th bModel = m bPart = p break end
                end
                if not bType then
                    local wantSpeed = _G.AutoFarm and (_G.FarmWalkSpeed or 32) or 16
                    if h.WalkSpeed ~= wantSpeed then h.WalkSpeed = wantSpeed end
                    return
                end
                if bType == "กระสือ" or bType == "Ghoul" then
                    if h.WalkSpeed ~= 16 then h.WalkSpeed = 16 end
                    p888MoveForGun(h, r, bPart)
                    p888BossShootGun(bPart, now)
                elseif bType == "กระหัง" then
                    if p888GoGround(r) then return end
                    if h.WalkSpeed ~= 16 then h.WalkSpeed = 16 end
                    p888MoveForGun(h, r, bPart)
                    p888BossShootGun(bPart, now)
                elseif bType == "เปรต" then
                    if p888GoGround(r) then return end
                    local speed = math.max(16, tonumber(_G.BossKiteSpeed) or 70)
                    h.WalkSpeed = speed
                    local keep = tonumber(_G.BossKeepDist) or 45
                    local orbitR = tonumber(_G.BossOrbitRadius) or 80
                    local basePos = p888BaseCenter()
                    if basePos and bPart then
                        local flat = Vector3.new(r.Position.X, basePos.Y, r.Position.Z)
                        local toBase = flat - basePos
                        local distBase = toBase.Magnitude
                        local radial = distBase > 0.1 and toBase.Unit or Vector3.new(1, 0, 0)
                        local tangent = Vector3.new(-radial.Z, 0, radial.X)
                        local toBoss = Vector3.new(bPart.Position.X - r.Position.X, 0, bPart.Position.Z - r.Position.Z)
                        local distBoss = toBoss.Magnitude
                        local moveDir = tangent
                        if distBoss < keep and distBoss > 0.1 then
                            moveDir = (tangent * 0.5 - toBoss.Unit * 1.5).Unit
                        elseif distBase > orbitR then
                            moveDir = (-radial * 1.3 + tangent * 0.8).Unit
                        elseif distBase < orbitR * 0.45 then
                            moveDir = (radial * 1.2 + tangent * 0.8).Unit
                        end
                        pcall(function() h:Move(moveDir, false) end)
                        local extra = (speed - 16) * 0.12
                        if extra > 0 then
                            pcall(function() r.CFrame = r.CFrame + moveDir * extra end)
                        end
                        p888BossShootGun(bPart, now)
                    end
                elseif bType == "เสือสมิง" then
                    if p888GoGround(r) then return end
                    local wantSpeed = _G.AutoFarm and (_G.FarmWalkSpeed or 32) or 16
                    if h.WalkSpeed ~= wantSpeed then h.WalkSpeed = wantSpeed end
                    -- เข้าใกล้บอสจริง: ถ้าไกลให้วาร์ปเข้าใกล้ แล้ววิ่งตาม
                    if bPart and bPart.Parent then
                        local dist = (bPart.Position - r.Position).Magnitude
                        if dist > 12 then
                            pcall(function()
                                local dir = (r.Position - bPart.Position)
                                if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, 1) end
                                r.CFrame = CFrame.new(bPart.Position + dir.Unit * 6 + Vector3.new(0, 3, 0))
                            end)
                        end
                        pcall(function() h:MoveTo(bPart.Position) end)
                    end
                    p888TryUseSkill(bPart, now)
                elseif bType == "นาเดีย" then
                    if p888GoGround(r) then return end
                    if h.WalkSpeed ~= 16 then h.WalkSpeed = 16 end
                    p888MoveForGun(h, r, bPart)
                    local curTool = c:FindFirstChildOfClass("Tool")
                    if (curTool and P888H.IsGun(curTool)) or #P888H.GunChoices() > 0 then
                        p888BossShootGun(bPart, now)
                    else
                        p888TryUseSkill(bPart, now)
                    end
                end
            end)
        end
    end
end)

-- ===== Auto hit wood / stone nodes when nearby =====
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.2) and getgenv().__P888_GEN == gen do
        if _G.AutoHitNodes then
            pcall(function()
                local c, h, r = p888Char()
                if not (h and r and c and h.Health > 0) then return end
                local range = tonumber(_G.AutoHitRange) or 10
                local targetObj, targetCat, bestD = nil, nil, range
                for obj, data in pairs(scannedEntities) do
                    if obj and obj.Parent and (data.Category == "Wood" or data.Category == "Ore") then
                        local p = getModelPivotPos(obj)
                        if p then
                            local d = (p - r.Position).Magnitude
                            if d < bestD then bestD = d targetObj = obj targetCat = data.Category end
                        end
                    end
                end
                if not targetObj then return end
                local tPos = getModelPivotPos(targetObj)
                if not tPos then return end
                local toolKw
                if targetCat == "Wood" then
                    if _G.WoodToolMode == "มีด" then
                        toolKw = {"knife", "dagger", "machete", "มีด"}
                    elseif _G.WoodToolMode == "อัตโนมัติ" then
                        toolKw = {"axe", "ขวาน", "khmer", "yantra", "knife", "dagger", "machete", "มีด"}
                    else
                        toolKw = {"axe", "ขวาน", "khmer", "yantra"}
                    end
                else
                    toolKw = {"pickaxe", "pick", "steel pickaxe", "พิกแอกซ์"}
                end
                local cur = c:FindFirstChildOfClass("Tool")
                if not (cur and matchesAnyKeyword(cur.Name, toolKw)) then
                    local t = findToolByKeywords(toolKw, {"ammo", "shells", "sword", "gun", "rifle", "pistol"}, true)
                    if t then
                        equipToolNow(t)
                        cur = c:FindFirstChildOfClass("Tool")
                    end
                end
                pcall(function()
                    r.CFrame = CFrame.lookAt(r.Position, Vector3.new(tPos.X, r.Position.Y, tPos.Z))
                end)
                if cur then
                    pcall(function() cur:Activate() end)
                    if matchesAnyKeyword(cur.Name, {"khmer", "yantra", "axe", "ขวาน"}) then
                        local ks = p888FindRemoteByPath("Systems.Combat.Remotes.KhmerSlash")
                        if ks then pcall(function() ks:FireServer(1, {targetObj}) end) end
                    end
                end
            end)
        end
    end
end)

-- ===== Gun FX loop: keep gun animations/sounds off while firing =====
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.1) and getgenv().__P888_GEN == gen do
        if _G.NoGunAnim or _G.SilentGun then
            pcall(function()
                local c, h = p888Char()
                local tool = c and c:FindFirstChildOfClass("Tool")
                if tool and P888H.IsGun(tool) then
                    P888H.SilenceGun(c, h, tool)
                end
            end)
        end
    end
end)

-- ===== Boss camera lock =====
local p888CamPart, p888CamAt = nil, 0
P888_Bind(game:GetService("RunService").RenderStepped, function()
    if not _G.LockCamBoss then p888CamPart = nil return end
    local now = os.clock()
    if now - p888CamAt > 0.4 then
        p888CamAt = now
        local _, _, r = p888Char()
        if r then
            local _, part = p888NearestMonster(r.Position, 5000, true)
            p888CamPart = part
        else
            p888CamPart = nil
        end
    end
    if p888CamPart and (not p888CamPart.Parent or P888H.IsFakeEntity(p888CamPart) or P888H.IsUnderground(p888CamPart)) then
        p888CamPart = nil
    end
    if p888CamPart and p888CamPart.Parent then
        local cam = workspace.CurrentCamera
        if cam then
            pcall(function() cam.CFrame = CFrame.lookAt(cam.CFrame.Position, p888CamPart.Position) end)
        end
    end
end)

-- ===== Sanity lock (smooth, no flicker) =====
local p888SanityOrig = nil
local p888SanityGuiOrig = {}
local p888SanityColorOrig = nil
local function p888SanityTick()
    local mx = lp:GetAttribute("MaxSanity")
    if type(mx) ~= "number" or mx <= 0 then mx = 100 end
    if not p888SanityOrig then
        p888SanityOrig = {}
        pcall(function()
            local sc = Lighting:FindFirstChild("SanityColor")
            if sc and sc:IsA("PostEffect") then
                p888SanityColorOrig = sc.Enabled
                sc.Enabled = false
            end
        end)
    end
    if lp:GetAttribute("Sanity") ~= mx then pcall(function() lp:SetAttribute("Sanity", mx) end) end
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and matchesAnyKeyword(gui.Name, {"sanity", "vignette", "hallucination", "madness"}) then
                if p888SanityGuiOrig[gui] == nil then p888SanityGuiOrig[gui] = gui.Enabled end
                if gui.Enabled then gui.Enabled = false end
            end
        end
    end
end
local function p888SanityRestore()
    if p888SanityOrig then
        for k, v in pairs(p888SanityOrig) do
            if v ~= nil then pcall(function() lp:SetAttribute(k, v) end) end
        end
        p888SanityOrig = nil
    end
    for gui, was in pairs(p888SanityGuiOrig) do
        if gui and gui.Parent then pcall(function() gui.Enabled = was end) end
    end
    p888SanityGuiOrig = {}
    if p888SanityColorOrig ~= nil then
        pcall(function()
            local sc = Lighting:FindFirstChild("SanityColor")
            if sc and sc:IsA("PostEffect") then sc.Enabled = p888SanityColorOrig end
        end)
        p888SanityColorOrig = nil
    end
end
P888_Bind(game:GetService("RunService").RenderStepped, function()
    if _G.P888 and _G.P888.SanityLock then pcall(p888SanityTick) end
end)

-- ===== Safe Warp: warp away when a monster comes near. During chest farm, warp to another chest with no monster. =====
local p888LastSafeWarp = 0
local function p888FindSafeSpot(pos, monsterPos)
    local cands = {}
    local function add(v) if v then cands[#cands + 1] = v end end
    for _, name in ipairs({"SleepSpot", "CraftTableAnchor", "UpTreeFireBox", "LadderPromptTop", "HunterCamp", "SpawnLocation"}) do
        local p = p888FirstPart(workspace:FindFirstChild(name))
        if p then add(p.Position) end
    end
    local up = workspace:FindFirstChild("UpTree")
    if up then
        local p = p888FirstPart(up)
        if p then add(p.Position) end
    end
    local away = Vector3.new(0, 0, 1)
    if monsterPos then
        local d = pos - monsterPos
        d = Vector3.new(d.X, 0, d.Z)
        if d.Magnitude > 0.1 then away = d.Unit end
    end
    local minDist = tonumber(_G.SafeWarpDist) or 220
    for k = 0, 3 do
        local dist = minDist + k * 160
        add(pos + away * dist)
        local left = Vector3.new(-away.Z, 0, away.X)
        add(pos + (away + left * 0.8).Unit * dist)
        add(pos + (away - left * 0.8).Unit * dist)
        add(pos + (away + left * 0.4).Unit * dist)
        add(pos + (away - left * 0.4).Unit * dist)
    end
    local clear = math.max(250, minDist)
    local safeBest, safeBestD = nil, nil
    local fallback, fallbackScore = nil, -1
    for _, cpos in ipairs(cands) do
        local d = (cpos - pos).Magnitude
        if d >= minDist then
            local nearM = p888NearestMonster(cpos, clear, false)
            if not nearM then
                if not safeBestD or d < safeBestD then safeBest = cpos safeBestD = d end
            else
                local m2 = p888NearestMonster(cpos, 5000, false)
                local md = 0
                if m2 then
                    local mp2 = getModelPivotPos(m2)
                    if mp2 then md = (cpos - mp2).Magnitude end
                end
                if md > fallbackScore then fallbackScore = md fallback = cpos end
            end
        end
    end
    return safeBest or fallback
end
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.15) and getgenv().__P888_GEN == gen do
        if _G.SafeWarp then
            pcall(function()
                local c, h, r = p888Char()
                if h and r and h.Health > 0 then
                    local now = os.clock()
                    -- Do not warp while finishing digging a chest (stay until done)
                    local _diggingChest = false
                    for _o, _d in pairs(scannedEntities) do
                        if _o and _o.Parent and _d.Category == "Chest" then
                            local _cp = getModelPivotPos(_o)
                            if _cp and (r.Position - _cp).Magnitude <= 15 then _diggingChest = true break end
                        end
                    end
                    if _diggingChest then return end
                    if now - p888LastSafeWarp >= (tonumber(_G.SafeWarpCd) or 6) then
                        local m, mp = p888AnyMonsterNear(r.Position, _G.SafeWarpRadius or 60)
                        if m and mp then
                            local spot = nil
                            -- During chest farm: warp to another chest that has no monster near it.
                            if _G.AutoFarm and (_G.FarmTarget == "ขุดหีบ" or _G.FarmTarget == "ทั้งหมด") then
                                local bestChest, bestScore = nil, -1
                                for obj, data in pairs(scannedEntities) do
                                    if obj and obj.Parent and data.Category == "Chest" then
                                        local cpos = getModelPivotPos(obj)
                                        if cpos then
                                            local nearM = p888NearestMonster(cpos, 200, false)
                                            if not nearM then
                                                local score = (cpos - mp.Position).Magnitude
                                                if score > bestScore then
                                                    bestScore = score
                                                    bestChest = cpos
                                                end
                                            end
                                        end
                                    end
                                end
                                if bestChest then spot = bestChest end
                            end
                            if not spot then
                                spot = p888FindSafeSpot(r.Position, mp.Position)
                            end
                            if spot then
                                p888LastSafeWarp = now
                                _G._p888EscapingUntil = now + 1.5
                                pcall(function() r.CFrame = CFrame.new(spot + Vector3.new(0, 3, 0)) end)
                                safeNotify("PASSS888", "วาปหนีมอน / Safe warp", 1.5)
                            end
                        end
                    end
                end
            end)
        end
    end
end)

-- ===== Auto Lantern: use the lantern at round start and at night =====
local p888LanternAt = 0
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.4) and getgenv().__P888_GEN == gen do
        if _G.AutoLantern then
            pcall(function()
                local c, h, r = p888Char()
                if not (h and r and h.Health > 0) then return end
                local night = Lighting.ClockTime >= 18 or Lighting.ClockTime < 6
                local lantern
                for _, cont in ipairs({c, lp:FindFirstChild("Backpack")}) do
                    if cont then
                        for _, t in ipairs(cont:GetChildren()) do
                            if t:IsA("Tool") and matchesAnyKeyword(t.Name, {"lantern", "โคมไฟ", "โคม"}) then
                                lantern = t
                                break
                            end
                        end
                    end
                    if lantern then break end
                end
                if not lantern then return end
                local state = _G.P888
                local needUse = false
                if state._lanternChar ~= c then
                    needUse = true
                elseif night and not state._lanternNight then
                    needUse = true
                elseif not night then
                    state._lanternNight = false
                end
                if needUse and os.clock() - p888LanternAt > 2 then
                    p888LanternAt = os.clock()
                    state._lanternChar = c
                    if night then state._lanternNight = true end
                    if lantern.Parent ~= c then pcall(function() h:EquipTool(lantern) end) end
                    task.delay(0.2, function()
                        if lantern and lantern.Parent then
                            pcall(function() lantern:Activate() end)
                            local ur = lantern:FindFirstChild("UseRemote")
                            if ur and ur:IsA("RemoteEvent") then pcall(function() ur:FireServer() end) end
                        end
                    end)
                end
            end)
        end
    end
end)

-- ===== Full auto cook: chop wood, fuel/light campfire, build ONE roasting stand, roast meat =====
local p888CookAt = 0
local function p888WoodCount()
    local w = lp:GetAttribute("Wood")
    if type(w) == "number" then return w end
    for _, cont in ipairs({lp.Character, lp:FindFirstChild("Backpack")}) do
        if cont then
            for _, it in ipairs(cont:GetChildren()) do
                if it:IsA("Tool") and (it:GetAttribute("Material") == "Wood" or string.lower(it.Name) == "wood") then
                    local cnt = it:GetAttribute("Count")
                    if type(cnt) == "number" then return cnt end
                end
            end
        end
    end
    return 0
end
local function p888FindNearestTree(pos)
    local mapForest = workspace:FindFirstChild("Map_Forest")
    local jungle = mapForest and mapForest:FindFirstChild("JungleForest")
    if not jungle then return nil end
    local best, bestD = nil, 2500
    local count = 0
    for _, ch in ipairs(jungle:GetChildren()) do
        if ch:IsA("Model") and matchesAnyKeyword(ch.Name, {"foresttree", "normaltree", "tree_"}) then
            local p = getModelPivotPos(ch)
            if p then
                local d = (p - pos).Magnitude
                if d < bestD then bestD = d best = p end
            end
            count = count + 1
            if count > 400 then break end
        end
    end
    return best
end
local function p888ChopForWood(need)
    local c, h, r = p888Char()
    if not r then return false end
    local treePos = p888FindNearestTree(r.Position)
    if not treePos then return false end
    if (r.Position - treePos).Magnitude > 8 then
        pcall(function() r.CFrame = CFrame.new(treePos + Vector3.new(0, 4, 0)) end)
    end
    local cur = c and c:FindFirstChildOfClass("Tool")
    if not (cur and matchesAnyKeyword(cur.Name, {"axe", "ขวาน", "khmer", "yantra"})) then
        local t = findToolByKeywords({"axe", "ขวาน", "khmer", "yantra"}, {"ammo", "gun", "sword"}, true)
        if t then equipToolNow(t) cur = lp.Character and lp.Character:FindFirstChildOfClass("Tool") or t end
    end
    if cur then pcall(function() cur:Activate() end) end
    return p888WoodCount() >= need
end
local function p888CookTick()
    local c, h, r = p888Char()
    if not (h and r and h.Health > 0) then return end
    local now = os.clock()
    if now - p888CookAt < 0.4 then return end
    p888CookAt = now
    if c:GetAttribute("InFireLighting") then
        local ev = P888_RS:FindFirstChild("FireLightingEvent")
        if ev and ev:IsA("RemoteEvent") then pcall(function() ev:FireServer("Hit") end) end
    end
    local box = workspace:FindFirstChild("UpTreeFireBox")
    local promptHolder = box and box:FindFirstChild("FireLightingPrompt")
    local addWood = promptHolder and promptHolder:FindFirstChild("AddWoodPrompt")
    local bundle = promptHolder and promptHolder:FindFirstChild("BundlePrompt")
    local lightP = promptHolder and promptHolder:FindFirstChild("LightFirePrompt")
    local fuel = box and (tonumber(box:GetAttribute("Fuel")) or 0) or 0
    local lit = box and box:GetAttribute("Lit") == true
    local wood = p888WoodCount()

    -- If a crafting UI is open, click the roasting stand recipe (only one stand)
    local pg = lp:FindFirstChild("PlayerGui")
    local craftGui = pg and (pg:FindFirstChild("CraftTableUI") or pg:FindFirstChild("CraftingUI"))
    if craftGui and craftGui.Enabled then
        for _, d in ipairs(craftGui:GetDescendants()) do
            if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
                local txt = tostring(d.Text or "") .. " " .. tostring(d.Name)
                if matchesAnyKeyword(txt, {"roast", "stand", "ย่าง", "grill"}) then
                    pcall(function() d:Activate() end)
                    return
                end
            end
        end
    end

    -- 1. Need wood -> chop trees
    if wood < 10 then
        p888ChopForWood(10)
        return
    end

    -- 2. Fuel and light the campfire
    if box then
        local fPart = p888FirstPart(box)
        if fPart and not lit then
            if fuel < 5 then
                if (r.Position - fPart.Position).Magnitude > 8 then
                    pcall(function() r.CFrame = CFrame.new(fPart.Position + Vector3.new(0, 5, 0)) end)
                else
                    for _, pr in ipairs({addWood, bundle}) do
                        if pr and pr.Enabled then pcall(tryFirePrompt, pr) break end
                    end
                end
                return
            elseif lightP and lightP.Enabled then
                if (r.Position - fPart.Position).Magnitude > 8 then
                    pcall(function() r.CFrame = CFrame.new(fPart.Position + Vector3.new(0, 5, 0)) end)
                else
                    pcall(tryFirePrompt, lightP)
                end
                return
            end
        end
    end

    -- 3. Roasting stand: find a built one (build only ONE)
    local spots = workspace:FindFirstChild("RoastSpots")
    if not spots then return end
    local builtSpot, unbuiltSpot = nil, nil
    for _, sp in ipairs(spots:GetChildren()) do
        if sp:IsA("BasePart") then
            if sp:GetAttribute("Built") == true then
                if not builtSpot then builtSpot = sp end
            elseif not unbuiltSpot then
                unbuiltSpot = sp
            end
        end
    end
    if not builtSpot then
        if unbuiltSpot then
            local pp = unbuiltSpot:FindFirstChild("PlaceStandPrompt")
            if pp and (r.Position - unbuiltSpot.Position).Magnitude > 5 then
                pcall(function() r.CFrame = CFrame.new(unbuiltSpot.Position + Vector3.new(0, 3, 0)) end)
                return
            elseif pp and pp.Enabled then
                pcall(tryFirePrompt, pp)
                return
            end
        end
        -- No stand yet: try the crafting table
        local anchor = p888FirstPart(workspace:FindFirstChild("CraftTableAnchor"))
        if anchor then
            if (r.Position - anchor.Position).Magnitude > 6 then
                pcall(function() r.CFrame = CFrame.new(anchor.Position + Vector3.new(0, 4, 0)) end)
            else
                local cp = anchor:FindFirstChildOfClass("ProximityPrompt") or anchor:FindFirstChild("ProximityPrompt", true)
                if cp and cp.Enabled then pcall(tryFirePrompt, cp) end
            end
        end
        return
    end

    -- 4. Roast the selected meat at the built stand
    local roastP = builtSpot:FindFirstChild("RoastMeatPrompt")
    if not roastP then return end
    local meat, equipped = findRoastMeatTool()
    if not meat then return end
    if (r.Position - builtSpot.Position).Magnitude > 5 then
        pcall(function() r.CFrame = CFrame.new(builtSpot.Position + Vector3.new(0, 3, 0)) end)
        return
    end
    if not equipped then pcall(function() equipToolNow(meat) end) end
    if roastP.Enabled then pcall(tryFirePrompt, roastP) end
end
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.5) and getgenv().__P888_GEN == gen do
        if _G.AutoCookFull then pcall(p888CookTick) end
    end
end)

-- ============================================================
-- PASSS888 extra cheats (Remote Spy/Replay, Prompt Aura, Auto Loot,
-- Auto Revive/Release, Melee Aura v2, Anti-Grab, Attribute Scanner)
-- ============================================================
P888X = P888X or {} -- ใช้ตารางเดียวกับด้านบน (กัน state แยกเป็นสองตาราง)
P888X.spyLog = {}
P888X.spyLast = {}
P888X.spyLastAny = nil
P888X.spyIdx = 0
P888X.spyHookInstalled = false
P888X.spyOn = false
P888X.spyPrint = false
P888X.autoName = "ปิด"
P888X.autoInterval = 2
P888X.lastAutoAt = 0
P888X.autoWarned = false
P888X.lastMeleeAt = 0
P888X.promptFired = {}
P888X.lastReviveAt = 0
P888X.lastGoodPos = nil
P888X.lastGoodChar = nil
P888X.KW = {
    skip = {"drop", "ทิ้ง", "leave", "exit", "ออกจาก", "sell", "ขาย", "reset", "รีเซ็ต", "delete", "ลบ", "kick", "เตะ"},
    loot = {"pick", "take", "collect", "loot", "item", "meat", "wood", "stone", "iron", "key", "ammo", "bandage", "chest", "harvest", "gather", "เก็บ", "หยิบ", "เนื้อ", "ไม้", "หิน", "เหล็ก", "กุญแจ", "กระสุน", "ผ้า", "หีบ", "ฟาง", "สมุนไพร"},
    fire = {"fire", "light", "ignite", "campfire", "wood", "fuel", "จุดไฟ", "กองไฟ", "ฟืน"},
    revive = {"revive", "ชุบ", "ฟื้น", "ปลุก", "ช่วยชีวิต"},
    release = {"release", "ปล่อย", "ส่งวิญญาณ", "เก็บศพ"},
    grab = {"grab", "grabbed", "carry", "carried", "held", "hold", "capture", "captured", "rooted", "immobil", "snare", "trap", "web", "จับ", "ลาก"},
    grabSkip = {"immune", "resist", "reduction", "chance", "block", "prevent", "cooldown", "duration", "power", "force", "damage", "slow", "buff", "bonus", "stat_", "perk"},
    grabConstraint = {AlignPosition = true, AlignOrientation = true, RopeConstraint = true, SpringConstraint = true, BodyPosition = true, BodyGyro = true, BodyVelocity = true, BodyForce = true, LinearVelocity = true, VectorForce = true, Torque = true, AngularVelocity = true},
}

function P888X.fmtVal(v, depth)
    local t = type(v)
    if t == "string" then return string.format("%q", v) end
    if t == "number" or t == "boolean" or t == "nil" then return tostring(v) end
    if t == "Instance" then
        local ok, n = pcall(function() return v:GetFullName() end)
        return ok and ("<" .. n .. ">") or "<Instance>"
    end
    if t == "table" then
        if (depth or 0) >= 1 then return "{...}" end
        local parts, n = {}, 0
        for k, val in pairs(v) do
            n = n + 1
            if n > 8 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. P888X.fmtVal(val, 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    local ok, s = pcall(tostring, v)
    return ok and s or ("<" .. t .. ">")
end

function P888X.fmtArgs(args)
    local out = {}
    local n = args.n or #args
    for i = 1, n do out[i] = P888X.fmtVal(args[i], 0) end
    return table.concat(out, ", ")
end

function P888X.record(remote, method, args)
    local nm = string.lower(tostring(remote.Name))
    -- Skip mouse/keyboard tape noise and control-state spam so the log stays readable.
    if nm == "inputtape" or nm == "controlstate" then return end
    local okp, path = pcall(function() return remote:GetFullName() end)
    path = okp and path or tostring(remote)
    local entry = { remote = remote, path = path, name = remote.Name, method = method, args = args, t = os.clock() }
    local log = P888X.spyLog
    log[#log + 1] = entry
    if #log > 80 then table.remove(log, 1) end
    P888X.spyLast[string.lower(remote.Name)] = entry
    P888X.spyLast[path] = entry
    P888X.spyLastAny = entry
    if P888X.spyPrint then
        print("[P888 SPY] " .. method .. " " .. path .. "(" .. P888X.fmtArgs(args) .. ")")
    end
    if P888X.logBox and P888X.logBox.Parent and P888X.logGui and P888X.logGui.Parent and P888X.logGui.Visible then
        pcall(function() P888X.logBox.Text = P888X.logText() end)
    end
end

function P888X.installSpy()
    if P888X.spyHookInstalled then return true end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        if not mt then error("no metatable") end
        local old = mt.__namecall
        if not old then error("no __namecall") end
        local wrapped = function(self, ...)
            local method = getnamecallmethod()
            if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
                local cn = self.ClassName
                if cn == "RemoteEvent" or cn == "RemoteFunction" or cn == "UnreliableRemoteEvent" then
                    local nm = string.lower(tostring(self.Name))
                    if _G.NoCamShake and string.find(nm, "shake", 1, true) then return nil end
                    if P888X.spyOn then
                        pcall(P888X.record, self, method, table.pack(...))
                        -- record เรียกเมธอดอื่นระหว่างทาง ท่า namecall อาจเปลี่ยน ต้องคืนค่าก่อนส่งต่อ
                        if setnamecallmethod then pcall(setnamecallmethod, method) end
                    end
                end
            end
            return old(self, ...)
        end
        if newcclosure then wrapped = newcclosure(wrapped) end
        setreadonly(mt, false)
        mt.__namecall = wrapped
        setreadonly(mt, true)
    end)
    if not ok then
        ok = pcall(function()
            local old
            old = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if (method == "FireServer" or method == "InvokeServer") and typeof(self) == "Instance" then
                    local cn = self.ClassName
                    if cn == "RemoteEvent" or cn == "RemoteFunction" or cn == "UnreliableRemoteEvent" then
                        local nm = string.lower(tostring(self.Name))
                        if _G.NoCamShake and string.find(nm, "shake", 1, true) then return nil end
                        if P888X.spyOn then
                            pcall(P888X.record, self, method, table.pack(...))
                            if setnamecallmethod then pcall(setnamecallmethod, method) end
                        end
                    end
                end
                return old(self, ...)
            end)
        end)
    end
    if ok then P888X.spyHookInstalled = true end
    return ok
end

function P888X.replay(entry, silent)
    if not entry or not entry.remote or not entry.remote.Parent then
        if not silent then safeNotify("PASSS888", "ไม่มี Remote ให้เล่นซ้ำ / No remote to replay", 3) end
        return false
    end
    local args = entry.args or {}
    local ok, err = pcall(function()
        if entry.method == "InvokeServer" then
            entry.remote:InvokeServer(table.unpack(args, 1, args.n or #args))
        else
            entry.remote:FireServer(table.unpack(args, 1, args.n or #args))
        end
    end)
    if not silent then
        safeNotify("PASSS888", (ok and "เล่นซ้ำ: " or "เล่นซ้ำพลาด: ") .. tostring(entry.name), 2)
    end
    if not ok then print("[P888 REPLAY] " .. tostring(err)) end
    return ok
end

function P888X.findLast(name)
    if not name or name == "ปิด" then return nil end
    local e = P888X.spyLast[string.lower(name)]
    if e then return e end
    local ln = string.lower(name)
    for i = #P888X.spyLog, 1, -1 do
        local en = P888X.spyLog[i]
        if string.find(string.lower(en.name), ln, 1, true) or string.find(string.lower(en.path), ln, 1, true) then
            return en
        end
    end
    return nil
end

function P888X.logText()
    local lines = {}
    local start = math.max(1, #P888X.spyLog - 59)
    for i = start, #P888X.spyLog do
        local e = P888X.spyLog[i]
        lines[#lines + 1] = string.format("[%d] %.1fs %s %s(%s)", i, e.t, e.method, e.path, P888X.fmtArgs(e.args))
    end
    if #lines == 0 then return "(ว่าง - เปิด Spy แล้วทำสิ่งนั้นในเกมก่อน)" end
    return table.concat(lines, "\n")
end

function P888X.copyLog()
    local txt = P888X.logText()
    local ok = false
    if type(setclipboard) == "function" then ok = pcall(setclipboard, txt) end
    if ok then
        safeNotify("PASSS888", "คัดลอก Log แล้ว (" .. #P888X.spyLog .. " รายการ) ไปวางที่แชทได้เลย", 3)
    else
        safeNotify("PASSS888", "ตัวรันไม่มี setclipboard - ใช้หน้าต่าง Log บนจอแทน", 3)
    end
    return ok
end

function P888X.showLogWindow()
    if P888X.logGui and P888X.logGui.Parent then
        P888X.logGui.Visible = true
        if P888X.logBox then P888X.logBox.Text = P888X.logText() end
        return
    end
    local parent = nil
    if type(gethui) == "function" then pcall(function() parent = gethui() end) end
    if not parent then pcall(function() parent = game:GetService("CoreGui") end) end
    if not parent then pcall(function() parent = lp:FindFirstChild("PlayerGui") end) end
    if not parent then safeNotify("PASSS888", "ไม่พบที่วางหน้าต่าง Log", 3) return end
    local ok, err = pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "P888LogGui"
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.DisplayOrder = 999
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 640, 0, 360)
        frame.Position = UDim2.new(0, 20, 0.5, -180)
        frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.Parent = gui
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = frame
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -70, 0, 30)
        title.Position = UDim2.new(0, 10, 0, 0)
        title.BackgroundTransparency = 1
        title.Text = "P888 Remote Log (ลากเพื่อย้าย)"
        title.TextColor3 = Color3.fromRGB(240, 240, 240)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = frame
        local dragging, dragStart, startPos = false, nil, nil
        title.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        title.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
        local function mkBtn(txt, x, w, cb)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, w, 0, 24)
            b.Position = UDim2.new(0, x, 0, 32)
            b.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
            b.BorderSizePixel = 0
            b.Text = txt
            b.TextColor3 = Color3.fromRGB(240, 240, 240)
            b.Font = Enum.Font.Gotham
            b.TextSize = 13
            b.Parent = frame
            b.MouseButton1Click:Connect(cb)
            return b
        end
        mkBtn("คัดลอก Log", 10, 120, function() pcall(P888X.copyLog) end)
        mkBtn("รีเฟรช", 138, 70, function() if P888X.logBox then P888X.logBox.Text = P888X.logText() end end)
        mkBtn("ปิด", 216, 50, function() gui.Visible = false end)
        local box = Instance.new("TextBox")
        box.Position = UDim2.new(0, 10, 0, 64)
        box.Size = UDim2.new(1, -20, 1, -74)
        box.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
        box.BorderSizePixel = 0
        box.ClearTextOnFocus = false
        box.TextEditable = false
        box.MultiLine = true
        box.TextWrapped = true
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextYAlignment = Enum.TextYAlignment.Top
        box.Font = Enum.Font.Code
        box.TextSize = 13
        box.TextColor3 = Color3.fromRGB(220, 220, 220)
        box.Text = P888X.logText()
        box.Parent = frame
        gui.Parent = parent
        P888X.logGui = gui
        P888X.logBox = box
    end)
    if not ok then safeNotify("PASSS888", "เปิดหน้าต่าง Log ไม่ได้: " .. tostring(err), 4) end
end

function P888X.fmtVal(v)
    if type(v) == "table" then
        local parts = {}
        local n = 0
        for k, val in pairs(v) do
            n = n + 1
            if n > 10 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. P888X.fmtVal(val)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    local t = typeof(v)
    if t == "Instance" then
        local ok, p = pcall(function() return v:GetFullName() end)
        return ok and p or tostring(v)
    end
    if t == "Vector3" then return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z) end
    if t == "CFrame" then local p = v.Position return string.format("CFrame(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z) end
    if t == "Color3" then return string.format("RGB(%d,%d,%d)", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5)) end
    if t == "string" then
        local s = #v > 120 and (v:sub(1, 120) .. "...") or v
        return string.format("%q", s)
    end
    return tostring(v)
end

function P888X.mapDumpText()
    local lines = {}
    local total = 0
    local MAX = 400000
    local work = 0
    local function tick()
        work = work + 1
        if work % 250 == 0 then task.wait() end
    end
    local function add(s)
        if total >= MAX then return false end
        s = tostring(s)
        lines[#lines + 1] = s
        total = total + #s + 1
        return true
    end
    local function attrsStr(obj)
        local ok, attrs = pcall(function() return obj:GetAttributes() end)
        if not ok or type(attrs) ~= "table" then return "" end
        local ks = {}
        for k in pairs(attrs) do ks[#ks + 1] = k end
        if #ks == 0 then return "" end
        table.sort(ks)
        local parts = {}
        for i, k in ipairs(ks) do
            if i > 25 then parts[#parts + 1] = "..." break end
            local okv, sv = pcall(P888X.fmtVal, attrs[k])
            parts[#parts + 1] = tostring(k) .. "=" .. (okv and sv or tostring(attrs[k]))
        end
        return " {" .. table.concat(parts, ", ") .. "}"
    end
    local function walk(obj, depth, maxDepth)
        if depth > maxDepth then return end
        local ok, kids = pcall(function() return obj:GetChildren() end)
        if not ok or not kids then return end
        local limit = 80
        local n = math.min(#kids, limit)
        for i = 1, n do
            tick()
            local ch = kids[i]
            local okc, cls = pcall(function() return ch.ClassName end)
            if okc then
                local line = string.rep("  ", depth) .. tostring(ch.Name) .. " [" .. tostring(cls) .. "]"
                if ch:IsA("BasePart") then
                    local okp, p = pcall(function() return ch.Position end)
                    if okp and p then line = line .. string.format(" @(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z) end
                elseif ch:IsA("Model") then
                    local okp, p = pcall(function() return ch:GetPivot().Position end)
                    if okp and p then line = line .. string.format(" @(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z) end
                end
                line = line .. attrsStr(ch)
                if not add(line) then return end
                walk(ch, depth + 1, maxDepth)
            end
        end
        if #kids > limit then
            add(string.rep("  ", depth) .. "... +" .. (#kids - limit) .. " more children in " .. tostring(obj.Name))
        end
    end
    add("===== P888 MAP DUMP =====")
    add("PlaceId: " .. tostring(game.PlaceId) .. "  JobId: " .. tostring(game.JobId))
    add("Time: " .. os.date("%Y-%m-%d %H:%M:%S"))
    local wsOk, ws = pcall(function() return game:GetService("Workspace") end)
    if wsOk and ws then
        add("")
        add("[Workspace attributes]")
        add("Workspace" .. attrsStr(ws))
        add("")
        add("[Workspace tree]")
        walk(ws, 1, 4)
        pcall(function()
            add("")
            add("[ProximityPrompts]")
            local count = 0
            for _, d in ipairs(ws:GetDescendants()) do
                tick()
                if d:IsA("ProximityPrompt") then
                    count = count + 1
                    if count > 300 then add("... more than 300 prompts") break end
                    add(d:GetFullName() .. " | ActionText=" .. tostring(d.ActionText) .. " ObjectText=" .. tostring(d.ObjectText) .. " HoldDuration=" .. tostring(d.HoldDuration) .. " MaxDist=" .. tostring(d.MaxActivationDistance) .. " Enabled=" .. tostring(d.Enabled) .. attrsStr(d))
                end
            end
        end)
    end
    pcall(function()
        local L = game:GetService("Lighting")
        add("")
        add("[Lighting]")
        local props = {"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "FogEnd", "FogStart", "GlobalShadows"}
        local pp = {}
        for _, p in ipairs(props) do
            local okv, v = pcall(function() return L[p] end)
            if okv then pp[#pp + 1] = p .. "=" .. tostring(v) end
        end
        add(table.concat(pp, "  "))
        add("Lighting" .. attrsStr(L))
    end)
    pcall(function()
        add("")
        add("[Remotes]")
        local function scanRemotes(obj, path, depth)
            if depth > 6 then return end
            local ok, kids = pcall(function() return obj:GetChildren() end)
            if not ok or not kids then return end
            for _, ch in ipairs(kids) do
                tick()
                local okc, cls = pcall(function() return ch.ClassName end)
                if okc then
                    if ch:IsA("RemoteEvent") or ch:IsA("RemoteFunction") or ch:IsA("UnreliableRemoteEvent") or ch:IsA("BindableEvent") or ch:IsA("BindableFunction") then
                        add(path .. "." .. tostring(ch.Name) .. " [" .. tostring(cls) .. "]")
                    else
                        scanRemotes(ch, path .. "." .. tostring(ch.Name), depth + 1)
                    end
                end
            end
        end
        for _, sn in ipairs({"ReplicatedStorage", "ReplicatedFirst"}) do
            local okS, svc = pcall(function() return game:GetService(sn) end)
            if okS and svc then scanRemotes(svc, sn, 0) end
        end
        local okS, svc = pcall(function() return game:GetService("ServerStorage") end)
        if okS and svc then
            add("(ServerStorage accessible)")
            scanRemotes(svc, "ServerStorage", 0)
        end
    end)
    pcall(function()
        add("")
        add("[LocalCharacter]")
        local c = lp.Character
        if c then
            add(c:GetFullName() .. attrsStr(c))
            for _, d in ipairs(c:GetDescendants()) do
                tick()
                local a = attrsStr(d)
                if #a > 0 then add("  " .. d:GetFullName() .. " [" .. d.ClassName .. "]" .. a) end
            end
        end
        add("")
        add("[PlayerGui]")
        local pg = lp:FindFirstChild("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetChildren()) do
                local txts = {}
                local okD, desc = pcall(function() return g:GetDescendants() end)
                if okD and desc then
                    for _, d in ipairs(desc) do
                        tick()
                        if #txts >= 40 then break end
                        if d:IsA("TextButton") or d:IsA("ImageButton") then
                            txts[#txts + 1] = d.Name .. "=\"" .. tostring(d.Text):sub(1, 40) .. "\""
                        end
                    end
                end
                add("  " .. g.Name .. " [" .. g.ClassName .. "]" .. (#txts > 0 and (" | " .. table.concat(txts, ", ")) or ""))
            end
        end
    end)
    return table.concat(lines, "\n")
end

function P888X.dumpMap()
    local ok, txt = pcall(P888X.mapDumpText)
    if not ok then
        safeNotify("PASSS888", "ดัมพ์แมพไม่สำเร็จ: " .. tostring(txt), 4)
        return nil
    end
    P888X.mapText = txt
    safeNotify("PASSS888", "ดัมพ์แมพเสร็จแล้ว (" .. #txt .. " ตัวอักษร)", 3)
    return txt
end

function P888X.mapDumpShortText()
    local lines = {}
    local function add(s) lines[#lines + 1] = tostring(s) end
    local function attrStr(obj)
        local ok, a = pcall(function() return obj:GetAttributes() end)
        if not ok or type(a) ~= "table" then return "" end
        local parts = {}
        for k, v in pairs(a) do
            if #parts >= 15 then parts[#parts + 1] = "..." break end
            local okv, sv = pcall(P888X.fmtVal, v)
            parts[#parts + 1] = tostring(k) .. "=" .. (okv and sv or tostring(v))
        end
        if #parts == 0 then return "" end
        return " {" .. table.concat(parts, ", ") .. "}"
    end
    add("===== P888 MAP DUMP (SHORT) =====")
    add("PlaceId: " .. tostring(game.PlaceId))
    local ws = game:GetService("Workspace")
    add("")
    add("[Workspace root]")
    for _, ch in ipairs(ws:GetChildren()) do
        add("  " .. ch.Name .. " [" .. ch.ClassName .. "]" .. attrStr(ch))
    end
    local function tree(obj, depth, maxD)
        if depth > maxD then return end
        local okk, kids = pcall(function() return obj:GetChildren() end)
        if not okk then return end
        for _, ch in ipairs(kids) do
            local pos = ""
            if ch:IsA("Model") then
                local okp, p = pcall(function() return ch:GetPivot().Position end)
                if okp and p then pos = string.format(" @(%.0f, %.0f, %.0f)", p.X, p.Y, p.Z) end
            elseif ch:IsA("BasePart") then
                local okp, p = pcall(function() return ch.Position end)
                if okp and p then pos = string.format(" @(%.0f, %.0f, %.0f)", p.X, p.Y, p.Z) end
            end
            add(string.rep("  ", depth) .. ch.Name .. " [" .. ch.ClassName .. "]" .. pos .. attrStr(ch))
            tree(ch, depth + 1, maxD)
        end
    end
    local ghosts = ws:FindFirstChild("Ghosts")
    if ghosts then
        add("")
        add("[Ghosts]")
        tree(ghosts, 1, 3)
    end
    add("")
    add("[ProximityPrompts]")
    local cnt = 0
    for _, d in ipairs(ws:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            cnt = cnt + 1
            if cnt > 250 then add("... more than 250") break end
            add(d:GetFullName() .. " | Action=" .. tostring(d.ActionText) .. " Object=" .. tostring(d.ObjectText) .. " Hold=" .. tostring(d.HoldDuration) .. " Dist=" .. tostring(d.MaxActivationDistance) .. " Enabled=" .. tostring(d.Enabled) .. attrStr(d))
        end
    end
    add("")
    add("[Remotes]")
    local function scanRem(obj, path, depth)
        if depth > 6 then return end
        local ok, kids = pcall(function() return obj:GetChildren() end)
        if not ok then return end
        for _, ch in ipairs(kids) do
            if ch:IsA("RemoteEvent") or ch:IsA("RemoteFunction") or ch:IsA("UnreliableRemoteEvent") or ch:IsA("BindableEvent") or ch:IsA("BindableFunction") then
                add(path .. "." .. ch.Name .. " [" .. ch.ClassName .. "]")
            else
                scanRem(ch, path .. "." .. ch.Name, depth + 1)
            end
        end
    end
    for _, sn in ipairs({"ReplicatedStorage", "ReplicatedFirst"}) do
        local ok, svc = pcall(function() return game:GetService(sn) end)
        if ok and svc then scanRem(svc, sn, 0) end
    end
    local okSS, ss = pcall(function() return game:GetService("ServerStorage") end)
    if okSS and ss then
        add("(ServerStorage accessible)")
        scanRem(ss, "ServerStorage", 0)
    end
    add("")
    add("[Lighting]")
    pcall(function()
        local L = game:GetService("Lighting")
        for _, p in ipairs({"ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "FogEnd", "FogStart", "GlobalShadows"}) do
            local okv, v = pcall(function() return L[p] end)
            if okv then add("  " .. p .. "=" .. tostring(v)) end
        end
        add("  Lighting" .. attrStr(L))
    end)
    add("")
    add("[LocalCharacter]")
    pcall(function()
        local c = lp.Character
        if c then
            add("  " .. c.Name .. attrStr(c))
            for _, d in ipairs(c:GetDescendants()) do
                local a = attrStr(d)
                if #a > 0 then add("  " .. d:GetFullName() .. " [" .. d.ClassName .. "]" .. a) end
            end
        end
    end)
    add("")
    add("[PlayerGui]")
    pcall(function()
        local pg = lp:FindFirstChild("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetChildren()) do
                local txts = {}
                local okD, desc = pcall(function() return g:GetDescendants() end)
                if okD and desc then
                    for _, d in ipairs(desc) do
                        if #txts >= 30 then break end
                        if d:IsA("TextButton") or d:IsA("ImageButton") then
                            txts[#txts + 1] = d.Name .. "=\"" .. tostring(d.Text):sub(1, 30) .. "\""
                        end
                    end
                end
                add("  " .. g.Name .. " [" .. g.ClassName .. "]" .. (#txts > 0 and (" | " .. table.concat(txts, ", ")) or ""))
            end
        end
    end)
    -- Stamina candidates (to find the real stamina value/attribute)
    pcall(function()
        local char = lp and lp.Character
        if not char then return end
        add("")
        add("[Stamina candidates]")
        add("  Character attributes:")
        local okA, attrs = pcall(function() return char:GetAttributes() end)
        if okA and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                local kl = string.lower(tostring(k))
                if string.find(kl, "stam", 1, true) or string.find(kl, "energy", 1, true)
                    or string.find(kl, "breath", 1, true) or string.find(kl, "vigour", 1, true)
                    or string.find(kl, "endurance", 1, true) then
                    add("    " .. tostring(k) .. " = " .. tostring(v))
                end
            end
        end
        add("  Player attributes:")
        local okP, pattrs = pcall(function() return lp:GetAttributes() end)
        if okP and type(pattrs) == "table" then
            for k, v in pairs(pattrs) do
                local kl = string.lower(tostring(k))
                if string.find(kl, "stam", 1, true) or string.find(kl, "energy", 1, true)
                    or string.find(kl, "breath", 1, true) or string.find(kl, "vigour", 1, true)
                    or string.find(kl, "endurance", 1, true) then
                    add("    " .. tostring(k) .. " = " .. tostring(v))
                end
            end
        end
        add("  Descendants with stamina/energy/breath in name:")
        for _, d in ipairs(char:GetDescendants()) do
            local okN, nm = pcall(function() return string.lower(d.Name) end)
            if okN and nm and (string.find(nm, "stam", 1, true) or string.find(nm, "energy", 1, true)
                or string.find(nm, "breath", 1, true) or string.find(nm, "vigour", 1, true)
                or string.find(nm, "endurance", 1, true)) then
                local extra = ""
                if d:IsA("ValueBase") then extra = " Value=" .. tostring(d.Value) end
                if d:IsA("BasePart") then extra = " (BasePart)" end
                add("    " .. d:GetFullName() .. " [" .. d.ClassName .. "]" .. extra)
            end
        end
        add("  Humanoid attributes:")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            local okH, hattrs = pcall(function() return hum:GetAttributes() end)
            if okH and type(hattrs) == "table" then
                for k, v in pairs(hattrs) do
                    local kl = string.lower(tostring(k))
                    if string.find(kl, "stam", 1, true) or string.find(kl, "energy", 1, true)
                        or string.find(kl, "breath", 1, true) or string.find(kl, "vigour", 1, true)
                        or string.find(kl, "endurance", 1, true) then
                        add("    " .. tostring(k) .. " = " .. tostring(v))
                    end
                end
            end
        end
    end)
    -- Detailed tree for skill/hotbar GUIs (to map Auto Skill buttons)
    pcall(function()
        local pg = lp:FindFirstChild("PlayerGui")
        if not pg then return end
        for _, sn in ipairs({"SkillBarHUD", "GunSkillHUD", "Hotbar"}) do
            local g = pg:FindFirstChild(sn)
            if g then
                add("")
                add("[" .. sn .. "]")
                local function dt(obj, depth)
                    if depth > 6 then return end
                    for _, ch in ipairs(obj:GetChildren()) do
                        local extra = ""
                        if ch:IsA("GuiObject") then
                            extra = string.format(" vis=%s pos=(%.0f,%.0f) size=(%.0f,%.0f)", tostring(ch.Visible), ch.AbsolutePosition.X, ch.AbsolutePosition.Y, ch.AbsoluteSize.X, ch.AbsoluteSize.Y)
                        end
                        if ch:IsA("TextLabel") or ch:IsA("TextButton") or ch:IsA("TextBox") then
                            extra = extra .. " text=\"" .. tostring(ch.Text):sub(1, 30) .. "\""
                        end
                        add(string.rep("  ", depth) .. ch.Name .. " [" .. ch.ClassName .. "]" .. extra)
                        dt(ch, depth + 1)
                    end
                end
                dt(g, 1)
            end
        end
    end)
    return table.concat(lines, "\n")
end

function P888X.dumpMapShort()
    local ok, txt = pcall(P888X.mapDumpShortText)
    if not ok then
        safeNotify("PASSS888", "ดัมพ์สั้นไม่สำเร็จ: " .. tostring(txt), 4)
        return nil
    end
    P888X.mapShortText = txt
    safeNotify("PASSS888", "ดัมพ์สั้นเสร็จแล้ว (" .. #txt .. " ตัวอักษร)", 3)
    return txt
end

function P888X.copyMapShort()
    local txt = P888X.mapShortText or P888X.dumpMapShort()
    if not txt then return end
    local ok = false
    if type(setclipboard) == "function" then ok = pcall(setclipboard, txt) end
    if ok then
        safeNotify("PASSS888", "คัดลอก Map Dump สั้นแล้ว (" .. #txt .. " ตัวอักษร)", 3)
    else
        safeNotify("PASSS888", "ตัวรันไม่มี setclipboard", 3)
    end
    return ok
end

function P888X.copyMap()
    local txt = P888X.mapText or P888X.dumpMap()
    if not txt then return end
    local ok = false
    if type(setclipboard) == "function" then ok = pcall(setclipboard, txt) end
    if ok then
        safeNotify("PASSS888", "คัดลอก Map Dump แล้ว (" .. #txt .. " ตัวอักษร) ไปวางในแชทได้เลย", 3)
    else
        safeNotify("PASSS888", "ตัวรันไม่มี setclipboard - ใช้หน้าต่าง Map Dump บนจอแทน", 3)
    end
    return ok
end

function P888X.showMapWindow()
    if P888X.mapGui and P888X.mapGui.Parent then
        P888X.mapGui.Visible = true
        if P888X.mapBox then P888X.mapBox.Text = P888X.mapText or "(กด รีเฟรช)" end
        return
    end
    local txt = P888X.mapText
    if not txt then txt = P888X.dumpMap() or "" end
    local parent = nil
    if type(gethui) == "function" then pcall(function() parent = gethui() end) end
    if not parent then pcall(function() parent = game:GetService("CoreGui") end) end
    if not parent then pcall(function() parent = lp:FindFirstChild("PlayerGui") end) end
    if not parent then safeNotify("PASSS888", "ไม่พบที่วางหน้าต่าง Map Dump", 3) return end
    local ok, err = pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "P888MapGui"
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.DisplayOrder = 998
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 680, 0, 420)
        frame.Position = UDim2.new(0, 40, 0.5, -210)
        frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.Parent = gui
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = frame
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -70, 0, 30)
        title.Position = UDim2.new(0, 10, 0, 0)
        title.BackgroundTransparency = 1
        title.Text = "P888 Map Dump (ลากเพื่อย้าย)"
        title.TextColor3 = Color3.fromRGB(240, 240, 240)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = frame
        local dragging, dragStart, startPos = false, nil, nil
        title.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        title.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
        local function mkBtn(btxt, x, w, cb)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, w, 0, 24)
            b.Position = UDim2.new(0, x, 0, 32)
            b.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
            b.BorderSizePixel = 0
            b.Text = btxt
            b.TextColor3 = Color3.fromRGB(240, 240, 240)
            b.Font = Enum.Font.Gotham
            b.TextSize = 13
            b.Parent = frame
            b.MouseButton1Click:Connect(cb)
            return b
        end
        mkBtn("คัดลอก Map Dump", 10, 150, function() pcall(P888X.copyMap) end)
        mkBtn("ดัมพ์ใหม่", 168, 80, function()
            local t = P888X.dumpMap()
            if P888X.mapBox then P888X.mapBox.Text = t or "" end
        end)
        mkBtn("ปิด", 256, 50, function() gui.Visible = false end)
        local box = Instance.new("TextBox")
        box.Position = UDim2.new(0, 10, 0, 64)
        box.Size = UDim2.new(1, -20, 1, -74)
        box.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
        box.BorderSizePixel = 0
        box.ClearTextOnFocus = false
        box.TextEditable = false
        box.MultiLine = true
        box.TextWrapped = false
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextYAlignment = Enum.TextYAlignment.Top
        box.Font = Enum.Font.Code
        box.TextSize = 12
        box.TextColor3 = Color3.fromRGB(220, 220, 220)
        box.Text = txt
        box.Parent = frame
        gui.Parent = parent
        P888X.mapGui = gui
        P888X.mapBox = box
    end)
    if not ok then safeNotify("PASSS888", "เปิดหน้าต่าง Map Dump ไม่ได้: " .. tostring(err), 4) end
end

function P888X.printLog()
    if P888X.logBox and P888X.logBox.Parent and P888X.logGui and P888X.logGui.Parent then
        P888X.logBox.Text = P888X.logText()
    end
    print("===== P888 REMOTE SPY LOG (" .. #P888X.spyLog .. ") =====")
    local start = math.max(1, #P888X.spyLog - 29)
    for i = start, #P888X.spyLog do
        local e = P888X.spyLog[i]
        print(string.format("[%d] %.1fs %s %s(%s)", i, e.t, e.method, e.path, P888X.fmtArgs(e.args)))
    end
    safeNotify("PASSS888", "พิมพ์ Log ลง F9 แล้ว (" .. #P888X.spyLog .. " รายการ)", 3)
end

function P888X.scanAttributes()
    local targets = {}
    local c, h = p888Char()
    targets[#targets + 1] = { "LocalPlayer", lp }
    if c then
        targets[#targets + 1] = { "Character", c }
        if h then targets[#targets + 1] = { "Humanoid", h } end
        local r = c:FindFirstChild("HumanoidRootPart")
        if r then targets[#targets + 1] = { "HumanoidRootPart", r } end
        local tool = c:FindFirstChildOfClass("Tool")
        if tool then targets[#targets + 1] = { "EquippedTool:" .. tool.Name, tool } end
    end
    local bp = lp:FindFirstChildOfClass("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then targets[#targets + 1] = { "Backpack:" .. t.Name, t } end
        end
    end
    local box = workspace:FindFirstChild("UpTreeFireBox")
    if box then targets[#targets + 1] = { "UpTreeFireBox", box } end
    print("===== P888 ATTRIBUTE SCAN =====")
    for _, item in ipairs(targets) do
        local ok, attrs = pcall(function() return item[2]:GetAttributes() end)
        print("-- " .. item[1])
        if ok and type(attrs) == "table" then
            local keys = {}
            for k in pairs(attrs) do keys[#keys + 1] = k end
            table.sort(keys)
            for _, k in ipairs(keys) do
                print("   " .. tostring(k) .. " = " .. P888X.fmtVal(attrs[k], 0))
            end
        end
    end
    safeNotify("PASSS888", "สแกน Attribute แล้ว ดูผลใน F9", 3)
end

function P888X.promptText(p)
    local parent = p.Parent
    return string.lower(tostring(p.ActionText or "") .. " " .. tostring(p.ObjectText or "") .. " " .. tostring(parent and parent.Name or ""))
end

function P888X.promptAuraTick(now)
    local _, _, r = p888Char()
    if not r then return end
    local range = tonumber(_G.P888.PromptRange) or 20
    local delay = tonumber(_G.P888.PromptDelay) or 0.3
    for _, p in ipairs(getPromptList()) do
        if p and p.Parent and p.Enabled then
            local pos = getPromptPosition(p)
            if pos and (pos - r.Position).Magnitude <= range then
                local txt = P888X.promptText(p)
                if not matchesAnyKeyword(txt, P888X.KW.skip) then
                    local last = P888X.promptFired[p] or 0
                    if now - last >= delay then
                        P888X.promptFired[p] = now
                        pcall(tryFirePrompt, p)
                    end
                end
            end
        end
    end
end

function P888X.lootTick(now)
    local _, _, r = p888Char()
    if not r then return end
    local range = tonumber(_G.P888.LootRange) or 30
    for _, p in ipairs(getPromptList()) do
        if p and p.Parent and p.Enabled then
            local pos = getPromptPosition(p)
            if pos and (pos - r.Position).Magnitude <= range then
                local txt = P888X.promptText(p)
                if matchesAnyKeyword(txt, P888X.KW.loot) and not matchesAnyKeyword(txt, P888X.KW.skip) then
                    local last = P888X.promptFired[p] or 0
                    if now - last >= 0.4 then
                        P888X.promptFired[p] = now
                        pcall(tryFirePrompt, p)
                    end
                end
            end
        end
    end
end

function P888X.autoFireTick()
    local _, _, r = p888Char()
    if not r then return end
    local now = os.clock()
    local box = workspace:FindFirstChild("UpTreeFireBox")
    local boxPart = box and p888FirstPart(box) or nil
    local boxPos = boxPart and boxPart.Position or nil
    for _, p in ipairs(getPromptList()) do
        if p and p.Parent and p.Enabled then
            local pos = getPromptPosition(p)
            if pos then
                local nearPlayer = (pos - r.Position).Magnitude <= 25
                local nearBox = boxPos and (pos - boxPos).Magnitude <= 30
                if nearPlayer or nearBox then
                    if matchesAnyKeyword(P888X.promptText(p), P888X.KW.fire) then
                        local last = P888X.promptFired[p] or 0
                        if now - last >= 0.5 then
                            P888X.promptFired[p] = now
                            pcall(tryFirePrompt, p)
                        end
                    end
                end
            end
        end
    end
    local pGui = lp:FindFirstChild("PlayerGui")
    local mg = pGui and pGui:FindFirstChild("FireMinigame", true)
    if mg and mg.Enabled then p888Fire("FireLightingEvent", "Hit") end
end

-- Auto-play click minigames: find the visible minigame GUI, then click its buttons.
P888X.lastMgAt = 0
P888X.mgClickAt = {}
P888X.KW.mgGui = {"minigame", "mini game", "minigames", "qte", "timing", "firelight", "fire lighting", "fishing", "fish", "dig", "cook", "grill", "roast", "bonfire", "campfire", "มินิเกม"}
P888X.KW.mgHit = {"hit", "strike", "tap", "press", "click", "go", "start", "begin", "กด", "ตี", "ชน", "เริ่ม"}
P888X.KW.mgSkip = {"close", "exit", "cancel", "back", "quit", "leave", "skip", "shop", "buy", "upgrade", "settings", "invite", "ปิด", "ออก", "ยกเลิก", "กลับ", "ร้าน", "ซื้อ", "อัปเกรด"}

function P888X.mgCollectButtons(root, depth, out)
    if depth > 6 then return end
    for _, d in ipairs(root:GetChildren()) do
        if d:IsA("TextButton") or d:IsA("ImageButton") then
            if d.Visible then
                local sz = d.AbsoluteSize
                if sz.X >= 16 and sz.Y >= 16 then
                    local label = string.lower(tostring(d.Text or "") .. " " .. tostring(d.Name))
                    for _, ch in ipairs(d:GetChildren()) do
                        if ch:IsA("TextLabel") or ch:IsA("ImageLabel") then
                            label = label .. " " .. string.lower(tostring(ch.Name or "") .. " " .. tostring(ch.Text or ""))
                        end
                    end
                    out[#out + 1] = { btn = d, label = label }
                end
            end
        end
        if d:IsA("GuiObject") then P888X.mgCollectButtons(d, depth + 1, out) end
    end
end

function P888X.minigameTick(now)
    if now - (P888X.lastMgAt or 0) < 0.08 then return end
    P888X.lastMgAt = now
    local c = lp.Character
    local inQte = (c and c:GetAttribute("InFireLighting")) and true or false
    local pg = lp:FindFirstChild("PlayerGui")
    if not pg then return end
    local vim = VirtualInputManager
    if not vim then return end
    for _, g in ipairs(pg:GetChildren()) do
        if g:IsA("ScreenGui") and g.Enabled and g.Visible and g.Name ~= "\0" and g.Name ~= "P888LogGui" then
            local nameMatch = matchesAnyKeyword(g.Name, P888X.KW.mgGui)
            if not nameMatch then
                for _, ch in ipairs(g:GetChildren()) do
                    if matchesAnyKeyword(tostring(ch.Name), P888X.KW.mgGui) then nameMatch = true break end
                end
            end
            if inQte and not nameMatch then
                -- While the fire-lighting QTE is active, also scan any small visible GUI.
                local okc, n = pcall(function() return #g:GetDescendants() end)
                nameMatch = okc and n <= 120
            end
            if nameMatch then
                local btns = {}
                P888X.mgCollectButtons(g, 0, btns)
                local hits, all = {}, {}
                for _, item in ipairs(btns) do
                    if not matchesAnyKeyword(item.label, P888X.KW.mgSkip) then
                        all[#all + 1] = item
                        if matchesAnyKeyword(item.label, P888X.KW.mgHit) then hits[#hits + 1] = item end
                    end
                end
                local targets = (#hits > 0) and hits or all
                local clicks = 0
                for _, item in ipairs(targets) do
                    if clicks >= 6 then break end
                    local btn = item.btn
                    if btn.Parent then
                        local last = P888X.mgClickAt[btn] or 0
                        if now - last >= 0.12 then
                            P888X.mgClickAt[btn] = now
                            clicks = clicks + 1
                            local cx = btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5
                            local cy = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5
                            pcall(function() vim:SendMouseButtonEvent(cx, cy, 0, true, 1, game) end)
                            pcall(function() vim:SendMouseButtonEvent(cx, cy, 0, false, 1, game) end)
                        end
                    end
                end
            end
        end
    end
end

function P888X.corpseTick(now)
    local st = _G.P888
    if not (st.AutoReviveCorpse or st.AutoReleaseCorpse) then return end
    if now - P888X.lastReviveAt < 0.5 then return end
    P888X.lastReviveAt = now
    local _, _, r = p888Char()
    if not r then return end
    for _, p in ipairs(getPromptList()) do
        if p and p.Parent and p.Enabled then
            local pos = getPromptPosition(p)
            if pos and (pos - r.Position).Magnitude <= 60 then
                local txt = P888X.promptText(p)
                if st.AutoReviveCorpse and matchesAnyKeyword(txt, P888X.KW.revive) then
                    pcall(tryFirePrompt, p)
                elseif st.AutoReleaseCorpse and matchesAnyKeyword(txt, P888X.KW.release) then
                    pcall(tryFirePrompt, p)
                end
            end
        end
    end
    if st.AutoReviveCorpse then
        local e = P888X.findLast("ReviveCorpse")
        if e then pcall(P888X.replay, e, true) end
    end
    if st.AutoReleaseCorpse then
        local e = P888X.findLast("ReleaseCorpse")
        if e then pcall(P888X.replay, e, true) end
    end
end

local P888_SWORD_KW = {"sword", "dagger", "knife", "machete", "katana", "axe", "khmer", "yantra", "ดาบ", "มีด", "ขวาน", "saber", "blade"}
function P888X.swordChoices()
    local names, seen = {"ทั้งหมด"}, {["ทั้งหมด"] = true}
    local function addCont(cont)
        if not cont then return end
        for _, t in ipairs(cont:GetChildren()) do
            if t:IsA("Tool") and isRealWeaponName(t.Name) and not seen[t.Name] then
                seen[t.Name] = true
                names[#names + 1] = t.Name
            end
        end
    end
    addCont(lp.Character)
    addCont(lp:FindFirstChild("Backpack"))
    return names
end
function P888X.findSelectedSword()
    local sel = _G.SelectedSword
    local useAll = (not sel) or sel == "ทั้งหมด" or sel == "All"
    for _, cont in ipairs({ lp.Character, lp:FindFirstChild("Backpack") }) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") and isRealWeaponName(t.Name) then
                    if useAll or string.find(string.lower(t.Name), string.lower(tostring(sel)), 1, true) then
                        return t, (cont == lp.Character)
                    end
                end
            end
        end
    end
    return nil, false
end
function P888X.meleeTick(now)
    local st = _G.P888
    local delay = math.max(0.03, tonumber(st.MeleeDelay) or 0.08)
    if now - P888X.lastMeleeAt < delay then return end
    local c, h, r = p888Char()
    if not (h and r and c and h.Health > 0) then return end
    -- หิว: กินอาหารให้เสร็จก่อน แล้วค่อยกลับมาใช้ดาบ
    local hunger = lp:GetAttribute("Hunger") or getStatValue({"hunger", "food", "หิว"})
    if type(hunger) == "number" and hunger <= (_G.EatBelowHunger or 45) then
        if now - (P888X.lastEatInMeleeAt or 0) >= 1 then
            P888X.lastEatInMeleeAt = now
            pcall(eatFoodNow)
        end
        return
    end
    -- ใช้ดาบอัตโนมัติ: ถ้าถือของที่ไม่ใช่ดาบ (เช่น พิกแอกซ์) ให้เปลี่ยนเป็นดาบก่อน ไม่งั้นดาเมจไม่เข้า
    local nowt = os.clock()
    if not (st and st.PickaxeAura) then
        if nowt - (P888X.lastSwordEquipAt or 0) >= 1 then
            P888X.lastSwordEquipAt = nowt
            local cur = c:FindFirstChildOfClass("Tool")
            if not (cur and isRealWeaponName(cur.Name)) then
                local t = findToolByKeywords(P888_SWORD_KW, P888_NOT_WEAPON_KW, true)
                if t then pcall(equipToolNow, t) end
            end
        end
    end
    -- กดสกิลลดดาเมจ (Barrier) อัตโนมัติ
    pcall(P888X.useBarrier, now)
    local range = tonumber(st.MeleeRange) or 18
    local targets = {}
    if st.MeleeMulti then
        for obj, data in pairs(scannedEntities) do
            if obj and obj.Parent and isTargetCategorySelected(data.Category, _G.KillAuraTargets, _G.FarmAnimals) then
                if not P888H.IsFakeEntity(obj) and not P888H.IsUnderground(obj) then
                    local alive = false
                    if data.Humanoid then
                        alive = data.Humanoid.Health > 0
                    else
                        local hp = obj:GetAttribute("Health") or obj:GetAttribute("HP")
                        alive = not (type(hp) == "number" and hp <= 0) and obj:GetAttribute("Alive") ~= false
                    end
                    if alive then
                        if data.Category ~= "Animal" or isAnimalAllowed(data.Name, _G.FarmAnimals) then
                            local tRoot = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
                            if tRoot and (tRoot.Position - r.Position).Magnitude <= range then
                                targets[#targets + 1] = { obj = obj, part = tRoot }
                            end
                        end
                    end
                end
            end
        end
    else
        local target = selectBestCombatTarget(_G.KillAuraTargets, range, "ใกล้ตัวที่สุด", false, false, false, _G.FarmAnimals)
        if target then
            local tRoot = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Head") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart", true)
            if tRoot then targets[1] = { obj = target, part = tRoot } end
        end
    end
    if #targets == 0 then return end
    P888X.lastMeleeAt = now
    local first = targets[1]
    local dir = first.part.Position - r.Position
    if dir.Magnitude > 0.5 then
        pcall(function()
            r.CFrame = CFrame.lookAt(r.Position, Vector3.new(first.part.Position.X, r.Position.Y, first.part.Position.Z))
        end)
    end
    local combo = ((P888X.meleeCombo or 0) % 3) + 1
    P888X.meleeCombo = combo
    p888Fire("SwordSwing", combo)
    -- Real client sends all BaseParts of each target that was hit.
    for _, t in ipairs(targets) do
        local hitParts = {}
        for _, child in ipairs(t.obj:GetChildren()) do
            if child:IsA("BasePart") then hitParts[#hitParts + 1] = child end
        end
        if #hitParts == 0 then hitParts[1] = t.part end
        p888Fire("SwordHit", combo, hitParts)
    end
end

P888X.lastPickaxeAuraAt = 0
P888X.lastNoStoneNotifyAt = 0
function P888X.pickaxeAuraTick(now)
    local st = _G.P888
    if not (st and st.PickaxeAura) then return end
    local delay = math.max(0.01, tonumber(st.PickaxeAuraDelay) or 0.01)
    if now - (P888X.lastPickaxeAuraAt or 0) < delay then return end
    local c, h, r = p888Char()
    if not (h and r and c and h.Health > 0) then return end
    local range = tonumber(st.PickaxeAuraRange) or 20
    local toolKw
    if _G.StoneToolMode == "อัตโนมัติ" then
        toolKw = {"pickaxe", "pick", "steel pickaxe", "พิกแอกซ์", "iron", "เหล็ก", "mining"}
    else
        toolKw = {"pickaxe", "pick", "steel pickaxe", "พิกแอกซ์", "iron", "เหล็ก"}
    end

    -- หาหิน/แร่ที่ใกล้ที่สุด
    local best, bestD = nil, range
    -- 1) scannedEntities Ore
    for obj, data in pairs(scannedEntities) do
        if obj and obj.Parent and data and data.Category == "Ore" then
            if not P888H.IsFakeEntity(obj) then
                local pos = getModelPivotPos(obj)
                if pos then
                    local d = (pos - r.Position).Magnitude
                    if d < bestD then bestD = d best = obj end
                end
            end
        end
    end
    -- ไม่ต้องหาหิน: ถ้าไม่มี Ore ที่ scan ไว้ ใช้ part ที่ใกล้ที่สุด (cached 5s) เพื่อให้ SwordHit มี part
    if not best and (now - (P888X.lastNearestPartScanAt or 0) > 5) then
        P888X.lastNearestPartScanAt = now
        local np, nd = nil, range
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Anchored then
                local anc = obj:FindFirstAncestorOfClass("Model")
                local isChar = anc and anc:FindFirstChildOfClass("Humanoid") ~= nil
                if not isChar then
                    local nm = string.lower(obj.Name)
                    if not (string.find(nm, "tree", 1, true) or string.find(nm, "wood", 1, true) or string.find(nm, "log", 1, true) or string.find(nm, "leaf", 1, true) or string.find(nm, "wall", 1, true) or string.find(nm, "ground", 1, true) or string.find(nm, "grass", 1, true) or string.find(nm, "mud", 1, true)) then
                        local d = (obj.Position - r.Position).Magnitude
                        if d < nd then nd = d np = obj end
                    end
                end
            end
        end
        P888X.lastNearestPart = np
    end
    if not best then best = P888X.lastNearestPart end

    -- ไม่ต้องหาหิน: ถ้าไม่พบ best ก็ยังยิง remote รัวๆ ถ้าถือพิกแอกซ์
    local cur = c:FindFirstChildOfClass("Tool")
    if not (cur and matchesAnyKeyword(cur.Name, toolKw)) then
        local t = findToolByKeywords(toolKw, {"ammo", "shells", "sword", "gun", "rifle", "pistol"}, true)
        if t then
            pcall(equipToolNow, t)
            cur = c:FindFirstChildOfClass("Tool")
        end
    end
    if not cur then
        if now - (P888X.lastNoStoneNotifyAt or 0) > 4 then
            P888X.lastNoStoneNotifyAt = now
            pcall(function() safeNotify("PASSS888", "ออร่าหิน: ไม่พบพิกแอกซ์ในกระเป๋า", 2) end)
        end
        return
    end
    if not matchesAnyKeyword(cur.Name, toolKw) then
        if now - (P888X.lastNoStoneNotifyAt or 0) > 4 then
            P888X.lastNoStoneNotifyAt = now
            pcall(function() safeNotify("PASSS888", "ออร่าหิน: ไม่พบพิกแอกซ์ในกระเป๋า", 2) end)
        end
        return
    end
    if best then
        local bPos = getModelPivotPos(best)
        if bPos then
            pcall(function()
                r.CFrame = CFrame.lookAt(r.Position, Vector3.new(bPos.X, r.Position.Y, bPos.Z))
            end)
        end
        if now - (P888X.lastPickaxeDiagAt or 0) > 3 then
            P888X.lastPickaxeDiagAt = now
            pcall(function() safeNotify("PASSS888", "ออร่าหิน: ตี " .. tostring(best.Name) .. " ด้วย " .. tostring(cur.Name), 1.5) end)
        end
    end
    -- ไม่ใช้ Activate() เพื่อไม่ให้มีอนิเมชั่น - ยิง remote ตรงๆ (รัวแม้ไม่พบหิน)
    P888X.suppressTemplate = true
    pcall(function()
        local combatRemotes = game:GetService("ReplicatedStorage"):FindFirstChild("Systems")
        combatRemotes = combatRemotes and combatRemotes:FindFirstChild("Combat") and combatRemotes.Combat:FindFirstChild("Remotes")
        if combatRemotes then
            local sw = combatRemotes:FindFirstChild("SwordSwing")
            local sh = combatRemotes:FindFirstChild("SwordHit")
            local combo = ((P888X.meleeCombo or 0) % 3) + 1
            P888X.meleeCombo = combo
            if sw then pcall(function() sw:FireServer(combo) end) end
            if sh and best then
                local hitParts = {}
                if best:IsA("BasePart") then
                    hitParts[1] = best
                else
                    for _, part in ipairs(best:GetChildren()) do
                        if part:IsA("BasePart") then table.insert(hitParts, part) end
                    end
                    if #hitParts == 0 then
                        local bp = best:FindFirstChildWhichIsA("BasePart", true)
                        if bp then hitParts[1] = bp end
                    end
                end
                if #hitParts > 0 then pcall(function() sh:FireServer(combo, hitParts) end) end
            end
        end
    end)
    P888X.suppressTemplate = false
    P888X.lastPickaxeAuraAt = now
end
function P888X.useBarrier(now)
    now = now or os.clock()
    if now - (P888X.lastBarrierAt or 0) < 6 then return end
    local c, h, r = p888Char()
    if not (c and h and r and h.Health > 0) then return end
    -- หาอาวุธ Akom
    local akomTool = nil
    for _, cont in ipairs({ c, lp:FindFirstChild("Backpack") }) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") and matchesAnyKeyword(t.Name, {"akom", "อาคม"}) then
                    akomTool = t
                    break
                end
            end
        end
        if akomTool then break end
    end
    if not akomTool then return end
    local skills = game:GetService("ReplicatedStorage"):FindFirstChild("Systems")
    skills = skills and skills:FindFirstChild("Skills")
    local ak2 = skills and skills:FindFirstChild("AkomSkill2Request")
    if ak2 then
        pcall(function()
            if ak2:IsA("RemoteEvent") then ak2:FireServer(akomTool) else ak2:InvokeServer(akomTool) end
        end)
        P888X.lastBarrierAt = now
    end
end

function P888X.antiGrabTick(now)
    local c, h, r = p888Char()
    if not (c and h and r and h.Health > 0) then
        P888X.lastGoodPos = nil
        P888X.lastGoodChar = nil
        return
    end
    local grabbed = false
    local function checkAttrs(inst)
        local ok, attrs = pcall(function() return inst:GetAttributes() end)
        if not (ok and type(attrs) == "table") then return end
        for k, v in pairs(attrs) do
            local kl = string.lower(k)
            if matchesAnyKeyword(kl, P888X.KW.grab) and not matchesAnyKeyword(kl, P888X.KW.grabSkip) then
                local active = false
                if type(v) == "boolean" then active = v
                elseif type(v) == "number" then active = v > 0
                elseif type(v) == "string" then active = v ~= "" and string.lower(v) ~= "false" and string.lower(v) ~= "none"
                elseif typeof(v) == "Instance" then active = true
                end
                if active then
                    grabbed = true
                    pcall(function() inst:SetAttribute(k, false) end)
                end
            end
        end
    end
    checkAttrs(c)
    checkAttrs(r)
    checkAttrs(h)
    for _, obj in ipairs({ c, r }) do
        for _, ch in ipairs(obj:GetChildren()) do
            if P888X.KW.grabConstraint[ch.ClassName] then
                if not string.find(string.lower(ch.Name), "aya", 1, true) then
                    grabbed = true
                    pcall(function() ch:Destroy() end)
                end
            end
        end
    end
    if r.Anchored then
        grabbed = true
        pcall(function() r.Anchored = false end)
    end
    if h.PlatformStand or h.Sit then
        grabbed = true
        pcall(function() h.PlatformStand = false; h.Sit = false end)
    end
    if grabbed then
        pcall(p888ApplyAntiStun, c, h, r, true)
        if P888X.lastGoodPos and P888X.lastGoodChar == c then
            pcall(function() r.CFrame = CFrame.new(P888X.lastGoodPos) end)
        end
    else
        P888X.lastGoodPos = r.Position
        P888X.lastGoodChar = c
    end
end

function P888X.autoReplayTick(now)
    local name = P888X.autoName
    if not name or name == "ปิด" then return end
    local interval = tonumber(P888X.autoInterval) or 2
    if interval < 0.5 then interval = 0.5 end
    if now - P888X.lastAutoAt < interval then return end
    P888X.lastAutoAt = now
    local e = P888X.findLast(name)
    if e then
        P888X.replay(e, true)
    elseif not P888X.autoWarned then
        P888X.autoWarned = true
        safeNotify("PASSS888", "ยังไม่เคยดัก " .. name .. " ได้: เปิด Spy แล้วทำในเกมก่อน 1 ครั้ง", 4)
    end
end

do
local _qteOk, _qteErr = pcall(function()
-- ============================================================
-- Auto QTE: มินิเกมர்க (ตัวอักษรสุ่มบนจอ + กดรัวตรงกลางจนปลด เช่นตอนถูกจับ / RESIST)
-- ============================================================
local P888_QTE_KEYS = {}
for P888_qteCode = string.byte("A"), string.byte("Z") do
    local ch = string.char(P888_qteCode)
    P888_QTE_KEYS[ch] = Enum.KeyCode[ch]
end
local P888_QTE_DIGITS = {"ZERO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE"}
for i, nm in ipairs(P888_QTE_DIGITS) do P888_QTE_KEYS[tostring(i - 1)] = Enum.KeyCode[nm] end
P888_QTE_KEYS["SPACE"] = Enum.KeyCode.Space
P888_QTE_KEYS["ENTER"] = Enum.KeyCode.Return
P888_QTE_KEYS["RETURN"] = Enum.KeyCode.Return
P888_QTE_KEYS["ESC"] = Enum.KeyCode.Escape
P888_QTE_KEYS["ESCAPE"] = Enum.KeyCode.Escape
P888_QTE_KEYS["SHIFT"] = Enum.KeyCode.LeftShift
P888_QTE_KEYS["CTRL"] = Enum.KeyCode.LeftControl
P888_QTE_KEYS["TAB"] = Enum.KeyCode.Tab
P888_QTE_KEYS["↑"] = Enum.KeyCode.Up
P888_QTE_KEYS["↓"] = Enum.KeyCode.Down
P888_QTE_KEYS["←"] = Enum.KeyCode.Left
P888_QTE_KEYS["→"] = Enum.KeyCode.Right
P888_QTE_KEYS["▲"] = Enum.KeyCode.Up
P888_QTE_KEYS["▼"] = Enum.KeyCode.Down
P888_QTE_KEYS["◀"] = Enum.KeyCode.Left
P888_QTE_KEYS["▶"] = Enum.KeyCode.Right

P888X.qte = { activeUntil = 0, keyAt = {}, lastScan = 0, centerAt = 0, spaceAt = 0, wasActive = false, diagAt = nil, diagDone = false }
P888X.qte.btnAt = setmetatable({}, { __mode = "k" })
P888X.KW.qteGuiSkip = {
    ["\0"] = true, ["P888LogGui"] = true, ["P888MapGui"] = true, ["P888LoadingGui"] = true,
    ["Hotbar"] = true, ["SkillBarHUD"] = true, ["GunSkillHUD"] = true, ["Inventory"] = true,
    ["MerchantUI"] = true, ["CraftingUI"] = true, ["CraftTableUI"] = true, ["MonkUI"] = true,
    ["MonkLearnUI"] = true, ["QuestFoldUI"] = true, ["PartyUi"] = true, ["PartyInvite"] = true,
    ["PartyFade"] = true, ["AllFlyButtons"] = true,
}
P888X.KW.qtePress = {"press", "click", "tap", "spam", "mash", "hold", "resist", "struggle", "break free", "กด", "คลิก", "ดิ้น", "ผลัก", "สะบัด", "ปลด", "หนี", "ต้าน"}
P888X.KW.qteSkip = {"close", "exit", "cancel", "back", "quit", "leave", "skip", "shop", "buy", "upgrade", "settings", "invite", "ปิด", "ออก", "ยกเลิก", "กลับ", "ร้าน", "ซื้อ", "อัปเกรด"}
P888X.KW.qteGrabAttr = {"grabbed", "beinggrabbed", "ingrab", "grabbedby", "grabactive", "grabstate", "captured", "beingcaptured", "heldby", "grabstun", "struggling", "resisting"}
P888X.KW.qteGrabSkip = {"immune", "resist", "reduction", "chance", "block", "prevent", "cooldown", "duration", "power", "force", "damage", "slow", "buff", "bonus", "stat_", "perk", "carry", "carried", "corpse", "corps"}

local function p888QteKeyName(txt)
    if type(txt) ~= "string" then return nil end
    local t = string.gsub(txt, "%s+", "")
    if t == "" or #t > 6 then return nil end
    t = string.upper(t)
    if P888_QTE_KEYS[t] then return t end
    return nil
end

function P888X.qteGrabbedByAttr()
    local c, h, r = p888Char()
    for _, inst in ipairs({ c, r, h }) do
        if inst then
            local ok, attrs = pcall(function() return inst:GetAttributes() end)
            if ok and type(attrs) == "table" then
                for k, v in pairs(attrs) do
                    local kl = string.lower(tostring(k))
                    if matchesAnyKeyword(kl, P888X.KW.qteGrabAttr) and not matchesAnyKeyword(kl, P888X.KW.qteGrabSkip) then
                        local on = false
                        if type(v) == "boolean" then on = v
                        elseif type(v) == "number" then on = v > 0
                        elseif type(v) == "string" then
                            local vl = string.lower(v)
                            on = vl ~= "" and vl ~= "false" and vl ~= "none" and vl ~= "0"
                        elseif typeof(v) == "Instance" then on = true
                        end
                        if on then return true end
                    end
                end
            end
        end
    end
    return false
end

function P888X.qteHubBlocks(x, y)
    local ok, holder = pcall(function() return Library and Library.Holder and Library.Holder.Instance end)
    if not (ok and holder) then return false end
    local blocked = false
    local function scan(inst, depth)
        if blocked or depth > 8 then return end
        for _, d in ipairs(inst:GetChildren()) do
            if blocked then return end
            if d:IsA("GuiObject") then
                local okv, vis = pcall(function() return d.Visible end)
                if okv and vis then
                    local okp, p = pcall(function() return d.AbsolutePosition end)
                    local oks, s = pcall(function() return d.AbsoluteSize end)
                    if okp and oks and s.X >= 4 and s.Y >= 4 and p.X <= x and x <= p.X + s.X and p.Y <= y and y <= p.Y + s.Y then
                        blocked = true
                        return
                    end
                    scan(d, depth + 1)
                end
            end
        end
    end
    pcall(scan, holder, 0)
    return blocked
end

function P888X.qteTick(now)
    local pg = lp and lp:FindFirstChild("PlayerGui")
    if not pg then return end
    local q = P888X.qte
    local grabbed = P888X.qteGrabbedByAttr()
    local active = grabbed or (now <= (q.activeUntil or 0))
    if now - (q.lastScan or 0) < (active and 0.05 or 0.12) then return end
    q.lastScan = now
    local vim = VirtualInputManager
    if not vim then return end
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    if vp.X < 10 or vp.Y < 10 then vp = Vector2.new(1280, 720) end
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local letters, centerItems = {}, {}
    local resistSeen = false

    local function walk(gui, allow, depth)
        if depth > 8 then return end
        for _, d in ipairs(gui:GetChildren()) do
            if d:IsA("GuiObject") then
                local okv, vis = pcall(function() return d.Visible end)
                if okv and vis then
                    local oks, sz = pcall(function() return d.AbsoluteSize end)
                    local okp, pos = pcall(function() return d.AbsolutePosition end)
                    if oks and okp and sz.X >= 8 and sz.Y >= 8 then
                        local isText = d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")
                        local raw = isText and tostring(d.Text or "") or ""
                        local comp = string.upper((string.gsub(raw, "%s+", "")))
                        if comp ~= "" then
                            if (string.find(comp, "RESIST", 1, true) and not string.find(comp, "RESISTANCE", 1, true))
                                or string.find(comp, "ต้านทาน", 1, true) or string.find(comp, "กดรัว", 1, true)
                                or string.find(comp, "ดิ้นรน", 1, true) then
                                resistSeen = true
                            end
                        end
                        if allow and isText and raw ~= "" then
                            local mx, my = pos.X + sz.X * 0.5, pos.Y + sz.Y * 0.5
                            local keyName = p888QteKeyName(raw)
                            if keyName and sz.X <= 220 and sz.Y <= 120 then
                                letters[#letters + 1] = { key = keyName, x = mx, y = my }
                            else
                                local inCenter = math.abs(mx - cx) <= vp.X * 0.24 and math.abs(my - cy) <= vp.Y * 0.26
                                if inCenter and sz.X >= 20 and sz.Y >= 20 and sz.X <= vp.X * 0.6 and sz.Y <= vp.Y * 0.5 then
                                    local isBtn = d:IsA("GuiButton")
                                    local label = string.lower(raw .. " " .. tostring(d.Name or ""))
                                    if (isBtn or matchesAnyKeyword(label, P888X.KW.qtePress)) and not matchesAnyKeyword(label, P888X.KW.qteSkip) then
                                        centerItems[#centerItems + 1] = { btn = d, x = mx, y = my }
                                    end
                                end
                            end
                        end
                        if #d:GetChildren() > 0 then walk(d, allow, depth + 1) end
                    end
                end
            end
        end
    end

    for _, g in ipairs(pg:GetChildren()) do
        if g:IsA("ScreenGui") then
            local oke, en = pcall(function() return g.Enabled and g.Visible end)
            if oke and en then
                walk(g, not P888X.KW.qteGuiSkip[tostring(g.Name or "")], 0)
            end
        end
    end

    if resistSeen then
        q.activeUntil = now + 0.8
        active = true
    end
    if not active then
        if q.wasActive then
            q.wasActive = false
            q.diagAt = nil
            q.diagDone = false
        end
        return
    end
    if not q.wasActive then
        q.wasActive = true
        q.diagAt = nil
        q.diagDone = false
        safeNotify("PASSS888", "Auto QTE: พบมินิเกม RESIST - กำลังกดปุ่มให้อัตโนมัติ", 2)
    end

    local function clickAt(x, y)
        if P888X.qteHubBlocks(x, y) then return end
        pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, 1, game) end)
        pcall(function() vim:SendMouseButtonEvent(x, y, 0, false, 1, game) end)
    end
    local function sendKey(keyName)
        local kc = P888_QTE_KEYS[keyName]
        if not kc then return end
        local ok = pcall(function() vim:SendKeyEvent(true, kc, false, game) end)
        if ok then
            task.delay(0.04, function() pcall(function() vim:SendKeyEvent(false, kc, false, game) end) end)
        elseif type(keypress) == "function" then
            pcall(keypress, string.lower(keyName))
        end
    end

    local didInput = false
    for i = 1, #letters do
        local it = letters[i]
        if now - (q.keyAt[it.key] or 0) >= 0.07 then
            q.keyAt[it.key] = now
            sendKey(it.key)
            clickAt(it.x, it.y)
            didInput = true
        end
    end
    local didCenter = false
    for i = 1, #centerItems do
        if i > 4 then break end
        local it = centerItems[i]
        if now - (q.btnAt[it.btn] or 0) >= 0.05 then
            q.btnAt[it.btn] = now
            clickAt(it.x, it.y)
            didCenter = true
            didInput = true
        end
    end
    if not didCenter then
        if now - (q.centerAt or 0) >= 0.06 then
            q.centerAt = now
            clickAt(cx, cy)
            didInput = true
        end
    end
    if not didInput then
        if now - (q.spaceAt or 0) >= 0.09 then
            q.spaceAt = now
            sendKey("SPACE")
        end
    end
    if #letters == 0 and #centerItems == 0 then
        if not q.diagAt then
            q.diagAt = now
        elseif not q.diagDone and now - q.diagAt >= 1.5 then
            q.diagDone = true
            safeNotify("PASSS888", "Auto QTE: ไม่เจอตัวอักษร/ปุ่มกลางจอ - กดรัว Space + คลิกกลางจอแทน", 3)
        end
    else
        q.diagAt = nil
    end
end
end)
if not _qteOk then warn("[PASSS888] AutoQTE init error: " .. tostring(_qteErr)) end
end

-- ออร่ามีดแบบรัว: ลูปแยกที่ 30ms ไม่ผูกกับลูป 0.2 วิ
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.03) and getgenv().__P888_GEN == gen do
        local st = _G.P888
        if st and st.MeleeAura then pcall(P888X.meleeTick, os.clock()) end
    end
end)

-- ออร่าหินรัว: ลูปแยก 10ms (task.wait(0.01) เร็วสุดเท่าหนึ่งเฟรม)
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.01) and getgenv().__P888_GEN == gen do
        local st = _G.P888
        if st and st.PickaxeAura then pcall(P888X.pickaxeAuraTick, os.clock()) end
    end
end)

-- Auto QTE (ตัวอักษรสุ่ม/RESIST): ลูปแยก 50ms
task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.05) and getgenv().__P888_GEN == gen do
        if _G.AutoQTE and P888X.qteTick then pcall(P888X.qteTick, os.clock()) end
    end
end)

task.spawn(function()
    local gen = getgenv().__P888_GEN
    while task.wait(0.2) and getgenv().__P888_GEN == gen do
        pcall(function()
            local st = _G.P888
            local c, h, r = p888Char()
            if st.AttrHack then p888ApplyHack() end
            if st.FillItems then pcall(p888FillItems, true) end
            -- SanityLock ถูกเรียกจาก RenderStepped แล้ว (ไม่เรียกซ้ำที่นี่)
            if st.AntiRagdoll and h and c and h.Health > 0 then
                p888ApplyAntiStun(c, h, r, true)
                if r then
                    for _, ch in ipairs(r:GetChildren()) do
                        if ch:IsA("BodyVelocity") or ch:IsA("LinearVelocity") or ch:IsA("BodyForce") or ch:IsA("VectorForce") then
                            pcall(function() ch:Destroy() end)
                        end
                    end
                end
            end
            if _G.AutoMinigame then pcall(P888X.minigameTick, os.clock()) end
            if st.AutoReequipLast then
                pcall(function()
                    local c, h, r = p888Char()
                    if not (c and h and h.Health > 0) then return end
                    local cur = c:FindFirstChildOfClass("Tool")
                    if cur then
                        _G.LastHeldToolName = cur.Name
                    else
                        local name = _G.LastHeldToolName
                        if name and (os.clock() - (_G.LastReequipAt or 0)) >= 1.5 then
                            local bp = lp:FindFirstChildOfClass("Backpack")
                            local t = bp and bp:FindFirstChild(name)
                            if t then
                                _G.LastReequipAt = os.clock()
                                pcall(equipToolNow, t)
                            end
                        end
                    end
                end)
            end
            if st.PromptAura then pcall(P888X.promptAuraTick, os.clock()) end
            if st.AutoLoot then pcall(P888X.lootTick, os.clock()) end
            if st.AutoReviveCorpse or st.AutoReleaseCorpse then pcall(P888X.corpseTick, os.clock()) end
            if st.AntiGrab then pcall(P888X.antiGrabTick, os.clock()) end
            if P888X.spyOn and not P888X.spyHookInstalled then pcall(P888X.installSpy) end
            if P888X.autoName ~= "ปิด" then pcall(P888X.autoReplayTick, os.clock()) end
        end)
    end
end)

-- ============================================================
-- PASSS888 page (added to the existing window)
-- ============================================================
local P888Page = Window:Page({Name = "ระบบ PASSS888", Columns = 2})
do
    local LangSection = P888Page:Section({Name = "ภาษา / Language", Side = 2})
    LangSection:Dropdown({
        Name = "ภาษา / Language",
        Flag = "P888_Language",
        Items = {"ไทย", "English"},
        Default = "ไทย",
        Multi = false,
        Callback = function(v)
            _G.Lang = (v == "English") and "en" or "th"
            pcall(walkI18N)
        end,
    })

    local AttrSection = P888Page:Section({Name = "แฮกค่าตัวละคร (Client Attributes)", Side = 1})
    AttrSection:Toggle({
        Name = "แฮกค่า Perk / Freecam",
        Flag = "P888_AttrHack",
        Default = false,
        Callback = function(v)
            _G.P888.AttrHack = v
            if v then p888ApplyHack() else p888RestoreHack() end
            safeNotify("PASSS888", v and "Speed hack: ON" or "Speed hack: OFF", 2)
        end,
    })
    AttrSection:Slider({
        Name = "ความเร็วแฮก (ตัวคูณ)",
        Flag = "P888_HackSpeed",
        Min = 0.8, Max = 4, Default = 1.5, Suffix = "x", Decimals = 0.1,
        Callback = function(v)
            _G.HackSpeedMult = v
            if _G.P888.AttrHack then p888ApplyHack() end
        end,
    })
    AttrSection:Toggle({
        Name = "เติมไอเทม (กุญแจ/กระสุน/แต้ม)",
        Flag = "P888_FillItems",
        Default = false,
        Callback = function(v)
            _G.P888.FillItems = v
            if v then p888FillItems() end
        end,
    })
    AttrSection:Toggle({
        Name = "ล็อกค่า Sanity เต็ม",
        Flag = "P888_SanityLock",
        Default = false,
        Callback = function(v)
            _G.P888.SanityLock = v
            if not v then p888SanityRestore() end
        end,
    })
    AttrSection:Toggle({
        Name = "กัน Ragdoll / ล้ม",
        Flag = "P888_AntiRagdoll",
        Default = false,
        Callback = function(v) _G.P888.AntiRagdoll = v end,
    })
    do
        local scanRow = AttrSection:Button()
        scanRow:Add("สแกน Attribute (F9)", function() pcall(P888X.scanAttributes) end)
    end

    local FireSection = P888Page:Section({Name = "ไฟ & ต่อสู้ระยะประชิด", Side = 2})
    FireSection:Toggle({
        Name = "ตีออร่าดาบ (SwordSwing/Hit)",
        Flag = "P888_MeleeAura",
        Default = false,
        Callback = function(v)
            _G.P888.MeleeAura = v
            if v and P888X and P888X.installSpy then pcall(P888X.installSpy) end
        end,
    })
    FireSection:Toggle({
        Name = "ออร่าหิน (พิกแอกซ์)",
        Flag = "P888_PickaxeAura",
        Default = false,
        Callback = function(v) _G.P888.PickaxeAura = v end,
    })
    FireSection:Slider({
        Name = "ระยะออร่าหิน",
        Flag = "P888_PickaxeAuraRange",
        Min = 4, Max = 30, Default = 12, Suffix = " สตัด", Decimals = 1,
        Callback = function(v) _G.P888.PickaxeAuraRange = v end,
    })
    FireSection:Slider({
        Name = "ดีเลย์ออร่าหิน",
        Flag = "P888_PickaxeAuraDelay",
        Min = 0.01, Max = 1, Default = 0.01, Suffix = " วิ", Decimals = 0.01,
        Callback = function(v) _G.P888.PickaxeAuraDelay = v end,
    })
    FireSection:Slider({
        Name = "ระยะตีออร่าดาบ",
        Flag = "P888_MeleeRange",
        Min = 5, Max = 60, Default = 18, Suffix = " สตัด", Decimals = 1,
        Callback = function(v) _G.P888.MeleeRange = v end,
    })
    FireSection:Slider({
        Name = "ดีเลย์ตีออร่าดาบ",
        Flag = "P888_MeleeDelay",
        Min = 0.03, Max = 1, Default = 0.08, Suffix = " วิ", Decimals = 0.01,
        Callback = function(v) _G.P888.MeleeDelay = v end,
    })
    FireSection:Toggle({
        Name = "ตีหลายเป้าพร้อมกัน",
        Flag = "P888_MeleeMulti",
        Default = true,
        Callback = function(v) _G.P888.MeleeMulti = v end,
    })

    local WarpSection = P888Page:Section({Name = "วาร์ปด่วน (Quick Warp)", Side = 1})
    local warpTargets = {
        { "วาร์ป: หลุมขุด (ใกล้สุด)", p888WarpDigSite },
        { "วาร์ป: ที่นอน", function() local p = p888FirstPart(workspace:FindFirstChild("SleepSpot")); return p and p.Position end },
        { "วาร์ป: โต๊ะคราฟ", function() local p = p888FirstPart(workspace:FindFirstChild("CraftTableAnchor")); return p and p.Position end },
        { "วาร์ป: กองไฟ", function() local p = p888FirstPart(workspace:FindFirstChild("UpTreeFireBox")); return p and p.Position end },
        { "วาร์ป: ที่ย่างเนื้อ", function()
            local f = workspace:FindFirstChild("RoastSpots")
            local c = f and f:FindFirstChild("RoastSpot1")
            local p = p888FirstPart(c)
            return p and p.Position
        end },
        { "วาร์ป: กำแพงต้นไม้", function()
            local f = workspace:FindFirstChild("TreeWalls")
            local c = f and f:FindFirstChild("E0")
            local p = p888FirstPart(c)
            return p and p.Position
        end },
        { "วาร์ป: บันไดล่าง", function() local p = p888FirstPart(workspace:FindFirstChild("LadderPromptBase")); return p and p.Position end },
        { "วาร์ป: บันไดบน", function() local p = p888FirstPart(workspace:FindFirstChild("LadderPromptTop")); return p and p.Position end },
        { "วาร์ป: แคมป์นักล่า", function() local p = p888FirstPart(workspace:FindFirstChild("HunterCamp")); return p and p.Position end },
        { "วาร์ป: จุดเกิด", function() local p = p888FirstPart(workspace:FindFirstChild("SpawnLocation")); return p and p.Position end },
    }
    for _, item in ipairs(warpTargets) do
        local rowBtn = WarpSection:Button()
        rowBtn:Add(item[1], function()
            local pos = item[2]()
            if pos then
                p888Warp(pos)
            else
                safeNotify("PASSS888", "ไม่พบจุดวาร์ป / Target not found", 3)
            end
        end)
    end

    local SkillSection = P888Page:Section({Name = "ใช้สกิลออโต้ & ล็อกกล้องบอส", Side = 2})
    SkillSection:Toggle({
        Name = "ใช้สกิลออโต้ (Z/X/C)",
        Flag = "P888_AutoSkill",
        Default = false,
        Callback = function(v)
            _G.AutoSkill = v
            _G._p888SkillDiagAt = 0
            if v then safeNotify("PASSS888", "Auto Skill: เปิดแล้ว", 2) end
        end,
    })
    SkillSection:Dropdown({
        Name = "โหมดเลือกอาวุธ",
        Items = {"หลายอาวุธ", "อาวุธเดียว"},
        Flag = "P888_SkillMode",
        Default = "หลายอาวุธ",
        Multi = false,
        Callback = function(v) _G.SkillMode = v end,
    })
    local SkillWeaponDropdown = SkillSection:Dropdown({
        Name = "อาวุธที่ใช้สกิล",
        Items = p888WeaponChoices(),
        Flag = "P888_SkillWeapons",
        Default = {"ทั้งหมด"},
        Multi = true,
        Callback = function(v) _G.SkillWeapons = v end,
    })
    task.spawn(function()
        local gen = getgenv().__P888_GEN
        local known = {}
        for _, n in ipairs(p888WeaponChoices()) do known[n] = true end
        while Library and getgenv().__P888_GEN == gen do
            task.wait(2)
            if _G.AutoSkill then
                pcall(function()
                    for _, n in ipairs(p888WeaponChoices()) do
                        if not known[n] then
                            known[n] = true
                            if SkillWeaponDropdown and SkillWeaponDropdown.Add then SkillWeaponDropdown:Add(n) end
                        end
                    end
                end)
            end
        end
    end)
    SkillSection:Toggle({
        Name = "กดสกิลอัตโนมัติเสมอ (ไม่ดูระยะ)",
        Flag = "P888_SkillAlways",
        Default = false,
        Callback = function(v) _G.SkillAlways = v end,
    })
    SkillSection:Toggle({
        Name = "ไม่สนคูลดาวน์ (สแปมสกิล)",
        Flag = "P888_NoSkillCD",
        Default = false,
        Callback = function(v)
            _G.P888.NoSkillCD = v
            safeNotify("PASSS888", v and "ไม่สนคูลดาวน์: เปิด (สแปมสกิล)" or "ไม่สนคูลดาวน์: ปิด", 2)
        end,
    })
    SkillSection:Slider({
        Name = "ระยะใช้สกิล",
        Flag = "P888_SkillRange",
        Min = 5, Max = 200, Default = 25, Suffix = " สตัด", Decimals = 5,
        Callback = function(v) _G.SkillRange = v end,
    })
    SkillSection:Toggle({
        Name = "ล็อกกล้องที่บอส",
        Flag = "P888_LockCamBoss",
        Default = false,
        Callback = function(v) _G.LockCamBoss = v end,
    })
    SkillSection:Dropdown({
        Name = "บอสที่ล็อกกล้อง",
        Items = {"กระสือ", "กระหัง", "เปรต", "เสือสมิง", "Ghoul", "นาเดีย"},
        Flag = "P888_LockCamBossTypes",
        Default = {"กระสือ", "กระหัง", "เปรต", "เสือสมิง", "Ghoul", "นาเดีย"},
        Multi = true,
        Callback = function(v) _G.LockCamBossTypes = v end,
    })

    do
        local AuraSection = P888Page:Section({Name = "ออร่า & เก็บของ (Aura & Loot)", Side = 1})
        AuraSection:Toggle({
            Name = "กด Prompt ทั้งหมดในระยะ (Prompt Aura)",
            Flag = "P888_PromptAura",
            Default = false,
            Callback = function(v) _G.P888.PromptAura = v end,
        })
        AuraSection:Slider({
            Name = "ระยะ Prompt Aura",
            Flag = "P888_PromptRange",
            Min = 5, Max = 80, Default = 20, Suffix = " สตัด", Decimals = 1,
            Callback = function(v) _G.P888.PromptRange = v end,
        })
        AuraSection:Slider({
            Name = "ดีเลย์ Prompt Aura",
            Flag = "P888_PromptDelay",
            Min = 0.1, Max = 1, Default = 0.3, Suffix = " วิ", Decimals = 0.05,
            Callback = function(v) _G.P888.PromptDelay = v end,
        })
        AuraSection:Toggle({
            Name = "ดูดไอเทม / เก็บของอัตโนมัติ (Auto Loot)",
            Flag = "P888_AutoLoot",
            Default = false,
            Callback = function(v) _G.P888.AutoLoot = v end,
        })
        AuraSection:Slider({
            Name = "ระยะ Auto Loot",
            Flag = "P888_LootRange",
            Min = 5, Max = 120, Default = 30, Suffix = " สตัด", Decimals = 1,
            Callback = function(v) _G.P888.LootRange = v end,
        })
        AuraSection:Toggle({
            Name = "ชุบชีวิตศพอัตโนมัติ (Auto Revive Corpse)",
            Flag = "P888_AutoReviveCorpse",
            Default = false,
            Callback = function(v) _G.P888.AutoReviveCorpse = v end,
        })
        AuraSection:Toggle({
            Name = "ปล่อยศพอัตโนมัติ (Auto Release Corpse)",
            Flag = "P888_AutoReleaseCorpse",
            Default = false,
            Callback = function(v) _G.P888.AutoReleaseCorpse = v end,
        })

        local GrabSection = P888Page:Section({Name = "กันถูกจับ (Anti-Grab)", Side = 2})
        GrabSection:Toggle({
            Name = "กันถูกจับ / กันลาก / กันตรึง",
            Flag = "P888_AntiGrab",
            Default = false,
            Callback = function(v) _G.P888.AntiGrab = v end,
        })
        GrabSection:Toggle({
            Name = "กดปุ่มมินิเกม (ตัวอักษรสุ่ม / RESIST) อัตโนมัติ",
            Flag = "P888_AutoQTE",
            Default = true,
            Callback = function(v)
                _G.AutoQTE = v
                safeNotify("PASSS888", v and "Auto QTE: เปิด" or "Auto QTE: ปิด", 2)
            end,
        })

        local SpySection = P888Page:Section({Name = "Remote Spy & Replay", Side = 2})
        SpySection:Toggle({
            Name = "เปิด Remote Spy (ดักการยิง Remote)",
            Flag = "P888_SpyOn",
            Default = false,
            Callback = function(v)
                P888X.spyOn = v
                if v then
                    local ok = P888X.installSpy()
                    safeNotify("PASSS888", ok and "Remote Spy: ON" or "Remote Spy: ตัวรันไม่รองรับ hook", 3)
                end
            end,
        })
        SpySection:Toggle({
            Name = "พิมพ์ Log ลง F9",
            Flag = "P888_SpyPrint",
            Default = false,
            Callback = function(v) P888X.spyPrint = v end,
        })
        local spyBtn1 = SpySection:Button()
        spyBtn1:Add("แสดง Log ล่าสุด (F9)", function() pcall(P888X.printLog) end)
        local spyBtnCopy = SpySection:Button()
        spyBtnCopy:Add("คัดลอก Log (Clipboard)", function() pcall(P888X.copyLog) end)
        local spyBtnWin = SpySection:Button()
        spyBtnWin:Add("เปิดหน้าต่าง Log บนจอ", function() pcall(P888X.showLogWindow) end)
        local spyBtnMap1 = SpySection:Button()
        spyBtnMap1:Add("ดัมพ์แมพทั้งหมด (คัดลอกลง Clipboard)", function()
            task.spawn(function()
                P888X.dumpMap()
                pcall(P888X.copyMap)
            end)
        end)
        local spyBtnMap2 = SpySection:Button()
        spyBtnMap2:Add("เปิดหน้าต่าง Map Dump บนจอ", function() pcall(P888X.showMapWindow) end)
        local spyBtnMap3 = SpySection:Button()
        spyBtnMap3:Add("ดัมพ์แบบสั้น (เฉพาะสำคัญ) + คัดลอก", function()
            task.spawn(function()
                P888X.dumpMapShort()
                pcall(P888X.copyMapShort)
            end)
        end)
        local spyBtn2 = SpySection:Button()
        spyBtn2:Add("เล่นซ้ำรายการล่าสุด", function() pcall(P888X.replay, P888X.spyLastAny) end)
        local spyBtn3 = SpySection:Button()
        spyBtn3:Add("เล่นซ้ำรายการก่อนหน้า", function()
            local log = P888X.spyLog
            if #log == 0 then safeNotify("PASSS888", "Log ว่าง", 2) return end
            P888X.spyIdx = P888X.spyIdx - 1
            if P888X.spyIdx < 1 then P888X.spyIdx = #log end
            pcall(P888X.replay, log[P888X.spyIdx])
        end)
        local spyBtn4 = SpySection:Button()
        spyBtn4:Add("ล้าง Log", function()
            P888X.spyLog = {}
            P888X.spyLast = {}
            P888X.spyLastAny = nil
            P888X.spyIdx = 0
            safeNotify("PASSS888", "ล้าง Log แล้ว", 2)
        end)
        SpySection:Dropdown({
            Name = "Auto Replay Remote (ซื้อ/อัปเกรด/คราฟ)",
            Items = {"ปิด", "StatUpgrade", "StatReset", "Shop", "Merchant.Buy", "Craft", "TableCraft", "Enhance.Request", "Gacha.Roll", "RankRemote", "Perks.Request", "AkomSkillRequest", "AkomSkill2Request", "SwordSkill", "KhmerSkill", "VoidOrb", "DuoGunsShot", "AxeThrow", "GunFire", "BandageSelfHeal", "ReviveCorpse", "ReleaseCorpse", "InventoryDrop"},
            Flag = "P888_AutoReplayName",
            Default = "ปิด",
            Multi = false,
            Callback = function(v) P888X.autoName = v P888X.autoWarned = false end,
        })
        SpySection:Slider({
            Name = "Auto Replay ทุก",
            Flag = "P888_AutoReplayInterval",
            Min = 0.5, Max = 10, Default = 2, Suffix = " วิ", Decimals = 0.5,
            Callback = function(v) P888X.autoInterval = v end,
        })
    end

    -- ===== Quick TP: teleport to key map locations =====
    function P888X.findTpTarget(key)
        local ws = game:GetService("Workspace")
        if not ws then return nil end
        local function posOf(obj)
            if not obj then return nil end
            local ok, p = pcall(function()
                if obj:IsA("BasePart") then return obj.Position end
                if obj:IsA("Model") then
                    local ok2, cf = pcall(function() return obj:GetPivot() end)
                    if ok2 and cf then return cf.Position end
                    local pp = obj.PrimaryPart
                    if pp then return pp.Position end
                end
                for _, d in ipairs(obj:GetDescendants()) do
                    if d:IsA("BasePart") then return d.Position end
                end
                return nil
            end)
            if ok then return p end
            return nil
        end
        local function scanCave()
            local digs = ws:FindFirstChild("DigSites")
            if digs then
                for _, obj in ipairs(digs:GetChildren()) do
                    local okA, v = pcall(function() return obj:GetAttribute("CaveSite") end)
                    if okA and v == true then
                        local p = posOf(obj)
                        if p then return p, obj.Name .. " (CaveSite)" end
                    end
                end
            end
            for _, obj in ipairs(ws:GetDescendants()) do
                local okN, nm = pcall(function() return string.lower(obj.Name) end)
                if okN and nm and string.find(nm, "cave", 1, true) then
                    local p = posOf(obj)
                    if p then return p, obj.Name end
                end
            end
            return nil
        end
        if key == "cave" then return scanCave() end
        local named = {
            huntercamp = {ws, "HunterCamp"},
            sleep = {ws, "SleepSpot"},
            craft = {ws, "CraftTableAnchor"},
            uptree = {ws, "UpTree"},
            roast = {ws, "RoastSpots"},
            dig = {ws, "DigSites"},
            ghost = {ws, "GhostProps"},
            tpzone = {ws, "TeleportZones"},
            outposts = {ws, "Outposts"},
        }
        local sp = named[key]
        if sp then
            local obj = sp[1]:FindFirstChild(sp[2])
            local p = posOf(obj)
            if p then return p, sp[2] end
            return nil
        end
        if string.sub(key, 1, 8) == "outpost_" then
            local folder = ws:FindFirstChild("Outposts")
            if folder then
                for _, obj in ipairs(folder:GetChildren()) do
                    local okN, nm = pcall(function() return string.lower(obj.Name) end)
                    if okN and nm and string.find(nm, key, 1, true) then
                        local p = posOf(obj)
                        if p then return p, obj.Name end
                    end
                end
            end
        end
        return nil
    end
    function P888X.quickTp(key)
        local pos, nm = P888X.findTpTarget(key)
        if not pos then safeNotify("PASSS888", "ไม่พบจุดวาปนี้ในแมพ", 2.5) return false end
        local ch = lp and lp.Character
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        if not (root and root:IsA("BasePart")) then safeNotify("PASSS888", "ไม่พบตัวละคร", 2) return false end
        local ok = pcall(function() root.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0)) end)
        if ok then safeNotify("PASSS888", "วาปไป " .. tostring(nm or key), 2) end
        return ok
    end
    function P888X.fireGun(tool, targetPart)
        if not (tool and tool.Parent) then return false end
        local rs = game:GetService("ReplicatedStorage")
        local sys = rs and rs:FindFirstChild("Systems")
        local combat = sys and sys:FindFirstChild("Combat")
        local remotes = combat and combat:FindFirstChild("Remotes")
        local gf = remotes and remotes:FindFirstChild("GunFire")
        if not gf then return false end
        local root = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local dir = Vector3.new(0, 0, 1)
        if targetPart and targetPart.Parent and root then
            local d = (targetPart.Position - root.Position)
            if d.Magnitude > 0.1 then dir = d.Unit end
        end
        local shotId = math.floor(os.clock() * 1000000) + math.random(1, 9999)
        local ok = pcall(function() gf:FireServer(tool, dir, shotId) end)
        return ok
    end
    local TpSection = P888Page:Section({Name = "วาปจุดสำคัญ (Quick TP)", Side = 2})
    TpSection:Dropdown({
        Name = "เลือกจุดที่จะวาป",
        Items = {"ถ้ำ (Cave)", "Outpost 1", "Outpost 2", "Outpost 3", "Outpost 4", "Hunter Camp", "จุดนอน (SleepSpot)", "โต๊ะคราฟ (CraftTable)", "ต้นไม้ใหญ่ (UpTree)", "จุดย่างเนื้อ (RoastSpots)", "จุดขุด (DigSite)", "GhostProps", "TeleportZones"},
        Flag = "P888_TpChoice",
        Default = "ถ้ำ (Cave)",
        Multi = false,
        Callback = function(v) P888X.tpChoice = v end,
    })
    local tpBtn = TpSection:Button()
    tpBtn:Add("วาปไปจุดที่เลือก", function()
        local mapKey = {
            ["ถ้ำ (Cave)"] = "cave",
            ["Outpost 1"] = "outpost_1", ["Outpost 2"] = "outpost_2",
            ["Outpost 3"] = "outpost_3", ["Outpost 4"] = "outpost_4",
            ["Hunter Camp"] = "huntercamp",
            ["จุดนอน (SleepSpot)"] = "sleep",
            ["โต๊ะคราฟ (CraftTable)"] = "craft",
            ["ต้นไม้ใหญ่ (UpTree)"] = "uptree",
            ["จุดย่างเนื้อ (RoastSpots)"] = "roast",
            ["จุดขุด (DigSite)"] = "dig",
            ["GhostProps"] = "ghost",
            ["TeleportZones"] = "tpzone",
        }
        pcall(P888X.quickTp, mapKey[P888X.tpChoice or "ถ้ำ (Cave)"] or "cave")
    end)
    tpBtn:Add("วาปไปถ้ำทันที (Cave)", function() pcall(P888X.quickTp, "cave") end)

    local LabSection = P888Page:Section({Name = "Remote Lab (ทดสอบ Remote)", Side = 2})
    LabSection:Toggle({
        Name = "เปิดใช้ Remote Lab (เสี่ยงถูกแบน)",
        Flag = "P888_RemoteLab",
        Default = false,
        Callback = function(v) _G.P888.RemoteLab = v end,
    })
    local labList = {
        { "StatUpgrade", "Systems.Player.Remotes.StatUpgrade" },
        { "StatReset", "Systems.Player.Remotes.StatReset" },
        { "Gacha.Roll", "Systems.Perks.Gacha.Roll" },
        { "Perks.Request", "Systems.Perks.Request" },
        { "Perks.State", "Systems.Perks.State" },
        { "Enhance.Request", "Systems.Enhance.Remotes.Request" },
        { "Shop", "Systems.Shop.Shop" },
        { "Merchant.Buy", "Systems.Merchant.Buy" },
        { "Craft", "Systems.Crafting.Remotes.Craft" },
        { "TableCraft", "Systems.Crafting.Remotes.TableCraft" },
        { "RankRemote", "Systems.Ranks.RankRemote" },
        { "AkomSkillRequest", "Systems.Skills.AkomSkillRequest" },
        { "VoidSpinShot", "Systems.Combat.Remotes.VoidSpinShot" },
        { "ExitVote", "Systems.World.ExitVote" },
        { "InventoryDrop", "Systems.Items.InventoryDrop" },
        { "AdminGive", "Systems.GamePass.Remotes.AdminGive" },
        { "Admin.Announce", "Systems.Admin.Announce" },
        { "ReviveCorpse", "Systems.Character.ReviveCorpse" },
        { "ReleaseCorpse", "Systems.Character.ReleaseCorpse" },
        { "BandageSelfHeal", "Systems.Items.BandageSelfHeal" },
    }
    for _, item in ipairs(labList) do
        local labRow = LabSection:Button()
        labRow:Add(item[1], function()
            if not (_G.P888 and _G.P888.RemoteLab) then
                safeNotify("PASSS888", "Remote Lab ปิดอยู่: เปิดสวิตช์ก่อนใช้งาน", 3)
                return
            end
            p888TryRemote(item[2])
        end)
    end
end

local p888OldUnload = Library.Unload
Library.Unload = function(self)
    getgenv().__P888_GEN = (getgenv().__P888_GEN or 0) + 1 -- ให้ connection/ลูปของรอบนี้หยุดทำงาน
    _G.Gappo = false
    for _, key in ipairs({"GeppoLoopConnection", "GeppoJumpConnection", "GeppoCharConnection"}) do
        local conn = getgenv()[key]
        if conn then
            pcall(function() conn:Disconnect() end)
            getgenv()[key] = nil
        end
    end
    pcall(function()
        local plat = workspace:FindFirstChild("GeppoPlatformExecutor")
        if plat then plat:Destroy() end
    end)
    _G.WalkFling = false
    _G.Noclip = false
    p888RestoreHack()
    _G.P888.AttrHack = false
    _G.P888.FillItems = false
    _G.P888.SanityLock = false
    _G.P888.AntiRagdoll = false
    _G.P888.MeleeAura = false
    _G.P888.PickaxeAura = false
    _G.P888.PromptAura = false
    _G.P888.AutoLoot = false
    _G.P888.AutoReviveCorpse = false
    _G.P888.AutoReleaseCorpse = false
    _G.P888.AntiGrab = false
    P888X.spyOn = false
    P888X.autoName = "ปิด"
    pcall(function() if P888X.logGui then P888X.logGui:Destroy() end end)
    P888X.logGui = nil
    pcall(function() if P888X.mapGui then P888X.mapGui:Destroy() end end)
    P888X.mapGui = nil
    P888X.mapBox = nil
    P888X.mapText = nil
    P888X.mapShortText = nil
    P888X.logBox = nil
    p888SanityRestore()
    _G.AutoSkill = false
    _G.LockCamBoss = false
    _G.AutoSleep6PM = false
    _G._finishSleepNight = nil
    _G._sleepPressedAt = nil
    _G._sleepWarpAt = nil
    _G.P888.RemoteLab = false
    _G.AutoCookFull = false
    _G.SafeWarp = false
    _G.AutoLantern = false
    _G.AutoQTE = false
    _G.AutoBossFarm = false
    _G.AutoHitNodes = false
    _G.NoGunAnim = false
    _G.SilentGun = false
    if p888LoadingGui then pcall(function() p888LoadingGui:Destroy() end) p888LoadingGui = nil end
    if tipBox then pcall(function() tipBox:Destroy() end) tipBox = nil end
    if P888H and P888H.holdRelease then pcall(P888H.holdRelease) end
    if p888OldUnload then p888OldUnload(self) end
end

-- ============================================================
-- PASSS888 iOS Liquid Glass UI (merged from p888_ios_patch v2)
-- ทำเฉพาะหน้าตา UI: ธีม iOS, Liquid Glass, Dynamic Island, ฟอนต์,
-- แอนิเมชันเปิดเมนู, หน้าตั้งค่าใหม่ — ไม่แก้ logic/flag เดิมของ hub
-- ============================================================
local function p888ApplyIOSUI()
    local TweenService = game:GetService("TweenService")
    local RunService   = game:GetService("RunService")
    local UIS          = game:GetService("UserInputService")
    local Lighting     = game:GetService("Lighting")
    local GuiService   = game:GetService("GuiService")
    local StatsSvc     = game:GetService("Stats")
    local gen = getgenv().__P888_GEN
    local function alive() return Library ~= nil and getgenv().__P888_GEN == gen end
    local c3 = Color3.fromRGB
    local Ready = false

    -- ค่าตั้งต้น (เซฟอัตโนมัติผ่าน autosave เดิม เพราะใช้ Flag ของ Library)
    local S = {
        Theme = "iOS Dark", Accent = "Blue", CustomAccent = c3(10, 132, 255),
        Font = "iOS (Inter)",
        Compact = true, ShowDesc = false, HideHeading = true, ShowDots = true, TextBoost = 3,
        Thick = 8, Scale = 0.9, Radius = 100, Sidebar = 210,
        AnimOpen = true, AnimStyle = "Zoom", AnimEase = "Back", AnimTime = 0.35, Speed = "Normal",
        Blur = false, BlurSize = 16,
        Glass = true, GlassStrength = 30,
        IslandOn = true, IslandAlways = false, IslandHover = true, PeekMode = "เฉพาะตอนพับ",
        IslandScale = 100, IslandY = 8,
        NotifPos = "ล่างซ้าย", Streamer = false, CollapseKey = "ไม่ใช้",
        NotifOn = true, NotifAdmin = true, NotifSpawn = true, NotifJoin = true, NotifHop = true,
        NotifHeal = true, NotifLowHp = true, NotifMisc = true,
    }

    local Bases = {
        ["iOS Dark"] = {Background = c3(18,18,20), Border = c3(44,44,46), Inline = c3(28,28,30), ["Hovered Element"] = c3(72,72,75), ["Page Background"] = c3(44,44,46), Outline = c3(56,56,58), Element = c3(58,58,61), Text = c3(255,255,255), ["Placeholder Text"] = c3(212,212,218), ["Text Stroke"] = c3(0,0,0)},
        ["OLED Black"] = {Background = c3(0,0,0), Border = c3(22,22,24), Inline = c3(12,12,14), ["Hovered Element"] = c3(58,58,60), ["Page Background"] = c3(28,28,30), Outline = c3(38,38,40), Element = c3(38,38,40), Text = c3(255,255,255), ["Placeholder Text"] = c3(206,206,212), ["Text Stroke"] = c3(0,0,0)},
        ["Graphite"] = {Background = c3(36,37,40), Border = c3(28,29,32), Inline = c3(46,47,51), ["Hovered Element"] = c3(88,89,95), ["Page Background"] = c3(62,63,68), Outline = c3(72,73,79), Element = c3(66,67,72), Text = c3(245,245,247), ["Placeholder Text"] = c3(214,214,222), ["Text Stroke"] = c3(0,0,0)},
        ["Midnight"] = {Background = c3(12,14,22), Border = c3(10,12,18), Inline = c3(20,24,36), ["Hovered Element"] = c3(52,60,84), ["Page Background"] = c3(32,38,56), Outline = c3(42,48,68), Element = c3(36,42,60), Text = c3(240,243,255), ["Placeholder Text"] = c3(206,214,236), ["Text Stroke"] = c3(0,0,0)},
        ["iOS Light"] = {Background = c3(242,242,247), Border = c3(229,229,234), Inline = c3(255,255,255), ["Hovered Element"] = c3(209,209,214), ["Page Background"] = c3(229,229,234), Outline = c3(209,209,214), Element = c3(229,229,234), Text = c3(0,0,0), ["Placeholder Text"] = c3(178,178,182), ["Text Stroke"] = c3(255,255,255)},
    }
    local Accents = {
        Blue = c3(10,132,255), Green = c3(48,209,88), Indigo = c3(94,92,230), Purple = c3(191,90,242),
        Pink = c3(255,55,95), Red = c3(255,69,58), Orange = c3(255,159,10), Yellow = c3(255,214,10),
        Teal = c3(100,210,255), Mint = c3(102,212,207),
    }
    local AccentNames = {"Blue","Green","Indigo","Purple","Pink","Red","Orange","Yellow","Teal","Mint","กำหนดเอง"}

    local function setTheme(key, col)
        local f = Library.SetFlags[key .. "Theme"]
        if f then
            local ok = pcall(f, col, 0)
            if ok then return end
        end
        pcall(function() Library:ChangeTheme(key, col) end)
    end

    -- ฟอนต์
    local Orig = {Reg = Library.FontRegular or Library.Font, Med = Library.Font, Bold = Library.FontBold or Library.Font}
    local Cur = {Reg = Orig.Reg, Med = Orig.Med, Bold = Orig.Bold}

    local function setFont(name)
        if name == "Sarabun (ไทย)" then
            Cur = {Reg = Orig.Reg, Med = Orig.Med, Bold = Orig.Bold}
        else
            local fam = ({
                ["iOS (Inter)"] = "rbxasset://fonts/families/Inter.json",
                ["Gotham"] = "rbxasset://fonts/families/GothamSSm.json",
                ["Source Sans"] = "rbxasset://fonts/families/SourceSansPro.json",
            })[name] or "rbxasset://fonts/families/Inter.json"
            local ok, r, m, b = pcall(function()
                return Font.new(fam, Enum.FontWeight.Regular), Font.new(fam, Enum.FontWeight.Medium), Font.new(fam, Enum.FontWeight.SemiBold)
            end)
            if ok then Cur = {Reg = r, Med = m, Bold = b} end
        end
        Library.FontRegular, Library.Font, Library.FontBold = Cur.Reg, Cur.Med, Cur.Bold
    end

    local function sameFont(a, b)
        if a == b then return true end
        if not a or not b then return false end
        local ok, r = pcall(function() return a.Family == b.Family and a.Weight == b.Weight and a.Style == b.Style end)
        return ok and r == true
    end

    local weightMemo = setmetatable({}, {__mode = "k"})
    local function weightOf(obj)
        local w = weightMemo[obj]
        if w then return w end
        w = 500
        local ok, f = pcall(function() return obj.FontFace end)
        if ok and f then
            if sameFont(f, Orig.Bold) or sameFont(f, Library.FontBold) then w = 600
            elseif sameFont(f, Orig.Reg) or sameFont(f, Library.FontRegular) then w = 400
            elseif sameFont(f, Orig.Med) or sameFont(f, Library.Font) then w = 500
            else
                local ok2, v = pcall(function() return f.Weight.Value end)
                if ok2 and v then w = v end
            end
        end
        weightMemo[obj] = w
        return w
    end
    local function applyFontTo(d)
        local w = weightOf(d)
        local f = (w >= 600) and Cur.Bold or ((w >= 500) and Cur.Med or Cur.Reg)
        if f then d.FontFace = f end
    end

    -- Dynamic Island (ScreenGui แยก อยู่บนสุดของจอ)
    local ISL = {shown = false, mode = "idle", token = 0, collapsed = false, collapsing = false, restoreMorph = false, skipAnim = false}
    local ig = Instance.new("ScreenGui")
    ig.Name = "\0"
    ig.ResetOnSpawn = false
    ig.IgnoreGuiInset = true
    ig.DisplayOrder = 60
    pcall(function() ig.ZIndexBehavior = Enum.ZIndexBehavior.Sibling end)
    local igOk = pcall(function() ig.Parent = gethui() end)
    if not igOk then ig.Parent = game:GetService("CoreGui") end

    local isl = Instance.new("TextButton")
    isl.Name = "Island"
    isl.AutoButtonColor = false
    isl.Text = ""
    isl.BackgroundColor3 = Color3.new(0, 0, 0)
    isl.BorderSizePixel = 0
    isl.AnchorPoint = Vector2.new(0.5, 0)
    isl.Position = UDim2.new(0.5, 0, 0, -120)
    isl.Size = UDim2.fromOffset(128, 34)
    isl.ClipsDescendants = true
    isl.Visible = false
    isl.Parent = ig
    local islCorner = Instance.new("UICorner", isl); islCorner.CornerRadius = UDim.new(0, 24)
    local islStroke = Instance.new("UIStroke", isl)
    islStroke.Color = Color3.new(1, 1, 1)
    islStroke.Transparency = 0.9
    islStroke.Thickness = 1
    islStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    islStroke.LineJoinMode = Enum.LineJoinMode.Round
    local islScale = Instance.new("UIScale", isl)
    islScale.Scale = (tonumber(S.IslandScale) or 100) / 100

    local function mkText(sz, col, bold)
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.TextColor3 = col
        t.TextSize = sz
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextTruncate = Enum.TextTruncate.AtEnd
        t.FontFace = bold and Cur.Bold or Cur.Reg
        weightMemo[t] = bold and 600 or 400
        t.Parent = isl
        return t
    end
    local icon = Instance.new("ImageLabel", isl)
    icon.BackgroundTransparency = 1
    icon.Image = "rbxassetid://90504431196991"
    icon.ImageColor3 = Accents.Blue
    local glyph = Instance.new("TextLabel", isl)
    glyph.BackgroundTransparency = 1
    glyph.Text = ""
    glyph.TextScaled = true
    glyph.TextColor3 = Color3.new(1, 1, 1)
    glyph.TextXAlignment = Enum.TextXAlignment.Center
    glyph.TextYAlignment = Enum.TextYAlignment.Center
    glyph.Visible = false
    local title = mkText(13, Color3.new(1, 1, 1), true); title.Text = "PASSS888"
    local sub   = mkText(12, c3(152, 152, 157), false); sub.TextTransparency = 1
    local hint  = mkText(11, c3(110, 110, 116), false); hint.TextTransparency = 1
    local dot = Instance.new("Frame", isl)
    dot.BackgroundColor3 = c3(48, 209, 88); dot.BorderSizePixel = 0
    dot.Size = UDim2.fromOffset(8, 8); dot.AnchorPoint = Vector2.new(0.5, 0.5)
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    pcall(function()
        TweenService:Create(dot, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.6}):Play()
    end)

    local Lay = {
        idle  = {w = 128, h = 34, ip = UDim2.fromOffset(10, 8),  is = 18, tp = UDim2.fromOffset(36, 0),  tw = 76,  th = 34, ts = 13, sp = UDim2.fromOffset(36, 34), sw = 60,  hp = UDim2.fromOffset(36, 50), dy = 17, sub = false, hint = false},
        hover = {w = 312, h = 96, ip = UDim2.fromOffset(16, 14), is = 26, tp = UDim2.fromOffset(52, 14), tw = 200, th = 26, ts = 15, sp = UDim2.fromOffset(18, 48), sw = 276, hp = UDim2.fromOffset(18, 70), dy = 27, sub = true,  hint = true},
        peek  = {w = 360, h = 64, ip = UDim2.fromOffset(14, 20), is = 24, tp = UDim2.fromOffset(48, 11), tw = 270, th = 20, ts = 14, sp = UDim2.fromOffset(48, 32), sw = 270, hp = UDim2.fromOffset(48, 50), dy = 32, sub = true,  hint = false},
    }
    local function layoutIsland(mode, animate)
        if not S.AnimOpen then animate = false end
        local L = Lay[mode]
        local tBack  = TweenInfo.new(animate and 0.45 or 0, Enum.EasingStyle.Back,  Enum.EasingDirection.Out)
        local tQuint = TweenInfo.new(animate and 0.30 or 0, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(isl, tBack, {Size = UDim2.fromOffset(L.w, L.h)}):Play()
        TweenService:Create(icon, tQuint, {Position = L.ip, Size = UDim2.fromOffset(L.is, L.is)}):Play()
        TweenService:Create(glyph, tQuint, {Position = L.ip, Size = UDim2.fromOffset(L.is, L.is)}):Play()
        title.TextSize = L.ts
        TweenService:Create(title, tQuint, {Position = L.tp, Size = UDim2.fromOffset(L.tw, L.th)}):Play()
        TweenService:Create(sub, tQuint, {Position = L.sp, Size = UDim2.fromOffset(L.sw, 16), TextTransparency = L.sub and 0 or 1}):Play()
        TweenService:Create(hint, tQuint, {Position = L.hp, Size = UDim2.fromOffset(L.sw, 14), TextTransparency = L.hint and 0 or 1}):Play()
        TweenService:Create(dot, tQuint, {Position = UDim2.fromOffset(L.w - 16, L.dy)}):Play()
    end

    local fps = 60
    Library:Connect(RunService.RenderStepped, function(dt)
        fps = fps + ((1 / math.max(dt, 0.001)) - fps) * 0.1
    end)
    local function updateSub()
        local ping = 0
        pcall(function() ping = math.floor(StatsSvc.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        local el = math.floor(os.clock() - (scriptStartTime or os.clock()))
        sub.Text = string.format("FPS %d   •   Ping %d ms   •   %02d:%02d:%02d", math.floor(fps), ping, math.floor(el / 3600), math.floor((el % 3600) / 60), el % 60)
    end
    task.spawn(function()
        while alive() do
            task.wait(0.5)
            if ISL.shown and ISL.mode == "hover" then pcall(updateSub) end
        end
    end)

    function ISL.setMode(mode)
        ISL.mode = mode
        if mode == "idle" then
            title.Text = "PASSS888"
            dot.BackgroundColor3 = c3(48, 209, 88)
            icon.Visible = true; glyph.Visible = false
        elseif mode == "hover" then
            title.Text = "PASSS888 HUB"
            icon.Visible = true; glyph.Visible = false
            updateSub()
            hint.Text = "แตะเพื่อเปิดเมนู  •  ปุ่ม: " .. string.gsub(tostring(Library.MenuKeybind), "Enum.KeyCode.", "")
        end
        layoutIsland(mode, true)
    end
    local islPosTween = nil
    function ISL.show(inPlace)
        if ISL.shown then return end
        ISL.shown = true
        ISL.mode = "idle"
        title.Text = "PASSS888"
        icon.Visible = true; glyph.Visible = false
        isl.Visible = true
        layoutIsland("idle", false)
        if islPosTween then pcall(function() islPosTween:Cancel() end) islPosTween = nil end
        if inPlace or not S.AnimOpen then
            isl.Position = UDim2.new(0.5, 0, 0, S.IslandY)
        else
            isl.Position = UDim2.new(0.5, 0, 0, -80)
            islPosTween = TweenService:Create(isl, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 0, S.IslandY)})
            islPosTween:Play()
        end
    end
    function ISL.hide(instant)
        if not ISL.shown then return end
        ISL.shown = false
        ISL.token = ISL.token + 1
        if islPosTween then pcall(function() islPosTween:Cancel() end) islPosTween = nil end
        if instant or not S.AnimOpen then isl.Visible = false return end
        islPosTween = TweenService:Create(isl, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(0.5, 0, 0, -120)})
        islPosTween:Play()
        islPosTween.Completed:Once(function() if not ISL.shown then isl.Visible = false end end)
    end
    local function islandKeep() return ISL.collapsed or (S.IslandAlways and S.IslandOn) end
    function ISL.peek(t, d, dur, crit, kind)
        if not S.IslandOn or S.PeekMode == "ปิด" then return end
        -- แจ้งเตือนวิกฤต: เด้งแม้ตั้ง "เฉพาะตอนพับ"
        if not crit and S.PeekMode == "เฉพาะตอนพับ" and not islandKeep() then return end
        ISL.token = ISL.token + 1
        local my = ISL.token
        if not ISL.shown then ISL.show() end
        title.Text = t
        sub.Text = string.gsub(d or "", "\n", " ")
        ISL.mode = "peek"
        dot.BackgroundColor3 = crit and c3(255, 69, 58) or c3(48, 209, 88)
        -- ไอคอนตามสถานะ: แจ้งเตือน = กระดิ่ง, เลือดต่ำ = เตือน
        icon.Visible = false
        glyph.Visible = true
        glyph.Text = (kind == "lowhp") and "⚠" or "🔔"
        glyph.TextColor3 = crit and c3(255, 69, 58) or Color3.new(1, 1, 1)
        layoutIsland("peek", true)
        task.delay(dur or 3, function()
            if ISL.token ~= my or not alive() then return end
            dot.BackgroundColor3 = c3(48, 209, 88)
            if islandKeep() then ISL.setMode("idle") else ISL.hide() end
        end)
    end
    isl.MouseEnter:Connect(function()
        if S.IslandHover and ISL.shown and ISL.mode == "idle" then ISL.setMode("hover") end
    end)
    isl.MouseLeave:Connect(function()
        if ISL.mode == "hover" then ISL.setMode("idle") end
    end)

    -- Blur ฉากหลังตอนเปิดเมนู (BlurEffect ของ patch เอง เพื่อไม่แตะ effect ของสคริปต์อื่น)
    local blur = Instance.new("BlurEffect")
    blur.Name = "P888LiquidGlassBlur"; blur.Size = 0; blur.Parent = Lighting
    local function setBlur(on)
        TweenService:Create(blur, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = (on and S.Blur) and S.BlurSize or 0}):Play()
    end

    -- Sweep: ฟอนต์ / เลย์เอาต์ / มุมโค้ง / สี
    local cornerMemo, sliderMemo, btnMemo = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})

    local function pageFix(d, heading)
        local y0 = S.HideHeading and 4 or 56
        heading.Visible = not S.HideHeading
        local subBar, body
        for _, c in ipairs(d:GetChildren()) do
            if c ~= heading and c:IsA("GuiObject") then
                local r = c:GetAttribute("P888Role")
                if not r then
                    if c:IsA("Frame") and c.Size.Y.Offset == 35 then r = "sub"
                    elseif c.Size.Y.Scale == 1 then r = "body" end
                    if r then c:SetAttribute("P888Role", r) end
                end
                if r == "sub" then subBar = c elseif r == "body" then body = c end
            end
        end
        if subBar then subBar.Position = UDim2.new(0, 0, 0, y0) end
        if body then
            local y = subBar and (y0 + 43) or y0
            body.Position = UDim2.new(0, 0, 0, y)
            body.Size = UDim2.new(1, 0, 1, -y)
        end
    end

    -- เพิ่มขนาดตัวอักษรทั้ง UI (จำค่าเดิมไว้ ปรับกี่ครั้งก็ไม่ทบ)
    local sizeMemo = setmetatable({}, {__mode = "k"})
    local function boostText(d)
        if not (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) then return end
        if d.TextScaled or d:GetAttribute("P888Sized") then return end
        local o = sizeMemo[d]
        if not o then o = d.TextSize; sizeMemo[d] = o end
        if o <= 16 then d.TextSize = math.min(o + (tonumber(S.TextBoost) or 0), 18) end
    end
    local function setSz(t, v)
        t.TextSize = v + (tonumber(S.TextBoost) or 0)
        t:SetAttribute("P888Sized", true)
    end

    local function layoutOne(d)
        local cls = d.ClassName
        if cls == "Frame" then
            local h = d:FindFirstChild("P888PageHeading")
            if h then pageFix(d, h) return end
            -- Label (มี SubElements)
            if d.Size.Y.Offset == 20 and d.Size.X.Scale == 1 and d.Size.X.Offset == 0 then
                local t, se
                for _, c in ipairs(d:GetChildren()) do
                    if c:IsA("TextLabel") then t = c elseif c:IsA("Frame") and c:FindFirstChildOfClass("UIListLayout") then se = c end
                end
                if t and se then se.Position = UDim2.new(0, t.TextBounds.X + 8, 0, 0) end
            end
            return
        end
        if cls ~= "TextButton" then return end
        -- Toggle
        local desc = d:FindFirstChild("P888ToggleDescription")
        if desc and d.Size.X.Scale == 1 and d.Size.X.Offset == 0 then
            local compact = S.Compact
            local showD = (not compact) or S.ShowDesc
            d.Size = UDim2.new(1, 0, 0, (not compact) and 62 or (S.ShowDesc and 52 or 40))
            desc.Visible = showD
            desc.Position = UDim2.new(0, 2, 0, compact and 30 or 34)
            desc.Size = UDim2.new(1, -80, 0, 16)
            setSz(desc, compact and 12 or 14)
            local txt, se
            for _, c in ipairs(d:GetChildren()) do
                if c:IsA("TextLabel") and c ~= desc then
                    txt = c
                    setSz(c, compact and 15 or 16)
                    c.Position = showD and UDim2.new(0, 2, 0, compact and 15 or 13) or UDim2.new(0, 2, 0.5, 0)
                elseif c:IsA("Frame") and c:FindFirstChildOfClass("UIListLayout") then
                    se = c
                end
            end
            if txt and se then se.Position = UDim2.new(0, txt.TextBounds.X + 18, 0, 0) end
            return
        end
        -- Dropdown / Textbox: เว้นช่องว่างระหว่างชื่อกับช่องกรอก
        if d.Size.X.Scale == 1 and d.Size.X.Offset == 0 and (d.Size.Y.Offset == 40 or d.Size.Y.Offset == 46 or d.Size.Y.Offset == 48) then
            local lbl, box
            for _, c in ipairs(d:GetChildren()) do
                if c:IsA("TextLabel") then lbl = c
                elseif (c:IsA("TextButton") or c:IsA("Frame")) and c.AnchorPoint.Y == 1 and c.Size.Y.Offset == 26 and c.Size.X.Scale == 1 then box = c end
            end
            if lbl and box then
                d.Size = UDim2.new(1, 0, 0, 48)
                lbl.Size = UDim2.new(0, 0, 0, 16)
                box.Position = UDim2.new(0, 0, 1, 0)
                return
            end
        end
        -- Slider (RealSlider คือ TextButton ที่ ClipsDescendants และสูง 10)
        if sliderMemo[d] or (d.ClipsDescendants and d.Size.Y.Offset == 10 and d.Size.X.Scale == 1 and d.Size.X.Offset == 0) then
            sliderMemo[d] = true
            local th = S.Thick
            d.ClipsDescendants = false
            d.BorderSizePixel = 0
            d.AnchorPoint = Vector2.new(0, 1)
            d.Position = UDim2.new(0, 0, 1, -4)
            d.Size = UDim2.new(1, 0, 0, th)
            local par = d.Parent
            if par and par:IsA("Frame") then
                par.Size = UDim2.new(1, 0, 0, 22 + th)
                for _, c in ipairs(par:GetChildren()) do
                    if c:IsA("TextLabel") then setSz(c, 14) end
                end
            end
            local accent
            for _, c in ipairs(d:GetChildren()) do if c:IsA("Frame") then accent = c end end
            if accent then
                if not accent:FindFirstChildOfClass("UICorner") then
                    Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)
                end
                local knob
                for _, c in ipairs(accent:GetChildren()) do if c:IsA("Frame") then knob = c end end
                if knob then
                    knob.AnchorPoint = Vector2.new(0.5, 0.5)
                    knob.Position = UDim2.new(1, 0, 0.5, 0)
                    knob.Size = UDim2.fromOffset(14, 14)
                    knob.BorderSizePixel = 0
                    knob.BackgroundColor3 = Color3.new(1, 1, 1)
                    pcall(function() Library:ChangeItemTheme(knob, {BackgroundColor3 = function() return Color3.new(1, 1, 1) end}) end)
                    local st = knob:FindFirstChildOfClass("UIStroke")
                    if st then st.Transparency = 0.75 end
                    if not knob:FindFirstChildOfClass("UICorner") then
                        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
                    end
                end
            end
            return
        end
        -- ปุ่ม (28px + UIGradient)
        if d.Size.Y.Offset == 28 and d.Size.X.Scale == 1 and d.Size.X.Offset == 0 and d:FindFirstChildOfClass("UIGradient") then
            if not btnMemo[d] then
                btnMemo[d] = true
                local cr = d:FindFirstChildOfClass("UICorner")
                if cr then cr.CornerRadius = UDim.new(0, 10) end
            end
            for _, c in ipairs(d:GetChildren()) do
                if c:IsA("TextLabel") then setSz(c, 14) end
            end
        end
    end

    local function radiusOne(d)
        local o = cornerMemo[d]
        if not o then o = d.CornerRadius; cornerMemo[d] = o end
        local k = math.clamp((tonumber(S.Radius) or 100) / 100, 0, 2)
        local r
        if o.Scale > 0 then
            -- ค่า Scale เดิมไม่โค้งในบางเครื่อง: เปลี่ยนเป็นพิกเซล (ค่ามาก = ทรงแคปซูล)
            r = math.floor(999 * k + 0.5)
        else
            r = math.floor(o.Offset * k + 0.5)
        end
        d.CornerRadius = UDim.new(0, math.max(0, r))
        local p = d.Parent
        if p and p:IsA("GuiObject") then
            local st = p:FindFirstChildOfClass("UIStroke")
            if st then st.LineJoinMode = Enum.LineJoinMode.Round end
        end
    end

    local function recolorOne(d)
        local n = d.Name
        if n == "P888ToggleDescription" or n == "P888BrandSubtitle" or n == "P888ProfileUser" or n == "P888PageHeadingSubtitle" or n == "P888NavGroup" then
            d.TextColor3 = Library.Theme["Placeholder Text"]
        elseif n == "P888ProfileName" then
            d.TextColor3 = Library.Theme.Text
        elseif n == "P888StatCell" then
            d.BackgroundColor3 = Library.Theme["Page Background"]
        elseif n == "P888StatCap" then
            d.TextColor3 = Library.Theme["Placeholder Text"]
        elseif n == "P888StatVal" then
            if d:GetAttribute("P888Dim") then d.TextColor3 = Library.Theme["Placeholder Text"]
            elseif not d:GetAttribute("P888Accent") then d.TextColor3 = Library.Theme.Text end
        elseif n == "P888ToggleDivider" then
            d.BackgroundColor3 = Library.Theme.Outline
        elseif d:IsA("ScrollingFrame") and not Library.ThemeMap[d] then
            d.ScrollBarImageColor3 = Library.Theme.Accent
        end
    end

    local function sweep(f)
        for _, root in ipairs({Library.Holder.Instance, Library.UnusedHolder.Instance, ig}) do
            local isIg = (root == ig)
            local list = root:GetDescendants()
            if not isIg and (f.font or f.layout or f.boost) then
                for _, d in ipairs(list) do pcall(boostText, d) end
            end
            for _, d in ipairs(list) do
                if f.font and (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) then
                    pcall(applyFontTo, d)
                end
                if not isIg then
                    if f.layout then pcall(layoutOne, d) end
                    if f.radius and d:IsA("UICorner") then pcall(radiusOne, d) end
                    if f.recolor then pcall(recolorOne, d) end
                end
            end
        end
    end
    for _, root in ipairs({Library.Holder.Instance, Library.UnusedHolder.Instance}) do
        Library:Connect(root.DescendantAdded, function(d)
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                if not weightMemo[d] then
                    task.defer(function() pcall(applyFontTo, d) end)
                end
                if not sizeMemo[d] and not d:GetAttribute("P888Sized") then
                    task.defer(function() pcall(boostText, d) end)
                end
            end
        end)
    end

    local function applyTheme()
        local b = Bases[S.Theme] or Bases["iOS Dark"]
        local acc = (S.Accent == "กำหนดเอง" and S.CustomAccent) or Accents[S.Accent] or Accents.Blue
        for k, v in pairs(b) do setTheme(k, v) end
        setTheme("Gradient", c3(255, 255, 255))
        setTheme("Accent", acc)
        icon.ImageColor3 = acc
    end

    -- Liquid Glass: โปร่งแสงพอดี + ขอบกระจกสะท้อนแสง
    -- หมายเหตุ: Roblox ใช้ UIStroke ได้ทีละตัวต่อ GuiObject จึงต้องปรับ stroke เดิม
    -- ไม่ใช่เพิ่ม UIStroke ตัวที่สอง (จะไม่แสดงผล)
    local glassMemo = setmetatable({}, {__mode = "k"})
    local function glassPanel(obj, transparency)
        if not obj or not obj:IsA("GuiObject") then return end
        local memo = glassMemo[obj]
        if not memo then
            memo = {BackgroundTransparency = obj.BackgroundTransparency, Stroke = nil, CreatedStroke = false}
            glassMemo[obj] = memo
        end
        obj.BackgroundTransparency = math.clamp(transparency, 0.08, 0.62)
        local stroke = obj:FindFirstChildOfClass("UIStroke")
        if not stroke then
            stroke = Instance.new("UIStroke")
            stroke.Name = "P888LiquidGlassStroke"
            stroke.Thickness = 1
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.LineJoinMode = Enum.LineJoinMode.Round
            stroke.Parent = obj
            memo.CreatedStroke = true
        elseif not memo.Stroke then
            memo.Stroke = stroke
            memo.StrokeCaptured = true
            memo.OriginalColor = stroke.Color
            memo.OriginalTransparency = stroke.Transparency
        end
        stroke.Color = Color3.new(1, 1, 1)
        stroke.Transparency = 0.72
    end

    local function applyGlass()
        local items = Window.Items
        if S.Glass then
            local strength = math.clamp(tonumber(S.GlassStrength) or 30, 10, 55)
            local adjust = (strength - 30) / 100
            local targets = {
                {"Window", 0.14},
                {"Side", 0.20},
                {"TopBar", 0.17},
            }
            for _, entry in ipairs(targets) do
                local item = items[entry[1]]
                local obj = item and item.Instance
                pcall(glassPanel, obj, entry[2] + adjust)
            end
            isl.BackgroundTransparency = 0.10 + adjust
            islStroke.Transparency = 0.48
        else
            for obj, memo in pairs(glassMemo) do
                if obj and obj.Parent then
                    pcall(function() obj.BackgroundTransparency = memo.BackgroundTransparency end)
                    local stroke = obj:FindFirstChildOfClass("UIStroke")
                    if stroke then
                        if memo.CreatedStroke then
                            stroke:Destroy()
                        elseif memo.StrokeCaptured then
                            stroke.Color = Library.Theme.Outline
                            stroke.Transparency = memo.OriginalTransparency or 0
                        end
                    end
                end
                glassMemo[obj] = nil
            end
            isl.BackgroundTransparency = 0
            islStroke.Transparency = 0.9
        end
    end

    local function applySide()
        local W = Window.Items
        local s = S.Sidebar
        W["Side"].Instance.Size = UDim2.new(0, s, 1, -16)
        W["Content"].Instance.Position = UDim2.new(0, s + 14, 0, 56)
        W["Content"].Instance.Size = UDim2.new(1, -(s + 26), 1, -66)
        W["TopBar"].Instance.Position = UDim2.new(0, s + 14, 0, 8)
        W["TopBar"].Instance.Size = UDim2.new(1, -(s + 26), 0, 42)
    end

    local function applyScale()
        local win = Window.Items["Window"].Instance
        local us = win:FindFirstChild("P888WindowScale")
        if us then us.Scale = S.Scale end
        win.Position = UDim2.new(0.5, -(win.Size.X.Offset * S.Scale) / 2, 0.5, -(win.Size.Y.Offset * S.Scale) / 2)
    end

    local function applyNotif()
        local nh = Library.NotifHolder.Instance
        local lay = nh:FindFirstChildOfClass("UIListLayout")
        local p = S.NotifPos
        local right = string.find(p, "ขวา", 1, true) ~= nil
        local top = string.find(p, "บน", 1, true) ~= nil
        nh.AnchorPoint = Vector2.new(right and 1 or 0, 0)
        nh.Position = UDim2.new(right and 1 or 0, 0, 0, 0)
        if lay then
            lay.VerticalAlignment = top and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
            lay.HorizontalAlignment = right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
        end
    end
    Library:Connect(Library.NotifHolder.Instance.ChildAdded, function(c)
        if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
            local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0, 14); u.Parent = c
        end
    end)

    -- เพิ่มชื่อผู้ใช้ที่เมนูล่างซ้าย (ข้าง avatar)
    do
        local side = Window.Items["Side"].Instance
        if not Window.Items["ProfileName"] then
            local pn = Instance.new("TextLabel")
            pn.Name = "P888ProfileName"
            pn.Parent = side
            pn.BackgroundTransparency = 1
            pn.Position = UDim2.new(0, 8, 1, -72)
            pn.Size = UDim2.new(1, -40, 0, 18)
            pn.FontFace = Cur.Bold
            pn.Text = tostring(lp.DisplayName)
            pn.TextColor3 = Library.Theme.Text
            pn.TextSize = 14; pn:SetAttribute("P888Sized", true)
            pn.TextXAlignment = Enum.TextXAlignment.Left
            pn.TextTruncate = Enum.TextTruncate.AtEnd
            Window.Items["ProfileName"] = {Instance = pn}
        end
        if not Window.Items["ProfileUser"] then
            local pu = Instance.new("TextLabel")
            pu.Name = "P888ProfileUser"
            pu.Parent = side
            pu.BackgroundTransparency = 1
            pu.Position = UDim2.new(0, 8, 1, -54)
            pu.Size = UDim2.new(1, -40, 0, 16)
            pu.FontFace = Cur.Reg
            pu.Text = "@" .. tostring(lp.Name)
            pu.TextColor3 = Library.Theme["Placeholder Text"]
            pu.TextSize = 12; pu:SetAttribute("P888Sized", true)
            pu.TextXAlignment = Enum.TextXAlignment.Left
            pu.TextTruncate = Enum.TextTruncate.AtEnd
            Window.Items["ProfileUser"] = {Instance = pu}
        end
    end
    local function applyStreamer()
        local it = Window.Items
        if it["ProfileName"] then it["ProfileName"].Instance.Text = S.Streamer and "Hidden" or tostring(lp.DisplayName) end
        if it["ProfileUser"] then it["ProfileUser"].Instance.Text = S.Streamer and "@hidden" or ("@" .. tostring(lp.Name)) end
        if it["Avatar"] then it["Avatar"].Instance.ImageTransparency = S.Streamer and 1 or 0 end
    end

    local function applySpeed()
        local m = ({Fast = {0.12, 0.12, 0.15}, Normal = {0.2, 0.2, 0.2}, Smooth = {0.32, 0.3, 0.32}, Off = {0.01, 0.01, 0.01}})[S.Speed]
        if not m then return end
        Library.Tween.Time = m[1]
        Library.FadeSpeed = m[2]
        Window.FadeTime = m[3]
    end

    local run
    local pending, sched = {}, false
    local function request(f)
        for k, v in pairs(f) do pending[k] = v end
        if not sched then
            sched = true
            task.defer(function()
                sched = false
                local p = pending
                pending = {}
                if alive() then run(p) end
            end)
        end
    end
    run = function(f)
        if f.theme then applyTheme(); f.recolor = true; f.glass = true end
        if f.font then setFont(S.Font) end
        if f.font or f.layout or f.radius or f.recolor or f.boost then sweep(f) end
        if f.font then
            task.delay(0.45, function() if alive() then sweep({layout = true}) end end)
        end
        if f.side then applySide() end
        if f.scale then applyScale(); islScale.Scale = (tonumber(S.IslandScale) or 100) / 100 end
        if f.notif then applyNotif() end
        if f.streamer then applyStreamer() end
        if f.speed then applySpeed() end
        if f.glass then applyGlass() end
        if f.dots then
            local tb = Window.Items["TopBar"].Instance
            for i = 1, 3 do
                local dd = tb:FindFirstChild("P888WindowDot" .. i)
                if dd then dd.Visible = S.ShowDots end
            end
        end
    end

    -- Collapse / Restore / Morph / แอนิเมชันเปิดเมนู
    -- ig ตั้ง IgnoreGuiInset = true ดังนั้น y=0 คือขอบบนสุดของจอจริง ไม่ต้องลบ inset
    local function morph(toIsland)
        local win = Window.Items["Window"].Instance
        local sc = S.Scale
        local isc = S.IslandScale / 100
        local iw, ih = Lay.idle.w * isc, Lay.idle.h * isc
        local islPos = UDim2.new(0.5, -iw / 2, 0, S.IslandY)
        local islSize = UDim2.fromOffset(iw / sc, ih / sc)
        local g = Instance.new("Frame")
        g.BorderSizePixel = 0
        g.ZIndex = 5000
        Instance.new("UIScale", g).Scale = sc
        local gc = Instance.new("UICorner", g)
        local winCol = Library.Theme.Background
        local black = Color3.new(0, 0, 0)
        local info = TweenInfo.new(S.AnimOpen and 0.42 or 0.01, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        local tw
        if toIsland then
            g.Position, g.Size, g.BackgroundColor3, g.BackgroundTransparency = win.Position, win.Size, winCol, 0.25
            gc.CornerRadius = UDim.new(0, 20)
            g.Parent = Library.Holder.Instance
            tw = TweenService:Create(g, info, {Position = islPos, Size = islSize, BackgroundColor3 = black, BackgroundTransparency = 0})
            TweenService:Create(gc, info, {CornerRadius = UDim.new(0, 17 / sc)}):Play()
        else
            g.Position, g.Size, g.BackgroundColor3, g.BackgroundTransparency = islPos, islSize, black, 0
            gc.CornerRadius = UDim.new(0, 17 / sc)
            g.Parent = Library.Holder.Instance
            tw = TweenService:Create(g, info, {Position = win.Position, Size = win.Size, BackgroundColor3 = winCol, BackgroundTransparency = 1})
            TweenService:Create(gc, info, {CornerRadius = UDim.new(0, 20)}):Play()
        end
        tw:Play()
        tw.Completed:Once(function() g:Destroy() end)
    end

    local function playOpen()
        if not S.AnimOpen then return end
        local win = Window.Items["Window"].Instance
        local us = win:FindFirstChild("P888WindowScale")
        if win.AnchorPoint.X ~= 0 then return end
        local es = Enum.EasingStyle[S.AnimEase] or Enum.EasingStyle.Back
        local info = TweenInfo.new(math.max(0.05, S.AnimTime), es, Enum.EasingDirection.Out)
        local pos0, anc0 = win.Position, win.AnchorPoint
        if S.AnimStyle == "Zoom" and us then
            local base = S.Scale
            local vw, vh = win.Size.X.Offset * base, win.Size.Y.Offset * base
            win.AnchorPoint = Vector2.new(0.5, 0.5)
            win.Position = pos0 + UDim2.fromOffset(vw / 2, vh / 2)
            us.Scale = base * 0.88
            local tw = TweenService:Create(us, info, {Scale = base})
            tw:Play()
            tw.Completed:Once(function() win.AnchorPoint = anc0; win.Position = pos0; us.Scale = base end)
        elseif S.AnimStyle == "Slide" then
            win.Position = pos0 + UDim2.fromOffset(0, 28)
            TweenService:Create(win, info, {Position = pos0}):Play()
        end
    end

    local function onOpen()
        ISL.collapsed = false
        if ISL.restoreMorph then
            ISL.restoreMorph = false
            morph(false)
            ISL.hide(true)
            ISL.skipAnim = true
        elseif S.IslandAlways and S.IslandOn then
            if not ISL.shown then ISL.show() end
        else
            ISL.hide()
        end
        setBlur(true)
        if ISL.skipAnim then ISL.skipAnim = false else playOpen() end
    end
    local function onClose()
        setBlur(false)
        if ISL.collapsing then
            ISL.collapsing = false
            ISL.collapsed = true
            morph(true)
            task.delay(S.AnimOpen and 0.38 or 0.02, function()
                if alive() and not Window.IsOpen then ISL.show(true) end
            end)
            return
        end
        if S.IslandAlways and S.IslandOn then
            if not ISL.shown then ISL.show() end
        else
            ISL.hide()
        end
    end

    local origSetOpen = Window.SetOpen
    local patchedSetOpen
    patchedSetOpen = function(self, Bool)
        local before = Window.IsOpen
        origSetOpen(self, Bool)
        if Window.IsOpen == Bool and before ~= Bool then
            if Bool then pcall(onOpen) else pcall(onClose) end
        end
    end
    Window.SetOpen = patchedSetOpen

    local function collapse()
        if not Window.IsOpen then return end
        if not S.IslandOn then Window:SetOpen(false) return end
        ISL.collapsing = true
        Window:SetOpen(false)
        ISL.collapsing = false
    end
    local function restore()
        if Window.IsOpen then return end
        if ISL.shown then ISL.restoreMorph = true end
        Window:SetOpen(true)
        ISL.restoreMorph = false
    end
    local function toggleCollapse()
        if Window.IsOpen then collapse() else restore() end
    end
    isl.MouseButton1Click:Connect(toggleCollapse)

    Library:Connect(UIS.InputBegan, function(input, gp)
        if gp or S.CollapseKey == "ไม่ใช้" then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == S.CollapseKey then
            toggleCollapse()
        end
    end)

    -- ตรวจว่าอยู่ในโหมดต่อสู้ไหม (เลือดต่ำ หรือมีคน/ศัตรูอยู่ใกล้)
    local function inCombat()
        local ok, res = pcall(function()
            local ch = lp and lp.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then return false end
            if hum.MaxHealth > 0 and (hum.Health / hum.MaxHealth) <= 0.3 then return true end
            local root = ch:FindFirstChild("HumanoidRootPart")
            if not root then return false end
            local pos = root.Position
            for _, m in ipairs(workspace:GetChildren()) do
                if m ~= ch and m:IsA("Model") then
                    local h2 = m:FindFirstChildOfClass("Humanoid")
                    local r2 = m:FindFirstChild("HumanoidRootPart")
                    if h2 and h2.Health > 0 and r2 and (r2.Position - pos).Magnitude <= 45 then return true end
                end
            end
            return false
        end)
        return ok and res == true
    end

    -- แบ่งประเภทแจ้งเตือน เพื่อเปิด/ปิดทีละอย่างได้
    local function notifKind(t)
        if string.find(t, "แอดมิน", 1, true) then return "NotifAdmin" end
        if string.find(t, "โผล่", 1, true) then return "NotifSpawn" end
        if string.find(t, "เข้าเซิร์ฟ", 1, true) then return "NotifJoin" end
        if string.find(t, "Server Hop", 1, true) then return "NotifHop" end
        if string.find(t, "พันแผล", 1, true) or string.find(t, "พ่อค้า", 1, true) then return "NotifHeal" end
        if string.find(t, "Error", 1, true) then return nil end
        return "NotifMisc"
    end

    -- แจ้งเตือน -> ให้ Island โชว์ (peek)
    local origNotif = Library.Notification
    local patchedNotif
    patchedNotif = function(self, Title, Description, Duration)
        local t = tostring(Title or "")
        local kind = notifKind(t)
        if kind then
            if not S.NotifOn or S[kind] == false then return end
        end
        local r = origNotif(self, Title, Description, Duration)
        pcall(function()
            local dur = tonumber(Duration) or 3
            local crit = dur >= 6 or string.find(t, "แอดมิน", 1, true) ~= nil or string.find(t, "โผล่", 1, true) ~= nil or string.find(t, "⚠", 1, true) ~= nil
            -- ตอนสู้/เลือดต่ำ: ลดเวลาเด้งเหลือ 2 วินาที
            local fight = inCombat()
            local pDur = fight and math.min(dur, 2) or (crit and math.min(math.max(dur, 5), 6) or math.min(dur, 4))
            ISL.peek(t, tostring(Description or ""), pDur, crit, nil)
        end)
        return r
    end
    Library.Notification = patchedNotif

    -- แจ้งเตือนวิกฤต: เลือดต่ำกว่า 30%
    local lastHpWarn = 0
    task.spawn(function()
        while alive() do
            task.wait(1)
            pcall(function()
                if not S.NotifOn or not S.NotifLowHp then return end
                local ch = lp and lp.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if hum and hum.MaxHealth > 0 and hum.Health > 0 then
                    local pct = (hum.Health / hum.MaxHealth) * 100
                    if pct <= 30 and os.clock() - lastHpWarn > 10 then
                        lastHpWarn = os.clock()
                        local dur = inCombat() and 2 or 5
                        ISL.peek("เลือดต่ำ!", "เลือดเหลือ " .. string.format("%d", math.floor(pct)) .. "%", dur, true, "lowhp")
                    end
                end
            end)
        end
    end)

    -- จุด 3 สีบนแถบบน: แดง=ปิดเมนู / เหลือง=พับเป็น Island / เขียว=จัดกลางจอ
    do
        local tb = Window.Items["TopBar"].Instance
        local actions = {
            function() Window:SetOpen(false) end,
            collapse,
            applyScale,
        }
        for i = 1, 3 do
            local dd = tb:FindFirstChild("P888WindowDot" .. i)
            if dd then
                dd.Size = UDim2.fromOffset(12, 12)
                local b = Instance.new("TextButton")
                b.Name = "P888DotBtn"; b.BackgroundTransparency = 1; b.Text = ""
                b.Size = UDim2.fromScale(1, 1); b.Parent = dd
                b.MouseButton1Click:Connect(function() pcall(actions[i]) end)
            end
        end
    end

    -- หน้าตั้งค่าใหม่ (iOS Settings) — ใช้ Flag P888ios_* เก็บร่วมกับ autosave เดิม
    local controls = {}
    local function reg(ctl, def) controls[#controls + 1] = {ctl, def}; return ctl end

    local Page = Window:Page({Name = "ตั้งค่า", SubPages = true})
    local sp = Page:SubPage({Name = "ทั้งหมด", Columns = 2})

    -- ธีม
    do
        local sec = sp:Section({Name = "ชุดสี iPhone", Side = 1})
        reg(sec:Dropdown({
            Name = "โทนหน้าต่าง", Flag = "P888ios_Theme", Default = S.Theme,
            Items = {"iOS Dark", "OLED Black", "Graphite", "Midnight", "iOS Light"}, Multi = false,
            Callback = function(v)
                S.Theme = v
                if _G._IsLoadingConfig then return end
                request({theme = true})
            end,
        }), S.Theme)
        reg(sec:Dropdown({
            Name = "สีเน้น (Accent)", Flag = "P888ios_Accent", Default = S.Accent,
            Items = AccentNames, Multi = false,
            Callback = function(v)
                S.Accent = v
                if _G._IsLoadingConfig then return end
                request({theme = true})
            end,
        }), S.Accent)
        reg(sec:Toggle({Name = "Liquid Glass (กระจกโปร่งแสง)", Flag = "P888ios_Glass", Default = S.Glass,
            Callback = function(v) S.Glass = v; request({glass = true}) end}), S.Glass)
        reg(sec:Slider({Name = "ความโปร่งใสของกระจก", Flag = "P888ios_GlassStrength", Min = 10, Max = 55, Default = S.GlassStrength, Suffix = "%", Decimals = 1,
            Callback = function(v) S.GlassStrength = v; request({glass = true}) end}), S.GlassStrength)
        sec:Label("สีเน้นกำหนดเอง"):Colorpicker({
            Flag = "P888ios_CustomAccent", Default = S.CustomAccent,
            Callback = function(c)
                S.CustomAccent = c
                if S.Accent == "กำหนดเอง" and not _G._IsLoadingConfig then request({theme = true}) end
            end,
        })
        local b1 = sec:Button()
        b1:Add("สุ่มสีเน้น", function()
            local keys = {"Blue","Green","Indigo","Purple","Pink","Red","Orange","Yellow","Teal","Mint"}
            S.Accent = keys[math.random(#keys)]
            request({theme = true})
        end)
        b1:Add("รีเซ็ตธีม", function()
            S.Theme, S.Accent = "iOS Dark", "Blue"
            request({theme = true})
        end)

        local sec2 = sp:Section({Name = "ความโค้ง & ขนาด", Side = 2})
        reg(sec2:Slider({Name = "ความโค้งมุม", Flag = "P888ios_Radius", Min = 0, Max = 150, Default = S.Radius, Suffix = "%", Decimals = 5,
            Callback = function(v) S.Radius = v; request({radius = true}) end}), S.Radius)
        reg(sec2:Slider({Name = "ความกว้างแถบข้าง", Flag = "P888ios_Sidebar", Min = 150, Max = 280, Default = S.Sidebar, Suffix = "px", Decimals = 5,
            Callback = function(v) S.Sidebar = v; request({side = true}) end}), S.Sidebar)
    end

    -- รูปแบบ
    do
        local sec = sp:Section({Name = "ฟอนต์ & ความกะทัดรัด", Side = 1})
        reg(sec:Dropdown({
            Name = "ฟอนต์", Flag = "P888ios_Font", Default = S.Font,
            Items = {"iOS (Inter)", "Sarabun (ไทย)", "Gotham", "Source Sans"}, Multi = false,
            Callback = function(v) S.Font = v; request({font = true}) end,
        }), S.Font)
        reg(sec:Toggle({Name = "โหมดกะทัดรัด", Flag = "P888ios_Compact", Default = S.Compact,
            Callback = function(v) S.Compact = v; request({layout = true}) end}), S.Compact)
        reg(sec:Toggle({Name = "แสดงคำอธิบายใต้สวิตช์", Flag = "P888ios_ShowDesc", Default = S.ShowDesc,
            Callback = function(v) S.ShowDesc = v; request({layout = true}) end}), S.ShowDesc)
        reg(sec:Toggle({Name = "ซ่อนหัวข้อหน้า (ซ้ำกับแถบบน)", Flag = "P888ios_HideHeading", Default = S.HideHeading,
            Callback = function(v) S.HideHeading = v; request({layout = true}) end}), S.HideHeading)
        reg(sec:Slider({Name = "เพิ่มขนาดตัวอักษร", Flag = "P888ios_TextBoost", Min = 0, Max = 4, Default = S.TextBoost, Suffix = "px", Decimals = 1,
            Callback = function(v) S.TextBoost = v; request({font = true, layout = true, boost = true}) end}), S.TextBoost)
        reg(sec:Slider({Name = "ความหนาหลอดสไลเดอร์", Flag = "P888ios_Thick", Min = 3, Max = 12, Default = S.Thick, Suffix = "px", Decimals = 1,
            Callback = function(v) S.Thick = v; request({layout = true}) end}), S.Thick)

        local sec2 = sp:Section({Name = "ขนาดหน้าต่าง", Side = 2})
        local scaleSlider = reg(sec2:Slider({Name = "สเกลหน้าต่าง", Flag = "P888ios_Scale", Min = 0.7, Max = 1.3, Default = S.Scale, Suffix = "x", Decimals = 0.01,
            Callback = function(v) S.Scale = v; request({scale = true}) end}), S.Scale)
        local sb = sec2:Button()
        sb:Add("เล็ก", function() scaleSlider:Set(0.78) end)
        sb:Add("ปกติ", function() scaleSlider:Set(0.85) end)
        sb:Add("ใหญ่", function() scaleSlider:Set(1.1) end)
        reg(sec2:Toggle({Name = "แสดงจุด 3 สี (ปิด/พับ/จัดกลาง)", Flag = "P888ios_Dots", Default = S.ShowDots,
            Callback = function(v) S.ShowDots = v; request({dots = true}) end}), S.ShowDots)
    end

    -- แอนิเมชัน
    do
        local sec = sp:Section({Name = "เปิดเมนู", Side = 1})
        reg(sec:Toggle({Name = "เปิดแอนิเมชันตอนเปิดเมนู", Flag = "P888ios_AnimOpen", Default = S.AnimOpen,
            Callback = function(v) S.AnimOpen = v end}), S.AnimOpen)
        reg(sec:Dropdown({Name = "สไตล์", Flag = "P888ios_AnimStyle", Default = S.AnimStyle, Items = {"Zoom", "Slide"}, Multi = false,
            Callback = function(v) S.AnimStyle = v end}), S.AnimStyle)
        reg(sec:Dropdown({Name = "Easing", Flag = "P888ios_AnimEase", Default = S.AnimEase, Items = {"Back", "Quint", "Quart", "Sine", "Exponential", "Elastic", "Bounce"}, Multi = false,
            Callback = function(v) S.AnimEase = v end}), S.AnimEase)
        reg(sec:Slider({Name = "ระยะเวลา", Flag = "P888ios_AnimTime", Min = 0.1, Max = 0.8, Default = S.AnimTime, Suffix = " s", Decimals = 0.01,
            Callback = function(v) S.AnimTime = v end}), S.AnimTime)

        local sec2 = sp:Section({Name = "ความเร็ว UI & เบลอ", Side = 2})
        reg(sec2:Dropdown({Name = "ความเร็วโดยรวม", Flag = "P888ios_Speed", Default = S.Speed, Items = {"Fast", "Normal", "Smooth", "Off"}, Multi = false,
            Callback = function(v) S.Speed = v; request({speed = true}) end}), S.Speed)
        reg(sec2:Toggle({Name = "เบลอฉากหลังตอนเปิดเมนู", Flag = "P888ios_Blur", Default = S.Blur,
            Callback = function(v) S.Blur = v; setBlur(Window.IsOpen) end}), S.Blur)
        reg(sec2:Slider({Name = "ความเบลอ", Flag = "P888ios_BlurSize", Min = 4, Max = 40, Default = S.BlurSize, Suffix = "", Decimals = 1,
            Callback = function(v) S.BlurSize = v; setBlur(Window.IsOpen) end}), S.BlurSize)
    end

    -- Dynamic Island
    do
        local sec = sp:Section({Name = "Island", Side = 1})
        reg(sec:Toggle({Name = "เปิดใช้ Dynamic Island", Flag = "P888ios_IslandOn", Default = S.IslandOn,
            Callback = function(v)
                S.IslandOn = v
                if not v then
                    ISL.collapsed = false
                    ISL.restoreMorph = false
                    ISL.token = ISL.token + 1
                    ISL.hide(true)
                end
            end}), S.IslandOn)
        reg(sec:Toggle({Name = "แสดง Island ตลอดเวลา", Flag = "P888ios_IslandAlways", Default = S.IslandAlways,
            Callback = function(v)
                S.IslandAlways = v
                if not Ready then return end
                if v and S.IslandOn then ISL.show() elseif not ISL.collapsed then ISL.hide(true) end
            end}), S.IslandAlways)
        reg(sec:Toggle({Name = "ชี้เมาส์แล้วขยาย (โชว์ FPS/Ping)", Flag = "P888ios_IslandHover", Default = S.IslandHover,
            Callback = function(v) S.IslandHover = v end}), S.IslandHover)
        reg(sec:Dropdown({Name = "แจ้งเตือนเด้งที่ Island", Flag = "P888ios_PeekMode", Default = S.PeekMode, Items = {"เฉพาะตอนพับ", "เสมอ", "ปิด"}, Multi = false,
            Callback = function(v) S.PeekMode = v end}), S.PeekMode)
        reg(sec:Dropdown({Name = "ปุ่มลัดพับ/กางเมนู", Flag = "P888ios_CollapseKey", Default = S.CollapseKey,
            Items = {"ไม่ใช้", "RightAlt", "RightShift", "Insert", "Home", "End", "Delete", "F1", "F2", "F4"}, Multi = false,
            Callback = function(v) S.CollapseKey = v end}), S.CollapseKey)

        local sec2 = sp:Section({Name = "ขนาด & ตำแหน่ง", Side = 2})
        reg(sec2:Slider({Name = "ขนาด Island", Flag = "P888ios_IslandScale", Min = 60, Max = 150, Default = S.IslandScale, Suffix = "%", Decimals = 5,
            Callback = function(v) S.IslandScale = v; islScale.Scale = v / 100 end}), S.IslandScale)
        reg(sec2:Slider({Name = "ระยะจากขอบบน", Flag = "P888ios_IslandY", Min = 0, Max = 120, Default = S.IslandY, Suffix = "px", Decimals = 1,
            Callback = function(v)
                S.IslandY = v
                if ISL.shown then isl.Position = UDim2.new(0.5, 0, 0, v) end
            end}), S.IslandY)
        local bb = sec2:Button()
        bb:Add("ทดสอบ Island", function()
            local keep = S.PeekMode
            S.PeekMode = "เสมอ"
            ISL.peek("PASSS888", "ทดสอบ Dynamic Island ทำงานปกติ", 3)
            S.PeekMode = keep
        end)
        bb:Add("พับเป็น Island", collapse)

        local sec3 = sp:Section({Name = "แจ้งเตือน", Side = 2})
        local notifList = {
            {"เปิดแจ้งเตือน", "NotifOn", "P888ios_NotifOn"},
            {"แอดมินเข้าเกม", "NotifAdmin", "P888ios_NotifAdmin"},
            {"พระ/สมศรีโผล่", "NotifSpawn", "P888ios_NotifSpawn"},
            {"คนเข้าเซิร์ฟ", "NotifJoin", "P888ios_NotifJoin"},
            {"Server Hop", "NotifHop", "P888ios_NotifHop"},
            {"พันแผล / พ่อค้า", "NotifHeal", "P888ios_NotifHeal"},
            {"เลือดต่ำ", "NotifLowHp", "P888ios_NotifLowHp"},
            {"แจ้งเตือนอื่น ๆ", "NotifMisc", "P888ios_NotifMisc"},
        }
        for _, n in ipairs(notifList) do
            local k = n[2]
            reg(sec3:Toggle({Name = n[1], Flag = n[3], Default = S[k],
                Callback = function(v) S[k] = v end}), S[k])
        end
    end

    -- ระบบ
    do
        local sec = sp:Section({Name = "ทั่วไป", Side = 1})
        reg(sec:Toggle({Name = "โหมดสตรีมเมอร์ (ซ่อนชื่อ/รูป)", Flag = "P888ios_Streamer", Default = S.Streamer,
            Callback = function(v) S.Streamer = v; request({streamer = true}) end}), S.Streamer)
        reg(sec:Dropdown({Name = "ตำแหน่งแจ้งเตือน", Flag = "P888ios_NotifPos", Default = S.NotifPos, Items = {"ล่างซ้าย", "ล่างขวา", "บนซ้าย", "บนขวา"}, Multi = false,
            Callback = function(v) S.NotifPos = v; request({notif = true}) end}), S.NotifPos)
        sec:Label("ปุ่มเปิด/ปิดเมนู"):Keybind({
            Name = "Menu keybind",
            Flag = "UIKeybind",
            Default = Library.MenuKeybind,
            Mode = "Toggle",
            Callback = function()
                Library.MenuKeybind = Library.Flags["UIKeybind"].Key
            end
        })
        local sec2 = sp:Section({Name = "เครื่องมือ", Side = 2})
        local b = sec2:Button()
        b:Add("เซฟคอนฟิกตอนนี้", function()
            pcall(function() writefile(autoSavePath, Library:GetConfig()) end)
            Library:Notification("Saved", "บันทึกการตั้งค่าแล้ว", 3)
        end)
        b:Add("จัดหน้าต่างกลางจอ", function() applyScale() end)
        local b2 = sec2:Button()
        b2:Add("รีเซ็ต UI ทั้งหมด", function()
            for _, item in ipairs(controls) do pcall(function() item[1]:Set(item[2]) end) end
            S.Theme, S.Accent = "iOS Dark", "Blue"
            request({theme = true, font = true, layout = true, radius = true, side = true, scale = true, notif = true, streamer = true, dots = true, speed = true, glass = true})
        end)
        b2:Add("Unload", function() Library:Unload() end)
        sec2:Label("iOS + Liquid Glass Patch v2")
    end

    -- ซ่อนชื่อเหนือหัว: ใช้กับตัวละครใหม่ด้วย
    do
        local function applyHead(p)
            pcall(function()
                if p and p.Character then
                    local hum = p.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        hum.DisplayDistanceType = _G.HideHeadNames and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
                    end
                end
            end)
        end
        local function hookPlayer(p)
            p.CharacterAdded:Connect(function()
                task.delay(1, function() if alive() then applyHead(p) end end)
            end)
            if p.Character then applyHead(p) end
        end
        for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
        Players.PlayerAdded:Connect(function(p)
            if alive() then hookPlayer(p) end
        end)
    end

    -- Unload cleanup
    local prevUnload = Library.Unload
    local patchedUnload
    patchedUnload = function(self)
        Ready = false
        -- คืน method ที่ patch ครอบไว้ ป้องกัน method ค้างหลัง unload
        pcall(function() if Window.SetOpen == patchedSetOpen then Window.SetOpen = origSetOpen end end)
        pcall(function() if Library.Notification == patchedNotif then Library.Notification = origNotif end end)
        pcall(function() if Library.Unload == patchedUnload then Library.Unload = prevUnload end end)
        pcall(function() ig:Destroy() end)
        pcall(function() blur:Destroy() end)
        if prevUnload then return prevUnload(self) end
    end
    Library.Unload = patchedUnload

    -- รันครั้งแรก
    run({theme = true, font = true, layout = true, radius = true, recolor = true, side = true, scale = true, notif = true, streamer = true, dots = true, speed = true, glass = true})
    task.delay(0.5, function() if alive() then run({layout = true}) end end)
    -- รีเซ็ตธีมหลัง autosave เดิมโหลดเสร็จ (กันสีเก่าทับ)
    task.delay(1.2, function() if alive() then run({theme = true}) end end)
    task.delay(1.6, function() if alive() then Ready = true end end)
end

do
    local okIOS, errIOS = pcall(p888ApplyIOSUI)
    if not okIOS then
        getgenv()._P888_IOSERR = tostring(errIOS)
        pcall(function() warn("[PASSS888] iOS UI error: " .. tostring(errIOS)) end)
    end
end

-- UI is fully built: close the loading screen and open the window once
task.defer(function()
    pcall(walkI18N)
    if p888LoadingGui then
        pcall(function() p888LoadingGui:Destroy() end)
        p888LoadingGui = nil
    end
    pcall(function()
        if not Window.IsOpen then Window:SetOpen(true) end
    end)
end)

Library:Notification("Loaded!", "PASSS888 HUB loaded successfully", 5)
end
local _p888ok, _p888err = pcall(p888Main)
if not _p888ok then
    getgenv()._P888_LASTERR = tostring(_p888err)
    pcall(function() if p888LoadingGui then p888LoadingGui:Destroy() end end)
    p888LoadingGui = nil
    pcall(function() warn("[PASSS888] ERROR: " .. tostring(_p888err)) end)
    pcall(function() if writefile then writefile("p888_error.txt", tostring(_p888err)) end end)
    pcall(function() Library:Notification("Error", tostring(_p888err), 20) end)
end

getgenv().Library = Library

return Library
