{{- define "custom-openproject.name" -}}
{{- default .Chart.Name .Values.nameOverride -}}
{{- end -}}

{{- define "custom-openproject.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else if .Values.nameOverride }}
{{- printf "%s-%s" .Values.nameOverride .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else }}
{{- printf "%s-%s" .Chart.Name .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/* Valid Kubernetes label-safe chart name */}}
{{- define "custom-openproject.chart" -}}
{{ printf "%s-%s" .Chart.Name (.Chart.Version | replace "+" "_" ) }}
{{- end -}}

{{/* Common base labels */}}
{{- define "custom-openproject.labels" -}}
helm.sh/chart: {{ include "custom-openproject.chart" . }}
app.kubernetes.io/name: {{ include "custom-openproject.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/* Labels for selector */}}
{{- define "custom-openproject.selectorLabels" -}}
app.kubernetes.io/name: {{ include "custom-openproject.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/* Pod Labels */}}
{{- define "custom-openproject.podLabels" -}}
{{- include "custom-openproject.labels" . | nindent 4 }}
{{- with .Values.podLabels }}
{{- toYaml . | nindent 4 }}
{{- end }}
{{- end -}}

{{/* ConfigMap + Secret envFrom */}}
{{- define "custom-openproject.envFrom" -}}
{{- if .Values.configMap.enabled }}
- configMapRef:
    name: {{ include "custom-openproject.fullname" . }}-config
{{- end }}
{{- if .Values.secret.enabled }}
- secretRef:
    name: {{ include "custom-openproject.fullname" . }}-secret
{{- end }}
{{- end -}}

{{/* Environment variables */}}
{{- define "custom-openproject.env" -}}

{{/* Custom ENV vars from .Values */}}
{{- range .Values.env.existing }}
- name: {{ .name }}
  {{- if hasKey . "valueFrom" }}
  valueFrom:
{{ toYaml .valueFrom | indent 4 }}
  {{- else }}
  value: {{ .value | quote }}
  {{- end }}
{{- end }}

{{/* External Postgres */}}
{{- if .Values.externalPostgres.enabled }}
- name: DB_HOST
  value: {{ .Values.externalPostgres.host | quote }}

- name: DB_PORT
  value: {{ printf "%v" .Values.externalPostgres.port | quote }}

{{- if .Values.externalPostgres.useExistingSecret }}

- name: DB_NAME
  valueFrom:
    secretKeyRef:
      name: {{ .Values.externalPostgres.existingSecret.name | quote }}
      key: {{ .Values.externalPostgres.existingSecret.databaseKey | quote }}

- name: DB_USER
  valueFrom:
    secretKeyRef:
      name: {{ .Values.externalPostgres.existingSecret.name | quote }}
      key: {{ .Values.externalPostgres.existingSecret.usernameKey | quote }}

- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .Values.externalPostgres.existingSecret.name | quote }}
      key: {{ .Values.externalPostgres.existingSecret.passwordKey | quote }}

{{- else }}

- name: DB_NAME
  value: {{ .Values.externalPostgres.database | quote }}

- name: DB_USER
  value: {{ .Values.externalPostgres.user | quote }}

- name: DB_PASSWORD
  value: {{ .Values.externalPostgres.password | quote }}

{{- end }}
{{- end }}

{{- end -}}
