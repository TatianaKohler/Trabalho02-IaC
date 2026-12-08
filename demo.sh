set -euo pipefail

cd "$(dirname "$0")"

run() {
  echo
  echo "\$ $*"
  "$@"
}

pausa() {
  echo
  read -rp ">>> [ENTER] $1 " _
}

pausa "Ciclo de Vida: aplicar os manifestos"
run kubectl apply -f manifestos/
run kubectl rollout status deployment/meu-deployment --timeout=120s

pausa "Mostrar Deployment, ReplicaSets, Pods e Services ativos"
run kubectl get deployments,replicasets
run kubectl get pods --show-labels
run kubectl get services

pausa "Resiliencia: deletar um Pod do Deployment"
POD=$(kubectl get pods -l app=web-app,pod-template-hash -o jsonpath='{.items[0].metadata.name}')
run kubectl get pods -l app=web-app,pod-template-hash
run kubectl delete pod "$POD"
run kubectl wait --for=condition=available deployment/meu-deployment --timeout=120s
run kubectl get pods -l app=web-app,pod-template-hash

pausa "Acesso via NodePort 30007"
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
run kubectl get nodes -o wide
run curl -s -I "http://${NODE_IP}:30007"
echo
echo "Navegador (Windows): http://${NODE_IP}:30007"
