-- lua/plugins/obsidian.lua
--
-- Neovim-first Obsidian vault integration (leader = "o" for Obsidian stuff)

return {
  {
    "epwalsh/obsidian.nvim",
    version = "*",
    lazy = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "hrsh7th/nvim-cmp",
    },

    opts = {
      ui = {
        enable = false,
      },
      workspaces = {
        { name = "vault", path = "~/obsidian" },
      },

      -- New notes (ObsidianNew, link-follow creation, etc.) start at the vault/repo root,
      -- not the current note's folder. Type "aws/SSL Setup" to put one in a folder.
      new_notes_location = "notes_subdir",

      -- Daily notes
      daily_notes = {
        folder = "daily",
        date_format = "%Y-%m-%d",
        alias_format = "%B %-d, %Y",
      },

      -- Name new notes after their title ("SSL Setup.md") instead of a random ID
      note_id_func = function(title)
        if title ~= nil and title ~= "" then
          return title
        end
        return require("obsidian.util").zettel_id()
      end,

      -- Use Obsidian-style [[wikilinks]]
      preferred_link_style = "wiki",

      -- If you use nvim-cmp, this enables completion for [[links]]
      completion = {
        nvim_cmp = true,
        min_chars = 2,
      },
      picker = {
        name = "telescope.nvim",
      },

      -- Turn wiki links into nice URLs when needed
      follow_url_func = function(url)
        vim.ui.open(url)
      end,

      -- Optional: keep frontmatter minimal and predictable
      -- (You can delete this whole block if you don't want frontmatter at all.)
      note_frontmatter_func = function(note)
        -- Only add frontmatter if you set tags or aliases later
        if (note.tags and #note.tags > 0) or (note.aliases and #note.aliases > 0) then
          return {
            aliases = note.aliases,
            tags = note.tags,
          }
        end
        return nil
      end,
    },

    config = function(_, opts)
      require("obsidian").setup(opts)

      -- Keymaps: <leader>o... is "Obsidian stuff"
      local map = function(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { desc = desc, silent = true })
      end

      map("<leader>od", "<cmd>ObsidianToday<CR>", "Obsidian: Today")
      map("<leader>oy", "<cmd>ObsidianYesterday<CR>", "Obsidian: Yesterday")
      map("<leader>ot", "<cmd>ObsidianTomorrow<CR>", "Obsidian: Tomorrow")

      -- New note: paths are relative to the vault/repo root, and so is <Tab> completion
      local vault = vim.fs.normalize(opts.workspaces[1].path)
      _G.obsidian_vault_complete = function(arglead)
        return vim.tbl_map(function(p)
          return p:sub(#vault + 2)
        end, vim.fn.getcompletion(vault .. "/" .. arglead, "file"))
      end

      map("<leader>on", function()
        local input = vim.trim(vim.fn.input({
          prompt = "Note title or path: ",
          completion = "customlist,v:lua.obsidian_vault_complete",
        }))
        if input == "" then
          return
        end
        -- A full path inside the vault (/Users/.../obsidian/aws/Note) becomes aws/Note
        input = vim.fs.normalize(input)
        if vim.startswith(input, vault .. "/") then
          input = input:sub(#vault + 2)
        end
        vim.cmd({ cmd = "ObsidianNew", args = { input } })
      end, "Obsidian: New note")
      map("<leader>oq", "<cmd>ObsidianQuickSwitch<CR>", "Obsidian: Quick switch")

      map("<leader>ob", "<cmd>ObsidianBacklinks<CR>", "Obsidian: Backlinks")
      map("<leader>ol", "<cmd>ObsidianLinks<CR>", "Obsidian: Outgoing links")

      map("<leader>oo", "<cmd>ObsidianOpen<CR>", "Obsidian: Open in app")
      map("<leader>os", "<cmd>ObsidianSearch<CR>", "Obsidian: Search vault")
    end,
  },
}
