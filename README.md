# adk-http

> 🚧 WIP project.

Http server implementation in - ZIGGGGGGGGG!!!

Tiny HTTP server experiments written in Zig.

## Features

- Listens on `127.0.0.1:6969`
- Accepts a TCP connection and reads an HTTP request
- Parses the request line into method, path, and HTTP version
- Parses selected headers like `Host`, `Connection`, and `Content-Length`
- Reads request bodies for non-`GET` methods
- Supports these methods: `GET`, `POST`, `OPTIONS`, `DELETE`, `PUT`, `PATCH`
- Writes back a minimal `HTTP/1.1 200 OK` response
- Prints parsed request details to stdout for debugging

## Current Status

This is not a production-ready server. It is a work-in-progress playground for learning how HTTP handling works in Zig.

Current limitations:

- Handles one accepted connection in the current flow
- Response body is empty
- Body parsing logic is still a stub beyond raw body reads
- Fixed-size header and body buffers
- No routing, no middleware, no concurrency, no fancy stuff

## Run

```bash
zig build run
```

Then hit it from another terminal:

```bash
curl -i http://127.0.0.1:6969/
```

Or send a body:

```bash
curl -i \
  -X POST http://127.0.0.1:6969/hello \
  -H 'Content-Type: application/json' \
  -d '{"message":"hello from curl"}'
```

## Test

```bash
zig build test
```

## Why This Exists

To revive my dead programming soul because of AI slop
