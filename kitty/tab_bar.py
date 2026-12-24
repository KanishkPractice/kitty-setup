#!/usr/bin/env python3
"""
Custom Kitty tab bar: Floating Rounded Pills
Provides concise, context-aware tab names with Nerd Font icons and status badges.
"""
import os
import re
from kitty.fast_data_types import Screen, get_boss, wcswidth
from kitty.tab_bar import DrawData, TabBarData, ExtraData, as_rgb, truncate_line

ICON_MAP = {
    'zsh': '󰉋', 'bash': '󰉋', 'fish': '󰉋', 'sh': '󰉋',
    'nvim': '', 'vim': '', 'helix': '󰈺', 'hx': '󰈺',
    'nano': '󰏫', 'micro': '󰏫', 'emacs': '',
    'git': '󰊢', 'lazygit': '󰊢', 'gh': '󰊢', 'tig': '󰊢',
    'btop': '󰄯', 'htop': '󰄯', 'top': '󰄯', 'nvtop': '󰄯',
    'fastfetch': '󰄛',
    'codex': '󰆍', 'opencode': '󰆍', 'claude': '󰆍', 'gemini': '󰆍', 'agy': '󰆍',
    'ssh': '󰣀', 'mosh': '󰣀',
    'docker': '󰡨', 'podman': '󰡨', 'kubectl': '󰡨', 'k9s': '󰡨',
    'python': '', 'pytest': '', 'uv': '', 'pip': '',
    'node': '󰎙', 'bun': '󰎙', 'deno': '󰎙', 'npm': '󰎙',
    'cargo': '', 'rustc': '', 'go': '',
    'yazi': '󰉋', 'ranger': '󰉋', 'lf': '󰉋', 'mc': '󰉋',
    'tmux': '', 'man': '󰈙', 'less': '󰈙', 'bat': '󰈙',
}

HOME = os.path.expanduser('~')
SHELLS = frozenset(('zsh', 'bash', 'fish', 'sh', 'dash', 'ksh', 'nu', 'elvish'))
EDITORS = frozenset(('nvim', 'vim', 'helix', 'hx', 'nano', 'micro', 'emacs'))
WRAPPERS = frozenset(('sudo', 'doas', 'env', 'time', 'nice', 'nohup', 'watch'))
RUNNERS = frozenset(('node', 'bun', 'deno', 'python', 'npx', 'uv'))
AGENT_TOOLS = frozenset(('codex', 'opencode', 'claude', 'gemini', 'agy'))
SSH_ARG_FLAGS = frozenset('bcDEeFIiJLlmOopQRSWw')
EXE_ALIASES = {
    'nodejs': 'node',
    'vi': 'vim',
    'lg': 'lazygit',
    'batcat': 'bat',
}


def normalize_exe(name):
    exe = os.path.basename((name or '').strip()).lower()
    if not exe:
        return ''
    if exe in EXE_ALIASES:
        return EXE_ALIASES[exe]
    if re.fullmatch(r'python(?:\d+(?:\.\d+)*)?', exe):
        return 'python'
    return exe


def folder_name(cwd):
    if not cwd:
        return '~'
    norm = os.path.normpath(cwd)
    if norm == HOME:
        return '~'
    if norm == '/':
        return '/'
    return os.path.basename(norm) or '/'


def build_badges(tab):
    win_badge = f' 󰖲{tab.num_windows}' if tab.num_windows > 1 else ''
    layout_badge = ' 󰖯' if tab.layout_name == 'stack' else ''
    alert_badge = ' ' if tab.needs_attention else (' ●' if tab.has_activity_since_last_focus else '')
    return f'{win_badge}{layout_badge}{alert_badge}'


def get_foreground_cmdline(tab_obj):
    try:
        win = tab_obj.active_window
        procs = win.child.foreground_processes if win and win.child else None
        if procs:
            newest = max(procs, key=lambda p: p.get('pid', 0))
            return newest.get('cmdline') or []
    except Exception:
        pass
    return []


def unwrap_cmdline(cmdline):
    idx = 0
    while idx < len(cmdline):
        token = normalize_exe(cmdline[idx])
        if token not in WRAPPERS:
            break
        idx += 1
        while idx < len(cmdline):
            arg = cmdline[idx]
            if arg.startswith('-') or (token == 'env' and '=' in arg and not arg.startswith('/')):
                idx += 1
                continue
            break
    return cmdline[idx:]


def extract_ssh_target(args):
    skip_next = False
    for arg in args:
        if skip_next:
            skip_next = False
            continue
        if arg.startswith('-') and len(arg) > 1:
            if len(arg) == 2 and arg[1] in SSH_ARG_FLAGS:
                skip_next = True
            continue
        host = arg.split('@')[-1]
        return host or arg
    return ''


def detect_runner_tool(runner, args):
    i = 0
    while i < len(args):
        arg = args[i]
        if runner == 'python' and arg == '-m' and i + 1 < len(args):
            mod = args[i + 1].split('.')[0].lower()
            return mod if mod in ICON_MAP else args[i + 1].split('.')[-1]
        if arg.startswith('-'):
            i += 1
            continue
        candidate = os.path.basename(arg).lower()
        for ext in ('.py', '.js', '.mjs', '.cjs', '.ts'):
            if candidate.endswith(ext):
                candidate = candidate[:-len(ext)]
                break
        if candidate in ICON_MAP or candidate in AGENT_TOOLS:
            return candidate
        break
    return runner


def resolve_app_and_label(exe_lower, cmdline, raw_title, cwd):
    unwrapped = unwrap_cmdline(cmdline)
    cmd_exe = normalize_exe(unwrapped[0]) if unwrapped else ''
    app = cmd_exe or exe_lower

    if app in RUNNERS and len(unwrapped) > 1:
        tool = detect_runner_tool(app, unwrapped[1:])
        if tool != app:
            icon = ICON_MAP.get(tool, ICON_MAP.get(app, '󰆍'))
            return icon, tool

    if app in AGENT_TOOLS:
        return ICON_MAP[app], app

    title_lower = raw_title.lower()
    for agent in AGENT_TOOLS:
        if agent in exe_lower or re.search(rf'\b{agent}\b', title_lower):
            return ICON_MAP[agent], agent
    if 'dangerously-skip-permissions' in title_lower:
        return ICON_MAP['codex'], 'codex'

    if app in ('ssh', 'mosh'):
        target = extract_ssh_target(unwrapped[1:])
        return ICON_MAP[app], target or app

    if app in SHELLS or (not app and not raw_title):
        return '󰉋', folder_name(cwd)

    if app in EDITORS:
        folder = folder_name(cwd)
        return ICON_MAP[app], (folder if folder not in ('~', '/') else app)

    if app in ICON_MAP:
        return ICON_MAP[app], app

    if raw_title.startswith('~') or raw_title.startswith('/'):
        return '󰉋', folder_name(os.path.expanduser(raw_title))

    cmd_token = raw_title.split()[0] if raw_title else ''
    fallback = app or normalize_exe(cmd_token) or raw_title or folder_name(cwd)
    return ICON_MAP.get(fallback, '󰉋'), fallback


def get_tab_title(tab):
    boss = get_boss()
    tab_obj = boss.tab_for_id(tab.tab_id) if boss else None
    badges = build_badges(tab)

    if tab_obj and tab_obj.name:
        name = tab_obj.name.strip()
        icon = ICON_MAP.get(name.lower())
        base = f'{icon} {name}' if icon else name
        return f'{base}{badges}'

    cwd = ''
    exe = ''
    cmdline = []
    if tab_obj:
        try:
            cwd = tab_obj.get_cwd_of_active_window() or ''
        except Exception:
            pass
        try:
            exe = tab_obj.get_exe_of_active_window() or ''
        except Exception:
            pass
        cmdline = get_foreground_cmdline(tab_obj)

    raw_title = (tab.title or '').strip()
    icon, label = resolve_app_and_label(normalize_exe(exe), cmdline, raw_title, cwd)
    return f'{icon} {label}{badges}'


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
    screen.cursor.bold = tab.is_active
    screen.draw(f'{" " * inner_pad}{content}{" " * inner_pad}')
    if arrow:
        next_tab = extra_data.next_tab
        # An unset background inherits the tab bar's transparency.
        screen.cursor.bg = 0 if next_tab is None else tab_background(next_tab)
        screen.cursor.fg = bg
        screen.draw('')
    return screen.cursor.x
