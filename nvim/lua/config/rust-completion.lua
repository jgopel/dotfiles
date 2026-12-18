local enabled = true

vim.api.nvim_create_user_command("RustQualifiedToggle", function()
  enabled = not enabled
  print(enabled and "Rust: qualified paths" or "Rust: auto-imports")
end, {})

local function qualify(item)
  if item.client_name ~= "rust_analyzer" or item.rust_qualified then
    return item
  end
  local imports = type(item.data) == "table" and item.data.imports
  if type(imports) ~= "table" or #imports == 0 then
    return item
  end

  -- Trait methods and partial paths need edits outside the completed identifier.
  if #imports ~= 1 or imports[1].as_underscore or item.additionalTextEdits or item.command then
    return nil
  end
  local path = imports[1].full_import_path or ""
  local prefix, name = path:match("^(.*::)([^:]+)$")
  if not prefix or name ~= item.filterText or not item.textEdit then
    return nil
  end
  if not vim.startswith(item.textEdit.newText, name) or not vim.startswith(item.label, name) then
    return nil
  end

  local copy = vim.deepcopy(item)
  copy.label = prefix .. item.label
  copy.textEdit.newText = prefix .. item.textEdit.newText
  copy.rust_qualified = true
  if copy.labelDetails then
    copy.labelDetails.detail = nil
    if copy.labelDetails.description == name then
      copy.labelDetails.description = nil
    end
  end
  return copy
end

return {
  transform_items = function(_, items)
    if not enabled then
      return items
    end
    local result = {}
    for _, item in ipairs(items) do
      result[#result + 1] = qualify(item)
    end
    return result
  end,
  override = {
    resolve = function(source, item, callback)
      -- Resolving a qualified item would ask rust-analyzer to add the import anyway.
      if item.rust_qualified then
        return callback(item)
      end
      return source:resolve(item, callback)
    end,
  },
}
