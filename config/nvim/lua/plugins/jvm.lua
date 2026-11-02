-- Java + Kotlin on top of LazyVim's lang.java / lang.kotlin extras, plus the
-- dap.core, test.core and editor.overseer extras (enabled in lazyvim.json).
--
--   Java:   jdtls (nvim-jdtls) + java-debug-adapter, tests via neotest-java
--   Kotlin: JetBrains' kotlin-lsp, kotlin-debug-adapter, tests via neotest-kotlin
--   Logs:   overseer for Gradle/Maven tasks, log-highlight for *.log files
--
-- One-time after install: run `:NeotestJava setup` (downloads the JUnit console jar).

---Directory of the nearest Gradle wrapper or Maven pom, if any.
local function build_root(dir)
  return vim.fs.root(dir or 0, { "gradlew", "pom.xml", "build.gradle.kts", "build.gradle" })
end

return {
  -- Tools the extras don't install on their own.
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "kotlin-lsp",
        "kotlin-debug-adapter",
        "java-debug-adapter",
      },
    },
  },

  -- Kotlin: replace the unmaintained fwcd server with JetBrains' kotlin-lsp.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        kotlin_language_server = { enabled = false },
        kotlin_lsp = {},
      },
    },
  },

  -- Java: drop jdtls's own <leader>t* test maps (they shadow neotest's in
  -- Java buffers). Debugging (hot code replace, main-class launch configs) stays.
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      test = false,
      settings = {
        java = {
          configuration = { updateBuildConfiguration = "interactive" },
          eclipse = { downloadSources = true },
          maven = { downloadSources = true },
          references = { includeDecompiledSources = true },
          signatureHelp = { enabled = true },
          contentProvider = { preferred = "fernflower" }, -- decompile library classes
          sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
        },
      },
    },
  },

  -- Tests: neotest adapters. <leader>tr nearest, <leader>tt file, <leader>td debug nearest.
  {
    "nvim-neotest/neotest",
    dependencies = {
      { "rcasia/neotest-java", dependencies = { "mfussenegger/nvim-jdtls" } },
      "codymikol/neotest-kotlin",
    },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      table.insert(opts.adapters, require("neotest-java")({}))
      table.insert(opts.adapters, require("neotest-kotlin"))
    end,
  },

  -- Debugging: Java configs come from jdtls (main classes found automatically).
  -- Add attach configs for a JVM started with JDWP on :5005, e.g.
  --   ./gradlew bootRun --debug-jvm        ./gradlew test --debug-jvm
  --   mvn spring-boot:run -Dspring-boot.run.jvmArguments="-agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address=5005"
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      dap.configurations.java = dap.configurations.java or {}
      table.insert(dap.configurations.java, {
        type = "java",
        request = "attach",
        name = "Attach to localhost:5005",
        hostName = "127.0.0.1",
        port = 5005,
      })
    end,
  },

  -- Logs / running the app: build tasks in overseer (<leader>oo to run, <leader>ow
  -- for the task list and live output).
  {
    "stevearc/overseer.nvim",
    opts = function()
      local jdwp = "-agentlib:jdwp=transport=dt_socket,server=y,suspend=y,address=5005"
      local tasks = {
        gradle = {
          { "build", { "build" } },
          { "test", { "test" } },
          { "run", { "run" } },
          { "bootRun", { "bootRun" } },
          { "bootRun (debug :5005)", { "bootRun", "--debug-jvm" } },
          { "test (debug :5005)", { "test", "--debug-jvm" } },
        },
        maven = {
          { "package", { "package" } },
          { "test", { "test" } },
          { "spring-boot:run", { "spring-boot:run" } },
          { "spring-boot:run (debug :5005)", { "spring-boot:run", "-Dspring-boot.run.jvmArguments=" .. jdwp } },
          { "test (debug :5005)", { "test", "-Dmaven.surefire.debug" } },
        },
      }
      require("overseer").register_template({
        name = "jvm build tasks",
        generator = function(search)
          local root = build_root(search.dir)
          if not root then
            return {}
          end
          local tool, cmd
          if vim.uv.fs_stat(root .. "/gradlew") then
            tool, cmd = "gradle", root .. "/gradlew"
          elseif vim.uv.fs_stat(root .. "/pom.xml") then
            tool = "maven"
            cmd = vim.uv.fs_stat(root .. "/mvnw") and root .. "/mvnw" or "mvn"
          else
            tool, cmd = "gradle", "gradle"
          end
          return vim.tbl_map(function(t)
            return {
              name = tool .. ": " .. t[1],
              builder = function()
                return { cmd = vim.list_extend({ cmd }, t[2]), cwd = root }
              end,
            }
          end, tasks[tool])
        end,
      })
    end,
  },

  -- Highlight levels, timestamps, stack traces etc. in *.log files.
  {
    "fei6409/log-highlight.nvim",
    event = { "BufReadPre *.log", "BufNewFile *.log" },
    opts = {},
  },
}
