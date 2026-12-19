# 5.0.12

- Update cert-manager to v1.22.0 after validating v1.21.4 on the NAS.
- Pin all five cert-manager images by digest and retain the existing Helm CRD installation mode.
- Omit only the four issuerRef selectableFields lists for Kubernetes 1.26.
