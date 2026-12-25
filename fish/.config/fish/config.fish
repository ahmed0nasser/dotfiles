if status is-interactive
    # Commands to run in interactive sessions can go here
end

set -gx PATH "$PATH:$HOME/.local/bin/"
set -gx EDITOR helix

# Enable Vi mode
fish_vi_key_bindings
# Enable Helix mode (functions/fish_helix_key_bindings.fish)
#set -g fish_key_bindings fish_helix_key_bindings

# Cursor shapes for Vi modes
set -g fish_cursor_insert line # Insert mode → line cursor (like Neovim)
set -g fish_cursor_default block # Normal mode → block cursor
set -g fish_cursor_visual block # Visual → block
set -g fish_cursor_replace underscore
set -g fish_cursor_unknown block

# Aliasses
alias sudo='sudo '
alias vim='nvim '
alias pn=pnpm
alias hx=helix

# pnpm
set -gx PNPM_HOME "/home/ahmed/.local/share/pnpm"
if not string match -q -- $PNPM_HOME $PATH
    set -gx PATH "$PNPM_HOME" $PATH
end
set -gx PNPM_BIN "/home/ahmed/.local/share/pnpm/bin"
if not string match -q -- $PNPM_BIN $PATH
    set -gx PATH "$PNPM_BIN" $PATH
end
# pnpm end
