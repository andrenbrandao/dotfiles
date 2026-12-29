-- "gc" to comment visual regions/lines
return {
  "numToStr/Comment.nvim",
  config = function()
    require("Comment").setup({
      mappings = {
        basic = false,
        extra = false,
      },
    })

    -- Fix Comment.nvim on Neovim 0.12+/0.13 where vim.treesitter.get_parser
    -- returns (nil, err) instead of throwing when no parser is available.
    local ft = require("Comment.ft")
    ft.calculate = function(ctx)
      local ok, parser = pcall(vim.treesitter.get_parser, vim.api.nvim_get_current_buf())
      if not ok or not parser then
        return ft.get(vim.bo.filetype, ctx.ctype)
      end

      local lang = ft.contains(parser, {
        ctx.range.srow - 1,
        ctx.range.scol,
        ctx.range.erow - 1,
        ctx.range.ecol,
      }):lang()

      return ft.get(lang, ctx.ctype) or ft.get(vim.bo.filetype, ctx.ctype)
    end

    local api = require("Comment.api")

    -- Toggle current line (linewise) using C-/
    vim.keymap.set("n", "<C-_>", api.toggle.linewise.current)

    local esc = vim.api.nvim_replace_termcodes("<ESC>", true, false, true)

    -- Toggle selection (linewise) using C-/
    vim.keymap.set("x", "<C-_>", function()
      vim.api.nvim_feedkeys(esc, "nx", false)
      api.toggle.linewise(vim.fn.visualmode())
    end)
  end,
}
