# vim: set ft=make :
# dinokeeper as a system extension. An image adds these recipes to ujust with this line in its
# 60-custom.just:
#   import "/usr/share/dinokeeper/sysext.just"

# invoke-dinokeeper, present while the extension is installed
import? "/usr/share/dinokeeper/dinokeeper.just"

# Install dinokeeper, the sysadmin agent, as a system extension
[group('dinokeeper')]
install-dinokeeper:
    pkexec /usr/libexec/dinokeeper/sysext install

# Update dinokeeper to its latest signed release
[group('dinokeeper')]
update-dinokeeper:
    pkexec /usr/libexec/dinokeeper/sysext install

# Remove dinokeeper; it stays removed until install-dinokeeper
[group('dinokeeper')]
remove-dinokeeper:
    pkexec /usr/libexec/dinokeeper/sysext remove
