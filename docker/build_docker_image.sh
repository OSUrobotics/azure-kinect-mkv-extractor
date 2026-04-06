#!/bin/bash

DOCKERFILE_PATH="/media/cindy/UbiSpace/VSCode/azure-kinect-mkv-extractor/docker/Dockerfile"
BUILD_CONTEXT="/media/cindy/UbiSpace/VSCode/azure-kinect-mkv-extractor"

docker build -t azure-kinect-mkv-extractor:latest -f "$DOCKERFILE_PATH" "$BUILD_CONTEXT"
