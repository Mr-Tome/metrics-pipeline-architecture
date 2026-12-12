#!/usr/bin/env bash
# Deploys the staging add-on (CPU stand-ins), after ./deploy.sh apps --staging and gateway-key. Two steps:
#
#   sudo ./deploy-addon.sh models /srv/si/staging-addon                  host step, with sudo, on the model node
#                                                                         (the VM named in MODEL_NODES)
#   ./deploy-addon.sh package /srv/si/staging-addon /srv/si/bundle       cluster step, without sudo, from the account
#                                                                         given deploy.sh admin-access
set -euo pipefail
step="${1:-}"
addon="${2:-}"
export PATH="/var/lib/rancher/rke2/bin:${PATH}"
log() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { printf '[%s] ERROR: %s\n' "$(date +%H:%M:%S)" "$*" >&2; exit 1; }
if [[ -z "${KUBECONFIG:-}" ]]; then
    if [[ -r "${HOME}/.kube/config" ]]; then KUBECONFIG="${HOME}/.kube/config"
    elif [[ ${EUID} -eq 0 ]]; then KUBECONFIG=/etc/rancher/rke2/rke2.yaml
    fi
fi
export KUBECONFIG="${KUBECONFIG:-}"

case "${step}" in
models)
    [[ -n "${addon}" ]] || die "usage: sudo $0 models ADDON_DIR"
    [[ ${EUID} -eq 0 ]] || die "'models' writes to /var/lib/models and needs sudo: sudo $0 models ..."
    node="$(kubectl get nodes -l node-role.si/models=true -o jsonpath='{.items[0].metadata.name}')"
    [[ "${node}" == "$(hostname -s)" || "${node}" == "$(hostname -f)" || "${node}" == "$(hostname)" ]] \
        || die "run this on the model node (${node}); the stand-in weights must be on its disk"
    mkdir -p /var/lib/models/staging
    rsync -a "${addon}/models/" /var/lib/models/staging/
    ( cd /var/lib/models/staging/standin-llm && sha256sum --quiet -c SHA256SUMS ) || die "stand-in model checksum failed"
    log "stand-in model in /var/lib/models/staging, checksums OK. Next, without sudo: $0 package ${addon} <bundle>"
    ;;
package)
    bundle="${3:-}"
    [[ -n "${addon}" && -n "${bundle}" ]] || die "usage: $0 package ADDON_DIR BUNDLE_DIR"
    [[ -n "${KUBECONFIG}" ]] || die "no cluster access for $(id -un): root runs deploy.sh admin-access $(id -un) on the first server"
    pkg=$(ls "${addon}"/package/zarf-package-si-staging-addon-*.tar.zst | head -1)
    ( cd "${bundle}/zarf" && ./zarf package deploy "${pkg}" --confirm )
    log "add-on deployed. The stand-in model takes a few minutes to load: kubectl -n si get pods -w"
    ;;
*)
    sed -n '2,/^set -euo/p' "$0" | sed '$d'; exit 1 ;;
esac
