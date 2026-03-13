local tempLastScan = "" -- Переменная для хранения старой даты на время скана
local listener = CreateFrame("Frame")

local function ProcessScanText(msg)
    if not msg or type(msg) ~= "string" or not MyItemCounterDB then return end
    
    -- 1. СТАРТ СКАНА
    if msg:find("Starting a full scan") then
        -- Сохраняем текущую дату перед тем, как написать "Сканирование"
        if MyItemCounterDB.lastScanTime and not MyItemCounterDB.lastScanTime:find("Сканирование") then
            tempLastScan = MyItemCounterDB.lastScanTime
        end
        
        MyItemCounterDB.lastScanTime = "|cffffff00(Сканирование...)|r"
        if MyItemValueFrame and MyItemValueFrame.UpdateHeaderTime then
            MyItemValueFrame:UpdateHeaderTime()
        end
    
    -- 2. ЗАВЕРШЕНИЕ
    elseif msg:find("Finished processing") then
        local now = date("%H:%M")
        local today = date("%d.%m")
        
        C_Timer.After(2, function()
            MyItemCounterDB.lastScanTime = "|cff00ff00(" .. today .. " " .. now .. ")|r"
            tempLastScan = MyItemCounterDB.lastScanTime -- Обновляем "память" новой датой
            if MyItemValueFrame and MyItemValueFrame.UpdateHeaderTime then
                MyItemValueFrame:UpdateHeaderTime()
            end
        end)
    end
end

-- Хук на системный вывод чата
hooksecurefunc(DEFAULT_CHAT_FRAME, "AddMessage", function(self, msg)
    ProcessScanText(msg)
end)

-- 3. ОБРАБОТКА ПРЕРЫВАНИЯ (с возвратом даты через 3 сек)
listener:RegisterEvent("AUCTION_HOUSE_CLOSED")
listener:SetScript("OnEvent", function()
    if MyItemCounterDB and MyItemCounterDB.lastScanTime and MyItemCounterDB.lastScanTime:find("Сканирование") then
        MyItemCounterDB.lastScanTime = "|cffff0000(Прервано)|r"
        if MyItemValueFrame and MyItemValueFrame.UpdateHeaderTime then
            MyItemValueFrame:UpdateHeaderTime()
        end
        
        -- Возвращаем старую дату через 3 секунды
        C_Timer.After(3, function()
            if MyItemCounterDB.lastScanTime:find("Прервано") then
                MyItemCounterDB.lastScanTime = tempLastScan ~= "" and tempLastScan or "|cffff0000(Нет данных)|r"
                if MyItemValueFrame and MyItemValueFrame.UpdateHeaderTime then
                    MyItemValueFrame:UpdateHeaderTime()
                end
            end
        end)
    end
end)
