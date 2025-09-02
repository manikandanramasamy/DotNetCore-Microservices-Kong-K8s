#!/bin/bash

# Exit immediately if any command fails
set -e

# Define variables for the services and their paths
PAYMENT_SERVICE_DIR="./PaymentService/src/PaymentService.API"
ORDER_SERVICE_DIR="./OrderService/src/OrderService.API"

# Function to increment version (Patch version)
increment_version() {
  local version_file=$1
  # Read the current version from the file
  current_version=$(cat "$version_file")
  # Split the version into parts (MAJOR.MINOR.PATCH)
  IFS='.' read -r -a version_parts <<< "$current_version"
  
  # Increment the PATCH version by 1
  PATCH=$((version_parts[2] + 1))

  # Create the new version (you could also increment MINOR or MAJOR as per your need)
  new_version="${version_parts[0]}.${version_parts[1]}.$PATCH"

  # Add 'v' prefix for versioning
  new_version_with_prefix="v$new_version"

  # Save the new version to the version.txt file
  echo "$new_version" > "$version_file"

  # Return the new version
  echo "$new_version_with_prefix"
}

# Build Docker images for PaymentService
echo "Building Docker image for PaymentService..."

# Increment version for PaymentService
PAYMENT_SERVICE_NEW_VERSION=$(increment_version "$PAYMENT_SERVICE_DIR/version.txt")

# Build Docker image for PaymentService
docker build -t "myapp/paymentservice:$PAYMENT_SERVICE_NEW_VERSION" -f "$PAYMENT_SERVICE_DIR/Dockerfile" "$PAYMENT_SERVICE_DIR"

# Build Docker image for OrderService
echo "Building Docker image for OrderService..."

# Increment version for OrderService
ORDER_SERVICE_NEW_VERSION=$(increment_version "$ORDER_SERVICE_DIR/version.txt")

# Build Docker image for OrderService
docker build -t "myapp/orderservice:$ORDER_SERVICE_NEW_VERSION" -f "$ORDER_SERVICE_DIR/Dockerfile" "$ORDER_SERVICE_DIR"

# Optionally, you can push images to Docker Hub (or any other registry)
# docker push "myapp/paymentservice:$PAYMENT_SERVICE_NEW_VERSION"
# docker push "myapp/orderservice:$ORDER_SERVICE_NEW_VERSION"

# Confirm the build
echo "Build complete with versions:"
echo "PaymentService: $PAYMENT_SERVICE_NEW_VERSION"
echo "OrderService: $ORDER_SERVICE_NEW_VERSION"
