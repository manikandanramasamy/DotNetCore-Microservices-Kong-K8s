# MicroServiceDemo Kubernetes & Kong Setup

This guide explains how to deploy microservices with Kong API Gateway in Kubernetes, including authentication and rate limiting.

## Prerequisites

- Kubernetes cluster (local or cloud)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- Kong Ingress Controller installed in your cluster

## Files Overview

- `04-kong-secret.yaml`: Defines the API key secret for Kong authentication.
- `05-kong-consumer.yaml`: Creates a Kong consumer and links it to the API key.
- `06-kong-plugin.yaml`: Configures Kong plugins (auth, rate limiting).
- `07-ingress.yaml`: Sets up Ingress rules for your microservices.

## Deployment Steps

### 1. Create Namespace

```powershell
kubectl create namespace microservice-demo
```

### 2. Deploy Microservices

Apply your microservice deployments and services (not shown here).

### 3. Create Kong API Key Secret

```powershell
kubectl apply -f 04-kong-secret.yaml
```

### 4. Create Kong Consumer

```powershell
kubectl apply -f 05-kong-consumer.yaml
```

### 5. Configure Kong Plugins

```powershell
kubectl apply -f 06-kong-plugin.yaml
```

### 6. Set Up Ingress

```powershell
kubectl apply -f 07-ingress.yaml
```

### 7. Verify Setup

- List services:
  ```powershell
  kubectl get svc -n microservice-demo
  ```
- Check Ingress:
  ```powershell
  kubectl get ingress -n microservice-demo
  kubectl describe ingress microservice-demo-ingress -n microservice-demo
  ```

### 8. Test API Access

Use the API key from your secret to access the endpoints via Kong.

## Scale a Deployment

To scale the `ms-orderservice` deployment to 2 replicas in the `microservice-demo` namespace, use:

```powershell
kubectl scale deployment ms-orderservice --replicas=2 -n microservice-demo
```

This increases or decreases the number of pods for the `ms-orderservice` deployment.

## Rolling Update: One Pod at a Time

Kubernetes supports rolling updates, gradually replacing old pods with new ones to ensure zero downtime.  
To perform a rolling update **one pod at a time** (ideal for a single-node cluster), configure your deployment YAML as follows:

```yaml
spec:
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
```

This ensures:
- Only one new pod is created at a time (`maxSurge: 1`)
- No old pods are terminated until a new one is ready (`maxUnavailable: 0`)

**Steps:**

1. **Update your deployment YAML** (e.g., change the container image tag).
2. **Apply the changes:**
   ```powershell
   kubectl apply -f <your-deployment-file>.yaml
   ```
3. **Check the rollout status:**
   ```powershell
   kubectl rollout status deployment <deployment-name> -n microservice-demo
   ```
4. **Undo a rollout if needed:**
   ```powershell
   kubectl rollout undo deployment <deployment-name> -n microservice-demo
   ```

Kubernetes will update pods one by one, minimizing downtime even on a single-node cluster.

## Notes

- Update service names in `07-ingress.yaml` to match your actual microservice service names.
- Each consumer should have a unique API key.
- Kong plugins can be customized in `06-kong-plugin.yaml`.

---

**For troubleshooting:**  
- Ensure all resources are in the `microservice-demo` namespace.
- Use `kubectl logs` and `kubectl describe` for debugging.
