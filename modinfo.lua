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

configuration_options = {{
    name = "onground_first",
    hover = "To plant seeds on the ground with higher priority than in containers.",
    options = {{
        description = "True", 
        hover = "Seeds on the ground first",
        data = true
    }, {
        description = "False",
        hover = "Seeds in containers first",
        data = false
    }},
    default = true
}}