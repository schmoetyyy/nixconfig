local function is_downloads(cwd)
  if not cwd then return false end
  cwd = cwd:gsub("/$", "")           -- trailing slash entfernen
  return cwd:lower():match("[/\\]downloads$") ~= nil
end

local function setup()
  ps.sub("ind-sort", function(opt)
    local cwd = cx.active.current.cwd

    if is_downloads(cwd) then
  opt.by = "created"
      opt.reverse = true   -- “neue oben” (bei dir getestet mit deiner Logik)
      opt.dir_first = false -- egal, nur zusammen mit sort sichtbar
    else
      opt.by = "alphabetical"
      opt.reverse = false
      opt.dir_first = false
    end

    return opt
  end)
end

return { setup = setup }

