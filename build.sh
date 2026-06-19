#!/bin/bash

# Default versions
LO_VERSION="26.2.4"
IMAGE_TAG="1.0.0"
IMAGE_AUTHOR="STPLF"
PUSH=false


# Usage details
usage() {
  echo "Usage: $0 [options]"
  echo "Options:"
  echo "  -v, --version <ver>  Set LibreOffice version to build (default: 26.2.4)"
  echo "  -t, --tag <tag>      Set the Docker image tag (default: 1.0.1)"
  echo "  -a, --author <name>  Set the image author metadata (default: Eugen Gross <info@stplf.de>)"
  echo "  -p, --push           Push the built images to Docker Hub"
  echo "  -h, --help           Show this help message"
  exit 1
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    -v|--version)
      LO_VERSION="$2"
      shift 2
      ;;
    -t|--tag)
      IMAGE_TAG="$2"
      shift 2
      ;;
    -a|--author)
      IMAGE_AUTHOR="$2"
      shift 2
      ;;
    -p|--push)
      PUSH=true
      shift
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown option: $1"
      usage
      ;;
  esac
done

IMAGE_NAME="stplf/temurin17-libreoffice"

echo "========================================="
echo "Building Docker Image: $IMAGE_NAME"
echo "Image Tag:             $IMAGE_TAG"
echo "Image Author:          $IMAGE_AUTHOR"
echo "LibreOffice Version:   $LO_VERSION"
echo "========================================="

if [ "$PUSH" = true ]; then
  echo "========================================="
  echo "Building and Pushing Multi-Arch Images (linux/amd64, linux/arm64)..."
  echo "========================================="
  docker buildx build \
    --platform linux/amd64,linux/arm64 \
    --provenance=true \
    --sbom=true \
    --build-arg LIBREOFFICE_VERSION="$LO_VERSION" \
    --build-arg IMAGE_VERSION="$IMAGE_TAG" \
    --build-arg IMAGE_AUTHOR="$IMAGE_AUTHOR" \
    -t "$IMAGE_NAME:$IMAGE_TAG" \
    -t "$IMAGE_NAME:latest" \
    --push \
    .
  
  if [ $? -eq 0 ]; then
    echo "Multi-arch build and push successful!"
  else
    echo "Error: Multi-arch build/push failed."
    exit 1
  fi
else
  echo "========================================="
  echo "Building and Loading Local Single-Arch Image (linux/amd64)..."
  echo "========================================="
  docker buildx build \
    --platform linux/amd64 \
    --provenance=false \
    --build-arg LIBREOFFICE_VERSION="$LO_VERSION" \
    --build-arg IMAGE_VERSION="$IMAGE_TAG" \
    --build-arg IMAGE_AUTHOR="$IMAGE_AUTHOR" \
    -t "$IMAGE_NAME:$IMAGE_TAG" \
    -t "$IMAGE_NAME:latest" \
    --load \
    .

    
  if [ $? -eq 0 ]; then
    echo "Local build successful! (Loaded to docker daemon)"
  else
    echo "Error: Local build failed."
    exit 1
  fi
fi
