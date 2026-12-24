#!/usr/bin/env python3
"""
Custom Kitty tab bar: Floating Rounded Pills
Provides elegant tabs with Nerd Font icons.
"""
import os
from kitty.fast_data_types import Screen, get_boss, wcswidth
from kitty.tab_bar import DrawData, TabBarData, ExtraData, as_rgb, truncate_line

ICON_MAP = {
    'zsh': '󰉋', 'bash': '󰉋', 'fish': '󰉋', 'sh': '󰉋',
    'nvim': '', 'vim': '', 'helix': '󰈺', 'hx': '󰈺',
    'git': '󰊢', 'btop': '󰄯', 'fastfetch': '󰄛',
    'codex': '󰆍', 'opencode': '󰆍',
    'python': '', 'node': '󰎙',
}
HOME = os.path.expanduser('~')
SHELLS = ('zsh', 'bash', 'fish', 'sh', 'dash', 'ksh', 'nu', 'elvish')
EDITORS = ('nvim', 'vim', 'helix', 'hx')

def get_app_name(exe_lower, cmd_name):
    if exe_lower in ICON_MAP:
        return exe_lower
    if cmd_name in ICON_MAP:
        return cmd_name
    return exe_lower or cmd_name

def get_tab_title(tab):
    boss = get_boss()
    tab_obj = boss.tab_for_id(tab.tab_id) if boss else None
    cwd = ''
    exe = ''
    if tab_obj and tab_obj.name:
        icon = ICON_MAP.get(tab_obj.name.lower())
        return f'{icon} {tab_obj.name}' if icon else tab_obj.name
    if tab_obj:
        try: cwd = tab_obj.get_cwd_of_active_window() or ''
        except: pass
        try: exe = os.path.basename(tab_obj.get_exe_of_active_window() or '')
        except: pass
    raw_title = (tab.title or '').strip()
    exe_lower = (exe or '').lower()
    cmd_token = raw_title.split()[0] if raw_title else exe_lower
    cmd_name = os.path.basename(cmd_token).lower()
    title_lower = raw_title.lower()
    if 'codex' in exe_lower or 'codex' in title_lower or 'dangerously-skip-permissions' in title_lower:
        return f"󰆍 codex{' 󰖲' + str(tab.num_windows) if tab.num_windows > 1 else ''}{' 󰖯' if tab.layout_name == 'stack' else ''}{' ' if tab.needs_attention else (' ●' if tab.has_activity_since_last_focus else '')}"

    # Shell and TUI titles often include the whole task or command. Prefer the
    # current folder so the tab remains short and readable like the prompt.
    folder_title = os.path.basename(cwd.rstrip('/')) if cwd and cwd != HOME else '~'
    if exe_lower in SHELLS or (folder_title != '~' and title_lower.endswith(folder_title.lower())):
        icon = '󰉋'
        label = folder_title or '~'
        win_badge = f' 󰖲{tab.num_windows}' if tab.num_windows > 1 else ''
        layout_badge = ' 󰖯' if tab.layout_name == 'stack' else ''
        alert_badge = ' ' if tab.needs_attention else (' ●' if tab.has_activity_since_last_focus else '')
        return f'{icon} {label}{win_badge}{layout_badge}{alert_badge}'
    app = get_app_name(exe_lower, cmd_name)
    if app in ICON_MAP and app not in SHELLS:
        icon = ICON_MAP[app]
        label = app
        if app in EDITORS:
            folder_title = '~' if not cwd or cwd == HOME else os.path.basename(cwd.rstrip('/')) or '~'
            label = folder_title if folder_title != '~' else app
    elif raw_title.startswith('~') or raw_title.startswith('/'):
        folder = os.path.basename(raw_title.rstrip('/')) or '~'
        icon = '󰉋'
        label = folder
    elif not raw_title or cmd_name in SHELLS or exe_lower in SHELLS or not exe_lower:
        folder = '~' if not cwd or cwd == HOME else os.path.basename(cwd.rstrip('/')) or '~'
        icon = '󰉋'
        label = folder
    else:
        icon = ICON_MAP.get(app, '󰉋')
        label = app or raw_title
    win_badge = f' 󰖲{tab.num_windows}' if tab.num_windows > 1 else ''
    layout_badge = ' 󰖯' if tab.layout_name == 'stack' else ''
    alert_badge = ' ' if tab.needs_attention else (' ●' if tab.has_activity_since_last_focus else '')
    return f'{icon} {label}{win_badge}{layout_badge}{alert_badge}'


def tab_background(tab):
    # Keep tab fills outside transparent_background_colors. Kitty composites
    # cell backgrounds from that list, while it draws arrow glyphs as foreground.
    return as_rgb(0xebbcba if tab.is_active else 0x2a273f)


def draw_tab(draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data):
    bg = tab_background(tab)
    fg = as_rgb(0x191724 if tab.is_active else 0xc4a7e7)
    content = get_tab_title(tab)
    width = max(1, max_tab_length)
    arrow = width >= 3
    leading_notch = index == 1 and width >= 8
    inner_pad = 1 if width >= 6 else 0
    available = width - int(arrow) - int(leading_notch) - 2 * inner_pad
    if wcswidth(content) > available:
        content = truncate_line(content, available)
    if leading_notch:
        # Draw the colored part of the notch over the transparent bar.
        screen.cursor.bg = 0
        screen.cursor.fg = bg
        screen.draw('🭨')
    screen.cursor.bg = bg
    screen.cursor.fg = fg
    screen.cursor.bold = False
    screen.draw(f'{" " * inner_pad}{content}{" " * inner_pad}')
    if arrow:
        next_tab = extra_data.next_tab
        # An unset background inherits the tab bar's transparency.
        screen.cursor.bg = 0 if next_tab is None else tab_background(next_tab)
        screen.cursor.fg = bg
        screen.draw('')
    return screen.cursor.x
