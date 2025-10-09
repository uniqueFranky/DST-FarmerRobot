local ChargableOnceUsage = Class(function(self, inst)
    self.inst = inst
    self.usage = 0
end, nil, {})

function ChargableOnceUsage:Charge() 
    self.usage = 1
end

function ChargableOnceUsage:Use() 
    if self.usage < 1 then 
        return false
    else
        self.usage = 0
        return true
    end
end

function ChargableOnceUsage:OnSave() 
    return {
        usage = self.usage
    }
end

function ChargableOnceUsage:OnLoad(data) 
    if data.usage then
        self.usage = data.usage
    end
end

return ChargableOnceUsage