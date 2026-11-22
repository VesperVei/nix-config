-- Transparent editor for agenix-managed AGE files.
--
-- The encrypted file remains the only on-disk representation.  Decryption
-- output is kept in the Neovim buffer and encryption writes to a ciphertext
-- temporary file before replacing the original.
local M = {}

local config = {
  root = vim.fn.expand("~/nix-secrets"),
  rules = vim.fn.expand("~/nix-secrets/secrets.nix"),
  identity = vim.fn.expand("~/.ssh/aly-ubuntu-24"),
  age = "age",
  nix_instantiate = "nix-instantiate",
}

local state = {}

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "AGE" })
end

local function canonical(path)
  return vim.uv.fs_realpath(path)
end

local function normalized(path)
  return vim.fs.normalize(path)
end

local function safe_real_path(path)
  local root_lexical = normalized(config.root)
  local path_lexical = normalized(path)
  local root_canonical = canonical(config.root)
  local lexical_under_root = path_lexical == root_lexical
    or path_lexical:sub(1, #root_lexical + 1) == root_lexical .. "/"

  -- Accept a canonicalized macOS alias (for example /private/var for /var),
  -- but reject an arbitrary path/symlink which merely resolves into root.
  local canonical_alias = root_canonical
    and (path_lexical == root_canonical
      or path_lexical:sub(1, #root_canonical + 1) == root_canonical .. "/")
  if not lexical_under_root and not canonical_alias then
    return nil
  end

  if lexical_under_root then
    local relative = path_lexical:sub(#root_lexical + 2)
    local current = root_lexical
    for component in relative:gmatch("[^/]+") do
      local next_path = current .. "/" .. component
      local stat = vim.uv.fs_lstat(next_path)
      if stat and stat.type == "link" then
        return nil
      end
      current = next_path
    end
  end

  local real = canonical(path)
  local root = canonical(config.root)
  if real then
    -- Canonical comparison handles harmless OS aliases such as macOS
    -- /var -> /private/var and prevents links outside the managed root.
    if not root or (real ~= root and real:sub(1, #root + 1) ~= root .. "/") then
      return nil
    end

    -- When the caller used the configured lexical root, reject symlink
    -- components explicitly.  Autocmd paths may be canonicalized by Neovim,
    -- in which case the canonical containment check above is authoritative.
    return real
  end

  -- New files are allowed only when their existing parent is an ordinary
  -- path below the managed root.  This also rejects a symlinked parent.
  local parent = canonical(vim.fn.fnamemodify(path, ":h"))
  local root = canonical(config.root)
  if parent and root and (parent == root or parent:sub(1, #root + 1) == root .. "/") then
    return normalized(path)
  end
  return nil
end

local function within_root(path)
  local root = canonical(config.root)
  local real = safe_real_path(path)
  if not root or not real then
    return false
  end
  return real == root or real:sub(1, #root + 1) == root .. "/"
end

local function relative_secret(path)
  local root = canonical(config.root)
  local real = safe_real_path(path)
  if not real then
    return nil
  end
  if not root or real:sub(1, #root + 1) ~= root .. "/" then
    return nil
  end
  local relative = real:sub(#root + 2)
  if not relative:match("%.age$") or relative == ".." or relative:sub(1, 3) == "../"
    or relative:find("/../", 1, true) or relative:sub(-3) == "/.." then
    return nil
  end
  return relative
end

local function managed_path(path)
  return within_root(path) and relative_secret(path) ~= nil
end

local function run(argv, input)
  local result = vim.system(argv, { text = false, stdin = input }):wait()
  if result.code ~= 0 then
    return nil, result.stderr or ("process exited with code " .. result.code)
  end
  return result.stdout or "", nil
end

local function json_metadata(path)
  local name = relative_secret(path)
  if not name then
    return nil, "file is outside the managed secrets directory"
  end

  local expression = string.format(
    [[let rules = import %q; entry = rules.%q; in { publicKeys = entry.publicKeys; armor = if entry ? armor then entry.armor else false; }]],
    config.rules,
    name
  )
  local output, err = run({ config.nix_instantiate, "--json", "--eval", "--strict", "-E", expression })
  if not output then
    return nil, "unable to evaluate secrets.nix: " .. err
  end

  local ok, metadata = pcall(vim.json.decode, output)
  if not ok or type(metadata) ~= "table" or type(metadata.publicKeys) ~= "table" then
    return nil, "secrets.nix returned invalid metadata for " .. name
  end
  if #metadata.publicKeys == 0 then
    return nil, "no recipients configured for " .. name
  end
  return metadata, nil
end

local function read_file(path)
  local output, err = run({ config.age, "--decrypt", "--identity", config.identity, "--", path })
  if not output then
    return nil, err
  end
  if output:find("%z") then
    return nil, "decrypted content contains NUL bytes and is not safe to edit as text"
  end
  return output, nil
end

local function buffer_text(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local text = table.concat(lines, "\n")
  if vim.bo[bufnr].endofline then
    text = text .. "\n"
  end
  return text
end

local function prepare_ciphertext(path, text, metadata)
  local directory = vim.fn.fnamemodify(path, ":h")
  local temporary = vim.fn.tempname()
  local temporary_in_directory = directory .. "/." .. vim.fn.fnamemodify(path, ":t") .. ".nvim-" .. vim.fn.fnamemodify(temporary, ":t")
  local args = { config.age, "--encrypt" }
  for _, recipient in ipairs(metadata.publicKeys) do
    table.insert(args, "--recipient")
    table.insert(args, recipient)
  end
  if metadata.armor then
    table.insert(args, "--armor")
  end
  table.insert(args, "-o")
  table.insert(args, temporary_in_directory)

  local output, err = run(args, text)
  if not output then
    vim.fn.delete(temporary_in_directory)
    return nil, err
  end

  local mode = vim.loop.fs_stat(path)
  if mode and mode.mode then
    vim.loop.fs_chmod(temporary_in_directory, mode.mode % 512)
  else
    vim.loop.fs_chmod(temporary_in_directory, 384) -- 0600
  end
  return temporary_in_directory, nil
end

local function replace_ciphertext(temporary, path)
  local renamed, rename_err = vim.loop.fs_rename(temporary, path)
  if not renamed then
    vim.fn.delete(temporary)
    return nil, rename_err or "unable to replace ciphertext"
  end
  return true, nil
end

local function atomic_ciphertext(path, text, metadata)
  local temporary, prepare_err = prepare_ciphertext(path, text, metadata)
  if not temporary then
    return nil, prepare_err
  end
  return replace_ciphertext(temporary, path)
end

local function set_secret_options(bufnr)
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].undofile = false
  vim.bo[bufnr].buftype = "acwrite"
  vim.bo[bufnr].bufhidden = "wipe"
  vim.bo[bufnr].modeline = false
  vim.bo[bufnr].modifiable = true
  vim.b[bufnr].chenhun_age_secret = true
  local filename = vim.api.nvim_buf_get_name(bufnr):gsub("%.age$", "")
  -- Keep filetype empty so LSP/formatter/linter auto-attach cannot see the
  -- plaintext, but still load the matching Vim syntax file explicitly.
  vim.bo[bufnr].filetype = ""
  vim.bo[bufnr].syntax = vim.filetype.match({ filename = filename }) or ""
end

local function secret_buffer(bufnr)
  return state[bufnr] ~= nil
end

local function close_confirm(bufnr)
  if not secret_buffer(bufnr) then
    return true
  end
  local answer = vim.fn.confirm("This buffer contains decrypted secrets.\nClose this buffer?", "&Yes\n&No", 2)
  return answer == 1
end

local function close_current_secret()
  local bufnr = vim.api.nvim_get_current_buf()
  if close_confirm(bufnr) then
    if state[bufnr] then
      state[bufnr].close_confirmed = true
    end
    vim.cmd.bdelete({ bang = false })
  end
end

local function mark_read_failure(bufnr)
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].bufhidden = "wipe"
  vim.bo[bufnr].modifiable = false
  vim.bo[bufnr].filetype = "age-error"
  vim.b[bufnr].chenhun_age_error = true
end

function M.info()
  local bufnr = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(bufnr)
  local metadata, err = json_metadata(path)
  if not metadata then
    notify(err, vim.log.levels.ERROR)
    return
  end
  notify(string.format("%s\nRecipients: %d\nArmor: %s", relative_secret(path), #metadata.publicKeys, tostring(metadata.armor)))
end

function M.rekey_current()
  local bufnr = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(bufnr)
  if not secret_buffer(bufnr) then
    notify("当前 buffer 不是受管 AGE 密文", vim.log.levels.ERROR)
    return
  end
  if vim.bo[bufnr].modified then
    notify("当前 buffer 有未保存修改，请先 :w 再重新加密", vim.log.levels.WARN)
    return
  end
  local metadata, err = json_metadata(path)
  if not metadata then
    notify(err, vim.log.levels.ERROR)
    return
  end
  local plaintext, decrypt_err = read_file(path)
  if not plaintext then
    notify("重新加密前解密失败: " .. decrypt_err, vim.log.levels.ERROR)
    return
  end
  local ok, encrypt_err = atomic_ciphertext(path, plaintext, metadata)
  if not ok then
    notify("重新加密失败: " .. encrypt_err, vim.log.levels.ERROR)
    return
  end
  notify("已按 secrets.nix 当前收件人重新加密")
end

local function read_managed_files(directory, result)
  directory = directory or config.root
  result = result or {}
  local handle = vim.fs.dir(directory)
  if not handle then
    return result
  end
  for name, kind in handle do
    local path = directory .. "/" .. name
    if kind == "directory" then
      read_managed_files(path, result)
    elseif kind == "file" and name:match("%.age$") then
      if json_metadata(path) then
        table.insert(result, path)
      end
    end
  end
  return result
end

function M.rekey_all()
  local paths = read_managed_files()
  if #paths == 0 then
    notify("没有找到受管 AGE 密文", vim.log.levels.WARN)
    return
  end
  if vim.fn.confirm(string.format("将重新加密 %d 个密文，继续？", #paths), "&Yes\n&No", 2) ~= 1 then
    return
  end
  local prepared, failed = {}, {}
  for _, path in ipairs(paths) do
    local metadata, metadata_err = json_metadata(path)
    local plaintext, decrypt_err = metadata and read_file(path)
    local temporary, encrypt_err
    if plaintext then
      temporary, encrypt_err = prepare_ciphertext(path, plaintext, metadata)
    end
    if temporary then
      table.insert(prepared, { temporary = temporary, path = path })
    else
      table.insert(failed, vim.fn.fnamemodify(path, ":t") .. ": " .. (metadata_err or decrypt_err or encrypt_err))
    end
  end

  if #failed > 0 then
    for _, item in ipairs(prepared) do
      vim.fn.delete(item.temporary)
    end
    notify(string.format("批量重新加密已取消：预检查失败 %d 个，未替换任何文件\n%s", #failed, table.concat(failed, "\n")), vim.log.levels.ERROR)
    return
  end

  local passed = 0
  for _, item in ipairs(prepared) do
    local ok, replace_err = replace_ciphertext(item.temporary, item.path)
    if ok then
      passed = passed + 1
    else
      table.insert(failed, vim.fn.fnamemodify(item.path, ":t") .. ": " .. replace_err)
    end
  end
  local message = string.format("重新加密完成：成功 %d，失败 %d", passed, #failed)
  if #failed > 0 then
    message = message .. "\n" .. table.concat(failed, "\n")
  end
  notify(message, #failed == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
end

function M.open_picker()
  local paths = read_managed_files()
  local items = {}
  for _, path in ipairs(paths) do
    table.insert(items, { text = relative_secret(path) or vim.fn.fnamemodify(path, ":t"), file = path })
  end
  Snacks.picker.pick({
    title = "AGE Secrets",
    items = items,
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.cmd.edit(vim.fn.fnameescape(item.file))
      end
    end,
  })
end

function M.new_secret(name)
  name = vim.trim(name or "")
  if name == "" or name:sub(1, 1) == "/" or not name:match("%.age$") then
    notify("文件名必须是受管目录下的 .age 文件", vim.log.levels.ERROR)
    return
  end
  local path = config.root .. "/" .. name
  if not relative_secret(path) then
    notify("文件路径必须位于受管目录内，且不能穿越符号链接", vim.log.levels.ERROR)
    return
  end
  if vim.fn.filereadable(path) == 1 then
    notify("文件已存在，不覆盖: " .. name, vim.log.levels.ERROR)
    return
  end
  local metadata, err = json_metadata(path)
  if not metadata then
    notify("请先在 secrets.nix 中声明该文件: " .. (err or name), vim.log.levels.ERROR)
    return
  end
  vim.cmd.enew()
  local bufnr = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_name(bufnr, path)
  state[bufnr] = { path = path, new = true }
  set_secret_options(bufnr)
  vim.bo[bufnr].modified = true
  notify("新建 AGE 密文 buffer：:w 后加密写入 " .. name)
end

local function read_cmd(args)
  local bufnr = args.buf
  local path = args.file
  if not managed_path(path) then
    notify("拒绝接管非受管或符号链接 AGE 文件", vim.log.levels.ERROR)
    mark_read_failure(bufnr)
    return
  end
  local metadata, metadata_err = json_metadata(path)
  if not metadata then
    notify(metadata_err, vim.log.levels.ERROR)
    mark_read_failure(bufnr)
    return
  end
  local plaintext, decrypt_err = read_file(path)
  if not plaintext then
    notify("解密失败: " .. decrypt_err, vim.log.levels.ERROR)
    mark_read_failure(bufnr)
    return
  end
  local has_eol = plaintext:sub(-1) == "\n"
  local lines = vim.split(plaintext, "\n", { plain = true, trimempty = false })
  if has_eol then
    table.remove(lines)
  end
  if #lines == 0 then
    lines = { "" }
  end
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  vim.bo[bufnr].endofline = has_eol
  state[bufnr] = { path = path, metadata = metadata }
  set_secret_options(bufnr)
  vim.bo[bufnr].modified = false
end

local function write_cmd(args)
  local bufnr = args.buf
  local path = vim.api.nvim_buf_get_name(bufnr)
  if not secret_buffer(bufnr) then
    vim.api.nvim_buf_call(bufnr, function()
      vim.cmd("noautocmd write")
    end)
    return
  end
  local metadata, metadata_err = json_metadata(path)
  if not metadata then
    notify(metadata_err, vim.log.levels.ERROR)
    return
  end
  local ok, encrypt_err = atomic_ciphertext(path, buffer_text(bufnr), metadata)
  if not ok then
    notify("加密写回失败: " .. encrypt_err, vim.log.levels.ERROR)
    return
  end
  vim.bo[bufnr].modified = false
  notify("已加密写回 " .. vim.fn.fnamemodify(path, ":t"))
end

function M.setup(opts)
  config = vim.tbl_deep_extend("force", config, opts or {})

  local group = vim.api.nvim_create_augroup("chenhun_age", { clear = true })
  vim.api.nvim_create_autocmd("BufReadCmd", {
    group = group,
    pattern = { config.root .. "/*.age", config.root .. "/**/*.age" },
    callback = read_cmd,
  })
  vim.api.nvim_create_autocmd("BufWriteCmd", {
    group = group,
    pattern = { config.root .. "/*.age", config.root .. "/**/*.age" },
    callback = write_cmd,
  })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(args)
      if vim.b[args.buf].chenhun_age_secret then
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client then
          vim.lsp.buf_detach_client(args.buf, client.id)
        end
      end
    end,
  })
  vim.api.nvim_create_autocmd("QuitPre", {
    group = group,
    callback = function(args)
      local secret = state[args.buf]
      if not secret or secret.close_confirmed or secret.prompting then
        return
      end
      -- QuitPre runs for :q, :wq and :qall. Raising an error aborts normal
      -- close commands. The force-quit path (:qa!) is not reliably
      -- distinguishable or cancellable from this event.
      if not close_confirm(args.buf) then
        error("AGE secret close cancelled")
      end
      secret.close_confirmed = true
    end,
  })
  vim.api.nvim_create_autocmd("BufDelete", {
    group = group,
    callback = function(args)
      -- :bdelete is not cancellable from a BufDelete event; only the
      -- dedicated :AgeClose command can guarantee confirmation for it.
      state[args.buf] = nil
    end,
  })
  vim.api.nvim_create_user_command("AgeInfo", M.info, {})
  vim.api.nvim_create_user_command("AgeNew", function(args) M.new_secret(args.args) end, { nargs = 1 })
  vim.api.nvim_create_user_command("AgeRekey", M.rekey_current, {})
  vim.api.nvim_create_user_command("AgeRekeyAll", M.rekey_all, {})
  vim.api.nvim_create_user_command("AgeClose", function()
    close_current_secret()
  end, {})
end

return M
