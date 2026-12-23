{{- define "intermediate.fullname" -}}
{{- .Release.Name -}}
{{- end -}}
{{- define "intermediate.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name | quote }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}
