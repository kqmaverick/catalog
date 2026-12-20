{{- define "recyclarr.webui" -}}
  {{- $web := .Values.webui -}}
  {{- $ingress := .Values.ingress.main -}}
  {{- if $web.enabled -}}
    {{- if not $ingress.enabled -}}
      {{- fail "Recyclarr Web UI requires the Main Ingress to be enabled" -}}
    {{- end -}}
    {{- $hosts := $ingress.hosts | default list -}}
    {{- if ne (len $hosts) 1 -}}
      {{- fail "Recyclarr Web UI requires one Main Ingress hostname" -}}
    {{- end -}}
    {{- $rule := first $hosts -}}
    {{- $host := tpl (required "Recyclarr Web UI requires an ingress hostname" $rule.host) . -}}
    {{- if not (regexMatch "^[a-zA-Z0-9.-]+$" $host) -}}
      {{- fail "Recyclarr Web UI requires a plain DNS hostname" -}}
    {{- end -}}
    {{- $paths := $rule.paths | default list -}}
    {{- $path := first $paths | default dict -}}
    {{- if or (ne (len $paths) 1) (ne ($path.path | default "/") "/") (ne ($path.pathType | default "Prefix") "Prefix") $path.overrideService -}}
      {{- fail "Recyclarr Web UI requires a single root Prefix path to the chart service" -}}
    {{- end -}}
    {{- $hasTLS := dig "certManager" "enabled" false ($ingress.integrations | default dict) -}}
    {{- range $ingress.tls -}}
      {{- if or .secretName .certificateIssuer .clusterCertificate -}}
        {{- range .hosts -}}
          {{- if eq (tpl . $) $host -}}
            {{- $hasTLS = true -}}
          {{- end -}}
        {{- end -}}
      {{- end -}}
    {{- end -}}
    {{- if not $hasTLS -}}
      {{- fail "Recyclarr Web UI Main Ingress requires TLS for its hostname" -}}
    {{- end -}}
    {{- $oidc := $web.oidc -}}
    {{- $issuer := trimSuffix "/" ($oidc.issuer | trim) -}}
    {{- if not (regexMatch "^https://[^/?#@ ]+(/[^?# ]*)?$" $issuer) -}}
      {{- fail "Recyclarr Web UI requires an HTTPS OIDC issuer URL" -}}
    {{- end -}}
    {{- $service := .Values.service.webui -}}
    {{- $_ := set $service "enabled" true -}}
    {{- $primaryService := true -}}
    {{- range $name, $other := .Values.service -}}
      {{- if and (ne $name "webui") $other.enabled $other.primary -}}
        {{- $primaryService = false -}}
      {{- end -}}
    {{- end -}}
    {{- $primaryIngress := true -}}
    {{- range $name, $other := .Values.ingress -}}
      {{- if and (ne $name "main") $other.enabled $other.primary -}}
        {{- $primaryIngress = false -}}
      {{- end -}}
    {{- end -}}
    {{- $_ := set $service "primary" $primaryService -}}
    {{- $_ := set $ingress "primary" $primaryIngress -}}
    {{- $_ := set $ingress "targetSelector" (dict "webui" "http") -}}
    {{- $env := .Values.workload.main.podSpec.containers.main.env -}}
    {{- $_ := set $env "RECYCLARR_AUTH_OIDC_ISSUER" $issuer -}}
    {{- $_ := set $env "RECYCLARR_AUTH_OIDC_CLIENT_ID" (required "Recyclarr Web UI requires an OIDC client ID" $oidc.clientID) -}}
    {{- $_ := set $env "RECYCLARR_AUTH_OIDC_REDIRECT_URL" (printf "https://%s/api/v1/auth/oidc/callback" $host) -}}
    {{- $secret := required "Recyclarr Web UI requires a client Secret name" $oidc.clientSecretName -}}
    {{- $key := required "Recyclarr Web UI requires a client Secret key" $oidc.clientSecretKey -}}
    {{- $_ := set $env "RECYCLARR_AUTH_OIDC_CLIENT_SECRET" (dict "secretKeyRef" (dict "name" $secret "key" $key "expandObjectName" false)) -}}
    {{- if and $oidc.allowedSubject $oidc.allowedEmail -}}
      {{- fail "Set either one Recyclarr OIDC subject or one verified email" -}}
    {{- end -}}
    {{- with $oidc.allowedSubject -}}
      {{- $_ := set $env "RECYCLARR_AUTH_OIDC_ALLOWED_SUBJECT" . -}}
    {{- end -}}
    {{- with $oidc.allowedEmail -}}
      {{- $_ := set $env "RECYCLARR_AUTH_OIDC_ALLOWED_EMAIL" . -}}
    {{- end -}}
  {{- else if $ingress.enabled -}}
    {{- fail "Enable the Recyclarr Web UI with OIDC before enabling its Main Ingress" -}}
  {{- else -}}
    {{- $_ := unset .Values.service "webui" -}}
  {{- end -}}
{{- end -}}
