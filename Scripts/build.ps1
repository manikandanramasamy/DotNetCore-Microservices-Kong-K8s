# Exit immediately if any command fails
$ErrorActionPreference = "Stop"

# Define variables for the services and their paths
$PaymentServiceDir = "./PaymentService/src/PaymentService.API"
$OrderServiceDir = "./OrderService/src/OrderService.API"
$DockerRegistry = "your-docker-registry" # Replace with your Docker registry (e.g., "dockerhub-username" or "ghcr.io/username")

# Function to increment version (Patch version)
function Increment-Version {
    param ($versionFile)

    # Read the current version from the file
    $currentVersion = Get-Content $versionFile
    $versionParts = $currentVersion.Split('.')

    # Increment the PATCH version by 1
    $patch = [int]$versionParts[2] + 1

    # Create the new version (you could also increment MINOR or MAJOR as per your need)
    $newVersion = "$($versionParts[0]).$($versionParts[1]).$patch"

    # Add 'v' prefix for versioning
    $newVersionWithPrefix = "v$newVersion"

    # Save the new version to the version.txt file
    Set-Content $versionFile $newVersion

    # Return the new version
    return $newVersionWithPrefix
}

# Build and push Docker image for PaymentService
Write-Host "Building Docker image for PaymentService..."

# Increment version for PaymentService
$paymentServiceNewVersion = Increment-Version "$PaymentServiceDir/version.txt"

# Build Docker image for PaymentService
Write-Host "Building Docker image: $DockerRegistry/paymentservice:$paymentServiceNewVersion"
docker build -t "$DockerRegistry/paymentservice:$paymentServiceNewVersion" -f "$PaymentServiceDir/Dockerfile" "$PaymentServiceDir"

# Push Docker image for PaymentService
Write-Host "Pushing Docker image: $DockerRegistry/paymentservice:$paymentServiceNewVersion"
docker push "$DockerRegistry/paymentservice:$paymentServiceNewVersion"

# Build and push Docker image for OrderService
Write-Host "Building Docker image for OrderService..."

# Increment version for OrderService
$orderServiceNewVersion = Increment-Version "$OrderServiceDir/version.txt"

# Build Docker image for OrderService
Write-Host "Building Docker image: $DockerRegistry/orderservice:$orderServiceNewVersion"
docker build -t "$DockerRegistry/orderservice:$orderServiceNewVersion" -f "$OrderServiceDir/Dockerfile" "$OrderServiceDir"

# Push Docker image for OrderService
Write-Host "Pushing Docker image: $DockerRegistry/orderservice:$orderServiceNewVersion"
docker push "$DockerRegistry/orderservice:$orderServiceNewVersion"

# Confirm the build and push
Write-Host "Build and push complete with versions:"
Write-Host "PaymentService: $paymentServiceNewVersion"
Write-Host "OrderService: $orderServiceNewVersion"
