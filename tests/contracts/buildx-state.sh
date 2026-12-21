#!/usr/bin/env bash
# Contract of the buildx internals that persistent BuildKit state relies on (ADR-0076). CI runs it on
# the host with the image's buildx as the docker CLI plugin (DOCKER_CONFIG/cli-plugins), so it is not one
# of the smoke tests in tests/*.sh, which run inside the image without a daemon. A buildx bump that
# fails here is not published.
#
# What must hold, as docker/setup-buildx-action uses buildx:
# - `buildx version` prints "github.com/docker/buildx v<version> ...";
# - the current builder is the first line of `buildx inspect`, as "Name: <builder>";
# - a docker-container builder runs as container buildx_buildkit_<builder>0, its state on the volume
#   buildx_buildkit_<builder>0_state;
# - when that container is removed, the next build recreates it on the same volume, and the build's
#   steps come from the cache kept there.
set -euo pipefail

b="tempus-contract-$$"
c="buildx_buildkit_${b}0"
ctx="$(mktemp -d)"
cleanup() {
  docker buildx rm --force "$b" >/dev/null 2>&1 || true
  docker rm -f "$c" >/dev/null 2>&1 || true
  docker volume rm -f "${c}_state" >/dev/null 2>&1 || true
  rm -rf "$ctx"
}
trap cleanup EXIT
fail() { echo "CONTRACT BROKEN: $*" >&2; exit 1; }

v="$(docker buildx version)"
echo "$v"
[[ "$v" =~ ^github\.com/docker/buildx\ v[0-9]+\.[0-9]+\. ]] || fail "unexpected 'buildx version' output: $v"

docker buildx create --name "$b" --driver docker-container --use >/dev/null
docker buildx inspect --bootstrap >/dev/null
name="$(docker buildx inspect | sed -n '1s/^Name: *//p')"
[ "$name" = "$b" ] || fail "'buildx inspect' first line names '$name', not the current builder $b"

state_volume() { docker inspect -f '{{range .Mounts}}{{if eq .Destination "/var/lib/buildkit"}}{{.Name}}{{end}}{{end}}' "$c" 2>/dev/null; }
vol="$(state_volume)" || fail "no container $c for builder $b"
[ "$vol" = "${c}_state" ] || fail "container $c keeps its state on '$vol', not ${c}_state"

head -c 1048576 /dev/urandom >"$ctx/blob"
printf 'FROM scratch\nCOPY blob /blob\n' >"$ctx/Dockerfile"
docker buildx build --progress=plain "$ctx" >/dev/null 2>&1 || fail "first build failed"

docker rm -f "$c" >/dev/null
log="$(docker buildx build --progress=plain "$ctx" 2>&1)" || { echo "$log" >&2; fail "build after removing $c failed"; }
vol="$(state_volume)" || fail "buildx did not recreate $c"
[ "$vol" = "${c}_state" ] || fail "recreated $c keeps its state on '$vol', not ${c}_state"
step="$(grep -oE '^#[0-9]+ \[[^]]*\] COPY blob /blob' <<<"$log" | head -n1 | cut -d' ' -f1)"
if [ -z "$step" ] || ! grep -qx "$step CACHED" <<<"$log"; then
  echo "$log" >&2
  fail "build on the recreated $c did not use the cache on ${c}_state"
fi

echo "OK: buildx state contract holds"
