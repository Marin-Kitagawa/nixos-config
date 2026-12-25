{
  lib,
  stdenvNoCC,
  callPackage,
  src,
  rev ? "dirty",
}:
let
  platform = stdenvNoCC.hostPlatform;
  bunCpu = if platform.isAarch64 then "arm64" else "x64";
  bunOs = if platform.isLinux then "linux" else "darwin";

  node_modules = (callPackage (src + "/nix/node_modules.nix") { inherit rev; }).overrideAttrs (old: {
    # The upstream fixed-output build occasionally fails when one of the many
    # npm registry lookups times out. Keep the Bun cache across retries so a
    # retry only needs to fetch the packages that are still missing.
    buildPhase = ''
      runHook preBuild
      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      for attempt in 1 2 3 4 5; do
        if bun install \
          --cpu="${bunCpu}" \
          --os="${bunOs}" \
          --filter './' \
          --filter './packages/cli' \
          --frozen-lockfile \
          --ignore-scripts \
          --no-progress
        then
          break
        fi
        find . -type d -name node_modules -prune -exec rm -rf {} +
        if [ "$attempt" -eq 5 ]; then
          echo "opencode: bun install failed after $attempt attempts" >&2
          exit 1
        fi
        echo "opencode: bun install failed (attempt $attempt), retrying" >&2
      done
      bun --bun ${src}/nix/scripts/canonicalize-node-modules.ts
      bun --bun ${src}/nix/scripts/normalize-bun-binaries.ts
      runHook postBuild
    '';
  });
in
callPackage (src + "/nix/opencode.nix") { inherit node_modules; }
