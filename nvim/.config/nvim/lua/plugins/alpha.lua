return {
  'goolord/alpha-nvim',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },

  config = function()
    local alpha = require 'alpha'
    local dashboard = require 'alpha.themes.startify'

    dashboard.section.header.val = {
      [[                                                    ]],
      [[ ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ]],
      [[ ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ]],
      [[ ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ]],
      [[ ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ]],
      [[ ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ]],
      [[ ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ]],
      [[                                                    ]],
    }
    -- Get the current OS username (works on Linux, macOS, and Windows)
    local username = os.getenv("USER") or os.getenv("USERNAME") or "Developer"

    -- Create the custom greeting label section
    local greeting = {
      type = "text",
      val = "Hello, " .. username .. " 󰻀",
      opts = {
        position = "left", -- Matches startify's left alignment (change to "center" if preferred)
        hl = "AlphaHeaderLabel",
      },
    }

    -- Insert the greeting right after the header in Startify's layout
    table.insert(dashboard.config.layout, 3, greeting)

    -- Apply header and button highlights
    dashboard.section.header.opts = dashboard.section.header.opts or {}
    dashboard.section.header.opts.hl = "AlphaHeader"

    -- Assign the custom highlight groups
    dashboard.section.header.opts.hl = "AlphaHeader"

    -- Apply highlights to Startify's generated button items
    for _, item in ipairs(dashboard.section.top_buttons.val) do
      item.opts.hl = "AlphaButtons"
      item.opts.hl_shortcut = "AlphaShortcut"
    end

    for _, item in ipairs(dashboard.section.bottom_buttons.val) do
      item.opts.hl = "AlphaButtons"
      item.opts.hl_shortcut = "AlphaShortcut"
    end

    alpha.setup(dashboard.opts)
  end,
}
