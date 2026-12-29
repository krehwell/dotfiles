if status is-interactive
    fish_vi_key_bindings
    set fish_greeting

    # `base24-<name>` switches the terminal palette; nvim reads the same symlink
    set -g theme_link ~/.config/tinted-shell/base16_shell_theme
    function paint
        isatty stdout; or return
        string match -rg '^color(\w+)="(.*?)"' <$theme_link | while read -l slot; read -l rgb
            switch $slot
                case _foreground
                    printf '\e]10;rgb:%s\e\\' $rgb
                case _background
                    printf '\e]11;rgb:%s\e\\\\\e]12;7\e\\' $rgb
                case '*'
                    printf '\e]4;%s;rgb:%s\e\\' (string replace -r '^0' '' $slot) $rgb
            end
        end
    end
    for name in neovim github-dark
        function base24-$name -V name
            command ln -fs ~/.config/tinted-shell/scripts/base24-$name.sh $theme_link
            paint
        end
    end
    alias reset='command reset; paint'
    if test -e $theme_link
        paint
    else
        base24-neovim
    end

    alias :q='exit'
    alias sex='bash -c \'(open . || explorer.exe . || nautilus .) &\''
    alias vim=nvim
    alias rm='rmtrash'
    alias cc='CLAUDE_CONFIG_DIR=$HOME/.claude-personal claude'

    set fish_cursor_insert block
end

fish_add_path -g $HOME/.local/bin /opt/homebrew/bin $HOME/go/bin $HOME/.cargo/bin $HOME/utils
