# ~/.config/fish/config.fish
# Modular config lives in conf.d/ — this file is intentionally minimal.

if status is-interactive
    starship init fish | source
end

if not pgrep -u (id -u) ssh-agent > /dev/null
    eval (ssh-agent -c)
end
