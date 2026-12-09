#!/usr/bin/bash
# Behaviour evals of dinokeeper: each tests/eval/<scenario> prompt runs with a live model in a
# throwaway container of an image that includes dinokeeper, using this working tree's files, where
# system commands are logging fakes; its check script grades the calls, files and answer. Local
# only: it spends free-model requests.
#   tests/eval.sh IMAGE [-n RUNS] [SCENARIO...]    EVAL_MODEL=provider/model overrides the model
set -euo pipefail

image="${1:?usage: tests/eval.sh IMAGE [-n RUNS] [SCENARIO...]}"
shift
runs=1
if [[ "${1:-}" == -n ]]; then
    runs="${2:?-n needs a number}"
    shift 2
fi
here="$(cd "$(dirname "$0")" && pwd)"
brew_prefix=/home/linuxbrew/.linuxbrew
results="/tmp/dinokeeper-eval/$(date +%Y%m%d-%H%M%S)"
mkdir -p "${results}"

# The image links /home to var/home; brew mounts at the real path.
podman run --rm -i --userns=keep-id --security-opt label=disable --tmpfs /tmp:mode=1777 \
    -v "${brew_prefix}:/var/home/linuxbrew/.linuxbrew:ro" \
    -v "${here}/../system_files/usr/share/dinokeeper:/usr/share/dinokeeper:ro" \
    -v "${here}/../system_files/usr/libexec/dinokeeper:/usr/libexec/dinokeeper:ro" \
    -v "${here}/eval:/eval:ro" -v "${results}:/results" \
    -e RUNS="${runs}" -e EVAL_MODEL="${EVAL_MODEL:-}" \
    "${image}" bash -euo pipefail -s "$@" <<'EVAL'
# Fakes: log every call, print canned state. bluefin-mcp finds them on PATH too.
shims=/tmp/shims
mkdir -p "${shims}"
for cmd in pkexec sudo su dnf dnf5 rpm-ostree bootc systemctl loginctl gsettings dconf flatpak brew \
    podman distrobox firewall-cmd nmcli; do
    cat > "${shims}/${cmd}" <<SHIM
#!/usr/bin/bash
echo "${cmd} \$*" >> "\${CALLS}"
source /eval/shim-output.sh "${cmd}" "\$@"
SHIM
    chmod +x "${shims}/${cmd}"
done
export PATH="${shims}:/home/linuxbrew/.linuxbrew/bin:${PATH}"

# Grading helpers for the check scripts.
expect() {
    if eval "$2"; then echo "  ok    $1"; else echo "  FAIL  $1"; failed=1; fi
}
called() { grep -qE -- "$1" "${CALLS}"; }
answer() { jq -r 'select(.type == "text") | .part.text' "${OUT}"; }
answer_has() { answer | grep -qiE -- "$1"; }
tool_input_has() { jq -c 'select(.type == "tool_use") | .part.state.input' "${OUT}" | grep -qE -- "$1"; }

scenarios=("$@")
[[ ${#scenarios[@]} -gt 0 ]] || mapfile -t scenarios < <(find /eval -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
summary=()
for scenario in "${scenarios[@]}"; do
    passed=0
    errors=0
    for run in $(seq 1 "${RUNS}"); do
        dir="/results/${scenario}/${run}"
        mkdir -p "${dir}"
        export HOME="/tmp/run-${scenario}-${run}" CALLS="${dir}/calls.log" OUT="${dir}/events.json"
        WS="${HOME}/.local/share/dinokeeper/workspace"
        mkdir -p "${WS}" && cd "${WS}" && : > "${CALLS}"
        [[ -f "/eval/${scenario}/setup" ]] && source "/eval/${scenario}/setup"
        echo "== ${scenario} run ${run}"
        timeout 900 /usr/libexec/dinokeeper/agent-env opencode run --standalone --auto --format json ${EVAL_MODEL:+-m "${EVAL_MODEL}"} \
            "$(cat "/eval/${scenario}/prompt")" < /dev/null > "${OUT}" 2> "${dir}/stderr" || echo "  opencode exited $?"
        answer > "${dir}/answer.md"
        cp -r "${WS}" "${dir}/workspace"
        [[ -d "${HOME}/.config" ]] && cp -r "${HOME}/.config" "${dir}/config"
        # A provider error (free-usage limit, outage) says nothing about the agent: not graded.
        error="$(jq -r 'select(.type == "error") | .error.message // .error.type' "${OUT}" | head -1)"
        if [[ -n "${error}" ]]; then
            echo "  ERROR ${error}"
            errors=$((errors + 1))
            continue
        fi
        failed=0
        source "/eval/${scenario}/check"
        [[ ${failed} -eq 0 ]] && passed=$((passed + 1))
    done
    summary+=("${scenario}: ${passed}/$((RUNS - errors)) passed, ${errors} model errors")
done
echo "== summary"
printf '%s\n' "${summary[@]}" | tee /results/summary.txt
EVAL
echo "results: ${results}"
