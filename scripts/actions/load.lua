local LOAD = Action()

LOAD.id = "LOAD"
LOAD.str = "Load an item from container"
LOAD.fn = function(act)
    
    local doer = act.doer
    local target = act.target
    local item = act.invobject
    
    if doer and doer.components.inventory and 
       target and target.components.container and
       item then
        
        local taken_item = target.components.container:RemoveItem(item)
        if taken_item then
            if doer.components.inventory:GiveItem(taken_item) then
                return true
            else
                target.components.container:GiveItem(taken_item)
                return false
            end
        end
    end
    
    return false
end

return LOAD
