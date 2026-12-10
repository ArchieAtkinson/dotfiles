fzf --fish | source
set -U fish_expand_tilde 1
set -U pure_enable_single_line_prompt true
set -U fish_transient_prompt 1
set -U pure_truncate_prompt_current_directory_keeps 1
set -U sponge_delay 5
set -U pure_enable_nixdevshell false

function fish_greeting
end

function new_direnv
    command echo "use flake" >.envrc
    command direnv allow .
end

function hibernate
    nohup hyprlock >/dev/null 2>&1 &
    sleep 1
    systemctl hibernate
end

function j
    just -g $argv
end

# Switch to a zellij session; with -c, create it first if it doesn't exist.
function d --description 'Switch to a zellij session (-c creates it if missing)'
    argparse -n d 'c/create' -- $argv; or return
    set -l name $argv[1]
    if test -z "$name"
        command zellij list-sessions
        return
    end
    set -l sessions (command zellij list-sessions -s -n 2>/dev/null)
    set -l exists 0
    contains -- $name $sessions; and set exists 1

    if test $exists -eq 0
        if not set -q _flag_c
            echo "d: no session named '$name'" >&2
            command zellij list-sessions >&2
            return 1
        end
        if set -q ZELLIJ
            command zellij attach --create-background $name options --default-layout default
        else
            command zellij attach --create $name
            return
        end
    end

    if set -q ZELLIJ
        command zellij action switch-session $name
    else
        command zellij attach $name
    end
end

complete -c d -f -a '(command zellij list-sessions -s -n 2>/dev/null)'
complete -c d -s c -l create -d 'Create the session if it does not exist'

function get
    nix shell nixpkgs#$argv
end

function run
    nix shell nixpkgs#$argv --command $argv
end

function reload
    source ~/.config/fish/config.fish
end

# direnv hook (previously emitted by Home Manager: programs.direnv)
if not functions -q __direnv_export_eval
    direnv hook fish | source
end

# yazi `y` wrapper (previously emitted by Home Manager: programs.yazi)
function y
    set -l tmp (mktemp -t "yazi-cwd.XXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read cwd < "$tmp"; and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

function __short_dir_name
    set -l dir (basename $PWD)
    if test "$PWD" = "$HOME"
        set dir "~"
    end
    echo $dir
end

# Zellij pane titles: show the folder, and the running command while busy.
function fish_title
    set -l dir (__short_dir_name)
    if set -q argv[1]
        echo "$argv[1]  $dir"
    else
        echo "$dir"
    end
end

# Name the current Zellij tab after the working directory.
# Remove this block to keep manual tab names.
set -g __zellij_tab_name ""
set -g __zellij_tab_pane ""
function __zellij_rename_tab --on-event fish_prompt
    if not set -q ZELLIJ
        return
    end
    set -l name (__short_dir_name)
    if test "$name" = "$__zellij_tab_name"; and test "$ZELLIJ_PANE_ID" = "$__zellij_tab_pane"
        return
    end
    set -g __zellij_tab_name $name
    set -g __zellij_tab_pane $ZELLIJ_PANE_ID
    command zellij action rename-tab -- "$name" 2>/dev/null
end

alias cd="z"

# Needs to be at the end
zoxide init fish | source
