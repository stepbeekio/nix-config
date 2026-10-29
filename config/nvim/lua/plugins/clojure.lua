-- The LazyVim Clojure extra doesn't configure an LSP server, so enable
-- clojure-lsp here (formatting, diagnostics, go-to-definition, rename...).
return {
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
}
