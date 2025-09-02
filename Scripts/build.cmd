:: docker build -f PaymentService/src/PaymentService.API/Dockerfile -t paymentservice:v1 .
:: docker tag paymentservice:v1 manikanttan/paymentservice:v1
:: docker push manikanttan/paymentservice:v1

@echo off
setlocal enabledelayedexpansion

:: Set paths for services
set PAYMENT_SERVICE_DIR=PaymentService\src\PaymentService.API
set ORDER_SERVICE_DIR=OrderService\src\OrderService.API

:: Set Docker registry (replace with your registry)
set DOCKER_REGISTRY=your-docker-username

:: Set the version for PaymentService and OrderService by reading version.txt
for /f "delims=" %%i in (%PAYMENT_SERVICE_DIR%\version.txt) do set PAYMENT_SERVICE_VERSION=%%i
for /f "delims=" %%i in (%ORDER_SERVICE_DIR%\version.txt) do set ORDER_SERVICE_VERSION=%%i

:: Add "v" prefix to versions (e.g., v1.0.1)
set PAYMENT_SERVICE_TAG=v%PAYMENT_SERVICE_VERSION%
set ORDER_SERVICE_TAG=v%ORDER_SERVICE_VERSION%

echo Building Docker image for PaymentService with version %PAYMENT_SERVICE_TAG%...
docker build -t %DOCKER_REGISTRY%/paymentservice:%PAYMENT_SERVICE_TAG% -f %PAYMENT_SERVICE_DIR%\Dockerfile %PAYMENT_SERVICE_DIR%

echo Pushing Docker image for PaymentService...
docker push %DOCKER_REGISTRY%/paymentservice:%PAYMENT_SERVICE_TAG%

echo Building Docker image for OrderService with version %ORDER_SERVICE_TAG%...
docker build -t %DOCKER_REGISTRY%/orderservice:%ORDER_SERVICE_TAG% -f %ORDER_SERVICE_DIR%\Dockerfile %ORDER_SERVICE_DIR%

echo Pushing Docker image for OrderService...
docker push %DOCKER_REGISTRY%/orderservice:%ORDER_SERVICE_TAG%

echo Build and push completed!
