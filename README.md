# Gloo Gateway Multiple ExtProc Example

This demo shows how can configure multiple ExtProc Servers in Gloo Gateway. From Gloo Gateway (Enterprise) versions v1.20.8, v1.19.14 and v1.18.24, you can configure 3 different ExtProc Server:
- extProcEarly
- extProc
- extProcLate

where both `extProcEarly` and `extProc` run in the HCM network filter (Downstream HTTP filters), and `extProcLate` runs in the upstream cluster's filter chain (Upstream HTTP filters). In this demo we're using this functionality to log the request at the beginning and end of the filter chain, which enables us to inspect how the requests and responses are being altered during filterchain processing.

## Installation

Add Gloo Gateway Helm repo:
```
helm repo add glooe https://storage.googleapis.com/gloo-ee-helm
```

Export your Gloo Gateway License Key to an environment variable:
```
export GLOO_GATEWAY_LICENSE_KEY={your license key}
```

Install Gloo Gateway:
```
cd install
./install-gloo-gateway-with-helm.sh
```

> NOTE
> The Gloo Gateway version that will be installed is set in a variable at the top of the `install/install-gloo-gateway-with-helm.sh` installation script.

## Setup the environment

Run the `install/setup.sh` script to setup the environment:

- Create the required namespaces
- Deploy the Gateways (Gloo Egde API)
- ExtProc Server
- Deploy the HTTPBin application
- Deploy the VirtualService (Gloo Edge API)

```
./setup.sh
```

## Access the HTTPBin application

__Gloo Edg API:__

```
./curl-request-ge-api.sh
```

or

```
curl -v http://api.example.com:81/get
```

## Multiple ExtProc
In the Gloo Gateway Helm values file, we've configured 3 ExtProc servers:
- extProcEarly
- extProc
- extProcLate

In this example, these 3 ExtProc configurations all use the same ExtProc Server, but each stage can point to a different ExtProc Server implementation, allowing the user to add different types of extensions to their route, at different stages of the filter chain.

In this demo, we've disabled the `extProc` in the `api-example-com` VirtualService. The `extProcEarly` and `extProcLate` both use the "basic-sink" ExtProc Server, which dumps the request and response to stdout.

To test your configuration, tail the log of the ExtProc Server:

```
kubectl -n default logs -f deployments/ext-proc-grpc
```

Next, send a request to the gateway:

```
curl -v http://api.example.com/get
```

You should see the output of the `extProcEarly` and `extProcLate` execution:

```
2026/03/16 10:39:17 INFO process
2026/03/16 10:39:17 INFO got RequestHeaders :
2026/03/16 10:39:17 INFO   => :authority : [api.example.com]
2026/03/16 10:39:17 INFO   => :path : [/get]
2026/03/16 10:39:17 INFO   => :method : [GET]
2026/03/16 10:39:17 INFO   => :scheme : [http]
2026/03/16 10:39:17 INFO   => user-agent : [curl/8.7.1]
2026/03/16 10:39:17 INFO   => accept : [*/*]
2026/03/16 10:39:17 INFO   => x-forwarded-proto : [http]
2026/03/16 10:39:17 INFO   => x-request-id : [4ccfe871-fea6-4478-adb8-046f5c62335c]
2026/03/16 10:39:17 INFO sending ProcessingResponse
2026/03/16 10:39:17 INFO process
2026/03/16 10:39:17 INFO got RequestHeaders :
2026/03/16 10:39:17 INFO   => :authority : [api.example.com]
2026/03/16 10:39:17 INFO   => :path : [/get]
2026/03/16 10:39:17 INFO   => :method : [GET]
2026/03/16 10:39:17 INFO   => :scheme : [http]
2026/03/16 10:39:17 INFO   => user-agent : [curl/8.7.1]
2026/03/16 10:39:17 INFO   => accept : [*/*]
2026/03/16 10:39:17 INFO   => x-forwarded-proto : [http]
2026/03/16 10:39:17 INFO   => x-request-id : [4ccfe871-fea6-4478-adb8-046f5c62335c]
2026/03/16 10:39:17 INFO   => request : [header]
2026/03/16 10:39:17 INFO   => x-envoy-expected-rq-timeout-ms : [15000]
2026/03/16 10:39:17 INFO sending ProcessingResponse
2026/03/16 10:39:17 INFO got ResponseHeaders :
2026/03/16 10:39:17 INFO   => :status : [200]
2026/03/16 10:39:17 INFO   => access-control-allow-credentials : [true]
2026/03/16 10:39:17 INFO   => access-control-allow-origin : [*]
2026/03/16 10:39:17 INFO   => content-type : [application/json; encoding=utf-8]
2026/03/16 10:39:17 INFO   => date : [Mon, 16 Mar 2026 10:39:17 GMT]
2026/03/16 10:39:17 INFO   => content-length : [454]
2026/03/16 10:39:17 INFO sending ProcessingResponse
2026/03/16 10:39:17 INFO got ResponseHeaders :
2026/03/16 10:39:17 INFO   => :status : [200]
2026/03/16 10:39:17 INFO   => access-control-allow-credentials : [true]
2026/03/16 10:39:17 INFO   => access-control-allow-origin : [*]
2026/03/16 10:39:17 INFO   => content-type : [application/json; encoding=utf-8]
2026/03/16 10:39:17 INFO   => date : [Mon, 16 Mar 2026 10:39:17 GMT]
2026/03/16 10:39:17 INFO   => content-length : [454]
2026/03/16 10:39:17 INFO   => x-envoy-upstream-service-time : [12]
2026/03/16 10:39:17 INFO   => response : [header]
2026/03/16 10:39:17 INFO sending ProcessingResponse
```