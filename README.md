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
- Load balancing
- Authentication
- Rate limiting
- Logging and monitoring

### Kubernetes (K8s):
The services are containerized with Docker and orchestrated using Kubernetes. The services are deployed to a Kubernetes cluster, ensuring scalability and high availability.

### Docker:
Each service (Order and Payment) is containerized into individual Docker containers for easy deployment and scalability.

## Getting Started

### Prerequisites
To run this project locally or deploy it to a cloud service, you need the following tools:
- [Docker](https://www.docker.com/get-started) - To build and run containers
- [Kubernetes](https://kubernetes.io/docs/setup/) - For orchestrating and managing the containers
- [Kong API Gateway](https://konghq.com/) - To route requests to services
- [Helm](https://helm.sh/) - To deploy services on Kubernetes (optional)

### Setup Instructions

#### Step 1: Clone the Repository
```bash
git clone https://github.com/manikanttan/microservices-order-payment-k8s-gateway.git
cd microservices-order-payment-k8s-gateway
