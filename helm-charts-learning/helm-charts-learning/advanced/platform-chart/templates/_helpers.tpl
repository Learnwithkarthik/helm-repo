{{- define "advanced.fullname" -}}
{{- .Release.Name -}}
{{- end -}}
{{- define "advanced.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name | quote }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}
