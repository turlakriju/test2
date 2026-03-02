#!/bin/bash

# Check if Docker engine is available and running
if docker info > /dev/null 2>&1; then
    exit 0
else
    exit 1
fi
