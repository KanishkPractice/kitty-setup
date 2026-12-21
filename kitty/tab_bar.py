#!/usr/bin/env python3
"""
Custom Kitty tab bar drawing script: Floating Rounded Pills
Provides elegant, floating isolated capsule tabs with:
- True rounded pill ends ( and )
- Smart process & file/directory detection with Nerd Font icons
- Multi-window split count badges (󰖲)
- Zoom/stack layout indicator (󰖯)
- Bell & activity notifications ( / ●)
- High contrast, glitch-free rendering
"""

import os
from kitty.fast_data_types import Screen, get_boss
from kitty.tab_bar import DrawData, TabBarData, ExtraData, as_rgb

ICON_MAP = {
    # Shells (idle in directory)
    'zsh': '󰉋',
    'bash': '󰉋',
    'fish': '󰉋',
    'sh': '󰉋',
    # AI & Agents
    'agy': '󰚩',
    'antigravity': '󰚩',
    'claude': '󰚩',
    # Editors
    'nvim': '',
    'vim': '',
    'helix': '󰈺',
    'hx': '󰈺',
    'nano': '',
    'emacs': '',
    'code': '󰨞',
    # Git & Version Control
    'git': '󰊢',
    'lazygit': '󰊢',
    'gh': '',
    # File Managers & Multiplexers
    'yazi': '󰇥',
    'tmux': '',
    # System & Monitoring
    'btop': '󰄯',
    'htop': '󰄯',
    'top': '󰄯',
    'fastfetch': '󰄛',
    'cmatrix': '󰘨',
    # Languages & Runtimes
    'python': '',
    'python3': '',
    'ipython': '',
    'node': '󰎙',
    'npm': '󰎙',
    'pnpm': '󰎙',
    'yarn': '󰎙',
    'bun': '󰎙',
    'cargo': '󱘗',
    'rustc': '󱘗',
    'go': '󰟓',
    'ruby': '',
    'lua': '',
    # Tools & Network
    'docker': '󰡨',
    'docker-compose': '󰡨',
    'ssh': '󰣀',
    'fzf': '',
    'man': '󰈙',
    'less': '󰈙',
}

HOME = os.path.expanduser('~')
SHELLS = ('zsh', 'bash', 'fish', 'sh', 'dash', 'ksh', 'nu', 'elvish')
EDITORS = ('nvim', 'vim', 'helix', 'hx')


def get_app_name(exe_lower: str, cmd_name: str) -> str:
    """Prefer the real foreground process; fall back to the title token."""
    if exe_lower in ICON_MAP:
        return exe_lower
    if cmd_name in ICON_MAP:
        return cmd_name
    return exe_lower or cmd_name


def get_file_label(raw_title: str) -> str:
    cleaned = raw_title.replace(' - NVIM', '').replace(' [No Name]', '').strip()
    if not cleaned:
        return ''
    first = os.path.basename(cleaned.split()[0])
    if first.lower() in EDITORS or first.startswith('-'):
        return ''
    return first


def get_tab_title(tab: TabBarData) -> str:
    boss = get_boss()
    tab_obj = boss.tab_for_id(tab.tab_id) if boss else None

    cwd = ''
    exe = ''
    if tab_obj:
        try:
            cwd = tab_obj.get_cwd_of_active_window() or ''
        except Exception:
            pass
        try:
            exe = os.path.basename(tab_obj.get_exe_of_active_window() or '')
        except Exception:
            pass

    raw_title = (tab.title or '').strip()
    exe_lower = (exe or '').lower()

    # Extract command name from title if running a command
    cmd_token = raw_title.split()[0] if raw_title else exe_lower
    cmd_name = os.path.basename(cmd_token).lower()
    app = get_app_name(exe_lower, cmd_name)

    # 1. Active CLI command / application (real process first, title as fallback)
    if app in ICON_MAP and app not in SHELLS:
        icon = ICON_MAP[app]
        label = app
        # Editors: show the file name when the title carries one
        if app in EDITORS:
            label = get_file_label(raw_title) or app
    # 2. Directory title in an idle shell (e.g. ~/Desktop, /etc)
    elif raw_title.startswith('~') or raw_title.startswith('/'):
        clean_path = raw_title.rstrip('/')
        folder = os.path.basename(clean_path) if clean_path not in ('~', '/') else clean_path
        icon = '󰉋'
        label = folder
    # 3. Idle in shell: show current working directory folder
    elif not raw_title or cmd_name in SHELLS or exe_lower in SHELLS or not exe_lower:
        if not cwd or cwd == HOME:
            folder = '~'
        else:
            folder = os.path.basename(cwd.rstrip('/')) or '~'
        icon = '󰉋'
        label = folder
    # 4. Fallback: generic icon with the command name
    else:
        icon = ICON_MAP.get(app, '󰆍')
        label = app or raw_title

    if len(label) > 18:
        label = label[:17] + '…'

    win_badge = f' 󰖲{tab.num_windows}' if tab.num_windows > 1 else ''
    layout_badge = ' 󰖯' if tab.layout_name == 'stack' else ''
    alert_badge = ' ' if tab.needs_attention else (' ●' if tab.has_activity_since_last_focus else '')

    return f'{icon} {label}{win_badge}{layout_badge}{alert_badge}'


INDEX_BADGES = ('➊', '➋', '➌', '➍', '➎', '➏', '➐', '➑', '➒', '➓')


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_tab_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    if tab.is_active:
        bg = as_rgb(int(draw_data.active_bg))
        fg = as_rgb(int(draw_data.active_fg))
    else:
        bg = as_rgb(int(draw_data.inactive_bg))
        fg = as_rgb(int(draw_data.inactive_fg))

    badge = INDEX_BADGES[index - 1] if 1 <= index <= len(INDEX_BADGES) else str(index)
    content = get_tab_title(tab)

    inner_pad = 1
    if max_tab_length > 0:
        spacer_len = 0 if is_last else 2
        overhead = 1 + len(badge) + 2 + 1 + (2 * inner_pad) + spacer_len
        available = max_tab_length - overhead
        if available <= 0:
            content = ''
        elif len(content) > available:
            content = (content[:available - 1] + '…') if available > 1 else content[:1]

    # Left rounded cap () with 0 background for seamless transparency
    screen.cursor.bg = 0
    screen.cursor.fg = bg
    screen.cursor.bold = False
    screen.draw('')

    # Pill body (index badge + icon + label) with inner padding
    screen.cursor.bg = bg
    screen.cursor.fg = fg
    screen.cursor.bold = tab.is_active
    screen.draw(f' {badge}  {content} ')

    # Right rounded cap () with 0 background for seamless transparency
    screen.cursor.bg = 0
    screen.cursor.fg = bg
    screen.cursor.bold = False
    screen.draw('')

    # Generous floating spacer between dock pills
    if not is_last:
        screen.cursor.bg = 0
        screen.cursor.fg = 0
        screen.draw('  ')

    screen.cursor.bg = 0
    screen.cursor.fg = 0
    return screen.cursor.x
