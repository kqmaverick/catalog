# 5.0.11

- Establish cert-manager v1.21.4 as the rollback target for the v1.22 upgrade.
- Pin all five cert-manager images by digest and retain the existing Helm CRD installation mode.
- Omit only the four issuerRef selectableFields lists for Kubernetes 1.26.
