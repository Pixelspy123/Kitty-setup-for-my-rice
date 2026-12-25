set -g fish_color_normal cdd6f4
set -g fish_color_command --bold a6e3a1
set -g fish_color_keyword f5c2e7
set -g fish_color_param 89b4fa
set -g fish_color_option 94e2d5
set -g fish_color_quote f9e2af
set -g fish_color_redirection 94e2d5
set -g fish_color_operator f5c2e7
set -g fish_color_end f5c2e7
set -g fish_color_comment 6c7086
set -g fish_color_error f38ba8
set -g fish_color_autosuggestion 7f849c
set -g fish_color_selection --background=45475a
set -g fish_color_search_match --background=f9e2af --foreground=1e1e2e
set -g fish_color_cancel f38ba8

set -l behemoth_config_dir "$HOME/.config"
if set -q XDG_CONFIG_HOME
    set behemoth_config_dir "$XDG_CONFIG_HOME"
end

if status is-interactive
    set -g fish_greeting ""
    if command -q fastfetch
        fastfetch --config "$behemoth_config_dir/fastfetch/config.jsonc"
    end
    if command -q kotofetch
        kotofetch --translation english,romaji --quote-color "#f9e2af" --translation-color "#b4befe" --bold true --border false --animation none
    end
    if command -q oh-my-posh
        oh-my-posh init fish --config "$behemoth_config_dir/oh-my-posh/tokyo.omp.json" | source
    end
end
