{{/*
Expand the name of the chart.
*/}}
{{- define "vlo-services.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "vlo-services.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "vlo-services.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "vlo-services.labels" -}}
helm.sh/chart: {{ include "vlo-services.chart" . }}
{{ include "vlo-services.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "vlo-services.selectorLabels" -}}
app.kubernetes.io/name: {{ include "vlo-services.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Service specific labels
*/}}
{{- define "vlo-services.serviceLabels" -}}
{{- $serviceName := .serviceName -}}
app.kubernetes.io/name: {{ $serviceName }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: {{ $serviceName }}
helm.sh/chart: {{ include "vlo-services.chart" .root }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "vlo-services.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "vlo-services.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Common environment variables for Spring Boot services
*/}}
{{- define "vlo-services.springEnv" -}}
- name: SERVER_PORT
  value: {{ .serverPort | quote }}
{{- if .contextPath }}
- name: SERVER_SERVLET_CONTEXT-PATH
  value: {{ .contextPath | quote }}
{{- end }}
- name: SPRING_DATASOURCE_URL
  value: "jdbc:postgresql://{{ .Values.commonConfig.database.host }}:{{ .Values.commonConfig.database.port }}/{{ .database.name }}"
- name: SPRING_DATASOURCE_USERNAME
  value: {{ .Values.commonConfig.database.username | quote }}
- name: SPRING_DATASOURCE_PASSWORD
  value: {{ .Values.commonConfig.database.password | quote }}
- name: SPRING_JPA_HIBERNATE_DDL-AUTO
  value: "update"
- name: SPRING_JPA_PROPERTIES_HIBERNATE_DIALECT
  value: "org.hibernate.dialect.PostgreSQLDialect"
- name: SPRING_JPA_OPEN-IN-VIEW
  value: "false"
- name: SPRING_JPA_SHOW-SQL
  value: "true"
- name: SPRING_SECURITY_PUBLIC-PATHS
  value: {{ .Values.commonConfig.security.publicPaths | quote }}
- name: SPRINGDOC_API-DOCS_PATH
  value: "/swagger-ui/api-docs"
- name: MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE
  value: {{ .Values.commonConfig.management.endpoints.exposure | quote }}
- name: MANAGEMENT_ENDPOINT_HEALTH_SHOW-DETAILS
  value: {{ .Values.commonConfig.management.health.showDetails | quote }}
- name: MANAGEMENT_ENDPOINT_PROMETHEUS_ACCESS
  value: {{ .Values.commonConfig.management.prometheus.access | quote }}
- name: MANAGEMENT_HEALTH_SSL_ENABLED
  value: "false"
- name: MANAGEMENT_HEALTH_PING_ENABLED
  value: "false"
- name: MANAGEMENT_HEALTH_DISKSPACE_ENABLED
  value: "false"
{{- end }}

{{/*
Common Kafka environment variables
*/}}
{{- define "vlo-services.kafkaEnv" -}}
- name: SPRING_KAFKA_BOOTSTRAP-SERVERS
  value: {{ .Values.commonConfig.kafka.bootstrapServers | quote }}
- name: SPRING_KAFKA_PRODUCER_RETRIES
  value: {{ .Values.commonConfig.kafka.retries | quote }}
- name: SPRING_KAFKA_PRODUCER_BATCH-SIZE
  value: {{ .Values.commonConfig.kafka.batchSize | quote }}
- name: SPRING_KAFKA_PRODUCER_BUFFER-MEMORY
  value: {{ .Values.commonConfig.kafka.bufferMemory | quote }}
- name: SPRING_KAFKA_PRODUCER_KEY-SERIALIZER
  value: {{ .Values.commonConfig.kafka.keySerializer | quote }}
- name: SPRING_KAFKA_PRODUCER_VALUE-SERIALIZER
  value: {{ .Values.commonConfig.kafka.valueSerializer | quote }}
{{- end }}

{{/*
Common Redis environment variables
*/}}
{{- define "vlo-services.redisEnv" -}}
- name: SPRING_REDIS_HOST
  value: {{ .Values.commonConfig.redis.host | quote }}
- name: SPRING_REDIS_PORT
  value: {{ .Values.commonConfig.redis.port | quote }}
- name: SPRING_REDIS_TIMEOUT
  value: {{ .Values.commonConfig.redis.timeout | quote }}
- name: SPRING_REDIS_LETTUCE_POOL_MAX-ACTIVE
  value: {{ .Values.commonConfig.redis.lettuce.pool.maxActive | quote }}
- name: SPRING_REDIS_LETTUCE_POOL_MAX-IDLE
  value: {{ .Values.commonConfig.redis.lettuce.pool.maxIdle | quote }}
- name: SPRING_REDIS_LETTUCE_POOL_MIN-IDLE
  value: {{ .Values.commonConfig.redis.lettuce.pool.minIdle | quote }}
{{- end }}

{{/*
Common MinIO environment variables
*/}}
{{- define "vlo-services.minioEnv" -}}
- name: MINIO_URL
  value: {{ .Values.commonConfig.minio.url | quote }}
- name: MINIO_ACCESSKEY
  value: {{ .Values.commonConfig.minio.accessKey | quote }}
- name: MINIO_SECRETKEY
  value: {{ .Values.commonConfig.minio.secretKey | quote }}
- name: MINIO_BUCKETNAME
  value: {{ .Values.commonConfig.minio.bucketName | quote }}
{{- end }}

{{/*
Common application services environment variables
*/}}
{{- define "vlo-services.servicesEnv" -}}
- name: SERVICES_SCORE_URL
  value: {{ .Values.commonConfig.services.scoreUrl | quote }}
- name: APP_SERVICES_SCORE-SERVICE_URL
  value: {{ .Values.commonConfig.services.scoreUrl | quote }}
- name: APP_SERVICES_OTP-SERVICE_URL
  value: {{ .Values.commonConfig.services.otpUrl | quote }}
- name: APP_SERVICES_ORY-SERVICE_URL
  value: {{ .Values.commonConfig.services.oryUrl | quote }}
- name: APP_SERVICES_ORY-SERVICE-PRIVATE_URL
  value: {{ .Values.commonConfig.services.oryPrivateUrl | quote }}
- name: APP_ENCRYPTION_KEY
  value: {{ .Values.commonConfig.security.encryptionKey | quote }}
{{- end }} 