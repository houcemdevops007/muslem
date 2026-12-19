{{- define "muslem-api.name" -}}{{ .Release.Name }}{{- end -}}
{{- define "muslem-api.labels" -}}
app.kubernetes.io/name: muslem-api
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Values.image.tag | quote }}
app.kubernetes.io/part-of: muslem
{{- end -}}
{{- define "muslem-api.selector" -}}
app.kubernetes.io/name: muslem-api
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
