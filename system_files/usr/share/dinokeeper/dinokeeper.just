# vim: set ft=make :
# dinokeeper recipes. An image adds them to ujust with this line in its 60-custom.just:
#   import "/usr/share/dinokeeper/dinokeeper.just"

# Open dinokeeper, the sysadmin agent (opencode), optionally with a first prompt: ujust invoke-dinokeeper install apache2 on port 8080
[group('dinokeeper')]
[positional-arguments]
invoke-dinokeeper *prompt:
    /usr/bin/dinokeeper "$@"
