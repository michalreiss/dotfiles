return {
  "rest-nvim/rest.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
  },
  ft = { "http" },
  config = function()
    vim.g.rest_nvim = {
      request = {
        skip_ssl_verification = false,
      },
      response = {
        hooks = {
          format = true,
          decode_url = true,
        },
      },
    }

    local parser_path = vim.fn.stdpath("data")
      .. "/lazy-rocks/rest.nvim/lib/lua/5.1/parser/http.so"
    if vim.fn.filereadable(parser_path) == 1 then
      pcall(vim.treesitter.language.add, "http", { path = parser_path })
    end

    local setup_http_buffer = function(buf)
      pcall(vim.treesitter.start, buf, "http")
      vim.keymap.set("n", "<leader>rr", "<cmd>Rest run<cr>", {
        buffer = buf,
        desc = "Run HTTP request",
      })
      vim.keymap.set("n", "<leader>rl", "<cmd>Rest last<cr>", {
        buffer = buf,
        desc = "Run last HTTP request",
      })
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "http",
      callback = function(args)
        setup_http_buffer(args.buf)
      end,
    })

    if vim.bo.filetype == "http" then
      setup_http_buffer(vim.api.nvim_get_current_buf())
    end
  end,
}
