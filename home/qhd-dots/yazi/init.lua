--require("folder-rules"):setup()
require("autosave"):setup()

function Entity:icon()
	local icon = th.icon:match(self._file)
	if not icon then
		return ""
	end
	return ui.Line(icon.text .. " "):style(icon.style)
end
