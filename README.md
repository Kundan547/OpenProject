# Custom OpenProject Helm Chart

A production-ready, fully configurable Helm chart for OpenProject with external PostgreSQL support.

## Features

- ✅ **External PostgreSQL Only** - Integrates with existing PostgreSQL (no bundled database)
- ✅ **Existing Secret Support** - Uses your existing `existing-postgres-secret` by default
- ✅ **Fully Configurable** - Everything controlled from `values.yaml` only
- ✅ **NodePort Service** - Easy local testing via `localhost:<nodePort>`
- ✅ **Optional Persistence** - PVC/PV support with custom storage classes
- ✅ **Health Probes** - Liveness and readiness probes configured
- ✅ **Rolling Updates** - Smooth deployments with configurable strategy
- ✅ **Production-Ready Templates** - Deployment, Service, ConfigMap, Secret, Ingress, PVC, PV, _helpers.tpl, NOTES.txt

## Chart Structure

```
custom-openproject/
├── Chart.yaml              # Chart metadata
├── values.yaml             # Default configuration values
├── README.md               # This file
└── templates/
    ├── _helpers.tpl        # Helper template functions
    ├── NOTES.txt           # Post-install instructions
    ├── deployment.yaml     # OpenProject Deployment
    ├── service.yaml        # NodePort Service
    ├── configmap.yaml      # ConfigMap for configuration
    ├── secret.yaml         # Secret (optional, for custom credentials)
    ├── pvc.yaml            # PersistentVolumeClaim (optional)
    ├── pv.yaml             # PersistentVolume (optional)
    └── ingress.yaml        # Ingress (disabled by default)
```

## Quick Start

### Prerequisites

- Kubernetes cluster
- Helm 3.x
- External PostgreSQL running (with `existing-postgres-secret` created)

### 1. Verify PostgreSQL Setup

```bash
# Check PostgreSQL service
kubectl get svc postgres -n default

# Verify the existing secret with credentials
kubectl get secret existing-postgres-secret -n default
kubectl describe secret existing-postgres-secret -n default
```

### 2. Deploy OpenProject

```bash
# Install with default values (uses existing-postgres-secret)
helm install openproject ./custom-openproject -n default

# Or use custom values file
helm install openproject ./custom-openproject -n default -f custom-values.yaml
```

### 3. Access OpenProject

```bash
# Get the NodePort
kubectl get svc openproject-custom-openproject -n default

# Access in browser
http://localhost:30080
```

## Configuration

### Default: Using Existing PostgreSQL Secret

The chart is pre-configured to use your existing `existing-postgres-secret`:

```yaml
externalPostgres:
  enabled: true
  host: postgres              # PostgreSQL service name
  port: 5432
  sslmode: disable
  useExistingSecret: true     # ✅ Uses existing secret
  existingSecret:
    name: existing-postgres-secret
    usernameKey: POSTGRES_USER
    passwordKey: POSTGRES_PASSWORD
    databaseKey: POSTGRES_DB
```

### Customization Examples

#### Custom NodePort

```yaml
service:
  nodePort: 31080
```

#### Enable Persistence

```yaml
persistence:
  enabled: true
  size: 10Gi
  storageClass: local-path
```

#### Add Environment Variables

```yaml
env:
  existing:
    - name: RAILS_ENV
      value: production
```

#### Custom Database Credentials (without existing secret)

```yaml
externalPostgres:
  useExistingSecret: false
  user: openproject
  password: "your-password"
  database: openproject_db
```

#### Labels and Annotations

```yaml
podLabels:
  team: platform
  
podAnnotations:
  prometheus.io/scrape: "true"
```

#### Resource Limits

```yaml
resources:
  requests:
    cpu: 200m
    memory: 512Mi
  limits:
    cpu: 2000m
    memory: 2Gi
```

#### Enable Ingress (for production)

```yaml
ingress:
  enabled: true
  hosts:
    - host: openproject.example.com
      paths:
        - path: /
          pathType: Prefix
```

## Common Operations

### Validate Chart

```bash
helm lint ./custom-openproject
```

### View Rendered Templates

```bash
helm template openproject ./custom-openproject
helm template openproject ./custom-openproject -f values-custom.yaml
```

### Dry-run Installation

```bash
helm install openproject ./custom-openproject -n default --dry-run --debug
```

### Upgrade Deployment

```bash
helm upgrade openproject ./custom-openproject -n default
```

### Uninstall

```bash
helm uninstall openproject -n default
```

### Check Deployment Status

```bash
kubectl get pods -l app.kubernetes.io/instance=openproject -n default
kubectl logs -l app.kubernetes.io/instance=openproject -n default
```

## Troubleshooting

### Pod not starting

```bash
# Check pod logs
kubectl logs -l app.kubernetes.io/instance=openproject -n default

# Describe pod for events
kubectl describe pod <pod-name> -n default
```

### Database connection issues

```bash
# Verify secret exists and has correct keys
kubectl describe secret existing-postgres-secret -n default

# Check env vars injected into pod
kubectl exec -it <pod-name> -n default -- env | grep DB_
```

### Service not accessible

```bash
# Verify service and endpoints
kubectl get svc openproject-custom-openproject -n default
kubectl get endpoints openproject-custom-openproject -n default
```

## All Configuration Options

See `values.yaml` for complete list of configurable fields:

- **Image**: repository, tag, pullPolicy
- **Replicas**: replicaCount
- **Service**: type, port, targetPort, nodePort
- **Ingress**: enabled, hosts, paths, tls, annotations
- **Persistence**: enabled, size, storageClass, accessModes, mountPath
- **PV**: enabled, hostPath, size
- **Resources**: requests, limits (CPU, memory)
- **Health Probes**: liveness, readiness
- **Deployment Strategy**: type, rollingUpdate
- **Node Scheduling**: nodeSelector, tolerations, affinity
- **ConfigMap**: enabled, data
- **Secret**: enabled, stringData
- **External PostgreSQL**: host, port, credentials (existing secret or inline)
- **Pod Metadata**: labels, annotations

## Requirements

- Kubernetes 1.20+
- Helm 3.0+
- External PostgreSQL 12+ (via separate Helm chart or installation)
- Existing `existing-postgres-secret` with keys: POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB

## Best Practices

1. **Use Existing Secrets**: Always use `useExistingSecret: true` with pre-created secrets (don't hardcode passwords)
2. **Enable Persistence**: For production, enable PVC to prevent data loss
3. **Set Resource Limits**: Define CPU/memory requests and limits
4. **Health Probes**: Keep enabled for production reliability
5. **Ingress**: Use only with proper TLS certificates in production
6. **Backups**: Regularly backup PostgreSQL database

## Support

- OpenProject: https://www.openproject.org/
- Kubernetes: https://kubernetes.io/
- Helm: https://helm.sh/

---

Chart Version: 0.1.0 | OpenProject Version: 11.4.7 | Created: 2025-12-12
  --set auth.password=your_secure_password \
  --set auth.database=openproject \
  -n openproject --create-namespace
```

### 2. Deploy OpenProject

```bash
# Create namespace
kubectl create namespace openproject

# Deploy OpenProject with default values (NodePort on port 30080)
helm install openproject ./custom-openproject \
  -n openproject \
  --set externalPostgres.password=your_secure_password
```

### 3. Access OpenProject Locally

```bash
# Get the NodePort
kubectl get svc -n openproject

# Access via browser
http://localhost:30080
```

## Configuration Examples

### Example 1: Basic Local Testing

```bash
helm install openproject ./custom-openproject \
  -n openproject \
  --set externalPostgres.host=postgres \
  --set externalPostgres.port=5432 \
  --set externalPostgres.user=openproject \
  --set externalPostgres.password=mypassword \
  --set externalPostgres.database=openproject \
  --set service.nodePort=30080
```

### Example 2: With Persistent Storage

```bash
helm install openproject ./custom-openproject \
  -n openproject \
  -f values.yaml \
  --set externalPostgres.password=mypassword \
  --set persistence.enabled=true \
  --set persistence.size=10Gi \
  --set persistence.storageClass=standard
```

### Example 3: With Custom Resources

```bash
helm install openproject ./custom-openproject \
  -n openproject \
  -f values.yaml \
  --set externalPostgres.password=mypassword \
  --set resources.requests.cpu=200m \
  --set resources.requests.memory=512Mi \
  --set resources.limits.cpu=2000m \
  --set resources.limits.memory=2Gi
```

### Example 4: With ConfigMap and Secret Data

**custom-values.yaml:**
```yaml
externalPostgres:
  host: postgres
  port: 5432
  user: openproject
  password: mypassword
  database: openproject

configMap:
  enabled: true
  data:
    RAILS_ENV: production
    OPENPROJECT_PLUGINS__INTEGRATED_AGILE_BOARD: "true"

secret:
  enabled: true
  stringData:
    OPENPROJECT_SECRET_KEY_BASE: "your-secret-key-here"
    OPENPROJECT_SMTP_ADDRESS: "smtp.example.com"

persistence:
  enabled: true
  size: 15Gi
```

```bash
helm install openproject ./custom-openproject \
  -n openproject \
  -f custom-values.yaml
```

## All Available Configuration Options

### Image Settings
- `image.repository`: Docker image repository
- `image.tag`: Docker image tag
- `image.pullPolicy`: Image pull policy (IfNotPresent, Always, Never)

### Service
- `service.type`: Service type (NodePort)
- `service.port`: Service port (80)
- `service.targetPort`: Container port (3000)
- `service.nodePort`: NodePort for local access (30080)
- `service.annotations`: Service annotations
- `service.labels`: Service labels

### External PostgreSQL
- `externalPostgres.enabled`: Enable external Postgres (true)
- `externalPostgres.host`: PostgreSQL host
- `externalPostgres.port`: PostgreSQL port
- `externalPostgres.user`: Database user
- `externalPostgres.password`: Database password
- `externalPostgres.database`: Database name
- `externalPostgres.sslmode`: SSL mode (disable)

### Persistence
- `persistence.enabled`: Enable PVC
- `persistence.storageClass`: Storage class name
- `persistence.accessModes`: Access modes
- `persistence.size`: PVC size
- `persistence.mountPath`: Mount path in container
- `persistence.existingClaim`: Use existing PVC

### PersistentVolume (Optional)
- `pv.enabled`: Enable PV creation
- `pv.name`: PV name
- `pv.hostPath`: Host path for local testing
- `pv.storageClass`: Storage class
- `pv.size`: PV size

### Resources
- `resources.requests.cpu`: CPU request
- `resources.requests.memory`: Memory request
- `resources.limits.cpu`: CPU limit
- `resources.limits.memory`: Memory limit

### Probes
- `probes.liveness.enabled`: Enable liveness probe
- `probes.liveness.path`: Probe path
- `probes.liveness.port`: Probe port
- `probes.liveness.initialDelaySeconds`: Initial delay
- `probes.readiness.enabled`: Enable readiness probe

### Pod Configuration
- `replicaCount`: Number of replicas
- `nodeSelector`: Node selector labels
- `tolerations`: Tolerations for taints
- `affinity`: Pod affinity rules
- `podAnnotations`: Pod annotations
- `podLabels`: Custom pod labels
- `strategy.type`: Deployment strategy (RollingUpdate)

### ConfigMap and Secret
- `configMap.enabled`: Enable ConfigMap
- `configMap.data`: ConfigMap data
- `secret.enabled`: Enable Secret
- `secret.stringData`: Secret data

### Environment Variables
- `env.existing`: Custom env variables list

## Uninstall

```bash
helm uninstall openproject -n openproject
```

## Notes

- All settings are defined in `values.yaml` with no hardcoding in templates
- External PostgreSQL is **required** (no embedded database support)
- Ingress is disabled by default; enable in values.yaml if needed
- NodePort is the default service type for local testing
- Persistent storage is optional and can be enabled via values
- All templates respect the `nameOverride` and `fullnameOverride` settings

## Troubleshooting

### Check Pod Status
```bash
kubectl get pods -n openproject
kubectl describe pod <pod-name> -n openproject
kubectl logs <pod-name> -n openproject
```

### Check Service and Access
```bash
kubectl get svc -n openproject
kubectl port-forward svc/custom-openproject-release-name 8080:80 -n openproject
# Then access http://localhost:8080
```

### Verify Environment Variables
```bash
kubectl exec -it <pod-name> -n openproject -- env | grep DB_
```

## License

This Helm chart is provided as-is for OpenProject deployment.
