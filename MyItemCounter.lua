local itemIDs = { 236761, 236767, 236770, 236771, 236778, 236779, 236774, 236775, 236776, 236777, 236780, 237359, 237361, 237362, 237363, 237364, 237365, 237366, 236951, 236952, 236950, 236949}
MyItemCounterDB = MyItemCounterDB or {}
local LSM = LibStub("LibSharedMedia-3.0")



-- Основной фрейм
local frame = CreateFrame("Frame", "MyItemValueFrame", UIParent, "BackdropTemplate")
frame:SetSize(360, 220)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetClampedToScreen(true)
frame:Hide() -- Скрыто по умолчанию

-- ElvUI Backdrop
frame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 }
})
frame:SetBackdropColor(0, 0, 0, 0.65)
frame:SetBackdropBorderColor(0, 0, 0, 1)

-- Сохранение позиции
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relativePoint, xOfs, yOfs = self:GetPoint()
    MyItemCounterDB.pos = { point = point, relativePoint = relativePoint, x = xOfs, y = yOfs }
end)

-- Шапка
local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
header:SetSize(360, 22)
header:SetPoint("TOP", frame, "TOP", 0, 0)
header:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
header:SetBackdropColor(0.07, 0.07, 0.07, 1)

frame.title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
frame.title:SetPoint("LEFT", header, "LEFT", 10, 0)
frame.title:SetText("СТОИМОСТЬ ПРЕДМЕТОВ")

-- КРЕСТИК ЗАКРЫТИЯ (Чистый ElvUI Style на текстурах)
local closeButton = CreateFrame("Button", nil, header)
closeButton:SetSize(16, 16)
closeButton:SetPoint("RIGHT", header, "RIGHT", -5, 0)

-- Рисуем линии крестика
local function CreateLine(btn, name, angle)
    local line = btn:CreateTexture(nil, "OVERLAY")
    line:SetTexture("Interface\\Buttons\\WHITE8X8")
    line:SetSize(14, 1.5) -- Длина и толщина линии
    line:SetPoint("CENTER")
    line:SetRotation(math.rad(angle))
    line:SetVertexColor(1, 1, 1) -- Изначально белый
    return line
end

closeButton.line1 = CreateLine(closeButton, "line1", 45)
closeButton.line2 = CreateLine(closeButton, "line2", -45)

-- Эффекты при наведении
closeButton:SetScript("OnEnter", function(self)
    self.line1:SetVertexColor(1, 0.2, 0.2) -- Краснеет при наведении
    self.line2:SetVertexColor(1, 0.2, 0.2)
end)
closeButton:SetScript("OnLeave", function(self)
    self.line1:SetVertexColor(1, 1, 1) -- Снова белый
    self.line2:SetVertexColor(1, 1, 1)
end)
closeButton:SetScript("OnClick", function() 
    frame:Hide() 
    -- Используем проверку через глобальное имя окна опций
    if MyItemFontFrame then 
        MyItemFontFrame:Hide() 
    end
    -- Сброс поиска при закрытии (для порядка)
    if MyItemGlobalSearch then 
        MyItemGlobalSearch:SetText("") 
    end
end)

-- Прямоугольная кнопка "ПОДСКАЗКИ"
local tooltipBtn = CreateFrame("Button", nil, header, "BackdropTemplate")
tooltipBtn:SetSize(80, 18) -- Ширина под слово "ПОДСКАЗКИ"
tooltipBtn:SetPoint("RIGHT", closeButton, "LEFT", -8, 0)

-- Фон кнопки (черный с рамкой)
tooltipBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
})
tooltipBtn:SetBackdropColor(0, 0, 0, 1)
tooltipBtn:SetBackdropBorderColor(0.2, 0.2, 0.2, 1)

-- Текст кнопки
tooltipBtn.text = tooltipBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
tooltipBtn.text:SetPoint("CENTER", 0, 0)
tooltipBtn.text:SetText("ПОДСКАЗКИ")

-- Функция обновления состояния (Цвет текста и рамки)
local function UpdateTooltipBtnStatus()
    -- 1. Проверка на существование базы данных
    if not MyItemCounterDB then return end
    
    -- 2. Инициализация значения, если в базе пусто (по умолчанию ВКЛ)
    if MyItemCounterDB.showTooltips == nil then 
        MyItemCounterDB.showTooltips = true 
    end

    -- 3. Установка визуального стиля в зависимости от настройки
    if MyItemCounterDB.showTooltips then
        -- СОСТОЯНИЕ: ВКЛЮЧЕНО (Зеленый)
        tooltipBtn.text:SetText("ПОДСКАЗКИ")
        tooltipBtn.text:SetTextColor(0, 1, 0, 1) -- Чистый зеленый
        tooltipBtn:SetBackdropBorderColor(0, 0.6, 0, 1) -- Темно-зеленая рамка
    else
        -- СОСТОЯНИЕ: ВЫКЛЮЧЕНО (Серый)
        tooltipBtn.text:SetText("ПОДСКАЗКИ")
        tooltipBtn.text:SetTextColor(0.5, 0.5, 0.5, 1) -- Спокойный серый
        tooltipBtn:SetBackdropBorderColor(0.3, 0.3, 0.3, 1) -- Темно-серая рамка
    end
end

-- Логика клика
tooltipBtn:SetScript("OnClick", function()
    MyItemCounterDB.showTooltips = not MyItemCounterDB.showTooltips
    UpdateTooltipBtnStatus()
    -- Если окно открыто, сразу обновляем тултипы в списке
    if UpdateValue then UpdateValue() end
end)

-- Эффект при наведении (подсветка рамки)
tooltipBtn:SetScript("OnEnter", function(self)
    self:SetBackdropColor(0.15, 0.15, 0.15, 1)
end)
tooltipBtn:SetScript("OnLeave", function(self)
    self:SetBackdropColor(0, 0, 0, 1)
end)

-- Футер
local footer = CreateFrame("Frame", nil, frame, "BackdropTemplate")
footer:SetSize(360, 28)
footer:SetPoint("BOTTOM", frame, "BOTTOM", 0, 0)
footer:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
footer:SetBackdropColor(0.07, 0.07, 0.07, 1)
local footerText = footer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
footerText:SetPoint("CENTER", footer, "CENTER", 0, 0)

-- Скролл
local scrollFrame = CreateFrame("ScrollFrame", "MyItemScrollFrame", frame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 2, -5)
scrollFrame:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", -2, 5) -- Было -15, стало -2

local slider = _G[scrollFrame:GetName().."ScrollBar"]
_G[slider:GetName().."ScrollUpButton"]:Hide()
_G[slider:GetName().."ScrollUpButton"]:SetSize(0.1, 0.1)
_G[slider:GetName().."ScrollDownButton"]:Hide()
_G[slider:GetName().."ScrollDownButton"]:SetSize(0.1, 0.1)

for i = 1, slider:GetNumRegions() do
    local region = select(i, slider:GetRegions())
    if region and region:IsObjectType("Texture") then region:SetTexture(nil) end
end

local thumb = slider:GetThumbTexture()
thumb:SetColorTexture(0.3, 0.3, 0.3, 1)
thumb:SetWidth(4)
slider:ClearAllPoints()
slider:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 10, 0)
slider:SetPoint("BOTTOMRIGHT", scrollFrame, "BOTTOMRIGHT", 10, 0)
slider:SetWidth(4)
-- Устанавливаем чувствительность прокрутки (чем меньше число, тем плавнее шаг)
scrollFrame.scrollStep = 10 -- По умолчанию в WoW обычно 20-30, поставь 10 или 5
slider:SetMinMaxValues(0, 100) -- Инициализация границ
slider:SetValueStep(1) -- Шаг самого ползунка

local content = CreateFrame("Frame", nil, scrollFrame)
content:SetSize(350, 1)
scrollFrame:SetScrollChild(content)

local rows = {}
local function GetRow(index)
    -- 1. Создание строки, если её нет
    if not rows[index] then
        local row = CreateFrame("Frame", nil, content, "BackdropTemplate")
        row:SetSize(355, 22)
        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -((index - 1) * 23))

        row.icon = row:CreateTexture(nil, "OVERLAY")
        row.icon:SetSize(18, 18)
        row.icon:SetPoint("LEFT", row, "LEFT", 2, 0)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.price = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")

        local btn = CreateFrame("Button", nil, row)
        btn:SetAllPoints()
        btn:SetScript("OnEnter", function(self)
            if MyItemCounterDB and MyItemCounterDB.showTooltips and row.itemLink then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetHyperlink(row.itemLink)
                GameTooltip:Show()
            end
        end)
        btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

        rows[index] = row
    end

    -- 2. Сброс состояния (важно для повторного использования фреймов)
    if rows[index].SetBackdrop then rows[index]:SetBackdrop(nil) end
    
    -- ОЧИСТКА ВСЕХ ТОЧЕК (Разрываем старые связи)
    rows[index].name:ClearAllPoints()
    rows[index].price:ClearAllPoints()
    
    -- 3. НЕЗАВИСИМОЕ ПОЗИЦИОНИРОВАНИЕ (Решает ошибку "anchor family connection")
    -- Ставим ЦЕНУ справа
    rows[index].price:SetPoint("RIGHT", rows[index], "RIGHT", -5, 0)
    rows[index].price:SetJustifyH("RIGHT")
    rows[index].price:SetWidth(100)

    -- Ставим ИМЯ слева (не привязывая его к цене!)
    rows[index].name:SetPoint("LEFT", rows[index].icon, "RIGHT", 5, 0)
    rows[index].name:SetWidth(210) -- Фиксируем ширину, чтобы не наезжала на цену
    rows[index].name:SetJustifyH("LEFT")
    rows[index].name:SetWordWrap(false)

    -- 4. Применение шрифтов
    if MyItemCounterDB and MyItemCounterDB.fontSettings and LSM then
        local s = MyItemCounterDB.fontSettings.body
        if s then
            local path = LSM:Fetch("font", s.name) or "Fonts\\FRIZQT__.TTF"
            rows[index].name:SetFont(path, s.size, "OUTLINE")
            rows[index].price:SetFont(path, s.size, "OUTLINE")
        end
    end

    return rows[index]
end


-- 1. Функция применения шрифта ко всем элементам
local currentEditPart = "body" -- Глобальная переменная для переключения режима
local tabs = {}

-- 2. ФУНКЦИЯ ПРИМЕНЕНИЯ (Универсальная)
local function ApplyCustomFont(part, name, size, x, y)
    if not MyItemCounterDB or not MyItemCounterDB.fontSettings then return end
    local s = MyItemCounterDB.fontSettings[part]
    if not s then return end
    
    if name then s.name = name end
    if size then s.size = size end
    if x then s.x = x end
    if y then s.y = y end

    local path = LSM:Fetch("font", s.name) or "Fonts\\FRIZQT__.TTF"

    if part == "header" and frame.title then
        frame.title:SetFont(path, s.size, "OUTLINE")
        frame.title:SetPoint("LEFT", header, "LEFT", 10 + s.x, 0 + s.y)
    elseif part == "footer" and footerText then
        footerText:SetFont(path, s.size, "OUTLINE")
        footerText:SetPoint("CENTER", footer, "CENTER", s.x, s.y)
    elseif part == "body" then
        if rows then
            for _, row in pairs(rows) do
                if row.name then 
                    row.name:SetFont(path, s.size, "OUTLINE") 
                    -- Для тела смещаем только если это не сепаратор
                    if row.itemLink then
                        row.name:SetPoint("LEFT", row.icon, "RIGHT", 5 + s.x, 0 + s.y)
                    end
                end
                if row.price then row.price:SetFont(path, s.size, "OUTLINE") end
            end
        end
    end
end

-- 3. СОЗДАНИЕ ОКНА ОПЦИЙ (Слева от основного, стиль ElvUI)
local fontFrame = CreateFrame("Frame", "MyItemFontFrame", UIParent, "BackdropTemplate")
fontFrame:SetSize(360, 220)
fontFrame:SetPoint("RIGHT", frame, "LEFT", -5, 0)
fontFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
})
fontFrame:SetBackdropColor(0, 0, 0, 0.65)
fontFrame:SetBackdropBorderColor(0, 0, 0, 1)
fontFrame:Hide()

-- Шапка окна опций
local fHeader = CreateFrame("Frame", nil, fontFrame, "BackdropTemplate")
fHeader:SetSize(360, 22)
fHeader:SetPoint("TOP", 0, 0)
fHeader:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
fHeader:SetBackdropColor(0.07, 0.07, 0.07, 1)

fontFrame.title = fHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
fontFrame.title:SetPoint("LEFT", 10, 0)
fontFrame.title:SetText("НАСТРОЙКИ ШРИФТА")

-- 4. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ИНТЕРФЕЙСА
local function CreateStyledBtn(text, parent, x, y, w, h)
    -- Проверка: если parent не указан, используем fontFrame
    local p = parent or fontFrame
    local b = CreateFrame("Button", nil, p, "BackdropTemplate")
    b:SetSize(w or 22, h or 22)
    b:SetPoint("BOTTOMLEFT", x, y)
    b:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    b:SetBackdropColor(0.1, 0.1, 0.1, 1)
    b:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.text:SetPoint("CENTER")
    b.text:SetText(text)
	b.text:SetTextColor(1, 1, 1, 1) -- ТЕПЕРЬ ТЕКСТ ВСЕГДА БЕЛЫЙ
    
    b:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(0, 1, 0, 1) end)
    b:SetScript("OnLeave", function(self) 
        -- Если это вкладка и она активна - оставляем зеленой, иначе серой
        if tabs[currentEditPart] == self then 
            self:SetBackdropBorderColor(0, 1, 0, 1) 
        else 
            self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1) 
        end 
    end)
    return b
end

-- Поле ввода размера (EditBox)
-- Функция создания линейки управления (Кнопки + Инпут)
local inputFields = {} -- Таблица для хранения ссылок на все EditBox

local function CreateOptionStepper(label, xOff, yOff, param)
    local lbl = fontFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("BOTTOMLEFT", xOff, yOff + 25)
    lbl:SetText(label)
    lbl:SetTextColor(1, 1, 1)

    local input = CreateFrame("EditBox", nil, fontFrame, "BackdropTemplate")
    input:SetSize(35, 22)
    input:SetPoint("BOTTOMLEFT", xOff + 32, yOff)
    input:SetFontObject("GameFontHighlightSmall")
    input:SetAutoFocus(false)
    input:SetJustifyH("CENTER")
    input:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
    input:SetBackdropColor(0, 0, 0, 1)
    input:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
    input:SetTextColor(1, 1, 1)

    -- Функция обновления конкретного поля
    local function Refresh()
        if MyItemCounterDB and MyItemCounterDB.fontSettings and currentEditPart then
            local val = MyItemCounterDB.fontSettings[currentEditPart][param] or 0
            input:SetText(val)
        end
    end

    -- Сохраняем функцию обновления в таблицу
    inputFields[param] = Refresh

    local btnM = CreateStyledBtn("-", fontFrame, xOff, yOff, 28, 22)
    btnM:SetScript("OnClick", function()
        local s = MyItemCounterDB.fontSettings[currentEditPart]
        s[param] = (s[param] or 0) - 1
        ApplyCustomFont(currentEditPart)
        Refresh()
    end)

    local btnP = CreateStyledBtn("+", fontFrame, xOff + 72, yOff, 28, 22)
    btnP:SetScript("OnClick", function()
        local s = MyItemCounterDB.fontSettings[currentEditPart]
        s[param] = (s[param] or 0) + 1
        ApplyCustomFont(currentEditPart)
        Refresh()
    end)

    input:SetScript("OnEnterPressed", function(self)
        local val = tonumber(self:GetText())
        if val then 
            MyItemCounterDB.fontSettings[currentEditPart][param] = val
            ApplyCustomFont(currentEditPart)
        end
        self:ClearFocus()
        Refresh() -- Перезаписываем текст для чистоты (например, если ввели буквы)
    end)

    return Refresh
end

-- Создаем 3 линейки
CreateOptionStepper("РАЗМЕР", 10, 10, "size")
CreateOptionStepper("СМЕЩ. X", 120, 10, "x")
CreateOptionStepper("СМЕЩ. Y", 230, 10, "y")

-- Единая функция обновления всех полей сразу
local function UpdateAllInputs()
    for _, refreshFunc in pairs(inputFields) do
        refreshFunc()
    end
end



-- КРЕСТИК ЗАКРЫТИЯ для окна опций
local closeFontBtn = CreateFrame("Button", nil, fHeader)
closeFontBtn:SetSize(16, 16)
closeFontBtn:SetPoint("RIGHT", fHeader, "RIGHT", -5, 0)

-- Функция рисования линий (используем ту же логику, что и в основном окне)
local function CreateCloseLine(btn, angle)
    local line = btn:CreateTexture(nil, "OVERLAY")
    line:SetTexture("Interface\\Buttons\\WHITE8X8")
    line:SetSize(14, 1.5)
    line:SetPoint("CENTER")
    line:SetRotation(math.rad(angle))
    line:SetVertexColor(1, 1, 1)
    return line
end

closeFontBtn.line1 = CreateCloseLine(closeFontBtn, 45)
closeFontBtn.line2 = CreateCloseLine(closeFontBtn, -45)

closeFontBtn:SetScript("OnEnter", function(self)
    self.line1:SetVertexColor(1, 0.2, 0.2)
    self.line2:SetVertexColor(1, 0.2, 0.2)
end)
closeFontBtn:SetScript("OnLeave", function(self)
    self.line1:SetVertexColor(1, 1, 1)
    self.line2:SetVertexColor(1, 1, 1)
end)
closeFontBtn:SetScript("OnClick", function() fontFrame:Hide() end)

-- Вкладки (Хедер, Тело, Футер)
local function CreateTab(text, part, x)
    local btn = CreateStyledBtn(text, fontFrame, 10 + x, 175, 80, 20)
    btn:SetScript("OnClick", function()
        currentEditPart = part
        for p, tabBtn in pairs(tabs) do
            tabBtn:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
            tabBtn.text:SetTextColor(1, 1, 1, 1)
        end
        btn:SetBackdropBorderColor(0, 1, 0, 1)
        btn.text:SetTextColor(0, 1, 0, 1)
        UpdateAllInputs() -- ВОТ ТУТ ДОЛЖНО БЫТЬ ЭТО ИМЯ
		if UpdateAllInputs then UpdateAllInputs() end  
    end)
    tabs[part] = btn
    return btn
end

local tabH = CreateTab("ЗАГОЛОВОК", "header", 0)
local tabB = CreateTab("СПИСОК", "body", 85)
local tabF = CreateTab("СУММА", "footer", 170)

-- 5. СКРОЛЛ И СПИСОК ШРИФТОВ
local fontScroll = CreateFrame("ScrollFrame", "MyItemFontScroll", fontFrame, "UIPanelScrollFrameTemplate")
fontScroll:SetPoint("TOPLEFT", fHeader, "BOTTOMLEFT", 5, -35)
fontScroll:SetPoint("BOTTOMRIGHT", -20, 45)

local fsSlider = _G[fontScroll:GetName().."ScrollBar"]
local fUp = _G[fsSlider:GetName().."ScrollUpButton"]
local fDown = _G[fsSlider:GetName().."ScrollDownButton"]
fUp:Hide(); fUp:SetSize(0.1, 0.1)
fDown:Hide(); fDown:SetSize(0.1, 0.1)

for i = 1, fsSlider:GetNumRegions() do
    local region = select(i, fsSlider:GetRegions())
    if region and region:IsObjectType("Texture") then region:SetTexture(nil) end
end

local fsThumb = fsSlider:GetThumbTexture()
fsThumb:SetColorTexture(0.3, 0.3, 0.3, 1)
fsThumb:SetWidth(4)

fsSlider:ClearAllPoints()
fsSlider:SetPoint("TOPRIGHT", fontScroll, "TOPRIGHT", 10, 0)
fsSlider:SetPoint("BOTTOMRIGHT", fontScroll, "BOTTOMRIGHT", 10, 0)
fsSlider:SetWidth(4)
fontScroll.scrollStep = 15

local fontContent = CreateFrame("Frame", nil, fontScroll)
fontContent:SetSize(320, 1)
fontScroll:SetScrollChild(fontContent)

local fontRows = {}
local function UpdateFontList()
    local fonts = LSM:List("font")
    local selectedName = MyItemCounterDB.fontSettings[currentEditPart].name

    for i, name in ipairs(fonts) do
        if not fontRows[i] then
            local fRow = CreateFrame("Button", nil, fontContent, "BackdropTemplate")
            fRow:SetSize(325, 20)
            fRow:SetPoint("TOPLEFT", 5, -(i-1)*22)
            
            -- Левая скобка [
            fRow.leftBracket = fRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            fRow.leftBracket:SetPoint("LEFT", 0, 0)
            fRow.leftBracket:SetText("[")
            
            -- Имя шрифта
            fRow.text = fRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            fRow.text:SetPoint("LEFT", 12, 0)
            
            -- Статус и правая скобка ]
            fRow.status = fRow:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fRow.status:SetPoint("RIGHT", -2, 0)
            -- Формируем текст статуса со скобкой в конце
            fRow.status:SetText("ИСПОЛЬЗУЕТСЯ ]")

            fRow:SetScript("OnClick", function() 
                ApplyCustomFont(currentEditPart, name) 
                UpdateFontList() 
            end)

            -- ПОДСВЕТКА (Желтый)
            fRow:SetScript("OnEnter", function(self) 
                if name ~= MyItemCounterDB.fontSettings[currentEditPart].name then
                    self.text:SetTextColor(1, 1, 0, 1) 
                end
            end)
            
            fRow:SetScript("OnLeave", function(self) 
                if name == MyItemCounterDB.fontSettings[currentEditPart].name then
                    self.text:SetTextColor(0, 1, 0, 1)
                else
                    self.text:SetTextColor(1, 1, 1, 1)
                end
            end)

            fontRows[i] = fRow
        end

        -- Обновление данных
        fontRows[i].text:SetText(name)
        fontRows[i].text:SetFont(LSM:Fetch("font", name), 12, "OUTLINE")
        
        -- ЛОГИКА СКОБОК И ЦВЕТА
        if name == selectedName then
            -- Выбранный: всё зеленое, скобки и статус видны
            fontRows[i].text:SetTextColor(0, 1, 0, 1) 
            fontRows[i].status:SetTextColor(0, 1, 0, 1)
            fontRows[i].leftBracket:SetTextColor(0, 1, 0, 1)
            fontRows[i].status:Show()
            fontRows[i].leftBracket:Show()
        else
            -- Не выбранный: имя белое, скобки и статус скрыты
            fontRows[i].text:SetTextColor(1, 1, 1, 1)
            fontRows[i].status:Hide()
            fontRows[i].leftBracket:Hide()
        end
    end
    fontContent:SetHeight(#fonts * 22)
end



-- 6. КНОПКА "ШРИФТ" В ФУТЕРЕ (Привязка к основному окну)
local fontBtn = CreateFrame("Button", nil, footer, "BackdropTemplate")
fontBtn:SetSize(60, 18)
fontBtn:SetPoint("RIGHT", footer, "RIGHT", -10, 0)
fontBtn:SetBackdrop(tooltipBtn:GetBackdrop())
fontBtn:SetBackdropColor(0, 0, 0, 1)
fontBtn.text = fontBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
fontBtn.text:SetPoint("CENTER")
fontBtn.text:SetText("ШРИФТ")
fontBtn.text:SetTextColor(1, 1, 1, 1)

fontBtn:SetScript("OnClick", function()
    if fontFrame:IsShown() then fontFrame:Hide() else 
            UpdateFontList()
            fontFrame:Show()
            -- Выбираем Тело по умолчанию и обновляем цифры
            if tabs["body"] then tabs["body"]:GetScript("OnClick")(tabs["body"]) end
            if UpdateAllInputs then UpdateAllInputs() end 
        end
    end)

local function UpdateValue()
    if not frame:IsShown() then return end
    for _, row in pairs(rows) do row:Hide() end

    local totalValue, visibleIndex = 0, 0
    local filter = ""
    if MyItemGlobalSearch then
        filter = strlower(MyItemGlobalSearch:GetText() or "")
    end

    -- Флаги, чтобы заголовок рисовался только один раз
    local headerDone = { grass = false, ore = false, reagents = false }

    local function AddSeparator(text)
        if filter ~= "" then return end
        visibleIndex = visibleIndex + 1
        local row = GetRow(visibleIndex)
        
        -- 1. Настройка фона (плашка на всю ширину)
        row:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
        })
        row:SetBackdropColor(0.15, 0.15, 0.15, 0.9) -- Темно-серый фон
        row:SetBackdropBorderColor(0, 0, 0, 1)      -- Черная рамка

        -- 2. Настройка текста
        row.icon:SetTexture(nil)
        row.itemLink = nil
		row.name:ClearAllPoints()
		row.price:ClearAllPoints()
		row.price:SetText("") -- Убираем текст цены, чтобы не мешал		
		row.name:SetPoint("CENTER", row, "CENTER", 0, 0) -- Точно в центр
		row.name:SetWidth(340) -- Указываем ширину числом, а не через GetWidth()
		row.name:SetJustifyH("CENTER") -- Выравнивание текста внутри блокаа
        row.name:SetText("|cffffd100" .. text .. "|r") 
        row:Show()
    end

    for i, id in ipairs(itemIDs) do
        local count = C_Item.GetItemCount(id, true)
        local name = C_Item.GetItemNameByID(id) or ""
        local nameLower = strlower(name)
        local isVisible = count > 0 and (filter == "" or strfind(nameLower, filter, 1, true))

        if isVisible then
            -- Проверка категорий: рисуем заголовок перед первым найденным предметом группы
            if filter == "" then
                if i >= 1 and i <= 10 and not headerDone.grass then
                    AddSeparator("ТРАВА")
                    headerDone.grass = true
                elseif i >= 11 and i <= 18 and not headerDone.ore then
                    AddSeparator("РУДА")
                    headerDone.ore = true
                elseif i >= 19 and i <= 22 and not headerDone.reagents then
                    AddSeparator("РЕАГЕНТЫ")
                    headerDone.reagents = true
                end
            end

            local _, itemLink, _, _, _, _, _, _, _, texture = C_Item.GetItemInfo(id)
            if itemLink and texture then
                visibleIndex = visibleIndex + 1
                local row = GetRow(visibleIndex)
                row.itemLink = itemLink
                row.itemCount = count
                row.icon:SetTexture(texture)
                row.name:SetJustifyH("LEFT")
                row.name:SetWidth(180)
                row.name:SetPoint("LEFT", row.icon, "RIGHT", 5, 0)

                local price = 0
                if Auctionator and Auctionator.API and Auctionator.API.v1 then
                    price = Auctionator.API.v1.GetAuctionPriceByItemLink("MyItemCounter", itemLink) or 0
                end

                row.singlePrice = price
                totalValue = totalValue + (price * count)
                row.name:SetText(string.format("%s |cffffffffx%d|r", itemLink, count))
                row.price:SetText(GetCoinTextureString(price * count))
                row:Show()
            end
        end
    end

    -- 5. Настройка скроллбара
    content:SetHeight(visibleIndex * 23)
    local scrollBar = _G[scrollFrame:GetName().."ScrollBar"]
    if visibleIndex <= 8 then 
        scrollFrame:SetVerticalScroll(0)
        scrollBar:Hide()
        scrollFrame:EnableMouseWheel(false)
    else
        scrollBar:Show()
        scrollFrame:EnableMouseWheel(true)
    end

    -- 6. Итоговая сумма
    if footerText then
        footerText:SetText("|cff00ff00ИТОГО:|r " .. GetCoinTextureString(totalValue))
    end
    
    if frame.UpdateHeaderTime then frame:UpdateHeaderTime() end
end



-- ПОЛЕ ПОИСКА (Вставляем ПОСЛЕ footerText)
local searchBox = CreateFrame("EditBox", "MyItemGlobalSearch", footer, "BackdropTemplate")
searchBox:SetSize(85, 18)
searchBox:SetPoint("LEFT", footer, "LEFT", 10, 0)
searchBox:SetFontObject("GameFontHighlightSmall")
searchBox:SetAutoFocus(false)
searchBox:SetTextInsets(5, 5, 0, 0)
searchBox:SetTextColor(1, 1, 1) -- Белый текст ввода

-- Оформление
searchBox:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
})
searchBox:SetBackdropColor(0, 0, 0, 1)
searchBox:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)

local searchPlaceholder = searchBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
searchPlaceholder:SetPoint("LEFT", 5, 0)
searchPlaceholder:SetText("Поиск...")

-- Скрипт обновления (Главный двигатель)
searchBox:SetScript("OnTextChanged", function(self)
    if self:GetText() ~= "" then searchPlaceholder:Hide() else searchPlaceholder:Show() end
    -- Прямой вызов глобальной функции
    if UpdateValue then UpdateValue() end 
end)

searchBox:SetScript("OnEscapePressed", function(self)
    self:SetText("")
    self:ClearFocus()
end)

-- Подсветка при клике
searchBox:SetScript("OnEditFocusGained", function(self) self:SetBackdropBorderColor(0, 1, 0, 1) end)
searchBox:SetScript("OnEditFocusLost", function(self) self:SetBackdropBorderColor(0.3, 0.3, 0.3, 1) end)





-- Функция переключения окна (безопасная)
local function ToggleUI()
    if frame:IsShown() then 
        frame:Hide() 
        if MyItemFontFrame then MyItemFontFrame:Hide() end 
        if MyItemGlobalSearch then MyItemGlobalSearch:SetText("") end
    else 
        frame:Show()
        UpdateValue() 
    end
end

local function CreateMinimapIcon()
    local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
    local LDBIcon = LibStub and LibStub("LibDBIcon-1.0", true) or LibStub("LibDBIcon-10.0", true)

    if LDB and LDBIcon and not LDBIcon:GetMinimapButton("MyItemCounter") then
        local obj = LDB:NewDataObject("MyItemCounter", {
            type = "launcher",
            text = "Item Counter",
            icon = "Interface\\Icons\\INV_Misc_Coin_01",
            OnClick = function(_, button)
                if button == "LeftButton" then ToggleUI() end
            end,
            OnTooltipShow = function(tooltip)
                tooltip:AddLine("|cffffd100My Item Counter|r")
                tooltip:AddLine("|cffffffffЛКМ:|r Открыть/Закрыть окно")
                tooltip:Show()
            end,
        })
        LDBIcon:Register("MyItemCounter", obj, MyItemCounterDB.minimap)
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("BAG_UPDATE")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
-- Регистрируем канал сообщений аддонов для отслеживания Auctionator
frame:RegisterEvent("CHAT_MSG_ADDON") 
C_ChatInfo.RegisterAddonMessagePrefix("Auctionator") -- Важно для Retail!

-- Обработка событий
frame:SetScript("OnEvent", function(self, event, ...)
    local arg1, arg2 = ... -- В Retail аргументы передаются так
    
    if event == "ADDON_LOADED" and arg1 == "MyItemCounter" then
        -- 1. Инициализация БД
        MyItemCounterDB = MyItemCounterDB or {}
        local parts = {"header", "body", "footer"}
        for _, p in ipairs(parts) do
            MyItemCounterDB.fontSettings[p] = MyItemCounterDB.fontSettings[p] or {}
            local s = MyItemCounterDB.fontSettings[p]
            s.name = s.name or "Expressway"
            s.size = s.size or 11
            s.x = s.x or 0 -- Если x нет, ставим 0
            s.y = s.y or 0 -- Если y нет, ставим 0
        end
        MyItemCounterDB.minimap = MyItemCounterDB.minimap or { hide = false }
        MyItemCounterDB.lastScanTime = MyItemCounterDB.lastScanTime or ""
        MyItemCounterDB.showTooltips = (MyItemCounterDB.showTooltips == nil) and true or MyItemCounterDB.showTooltips
        
        -- Обновляем статус кнопки подсказок
        if UpdateTooltipBtnStatus then UpdateTooltipBtnStatus() end

        -- ИСПРАВЛЕНИЕ: Применяем настройки для всех зон через задержку
        C_Timer.After(1, function()
            if MyItemCounterDB.fontSettings and ApplyCustomFont then
                for part, _ in pairs(MyItemCounterDB.fontSettings) do
                    ApplyCustomFont(part)
                end
            end
        end)
        
        -- 2. Восстановление позиции
        if MyItemCounterDB.pos and MyItemCounterDB.pos.point then
            self:ClearAllPoints()
            self:SetPoint(MyItemCounterDB.pos.point, UIParent, MyItemCounterDB.pos.relativePoint, MyItemCounterDB.pos.x, MyItemCounterDB.pos.y)
        end
        
        CreateMinimapIcon()
        
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- Задержка для прогрузки данных Auctionator при входе
        C_Timer.After(2, function()
            CreateMinimapIcon()
            UpdateValue()
        end)
        
    elseif event == "CHAT_MSG_ADDON" then
        local prefix = arg1
        -- Если Auctionator обновил базу (сканирование или покупка), обновляем и мы
        if prefix == "Auctionator" or prefix == "ATR" then
            if self:IsShown() then
                UpdateValue()
            end
        end
        
    elseif event == "BAG_UPDATE" or event == "GET_ITEM_INFO_RECEIVED" then
        -- Обновляем только если окно открыто, чтобы не тратить ресурсы
        if self:IsShown() then 
            UpdateValue() 
        end
    end
end)

function MyItemValueFrame:UpdateHeaderTime()
    local baseTitle = "СТОИМОСТЬ ПРЕДМЕТОВ"
    -- Читаем напрямую из сохраненных данных
    if MyItemCounterDB and MyItemCounterDB.lastScanTime then
        self.title:SetText(baseTitle .. " " .. MyItemCounterDB.lastScanTime)
    else
        self.title:SetText(baseTitle)
    end
end

-- Встраиваем вызов в твой UpdateValue
local oldUpdateValue = UpdateValue
UpdateValue = function()
    oldUpdateValue()
    if MyItemValueFrame.UpdateHeaderTime then
        MyItemValueFrame:UpdateHeaderTime()
    end
end

-- Обновляем время при каждом открытии окна
MyItemValueFrame:HookScript("OnShow", function(self)
    if self.UpdateHeaderTime then self:UpdateHeaderTime() end
end)

-- Функция принудительного обновления тултипа
local function RefreshTooltip(tooltip)
    local _, link = tooltip:GetItem()
    if not link then return end
    
    local itemID = select(1, C_Item.GetItemInfoInstant(link))
    if not itemID then return end

    -- Проверка: наш ли это предмет из списка
    local isTracked = false
    for _, id in ipairs(itemIDs) do
        if id == itemID then isTracked = true; break end
    end

    if isTracked and IsShiftKeyDown() then
        local count = C_Item.GetItemCount(itemID, true)
        if count > 0 then
            local price = 0
            if Auctionator and Auctionator.API and Auctionator.API.v1 then
                price = Auctionator.API.v1.GetAuctionPriceByItemLink("MyItemCounter", link) or 0
            end

            -- Добавляем строку расчета
            tooltip:AddLine(" ")
            tooltip:AddDoubleLine("|cff00ff00ИТОГО (x" .. count .. "):|r", GetCoinTextureString(price * count))
            tooltip:Show()
        end
    end
end



-- 1. Хук на саму отрисовку (стандартный)
if TooltipDataProcessor then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
	 if not MyItemCounterDB or not MyItemCounterDB.showTooltips then return end -- Глобальная заглушка
    if not IsShiftKeyDown() then return end
        RefreshTooltip(tooltip)
    end)
end

-- 2. СЛУШАТЕЛЬ КЛАВИАТУРЫ (Обновление "на лету")
local shiftWatcher = CreateFrame("Frame")
shiftWatcher:SetScript("OnEvent", function(self, event, key, down)
    if (key == "LSHIFT" or key == "RSHIFT") and GameTooltip:IsShown() then
        local _, link = GameTooltip:GetItem()
        if link then
            -- Перерисовываем тултип при нажатии/отпускании Shift
            GameTooltip:SetOwner(GameTooltip:GetOwner(), "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(link)
        end
    end
end)
shiftWatcher:RegisterEvent("MODIFIER_STATE_CHANGED")

local function SafeGetAura(spellID)
    local foundAura = nil
    -- Используем системный итератор Blizzard, он не вызывает ошибок в бою
    AuraUtil.ForEachAura("player", "HELPFUL", nil, function(auraData)
        if auraData.spellId == spellID then
            foundAura = auraData
            return true -- Остановить перебор
        end
    end)
    return foundAura
end

-- 1. Твои баффы
local buffConfigs = {
    { id = 1236767, icon = 7548898 }, 
    { id = 185562, icon = 463534 },
	{ id = 1223879, icon = 132130},
	{ id = 1225704, icon = 4695616}
}

local buffConfigs = {
    { id = 1236767, icon = 7548898 }, 
    { id = 185562, icon = 463534 },
    { id = 1223879, icon = 132130},
    { id = 1225704, icon = 4695616}
}

for i, config in ipairs(buffConfigs) do
    local bFrame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    bFrame:SetSize(40, 40)
    bFrame:SetPoint("BOTTOMLEFT", MyItemValueFrame, "TOPLEFT", 1 + (i-1)*44, 12)
    bFrame:SetBackdrop({edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
    
    -- ВКЛЮЧАЕМ МЫШЬ ДЛЯ ТУЛТИПОВ
    bFrame:EnableMouse(true)

    bFrame.icon = bFrame:CreateTexture(nil, "BACKGROUND")
    bFrame.icon:SetPoint("TOPLEFT", 1, -1)
    bFrame.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    bFrame.icon:SetTexture(config.icon)
    bFrame.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    -- Настройка шрифта
    local LSM = LibStub("LibSharedMedia-3.0")
    local fontPath = LSM:Fetch("font", "AmericanCaptain")
    bFrame.timeText = bFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    bFrame.timeText:SetPoint("BOTTOM", bFrame, "TOP", 0, 2)
    bFrame.timeText:SetFont(fontPath or "Fonts\\FRIZQT__.TTF", 20, "OUTLINE")

    bFrame.cd = CreateFrame("Cooldown", nil, bFrame, "CooldownFrameTemplate")
    bFrame.cd:SetAllPoints()
    bFrame.cd:SetReverse(true)
    bFrame.cd:SetHideCountdownNumbers(true)

    -- ЛОГИКА ТУЛТИПА (РАБОТАЕТ ВСЕГДА)
    bFrame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
        GameTooltip:SetSpellByID(config.id)
        GameTooltip:Show()
    end)
    
    bFrame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- ГЛАВНЫЙ ТАЙМЕР
    C_Timer.NewTicker(0.1, function()
        if MyItemValueFrame:IsShown() and MyItemValueFrame:GetAlpha() > 0 then
            bFrame:SetAlpha(1)
            
            local success, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, config.id)
            
            if success and aura and aura.expirationTime then
                bFrame:SetBackdropBorderColor(0, 1, 0, 1)
                bFrame.icon:SetDesaturated(false)
                
                local timeLeft = aura.expirationTime - GetTime()
                
                if timeLeft > 0 then
                    -- ЛОГИКА ЦВЕТА
                    if timeLeft >= 1200 then
                        bFrame.timeText:SetTextColor(0, 1, 0)
                    elseif timeLeft <= 180 then
                        bFrame.timeText:SetTextColor(1, 0, 0)
                    else
                        bFrame.timeText:SetTextColor(1, 1, 0)
                    end

                    bFrame.timeText:SetText(timeLeft > 60 and math.ceil(timeLeft/60).."м" or math.ceil(timeLeft).."с")
                    bFrame.cd:SetCooldown(aura.expirationTime - aura.duration, aura.duration)
                    bFrame.cd:Show()
                end
            else
                -- Если баффа нет
                bFrame:SetBackdropBorderColor(1, 0, 0, 1)
                bFrame.icon:SetDesaturated(true)
                bFrame.timeText:SetText("")
                bFrame.cd:Hide()
            end
        else
            bFrame:SetAlpha(0)
        end
    end)
end


-- Слэш-команды (всегда в конце)
SLASH_MYITEMCOUNTER1 = "/mic"
SlashCmdList["MYITEMCOUNTER"] = ToggleUI



-- 6. Авто-обновление при изменении базы Auctionator
if Auctionator and Auctionator.API and Auctionator.API.v1 then
    Auctionator.API.v1.RegisterForDBUpdate("MyItemCounter", function()
        if frame:IsShown() then
            UpdateValue()
        end
    end)
end

if UpdateTooltipBtnStatus then UpdateTooltipBtnStatus() end