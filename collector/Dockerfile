FROM golang:1.22-alpine AS build

# git is included as a fallback in case Go needs to download modules directly
# instead of using the Go module proxy.
RUN apk add --no-cache git ca-certificates

WORKDIR /app
COPY . .
RUN go mod tidy
RUN CGO_ENABLED=0 GOOS=linux go build -mod=mod -trimpath -ldflags="-s -w" -o /collector .

FROM alpine:3.20
RUN adduser -D -H appuser
USER appuser
COPY --from=build /collector /collector
EXPOSE 8080
ENTRYPOINT ["/collector"]
