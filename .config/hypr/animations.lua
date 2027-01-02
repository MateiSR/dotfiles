hl.curve("decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })

-- Every leaf not listed here inherits from "global".
hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "decel" })
hl.animation({ leaf = "windows", enabled = true, speed = 2, bezier = "decel", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.3, bezier = "decel", style = "popin 90%" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.3, bezier = "decel" })
hl.animation({ leaf = "layers", enabled = true, speed = 2, bezier = "decel", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "decel", style = "slidefade 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "decel", style = "slidefadevert 20%" })
