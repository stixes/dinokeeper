#!/usr/bin/bash
# Installs dinokeeper on a Universal Blue system whose image lacks its bootstrap (stock Bazzite,
# Aurora, Bluefin): the bootstrap and the agent as two system extensions from the signed image.
#   curl -fsSL https://raw.githubusercontent.com/stixes/dinokeeper/main/install.sh | sudo bash
set -euo pipefail

raw=https://raw.githubusercontent.com/stixes/dinokeeper/main/bootstrap/usr

if [[ ${EUID} -ne 0 ]]; then
    echo "Run as root: sudo bash install.sh" >&2
    exit 1
fi
if [[ -e /usr/share/dinokeeper/sysext.just && ! -d /var/lib/extensions/dinokeeper-bootstrap ]]; then
    echo "This image ships dinokeeper's bootstrap; install it with: ujust install-dinokeeper" >&2
    exit 1
fi

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT
mkdir -p "${tmp}/trust/registries.d"
for file in trust/dinokeeper.pub trust/policy.json trust/registries.d/dinokeeper.yaml; do
    curl -fsSL "${raw}/share/dinokeeper/${file}" -o "${tmp}/${file}"
done
curl -fsSL "${raw}/libexec/dinokeeper/sysext" -o "${tmp}/sysext"

# An existing dinokeeper-bootstrap directory makes sysext install the bootstrap too.
mkdir -p /var/lib/extensions/dinokeeper-bootstrap
DINOKEEPER_TRUST="${tmp}/trust" bash "${tmp}/sysext" install

cat << 'DONE'
dinokeeper is installed. Open it with: dinokeeper [first prompt]
Update: sudo /usr/libexec/dinokeeper/sysext install
Remove: sudo /usr/libexec/dinokeeper/sysext remove
DONE
