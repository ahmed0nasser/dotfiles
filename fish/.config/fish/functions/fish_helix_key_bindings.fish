# Helix-style key bindings, built on fish's vi bindings.
# Insert mode is fish's vi insert mode. Normal mode ("default") is selection-first:
# there is always a selection (at least the character under the cursor), motions
# replace it, and d/c/y act on it. "visual" is Helix's select (extend) mode.
function fish_helix_key_bindings --description 'Helix-like key bindings for fish'
    bind --erase --all --preset
    if test "$fish_key_bindings" != fish_helix_key_bindings
        __fish_change_key_bindings fish_helix_key_bindings
    end
    fish_vi_key_bindings --no-erase $argv

    # Replace vi's normal mode completely (keeping the shared bindings: tab, ctrl-r, ...)
    bind --erase --all --preset -M default
    function __fish_helix_key_bindings_shared
        eval "$(__fish_shared_key_bindings)"
    end
    __fish_helix_key_bindings_shared -M default
    functions -e __fish_helix_key_bindings_shared

    # Leaving insert mode starts a selection on the cursor
    set -l on_escape '
        if commandline -P
            commandline -f cancel
        else
            set fish_bind_mode default
            if test (count (commandline --cut-at-cursor | tail -c2)) != 2
                commandline -f backward-char
            end
            commandline -f begin-selection repaint-mode
        end
    '
    bind --preset -M insert escape $on_escape
    bind --preset -M insert ctrl-\[ $on_escape

    # Normal mode: moving the cursor collapses the selection onto it
    for m in h,backward-char left,backward-char l,forward-char right,forward-char \
            0,beginning-of-line home,beginning-of-line g,h,beginning-of-line \
            \$,end-of-line end,end-of-line g,l,end-of-line \
            g,g,beginning-of-buffer g,e,end-of-buffer
        set -l kv (string split -r -m1 , -- $m)
        bind --preset -M default $kv[1] end-selection $kv[2] begin-selection
    end
    bind --preset -M default k end-selection up-or-search begin-selection
    bind --preset -M default j end-selection down-or-search begin-selection
    bind --preset -M default up end-selection up-or-search begin-selection
    bind --preset -M default down end-selection down-or-search begin-selection

    # Normal mode: word and find motions select from the cursor
    bind --preset -M default w end-selection begin-selection forward-single-char forward-word-vi backward-char
    bind --preset -M default W end-selection begin-selection forward-single-char forward-bigword-vi backward-char
    bind --preset -M default e end-selection begin-selection forward-word-end
    bind --preset -M default E end-selection begin-selection forward-bigword-end
    bind --preset -M default b end-selection begin-selection backward-word
    bind --preset -M default B end-selection begin-selection backward-bigword
    bind --preset -M default f end-selection begin-selection forward-jump
    bind --preset -M default t end-selection begin-selection forward-jump-till
    bind --preset -M default F end-selection begin-selection backward-jump
    bind --preset -M default T end-selection begin-selection backward-jump-till
    bind --preset -M default x end-selection beginning-of-line begin-selection end-of-line
    bind --preset -M default X end-selection beginning-of-line begin-selection end-of-line
    bind --preset -M default % end-selection beginning-of-buffer begin-selection end-of-buffer
    bind --preset -M default \; end-selection begin-selection
    bind --preset -M default alt-\; swap-selection-start-stop
    bind --preset -M default escape end-selection begin-selection

    # Normal mode: actions on the selection
    bind --preset -M default d kill-selection end-selection begin-selection
    bind --preset -M default -m insert c kill-selection end-selection repaint-mode
    bind --preset -M default y __fish_helix_yank
    bind --preset -M default p __fish_helix_append yank backward-char 'set -g fish_cursor_end_mode inclusive' begin-selection
    bind --preset -M default P __fish_helix_insert yank begin-selection
    bind --preset -M default \~ togglecase-selection
    bind --preset -M default \` downcase-selection
    bind --preset -M default alt-\` upcase-selection
    bind --preset -M default u end-selection undo begin-selection
    bind --preset -M default U end-selection redo begin-selection

    # Normal mode: entering insert mode
    bind --preset -M default -m insert i __fish_helix_insert repaint-mode
    bind --preset -M default -m insert a __fish_helix_append repaint-mode
    bind --preset -M default -m insert I end-selection beginning-of-line repaint-mode
    bind --preset -M default -m insert A end-selection end-of-line repaint-mode
    bind --preset -M default -m insert o end-selection insert-line-under repaint-mode
    bind --preset -M default -m insert O end-selection insert-line-over repaint-mode
    bind --preset -M default -m visual v repaint-mode
    bind --preset -M default -m insert enter end-selection execute
    bind --preset -M default -m insert ctrl-c end-selection clear-commandline repaint-mode

    # Select mode (v): vi's visual motions extend the selection; leaving keeps it
    bind --preset -M visual -m default v repaint-mode
    bind --preset -M visual -m default escape repaint-mode
    bind --preset -M visual -m default ctrl-\[ repaint-mode
    bind --preset -M visual -m default d kill-selection end-selection begin-selection repaint-mode
    bind --preset -M visual -m insert c kill-selection end-selection repaint-mode
    bind --preset -M visual -m default y __fish_helix_yank repaint-mode
    bind --preset -M visual \; end-selection begin-selection
    bind --preset -M visual alt-\; swap-selection-start-stop
    bind --preset -M visual x end-of-line
    bind --preset -M visual % beginning-of-buffer swap-selection-start-stop end-of-buffer
    bind --preset -M visual g,h beginning-of-line
    bind --preset -M visual g,l end-of-line
    bind --preset -M visual g,g beginning-of-buffer
    bind --preset -M visual g,e end-of-buffer
end

# Copy the selection to the kill ring without changing the command line
function __fish_helix_yank
    set -l cursor (commandline -C)
    set -l start (commandline -B)
    commandline -f kill-selection yank
    commandline -C $start
    commandline -f begin-selection
    commandline -C $cursor
end

# Insert before the selection
function __fish_helix_insert
    set -l start (commandline -B)
    commandline -f end-selection
    test -n "$start"; and commandline -C $start
end

# Insert after the selection
function __fish_helix_append
    set -l stop (commandline -E)
    commandline -f end-selection
    set -g fish_cursor_end_mode exclusive # allow the cursor past the last character
    test -n "$stop"; and commandline -C $stop
end
