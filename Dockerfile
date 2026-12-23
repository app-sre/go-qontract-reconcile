FROM registry.access.redhat.com/ubi9/go-toolset:1.27.5-1797913595@sha256:e4d929b06a0eb3388e3cd3ffa031f405e3c42426e1b04d3641dae07b89abd195 as builder
WORKDIR /build
COPY --chown=1001:0 . .

ENV PATH="$HOME/go/bin:$PATH"
RUN go install github.com/golang/mock/mockgen && \
    go install github.com/Khan/genqlient

# Linting, build and unit tests
RUN make generate golint gobuild

FROM registry.access.redhat.com/ubi9-minimal:9.9-1797957508@sha256:ef035740c07083958046691de352cf88de710866187d28116e9616afb55e8215 as prod
COPY --chown=1001:0 --from=builder /build/go-qontract-reconcile /
COPY --chown=1001:0 --from=builder /build/licenses/LICENSE /licenses/LICENSE
RUN microdnf update -y && microdnf install -y ca-certificates git && microdnf clean all
USER 1001
ENTRYPOINT ["/go-qontract-reconcile"]
