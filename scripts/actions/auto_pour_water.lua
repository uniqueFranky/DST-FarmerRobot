local AUTO_POUR_WATER = Action()

AUTO_POUR_WATER.id = "AUTO_POUR_WATER"
AUTO_POUR_WATER.str = "Pour water"
AUTO_POUR_WATER.fn = function(act)
    if act.doer.components.chargableonceusage and act.doer.components.chargableonceusage:Use() then
        if act.target ~= nil and act.target:IsValid() then
			act.invobject.components.wateryprotection:SpreadProtection(act.target)
            return true
        end
    end
    return false
end

return AUTO_POUR_WATER
