# Microservices with Kong API Gateway, Kubernetes, and Docker

This repository contains a sample implementation of a **microservices architecture** for an **Order** and **Payment** service using:

- **ASP.NET Core** (C#) for building the microservices
- **Kong API Gateway** to manage and route API traffic
- **Docker** for containerization
- **Kubernetes (K8s)** for orchestration and scaling

The application demonstrates how to set up microservices, expose APIs through Kong API Gateway, and deploy the entire stack using **Docker** and **Kubernetes**.

## Architecture Overview

### Microservices:
- **Order Service**: Handles order-related operations.
- **Payment Service**: Manages payment processing.

### Kong API Gateway:
Kong is used as an API Gateway to route requests to different services based on the URL, and it can also handle features like:
- Authentication
- Rate limiting
- Logging and monitoring

### Kubernetes (K8s):
The services are containerized with Docker and orchestrated using Kubernetes. The services are deployed to a Kubernetes cluster, ensuring scalability and high availability.

### Docker:
Each service (Order and Payment) is containerized into individual Docker containers for easy deployment and scalability.

## Getting Started
### Prerequisites

To run this project locally or deploy it to a cloud environment, you’ll need the following tools:

- [Docker](https://www.docker.com/get-started) – Used to build and run containers.  
- [Kubernetes](https://kubernetes.io/docs/setup/) – Required for orchestrating and managing containers.  

  📖 For step-by-step Kubernetes cluster setup with **kubeadm**, see this guide:  
  [Kubernetes Cookbook – Launch Your Cluster with kubeadm](https://github.com/manikandanramasamy/Kubernetes-Cookbook/tree/main/1.Launch%20Your%20Kubernetes%20Cluster%20with%20kubeadm)  

- [Helm](https://helm.sh/) – Package manager for deploying services on Kubernetes.  

  Install Helm with:
  ```bash
  curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
  ```
 - [Kong API Gateway](https://konghq.com/) - For routing requests to backend services.
   
   Add the Kong Helm repository:
   ```bash
        helm repo add kong https://charts.konghq.com
        helm repo update
    ```
    Verify the available Kong charts:
   ```bash
      helm search repo kong
    ```   
    Example output:
    ```bash
    kong/kong               2.51.0          3.9             The Cloud-Native Ingress and API-management
    kong/kong-operator      0.0.4           2.0.0-alpha.3   Deploy Kong Operator
    kong/gateway-operator   0.6.1           1.6             Deploy Kong Gateway Operator
    kong/ingress            0.21.0          3.9             Deploy Kong Ingress Controller and Kong Gateway
    ```  
### Initializing Kong API Gateway

If running locally, you don’t need a load balancer. Instead, expose the proxy as a NodePort.

For more configuration options, refer to Kong [Helm Chart values.yaml](https://github.com/Kong/charts/blob/main/charts/kong/values.yaml?utm_source=chatgpt.com)

Install Kong locally with NodePort and DB-less mode:
 ```bash
helm install kong kong/kong \
  -n kong --create-namespace \
  --version 2.47.0 \
  --set proxy.type=NodePort \
  --set env.database=off
 ``` 
Example output:
 ```bash
NAME: kong
LAST DEPLOYED: Tue Sep  2 09:55:22 2025
NAMESPACE: kong
STATUS: deployed
REVISION: 1
TEST SUITE: None
NOTES:
To connect to Kong, please execute the following commands:
HOST=$(kubectl get nodes --namespace kong -o jsonpath='{.items[0].status.addresses[0].address}')
PORT=$(kubectl get svc --namespace kong kong-kong-proxy -o jsonpath='{.spec.ports[0].nodePort}')
export PROXY_IP=${HOST}:${PORT}
curl $PROXY_IP

Once installed, please follow along the getting started guide to start using
Kong: https://docs.konghq.com/kubernetes-ingress-controller/latest/guides/getting-started/

WARNING: Kong Manager will not be functional because the Admin API is not
enabled. Setting both .admin.enabled and .admin.http.enabled and/or
.admin.tls.enabled to true to enable the Admin API over HTTP/TLS.
 ``` 

##

> [!NOTE]  
>  At this stage, our Kong API Gateway, Kubernetes cluster, and Helm setup are ready. Next, we’ll begin deploying our microservices and configure Kong API Gateway with authorization and rate limiting.

#### Clone the Repository
```bash
git clone https://github.com/manikandanramasamy/DotNetCore-Microservices-Kong-K8s.git
cd DotNetCore-Microservices-Kong-K8s
```
## Deployment Steps

> [!NOTE]  
> All Kubernetes YAML manifests used in this project are located in the cloned repository under:  
> **`microservice-k8s-kong/K8S`**


### 1. Create Namespace

```powershell
kubectl apply -f NameSpaces.yaml
```

### 2. Deploy Microservices

Apply your microservice deployments and services .

```powershell
kubectl apply -f Deployments.yaml
```

```powershell
kubectl apply -f Services.yaml
```

> [!NOTE]  
> All Kong YAML manifests used in this project are located in the cloned repository under:  
> **`microservice-k8s-kong/Kong`**

### 3. Create Kong API Key Secret

```powershell
kubectl apply -f KongSecret.yaml
```

> [!NOTE]  
> When creating the Kong API key secret, ensure you define the key properly:  
> - `key: api-key` → This value will be used by your `KongPlugin` (e.g., `key-auth`) to authenticate requests.  


### 4. Configure Kong Plugins

```powershell
kubectl apply -f KongAuthPlugin.yaml
```
```powershell
kubectl apply -f KongRateLimitPlugin.yaml
```
### 5. Create Kong Consumer

```powershell
kubectl apply -f KongConsumer.yaml
```
### 6. Set Up Ingress

```powershell
kubectl apply -f Ingress.yaml
```

> [!NOTE]  
> In **Ingress.yaml**, make sure to update the plugin details:  
> - `konghq.com/plugins: <auth-plugin-name>, <ratelimit-plugin-name>` → Use the names of the KongPlugin resources you created.  
> - `konghq.com/methods: "GET, POST"` → Define the HTTP methods your service should support.  


### 7. Verify Setup

- List services:
  ```powershell
  kubectl get svc -n microservice-k8s-kong
  ```
- Check Ingress:
  ```powershell
  kubectl get ingress -n microservice-k8s-kong
  kubectl describe ingress microservice-ingress -n microservice-k8s-kong
  ```

### 8. Test API Access

Use the API key from your secret to access the endpoints via Kong.

> [!NOTE]  
> To access the Kong proxy for your services, use the following URLs:  
> ```
> http://<node-ip>:<node-port>/payment/api/v1/about
> ```  
> ```
> http://<node-ip>:<node-port>/order/api/v1/about
> ```  
>
> **How to get the Node IP:**  
> - For Kubernetes clusters:  
> ```bash
> kubectl get nodes -o wide
> ```  
> - Use the **INTERNAL-IP** of the master node as your `<node-ip>`.  
>
> **How to get the Kong proxy NodePort:**  
> ```bash
> kubectl get svc -n kong -o wide
> ```  
> - Look for the service **kong-kong-proxy** in the output.  
> - In the `PORT(S)` column, find the mapping `80:<NodePort>` for HTTP or `443:<NodePort>` for HTTPS.  
> - Use this `<NodePort>` in the URL above to access your services.

### Using HTTP request format (generic)  

```markdown
GET /payment/api/v1/about HTTP/1.1
Host: <node-ip>:<node-port>
apikey: api-key
``` 

```bash
curl -X GET "http://<node-ip>:<node-port>/payment/api/v1/about" \
  -H "apikey: api-key"
``` 

#### Test kong rate limit
To simulate rate limiting, repeatedly send requests to the endpoint using a loop. Once the configured limit is exceeded, Kong will respond with HTTP 429 Too Many Requests. 
```bash
for i in {1..10}; do
  curl -X GET "http://<node-ip>:<node-port>/payment/api/v1/about" \
    -H "apikey: api-key"
   sleep 1   # 1 second delay
done
``` 
Replace 10 with a number high enough to exceed your rate limit.

Once the limit is hit, Kong will start returning:
```
HTTP/1.1 429 Too Many Requests
``` 
---

## Scale a Deployment

To scale the `microservice-k8s-kong` deployment to 2 replicas in the `orderservice` namespace, use:

```powershell
kubectl scale deployment orderservice --replicas=2 -n microservice-k8s-kong
```

This increases or decreases the number of pods for the `orderservice` deployment.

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
   kubectl rollout status deployment <deployment-name> -n microservice-k8s-kong
   ```
4. **Undo a rollout if needed:**
   ```powershell
   kubectl rollout undo deployment <deployment-name> -n microservice-k8s-kong
   ```

Kubernetes will update pods one by one, minimizing downtime even on a single-node cluster.

## Notes

- Update service names in `Ingress.yaml` to match your actual microservice service names.
- Each consumer should have a unique API key.
- Kong plugins can be customized in `KongAuthPlugin.yaml`.

---

**For troubleshooting:**  
- Ensure all resources are in the `microservice-k8s-kong` namespace.
- Use `kubectl logs` and `kubectl describe` for debugging.
- Force-Delete (For Kubernetes): If you're using Kubernetes, the most common way to resolve a stuck pod is to force-delete it. This bypasses the graceful shutdown period and immediately removes the pod.
    ```powershell
    kubectl delete pod <pod-name> --grace-period=0 --force -n <namespace-name>
    ```