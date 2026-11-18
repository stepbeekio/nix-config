-- On save of a .clj/.cljc file (while connected to an nREPL), evaluate the file
-- with Conjure and then run the tests for that namespace: `foo.bar-test` when
-- saving `foo.bar`, or the namespace itself when saving `foo.bar-test`.
-- Runs them with Kaocha if it's on the REPL classpath, else clojure.test.
-- Toggle with <localleader>tw or :ClojureAutoTestToggle (on by default).
local function setup_autotest()
  vim.g.clojure_autotest = vim.g.clojure_autotest ~= false

  local function connected()
    local ok, state = pcall(require, "conjure.client.clojure.nrepl.state")
    return ok and state.get("conn") ~= nil
  end

  local function toggle()
    vim.g.clojure_autotest = not vim.g.clojure_autotest
    vim.notify("Clojure eval + test on save: " .. (vim.g.clojure_autotest and "ON" or "OFF"))
  end

  local group = vim.api.nvim_create_augroup("clojure_autotest", { clear = true })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "clojure",
    callback = function(ev)
      vim.keymap.set("n", "<localleader>tw", toggle, { buffer = ev.buf, desc = "Toggle eval + test on save" })
      vim.api.nvim_buf_create_user_command(ev.buf, "ClojureAutoTestToggle", toggle, {})
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = { "*.clj", "*.cljc" },
    callback = function()
      if not vim.g.clojure_autotest or not connected() then
        return
      end

      local ns = require("conjure.extract").context()
      if not ns then
        return
      end
      local test_ns = ns:match("%-test$") and ns or (ns .. "-test")

      -- Both evals go through the same nREPL session, so they run in order:
      -- the file is (re)loaded before its tests run. The test namespace is
      -- only required (not reloaded) when it isn't the file being saved.
      -- Uses Kaocha when it's on the classpath, otherwise clojure.test.
      vim.cmd("ConjureEvalFile")
      require("conjure.eval").command(string.format(
        [[(let [t '%s]
            (if (try (require t) true (catch java.io.FileNotFoundException _ false))
              (if-let [kaocha (try (requiring-resolve 'kaocha.repl/run)
                                   (catch java.io.FileNotFoundException _ nil))]
                (kaocha t {:kaocha/color? false})
                ((requiring-resolve 'clojure.test/run-tests) t))
              (str "no test namespace " t)))]],
        test_ns
      ))
    end,
  })
end

return {
  -- The LazyVim Clojure extra doesn't configure an LSP server, so enable
  -- clojure-lsp here (formatting, diagnostics, go-to-definition, rename...).
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clojure_lsp = {
          mason = false, -- use the Homebrew-installed clojure-lsp on PATH
          -- SDKMAN only sets up Java in interactive zsh, so point clojure-lsp's
          -- classpath lookup (`clojure -Spath`) at the SDKMAN JDK explicitly.
          cmd_env = { JAVA_HOME = vim.env.HOME .. "/.sdkman/candidates/java/current" },
        },
      },
    },
  },
  {
    "Olical/conjure",
    init = setup_autotest,
  },
}
