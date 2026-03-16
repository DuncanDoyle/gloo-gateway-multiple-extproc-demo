#!/bin/sh

pushd ..

# Deploy the Gateway

# Gloo Edge API
kubectl apply -f gateways/gateway-proxy.yaml

# Create the ExtProc Deployment and Service
kubectl apply -f extproc/basic-sink-extproc.yaml

# Create namespaces if they do not yet exist
# kubectl create namespace ingress-gw --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace httpbin --dry-run=client -o yaml | kubectl apply -f -

# Deploy the HTTPBin application
printf "\nDeploy HTTPBin application ...\n"
kubectl apply -f apis/httpbin.yaml

# VirtualServices
printf "\nDeploy VirtualServices ...\n"
kubectl apply -f virtualservices/api-example-com-vs.yaml

popd