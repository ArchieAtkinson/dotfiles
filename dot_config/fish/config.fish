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
