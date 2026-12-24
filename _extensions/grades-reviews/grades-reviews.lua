--[[
Grades.com Reviews: a Quarto shortcode that shows a Grades.com review widget in HTML output.

  {{< grades-reviews WIDGET_ID >}}
  {{< grades-reviews type=carousel key=gk_pub_... theme=dark >}}

Writes one empty element with data- attributes and adds the Grades.com loader script
(https://app.grades.com/embed/widget.js) once per page; the script fills the element.
Other formats (PDF, Word, ...) get nothing.
]]

local LOADER_URL = "https://app.grades.com/embed/widget.js"
local loader_added = false

local function escape(text)
  return (text:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("'", "&#39;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- showRatingWord or show_rating_word to show-rating-word
local function attribute_name(name)
  return (name:gsub("(%l)(%u)", "%1-%2"):gsub("(%d)(%u)", "%1-%2"):gsub("_", "-"):lower())
end

local function is_ref(value)
  return #value >= 1 and #value <= 120 and value:match("^[%w_%-]+$") ~= nil
end

local build

-- A mistake in the shortcode shows a clear message in the page and in the render log, where the widget would be.
-- (Quarto replaces Lua's error() with a function that only logs, so build returns the message instead of raising.)
local function grades_reviews(args, kwargs)
  local result, problem = build(args, kwargs)

  if not problem then
    return result
  end

  problem = "Grades.com reviews: " .. problem
  if quarto.log and quarto.log.error then quarto.log.error(problem) else io.stderr:write(problem .. "\n") end

  return pandoc.RawBlock("html", '<p class="grades-widget-error"><strong>' .. escape(problem) .. "</strong></p>")
end

build = function(args, kwargs)
  if not quarto.doc.is_format("html:js") then
    return pandoc.Null()
  end

  local widget, key, layout
  local settings = {}

  if args[1] ~= nil then
    widget = pandoc.utils.stringify(args[1])
  end

  for name, raw in pairs(kwargs) do
    local value = pandoc.utils.stringify(raw)
    if name == "widget" then
      widget = value
    elseif name == "key" or name == "publishableKey" or name == "publishable-key" then
      key = value
    elseif name == "type" then
      layout = value
    elseif value ~= "" and value ~= "false" then
      local attribute = attribute_name(name)
      if attribute:match("^%l[%l%d%-]*$") and #attribute <= 41 and #value <= 500 then
        settings[#settings + 1] = { attribute, value }
      end
    end
  end

  if widget == "" then widget = nil end
  if key == "" then key = nil end
  if layout == "" then layout = nil end

  -- A value starting with gk_ is a publishable key rather than a saved widget id.
  if widget and widget:match("^gk_") and not key then
    key = widget
    widget = nil
  end

  if not widget and not key then
    return nil, ('give a widget id ({{< grades-reviews WIDGET_ID >}}) or a publishable key (key=gk_pub_...).')
  end

  layout = layout or (widget and "saved" or "carousel")

  if not layout:match("^%l+$") or #layout > 30 then
    return nil, ('"' .. layout .. '" is not a widget type such as "carousel".')
  end
  if widget and not is_ref(widget) then
    return nil, ('the widget "' .. widget .. '" has characters a widget id never has.')
  end
  if key and not is_ref(key) then
    return nil, ('the key "' .. key .. '" has characters a key never has.')
  end

  -- Settings in alphabetical order, so the output does not change between renders.
  table.sort(settings, function(a, b) return a[1] < b[1] end)

  local tag = layout == "pill" and "span" or "div"
  local html = "<" .. tag .. ' class="grades-widget" data-grades-widget="' .. layout .. '"'

  if key then html = html .. ' data-key="' .. escape(key) .. '"' end
  if widget then html = html .. ' data-widget-id="' .. escape(widget) .. '"' end

  local seen = { ["grades-widget"] = true, ["key"] = true, ["widget-id"] = true }
  for _, setting in ipairs(settings) do
    if not seen[setting[1]] then
      seen[setting[1]] = true
      html = html .. " data-" .. setting[1] .. '="' .. escape(setting[2]) .. '"'
    end
  end

  html = html .. "></" .. tag .. ">"

  if not loader_added then
    loader_added = true
    quarto.doc.include_text("after-body", '<script src="' .. LOADER_URL .. '" defer></script>')
  end

  -- The rating pill sits inside a line of text.
  if tag == "span" then
    return pandoc.RawInline("html", html)
  end

  return pandoc.RawBlock("html", html)
end

return {
  ["grades-reviews"] = grades_reviews,
}
