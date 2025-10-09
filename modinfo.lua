name = "Farmer Robot"
description = "A robot which helps you with farming."
author = "uniqueFranky"
version = "0.1"
forumthread = ""

-- icon_atlas = "images/modicon.xml"
-- icon = "modicon.tex"

dst_compatible = true
client_only_mod = false
all_clients_require_mod = true
api_version = 10

configuration_options = {
    {
        name = "enable_auto_plant",
        hover = "Enable auto plant.",
        options = {{
            description = "Enable", 
            hover = "Enable auto plant.",
            data = true
        }, {
            description = "Disable",
            hover = "Disable auto plant.",
            data = false
        }},
        default = true
    }

}