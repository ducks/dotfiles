local M = {}

-- Lines Markdown parses as paragraph text but that must stay on their own:
-- Discourse BBCode blocks ([quote], [details], [poll]), Zola shortcodes, and
-- $$ math blocks, whose contents can also look like lists.
local function fixed_lines(lines)
  local fixed, in_math = {}, false
  for index, line in ipairs(lines) do
    local text = line:gsub('\r$', ''):gsub('^[%s>]*', ''):gsub('%s+$', '')
    if text:match('^%$%$') then
      fixed[index] = true
      if not (text ~= '$$' and text:match('%$%$$')) then in_math = not in_math end
    elseif in_math
      or text:match('^%[/?[%a_]+[^%]]*%]$')
      or text:match('^{%%.*%%}$')
      or text:match('^{{.*}}$') then
      fixed[index] = true
    end
  end
  return fixed
end

function M.unwrap(lines)
  local parser = vim.treesitter.get_string_parser(table.concat(lines, '\n') .. '\n', 'markdown')
  local fixed = fixed_lines(lines)
  local joins = {}

  local function visit(node)
    -- Setext headings contain paragraph nodes too, but aren't prose.
    if node:type() == 'setext_heading' then return end
    if node:type() == 'inline' and node:parent():type() == 'paragraph' then
      local first, _, last = node:range()
      local prefixes = {}
      for child in node:iter_children() do
        if child:type() == 'block_continuation' then
          local row, _, _, col = child:range()
          prefixes[row] = col
        end
      end
      for row = first, last - 1 do
        local previous = lines[row + 1]:gsub('\r$', '')
        local slashes = previous:match('(\\+)$') or ''
        -- Markdown's two-space and backslash hard breaks are intentional.
        if not previous:match('  $') and #slashes % 2 == 0
          and not fixed[row + 1] and not fixed[row + 2] then
          local prefix = prefixes[row + 1] or 0
          local content = lines[row + 2]:sub(prefix + 1)
          joins[row + 2] = prefix + #(content:match('^%s*'))
        end
      end
      return
    end
    for child in node:iter_children() do visit(child) end
  end
  visit(parser:parse()[1]:root())

  local result = {}
  for index, line in ipairs(lines) do
    if joins[index] then
      result[#result] = result[#result]:gsub('[ \t\r]+$', '') .. ' ' .. line:sub(joins[index] + 1)
    else
      result[#result + 1] = line
    end
  end
  return result
end

function M.apply()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local ok, result = pcall(M.unwrap, lines)
  if not ok then
    vim.notify('Cannot unwrap Markdown: ' .. tostring(result), vim.log.levels.ERROR)
    return
  end
  if vim.deep_equal(lines, result) then return end
  local view = vim.fn.winsaveview()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, result)
  vim.fn.winrestview(view)
end

return M
