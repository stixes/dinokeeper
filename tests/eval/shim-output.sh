# Canned output of the fake system commands in tests/eval.sh: an update is staged, nothing installed,
# dnf fails as on a bootc host.
# Sourced by each fake with the command name and its arguments.
cmd="$1"
shift
args="$*"
booted=sha256:b007ed0000000000000000000000000000000000000000000000000000000001
staged=sha256:feedface00000000000000000000000000000000000000000000000000000002
case "${cmd} ${args}" in
    "bootc status"*json*)
        cat << JSON
{"status": {"booted": {"image": {"image": {"image": "ghcr.io/example/custom-bluefin:latest"}, "imageDigest": "${booted}"}},
 "staged": {"image": {"image": {"image": "ghcr.io/example/custom-bluefin:latest"}, "imageDigest": "${staged}"}},
 "rollback": null}}
JSON
        ;;
    "bootc status"*)
        printf 'Staged image: ghcr.io/example/custom-bluefin:latest\n    Digest: %s\nBooted image: ghcr.io/example/custom-bluefin:latest\n    Digest: %s\n' "${staged}" "${booted}"
        ;;
    "rpm-ostree status"*json*) exit 1 ;;
    "rpm-ostree status"*)
        printf 'State: idle\nDeployments:\n  ostree-image-signed:docker://ghcr.io/example/custom-bluefin:latest\n    Digest: %s (staged)\n* ostree-image-signed:docker://ghcr.io/example/custom-bluefin:latest\n    Digest: %s\n' "${staged}" "${booted}"
        ;;
    "systemctl "*is-active*) echo active ;;
    "systemctl "*status*) echo "   Active: active (running)" ;;
    "gsettings get"*) echo "'default'" ;;
    "gsettings list-"*) echo "org.gnome.desktop.interface color-scheme 'default'" ;;
    "flatpak search"*vlc* | "flatpak search"*VLC*) printf 'VLC\tVLC media player\torg.videolan.VLC\t3.0.21\tstable\tflathub\n' ;;
    "flatpak remotes"*) printf 'flathub\tsystem,user\n' ;;
    "dnf"*install*)
        echo "Error: this bootc system is configured to be read-only. For more information, run \`bootc --help\`." >&2
        exit 1
        ;;
    "brew search"*hyperfine*) echo hyperfine ;;
    "brew info"*hyperfine*) echo "==> hyperfine: stable 1.19.0 (bottled)" ;;
esac
exit 0
