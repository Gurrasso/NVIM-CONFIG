return {
  "nvim-treesitter/nvim-treesitter",
	prefer_git = false,
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    -- import nvim-treesitter plugin
    local treesitter = require("nvim-treesitter.configs")

    -- configure treesitter
    treesitter.setup({ -- enable syntax highlighting
      highlight = {
        enable = true,
      },
      -- enable indentation
      indent = { enable = true },

      -- ensure these language parsers are installed
      ensure_installed = {
        "odin",
        "glsl",
        "json",
        "javascript",
        "html",
        "css",
        "bash",
        "lua",
        "vim",
        "dockerfile",
        "gitignore",
        "c",
      },
      incremental_selection = {
        enable = true,
        keymaps = {
          init_selection = "<C-space>",
          node_incremental = "<C-space>",
          scope_incremental = false,
          node_decremental = "<bs>",
        },
      },
    })

    -- Neovim 0.13 passes capture node lists (TSNode[]) to query directives,
    -- while nvim-treesitter master's custom directives expect a single TSNode.
    -- Unwrap the node so directives like #downcase! (used by bash heredocs) work.
    if vim.fn.has("nvim-0.11") == 1 then
      local add_directive = vim.treesitter.query.add_directive
      local opts = { force = true }

      local function first_node(node)
        return type(node) == "table" and node[1] or node
      end

      local html_script_type_languages = {
        ["importmap"] = "json",
        ["module"] = "javascript",
        ["application/ecmascript"] = "javascript",
        ["text/ecmascript"] = "javascript",
      }
      local aliases = {
        ex = "elixir",
        pl = "perl",
        sh = "bash",
        uxn = "uxntal",
        ts = "typescript",
      }

      add_directive("downcase!", function(match, _, bufnr, pred, metadata)
        local id = pred[2]
        local node = first_node(match[id])
        if not node then
          return
        end
        local text = vim.treesitter.get_node_text(node, bufnr, { metadata = metadata[id] }) or ""
        metadata[id] = metadata[id] or {}
        metadata[id].text = string.lower(text)
      end, opts)

      add_directive("set-lang-from-info-string!", function(match, _, bufnr, pred, metadata)
        local id = pred[2]
        local node = first_node(match[id])
        if not node then
          return
        end
        local alias = vim.treesitter.get_node_text(node, bufnr):lower()
        local ft = vim.filetype.match({ filename = "a." .. alias })
        metadata["injection.language"] = ft or aliases[alias] or alias
      end, opts)

      add_directive("set-lang-from-mimetype!", function(match, _, bufnr, pred, metadata)
        local id = pred[2]
        local node = first_node(match[id])
        if not node then
          return
        end
        local value = vim.treesitter.get_node_text(node, bufnr)
        if html_script_type_languages[value] then
          metadata["injection.language"] = html_script_type_languages[value]
        else
          local parts = vim.split(value, "/", {})
          metadata["injection.language"] = parts[#parts]
        end
      end, opts)
    end
  end,
}
