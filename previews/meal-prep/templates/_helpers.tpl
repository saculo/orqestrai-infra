{{/* The image CI pushed for this PR: {{ include "image" (list . "recipes") }} */}}
{{- define "image" -}}
{{- $root := index . 0 -}}
ghcr.io/saculo/meal-prep-{{ index . 1 }}:pr-{{ $root.Values.pr }}-{{ $root.Values.sha }}
{{- end -}}
