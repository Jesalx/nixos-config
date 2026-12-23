---
paths:
  - "**/Chart.yaml"
  - "**/values*.yaml"
  - "**/templates/**/*.yaml"
  - "**/templates/**/*.tpl"
  - "**/k8s/**/*.yaml"
  - "**/manifests/**/*.yaml"
  - "**/argocd/**/*.yaml"
trigger: glob
globs: "**/Chart.yaml, **/values*.yaml, **/templates/**/*.yaml, **/templates/**/*.tpl, **/k8s/**/*.yaml, **/manifests/**/*.yaml, **/argocd/**/*.yaml"
---

# Kubernetes Preferences

- Set CPU and memory requests, and a memory limit equal to the memory request.
  Set no CPU limit unless the namespace requires one, because limits throttle.
- Keep shared dependencies such as a database out of readiness probes. One outage
  would remove every pod from the Service.
- Write disruption budgets with `maxUnavailable`, never 0. `minAvailable: 1` blocks
  node drains when only one replica runs.
- Unless the workload cannot support it, meet the Restricted Pod Security Standard,
  set `readOnlyRootFilesystem: true` and `automountServiceAccountToken: false`, and
  spread replicas across zones. Say which of these you left out and why.
- After changing a chart, run `helm lint` and `helm template` with each affected
  values file, and check the rendered output.
