# Kubernetes 1.26 compatibility variant

The Certificate, CertificateRequest, Order and Challenge CRDs omit their issuerRef selectableFields lists for Kubernetes 1.26. The upstream validation schemas are retained. The five upstream images are pinned by digest. Kubernetes 1.26 is outside the upstream support range.

Chart 5.0.11 uses cert-manager v1.21.4 and keeps the existing Helm CRD mode. The image helper refreshes known earlier pins while preserving the resolution of other image references.

Upgrade to v1.21.4 before v1.22.0. Use v1.21.4 for a rollback from v1.22.0. The rollback keeps an existing implicit P-384 certificate eligible to stay Ready.

[Upstream upgrade and rollback notes](https://cert-manager.io/docs/releases/upgrading/upgrading-1.21-1.22/)
