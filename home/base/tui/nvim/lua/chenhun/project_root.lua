-- ============================================================
-- Project Root Detection
--
-- Priority:
--   1. Git root
--   2. LSP workspace root
--   3. Project marker files
--   4. Neovim cwd (fallback)
--
-- Usage:
--   local root = get_project_root()
--   Snacks.picker.files({ cwd = root })
--
-- Optional:
--   local root, method = get_project_root()
--   -- method: "git" | "lsp" | "markers" | "cwd"
-- ============================================================

local PROJECT_MARKERS = {
  -- Nix
  "flake.nix",
  "shell.nix",

  -- JavaScript / TypeScript
  "package.json",
  "pnpm-workspace.yaml",
  "yarn.lock",
  "bun.lock",
  "bun.lockb",

  -- Python
  "pyproject.toml",
  "uv.lock",
  "poetry.lock",
  "Pipfile",
  "setup.py",
  "requirements.txt",

  -- Rust / Go
  "Cargo.toml",
  "go.mod",
  "go.work",

  -- C / C++
  "CMakeLists.txt",
  "Makefile",

  -- Other languages
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "Gemfile",
  "composer.json",
  "mix.exs",
  "pubspec.yaml",

  -- Generic
  ".project",
}

local function get_project_root(opts)
  opts = opts or {}

  local uv = vim.uv or vim.loop

  -- ----------------------------------------------------------
  -- 1. Path utilities
  -- ----------------------------------------------------------

  -- Convert a path to an absolute, normalized path.
  -- Resolve symlinks when possible.
  local function normalize(path)
    if type(path) ~= "string" or path == "" then
      return nil
    end

    local absolute = vim.fn.fnamemodify(path, ":p")
    absolute = vim.fs.normalize(absolute)

    local realpath = uv.fs_realpath(absolute)

    return vim.fs.normalize(realpath or absolute)
  end

  -- Check whether `path` is inside `root`.
  local function is_inside(path, root)
    if not path or not root then
      return false
    end

    if path == root then
      return true
    end

    local sep = package.config:sub(1, 1)

    if root:sub(-1) ~= sep then
      root = root .. sep
    end

    return path:sub(1, #root) == root
  end

  -- ----------------------------------------------------------
  -- 2. Determine the search starting point
  -- ----------------------------------------------------------

  local bufnr = opts.bufnr

  if bufnr == nil or bufnr == 0 then
    bufnr = vim.api.nvim_get_current_buf()
  end

  if not vim.api.nvim_buf_is_valid(bufnr) then
    bufnr = vim.api.nvim_get_current_buf()
  end

  local source_path = opts.path

  if not source_path then
    source_path = vim.api.nvim_buf_get_name(bufnr)
  end

  -- Empty buffer or special buffer:
  -- use the current working directory.
  if type(source_path) ~= "string"
    or source_path == ""
    or source_path:find("://", 1, true)
  then
    source_path = vim.fn.getcwd()
  end

  source_path = normalize(source_path)

  if not source_path then
    return normalize(vim.fn.getcwd()), "cwd"
  end

  -- If source_path is a file, search from its parent directory.
  -- If it is a directory, search from itself.
  local stat = uv.fs_stat(source_path)

  local start_dir

  if stat and stat.type == "directory" then
    start_dir = source_path
  else
    start_dir = normalize(vim.fs.dirname(source_path))
  end

  start_dir = start_dir or normalize(vim.fn.getcwd())

  -- ----------------------------------------------------------
  -- 3. Git root detection
  -- ----------------------------------------------------------

  local function resolve_git_root()
    -- vim.fs.root searches upward for the specified marker.
    -- It supports both:
    --   .git directory
    --   .git file (Git worktrees / submodules)
    return vim.fs.root(start_dir, ".git")
  end

  -- ----------------------------------------------------------
  -- 4. LSP root detection
  -- ----------------------------------------------------------

  local function resolve_lsp_root()
    if not vim.lsp or not vim.lsp.get_clients then
      return nil
    end

    local ok, clients = pcall(vim.lsp.get_clients, {
      bufnr = bufnr,
    })

    if not ok or type(clients) ~= "table" then
      return nil
    end

    local candidates = {}

    local function add_candidate(path)
      if type(path) ~= "string" or path == "" then
        return
      end

      local root = normalize(path)

      -- Only accept an LSP root that actually contains
      -- the current buffer's path.
      if root and is_inside(source_path, root) then
        candidates[root] = true
      end
    end

    for _, client in ipairs(clients) do
      -- Traditional single-root LSP.
      if client.config then
        add_candidate(client.config.root_dir)
      end

      -- Some clients expose root_dir directly.
      add_candidate(client.root_dir)

      -- Multi-root workspace support.
      for _, folder in ipairs(client.workspace_folders or {}) do
        if folder.uri then
          local uri_ok, path = pcall(vim.uri_to_fname, folder.uri)

          if uri_ok then
            add_candidate(path)
          end
        end
      end
    end

    -- If multiple LSP roots contain the file,
    -- choose the deepest (most specific) root.
    local roots = {}

    for root in pairs(candidates) do
      table.insert(roots, root)
    end

    table.sort(roots, function(a, b)
      return #a > #b
    end)

    return roots[1]
  end

  -- ----------------------------------------------------------
  -- 5. Project marker detection
  -- ----------------------------------------------------------

  local function resolve_marker_root()
    local markers = opts.markers or PROJECT_MARKERS

    return vim.fs.root(start_dir, markers)
  end

  -- ----------------------------------------------------------
  -- 6. Strategy selection
  -- ----------------------------------------------------------

  local resolvers = {
    git = resolve_git_root,
    lsp = resolve_lsp_root,
    markers = resolve_marker_root,
  }

  -- Customize the detection priority if needed.
  local order = opts.order or {
    "git",
    "lsp",
    "markers",
  }

  for _, strategy in ipairs(order) do
    local resolver = resolvers[strategy]

    if resolver then
      local ok, root = pcall(resolver)

      if ok and root then
        root = normalize(root)

        if root then
          return root, strategy
        end
      end
    end
  end

  -- ----------------------------------------------------------
  -- 7. Fallback
  -- ----------------------------------------------------------

  -- Default: Neovim's current working directory.
  -- Can be overridden with opts.fallback.
  local fallback = normalize(opts.fallback or vim.fn.getcwd())

  return fallback or start_dir, opts.fallback and "fallback" or "cwd"
end

local M = {
  get_project_root = get_project_root,
}

return M
