FROM registry.access.redhat.com/ubi9/go-toolset:1.27.4-1797222830@sha256:c789b3c990cffaea55fed05bbcbb878d678d59cb3cb0c2e679c7e39430add291 as builder
WORKDIR /build
COPY --chown=1001:0 . .

ENV PATH="$HOME/go/bin:$PATH"
RUN go install github.com/golang/mock/mockgen && \
    go install github.com/Khan/genqlient

# Linting, build and unit tests
RUN make generate golint gobuild

FROM registry.access.redhat.com/ubi9-minimal:9.9-1797315903@sha256:1d62b1883cb801db5602de69e125bc565651709dd454556f13a722b731445820 as prod
COPY --chown=1001:0 --from=builder /build/go-qontract-reconcile /
COPY --chown=1001:0 --from=builder /build/licenses/LICENSE /licenses/LICENSE
RUN microdnf update -y && microdnf install -y ca-certificates git && microdnf clean all
USER 1001
ENTRYPOINT ["/go-qontract-reconcile"]
