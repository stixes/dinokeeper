# Build, test and evaluate the dinokeeper layer. CI publishes ghcr.io/stixes/dinokeeper:latest.

layer := "localhost/dinokeeper:latest"
test_image := "localhost/dinokeeper-test:latest"

default:
    @just --list

# Build the layer image
build:
    podman build --pull=newer -t {{ layer }} .

# Build a Universal Blue image with the layer: just test-image ghcr.io/ublue-os/bazzite:stable
test-image base="ghcr.io/ublue-os/bluefin:stable": build
    podman build --pull=newer --build-arg BASE={{ base }} --build-arg LAYER={{ layer }} \
        -f tests/consumer.Containerfile -t {{ test_image }} .

# Fixed checks (no model) inside an image that includes dinokeeper
selftest image=test_image:
    tests/selftest.sh {{ image }}

# Behaviour evals with a live model and fake system commands: [-n RUNS] [SCENARIO...]; just test_image=IMAGE eval
eval *args:
    tests/eval.sh {{ test_image }} {{ args }}

# shellcheck the scripts
lint:
    shellcheck system_files/usr/bin/dinokeeper system_files/usr/libexec/dinokeeper/* bootstrap/usr/libexec/dinokeeper/* install.sh tests/*.sh

# Check formatting of the Justfile and the ujust recipes
fmt-check:
    just --unstable --fmt --check
    just --unstable --fmt --check --justfile system_files/usr/share/dinokeeper/dinokeeper.just
    just --unstable --fmt --check --justfile bootstrap/usr/share/dinokeeper/sysext.just
