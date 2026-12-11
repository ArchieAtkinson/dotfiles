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
# An optional DIR (only with -c) is the session's starting directory.
function d --description 'Switch to a zellij session (-c creates it, optional DIR sets its start directory)'
    argparse -n d 'c/create' -- $argv; or return
    set -l name $argv[1]
    set -l dir $argv[2]

    if test (count $argv) -gt 2
        echo "d: too many arguments (expected NAME [DIR])" >&2
        return 2
    end

    if test -z "$name"
        command zellij list-sessions
        return
    end

    if test -n "$dir"
        if not set -q _flag_c
            echo "d: DIR requires -c" >&2
            return 2
        end
        set -l here $PWD
        if not builtin cd -- $dir 2>/dev/null
            echo "d: not a directory or not accessible: $dir" >&2
            return 1
        end
        set dir $PWD
        builtin cd -- $here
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
            if test -n "$dir"
                # --default-cwd is ignored by --create-background (zellij#5023),
                # so create the session from the target directory instead.
                set -l here $PWD
                builtin cd -- $dir; or return
                command zellij attach --create-background $name options --default-layout default --default-cwd "$dir"
                set -l rc $status
                builtin cd -- $here
                test $rc -eq 0; or return $rc
            else
                command zellij attach --create-background $name options --default-layout default
            end
        else
            if test -n "$dir"
                command zellij attach --create $name options --default-cwd "$dir"
            else
                command zellij attach --create $name
            end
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
complete -c d -n '__fish_contains_opt -s c create; and test (count (commandline -opc)) -ge 3' -F -d 'Start directory'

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

alias cd="z"

# Needs to be at the end
zoxide init fish | source
