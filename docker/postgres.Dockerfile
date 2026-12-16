# Rebuild the unchanged upstream helper with a patched Go toolchain. The
# PostgreSQL entrypoint, major version and existing data directory stay intact.
FROM golang:1.27.5-alpine AS gosu
WORKDIR /src
ADD --checksum=sha256:33d7537d588ea49458b9509bcf4554bdf5ceacc66da71e5caa1058ea3b689c3b \
    https://codeload.github.com/tianon/gosu/tar.gz/6456aaa0f3c854d199d0f037f068eb97515b7513 /tmp/gosu.tar.gz
RUN tar -xzf /tmp/gosu.tar.gz --strip-components=1
RUN CGO_ENABLED=0 go build -trimpath -o /out/gosu .

FROM postgres:16-alpine
RUN apk upgrade --no-cache
COPY --from=gosu /out/gosu /usr/local/bin/gosu
RUN gosu nobody true
