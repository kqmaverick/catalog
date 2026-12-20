# Recyclarr Web UI

Enable **Recyclarr Web UI** under App Configuration and **Main Ingress** under Ingress. Use one HTTPS hostname with a root Prefix path. The chart routes it to the Web UI and API on port 7982.

Register a confidential Authelia client with authorization code, PKCE S256, client_secret_basic, and the openid, profile and email scopes. Set its callback to `https://<hostname>/api/v1/auth/oidc/callback`. Restrict the client to a user or group in Authelia, or set one allowed subject or verified email in Recyclarr. Store the client secret in a namespace-local Kubernetes Secret. The default reference is `recyclarr-oidc`, key `client-secret`. Enter the issuer URL and client ID under Recyclarr Web UI.

Use Recyclarr's native OIDC sign-in on this ingress. The CodeServer add-on keeps its own ingress. Continue editing YAML-managed instances in `recyclarr.yml`.
