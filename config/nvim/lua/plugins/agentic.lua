-- Chat sidebar for ACP agents (Claude Code via claude-agent-acp).
-- Requires the `claude-agent-acp` binary on PATH.
return {
  {
    "carlos-algms/agentic.nvim",
    ---@type agentic.PartialUserConfig
    opts = {
      provider = "claude-agent-acp",
      acp_providers = {
        ["claude-agent-acp"] = {
          env = {
            CLAUDE_CODE_ENTRYPOINT = "agentic-nvim",
            -- Use the native installer's claude rather than the nixpkgs one the
            -- adapter is wrapped with: nixpkgs forces CLAUDE_CODE_CERT_STORE=system,
            -- which fails TLS verification here (UNABLE_TO_GET_ISSUER_CERT_LOCALLY).
            CLAUDE_CODE_EXECUTABLE = vim.fn.expand("~/.local/bin/claude"),
          },
        },
      },
    },
    keys = {
      {
        "<C-\\>",
        function() require("agentic").toggle() end,
        mode = { "n", "v", "i" },
        desc = "Toggle Agentic Chat",
      },
      {
        "<leader>aa",
        function() require("agentic").toggle() end,
        mode = { "n", "v" },
        desc = "Toggle Agentic Chat",
      },
      {
        "<C-'>",
        function() require("agentic").add_selection_or_file_to_context() end,
        mode = { "n", "v" },
        desc = "Add file or selection to Agentic context",
      },
      {
        "<C-,>",
        function() require("agentic").new_session() end,
        mode = { "n", "v", "i" },
        desc = "New Agentic Session",
      },
      {
        "<leader>ar",
        function() require("agentic").restore_session() end,
        desc = "Agentic Restore session",
      },
      {
        "<leader>ad",
        function() require("agentic").add_current_line_diagnostics() end,
        desc = "Add line diagnostic to Agentic",
      },
      {
        "<leader>aD",
        function() require("agentic").add_buffer_diagnostics() end,
        desc = "Add buffer diagnostics to Agentic",
      },
    },
  },
}
