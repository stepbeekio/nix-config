-- Chat sidebar for ACP agents (Claude Code via claude-agent-acp).
-- Requires the `claude-agent-acp` binary on PATH.
return {
  {
    "carlos-algms/agentic.nvim",
    ---@type agentic.PartialUserConfig
    opts = {
      provider = "claude-agent-acp",
    },
    keys = {
      {
        "<C-\\>",
        function() require("agentic").toggle() end,
        mode = { "n", "v", "i" },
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
