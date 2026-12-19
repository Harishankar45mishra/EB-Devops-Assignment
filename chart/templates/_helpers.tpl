{{/*
Chart Name
*/}}
{{- define "eb-devops-service.name" -}}
{{- .Chart.Name -}}
{{- end }}

{{/*
Full Name
*/}}
{{- define "eb-devops-service.fullname" -}}
{{- .Release.Name -}}
{{- end }}
