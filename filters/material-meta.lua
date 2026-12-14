-- Vloží na začátek stránky materiálu přehled metadat (předmět, témata, typ,
-- čas, úroveň) s odkazy do filtrovaného katalogu a tlačítka ke stažení.
-- Metadata se čtou z YAML hlavičky dokumentu, autor je tedy píše jen jednou.

local function to_list(value)
  local out = {}
  if value == nil then return out end
  local t = pandoc.utils.type(value)
  if t == "List" then
    for _, v in ipairs(value) do table.insert(out, v) end
  else
    table.insert(out, value)
  end
  return out
end

local function str(v) return pandoc.utils.stringify(v) end

local function esc(s)
  s = s:gsub("&", "&amp;")
  s = s:gsub("<", "&lt;")
  s = s:gsub(">", "&gt;")
  s = s:gsub('"', "&quot;")
  return s
end

local function urlencode(s)
  return (s:gsub("([^A-Za-z0-9%-_%.~])", function(c) return string.format("%%%02X", string.byte(c)) end))
end

local function root_offset()
  if quarto.project and quarto.project.offset then
    return quarto.project.offset
  end
  return ".."
end

local function chips(values, param, class, offset)
  local html = {}
  for _, v in ipairs(values) do
    local s = str(v)
    table.insert(html, string.format(
      '<a class="mm-chip %s" href="%s/katalog.html?%s=%s">%s</a>',
      class, offset, param, urlencode(s), esc(s)))
  end
  return table.concat(html, " ")
end

function Pandoc(doc)
  if not quarto.doc.is_format("html") then return doc end
  local m = doc.meta
  if m.typ == nil then return doc end

  local offset = root_offset()
  local rows = {}
  local function row(label, content)
    if content ~= "" then
      table.insert(rows, string.format('<div class="mm-row"><dt>%s</dt><dd>%s</dd></div>', label, content))
    end
  end
  row("Předmět", chips(to_list(m.predmety), "predmet", "mm-predmet", offset))
  row("Témata", chips(to_list(m.temata), "tema", "mm-tema", offset))
  row("Typ", chips(to_list(m.typ), "typ", "mm-typ", offset))
  row("Čas", chips(to_list(m.cas), "cas", "mm-cas", offset))
  if m.uroven then row("Úroveň", esc(str(m.uroven))) end

  local downloads = {}
  for _, f in ipairs(to_list(m["ke-stazeni"])) do
    local file = str(f.soubor)
    local label = f.popis and str(f.popis) or file
    table.insert(downloads, string.format(
      '<a class="btn btn-sm btn-primary mm-download" href="%s" download>&#11015; %s</a>', esc(file), esc(label)))
  end

  local html = '<div class="material-meta"><dl>' .. table.concat(rows) .. '</dl>'
  if #downloads > 0 then
    html = html .. '<div class="mm-downloads"><span class="mm-downloads-label">Ke stažení:</span> '
      .. table.concat(downloads, " ") .. '</div>'
  end
  html = html .. '</div>'

  table.insert(doc.blocks, 1, pandoc.RawBlock("html", html))
  return doc
end
