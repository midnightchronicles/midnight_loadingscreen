Config = {}

--[[
    LAYOUT DESIGN — changes the whole layout and look of the loadscreen.
    Every design uses the same music, staff, rules, updates and Config.Theme below.

    'default'    Floating panels: stats top, staff left, music right, progress bottom
    'sidebar'    One solid full-height column on the left, scenery on the right
    'cinematic'  Letterbox bars: stats + music in the top bar, title + progress in the bottom bar
    'focus'      Giant centred server name, small staff + music cards in the bottom corners
    'dispatch'   Police MDT terminal: monospace, square edges, segmented progress bar
]]
Config.Design = 'default'

--[[
    THEME COLOURS — one palette that works on every design.
    Use hex (#e8a838) for solid colours.
    Use rgba(...) strings where noted.
    *_rgb values are optional: they are worked out automatically from the matching hex colour.

    Per-design tweaks: add a table under `designs` keyed by design name.
    Only the keys you list are changed, everything else falls back to the base theme.

    Default palette: "Sodium Streetlight" — warm amber accent on asphalt night.
]]

Config.Theme = {
    -- Main accent — progress bar, active tabs, primary controls
    accent = '#e8a838',

    -- Full-page background behind the slideshow (also tints overlays and letterbox bars)
    background = '#0e0c0a',

    -- Panel surfaces (stats bar, staff panel, music player, sidebar column)
    glass_bg = 'rgba(20, 17, 13, 0.86)',
    glass_border = 'rgba(255, 255, 255, 0.08)',
    glass_highlight = 'rgba(255, 255, 255, 0.05)',

    -- Text
    text_primary = '#f2eee8',
    text_secondary = 'rgba(242, 238, 232, 0.78)',

    -- Top stats bar (solid surface; start/mid/end can match for a flat bar)
    stats_gradient_start = 'rgba(20, 17, 13, 0.92)',
    stats_gradient_mid = 'rgba(20, 17, 13, 0.92)',
    stats_gradient_end = 'rgba(20, 17, 13, 0.92)',

    -- Stat colours (top HUD)
    police = '#6ba8f7',
    ems = '#f48fb1',
    mechanic = '#ffca68',
    staff_stat = '#8fd694',
    connecting = '#4dd0e1',

    -- Side panel tabs
    tab_inactive_bg = 'rgba(255, 255, 255, 0.04)',
    tab_inactive_text = 'rgba(242, 238, 232, 0.55)',
    tab_active_bg = 'rgba(232, 168, 56, 0.1)',
    tab_active_text = 'rgba(242, 238, 232, 0.92)',
    tab_active_border = 'rgba(232, 168, 56, 0.22)',

    -- Side panel list items (staff rows, rules, updates)
    list_item_bg = 'rgba(255, 255, 255, 0.03)',
    list_item_border = 'rgba(255, 255, 255, 0.08)',
    list_item_hover_bg = 'rgba(255, 255, 255, 0.05)',

    -- Owner highlight card (neutral lift — role badge carries hierarchy)
    owner_card_bg = 'rgba(255, 255, 255, 0.04)',
    owner_card_border = 'rgba(255, 255, 255, 0.1)',

    -- Optional per-design overrides (examples, uncomment to use)
    designs = {
        -- dispatch = {
        --     accent = '#7fd18b',
        --     tab_active_bg = 'rgba(127, 209, 139, 0.12)',
        --     tab_active_border = 'rgba(127, 209, 139, 0.3)',
        -- },
        -- cinematic = {
        --     background = '#000000',
        -- },
    },
}
