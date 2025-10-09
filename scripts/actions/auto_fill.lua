local AUTO_FILL = Action()

AUTO_FILL.id = "AUTO_FILL"
AUTO_FILL.str = "Fill the robot with water automatically"
AUTO_FILL.fn = function(act)
    if act.invobject.components.chargableonceusage then
        act.invobject.components.chargableonceusage:Charge()
        return true
    end
    return false
end

return AUTO_FILL
