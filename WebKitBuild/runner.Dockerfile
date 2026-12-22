# The runner image of the Namespace profile `linux-xlarge`, which builds the
# x64 Linux and the cross-compiled macOS and Windows engines: what
# darwin/build-engine.sh and win/build-engine.sh would otherwise apt-get in
# every job. Keep their package lists and llvm_version in step, then push the
# file to the profile:
#
#     nsc github profile update --profile_id <id> --dockerfile WebKitBuild/runner.Dockerfile
ARG NAMESPACE_BASE_IMAGE_REF=""
FROM ${NAMESPACE_BASE_IMAGE_REF} AS base

USER root
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends cmake ninja-build pkgconf python3 python3-venv perl libjson-pp-perl \
        ruby gperf unifdef yasm libglib2.0-dev libglib2.0-dev-bin g++ git file patch zip xz-utils zstd curl \
        ca-certificates gnupg ccache jq; \
    . /etc/os-release; \
    curl -fsSL --retry 5 https://apt.llvm.org/llvm-snapshot.gpg.key -o /etc/apt/trusted.gpg.d/apt.llvm.org.asc; \
    echo "deb http://apt.llvm.org/$VERSION_CODENAME/ llvm-toolchain-$VERSION_CODENAME-23 main" >/etc/apt/sources.list.d/llvm-23.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends clang-23 lld-23 llvm-23; \
    rm -rf /var/lib/apt/lists/*

USER runner
