# Pipeline hardening (M21)

What changed in the CI and Docker Publish workflows of this repo, why, and what it gave.
Timings come from `scripts/workflow-timings.sh` over successful runs on `main`.

## Results

| Workflow | Before (10 runs) | After (warm runs) | Difference |
|---|---|---|---|
| CI | 57 s, 2 jobs | 34 s, 1 job | −23 s (≈ −40 %) |
| Docker Publish | 3 min 01 s | 1 min 07 s | −1 min 54 s (≈ −63 %) |

"After" is the average of warm runs after the merge; the first run after the change (cold cache) is excluded.

### What made it faster

- **CI**
  - One `build` job instead of `build` + `test`: checkout, setup and restore run once.
  - `dotnet test --no-build`: tests no longer rebuild the projects.
  - NuGet cache in `setup-dotnet` keyed on `packages.lock.json`; restore in `--locked-mode` (≈ 8 s → ≈ 2.5 s).
- **Docker Publish**
  - The image is built **once** (`load: true`), and that exact image goes through smoke test, SBOM, Trivy and push. Previously the push step rebuilt the image (≈ 60 s).
  - Build cache `type=gha,scope=dotnet`; the dependency layer depends only on the App and Core `.csproj` + `packages.lock.json`, the test project is not restored in the image.
  - `.dockerignore` with `**/bin`, `**/obj`: local build output stays out of the build context.

### What is slowest now

- CI: `Setup .NET` (≈ 11 s): the runner image has no .NET 10, so the SDK is downloaded on every run.
- Docker Publish: SBOM, Trivy (×2), build and push take 7–9 s each; there is no single bottleneck.

## Protection

- `GITHUB_TOKEN` is read-only by default; workflows declare `permissions: contents: read`, and `packages: write` only on the job that pushes.
- `persist-credentials: false` on checkout, `concurrency` (cancel in progress only for PRs), `timeout-minutes`.
- All actions are pinned to full commit SHAs (`scripts/pin-actions.sh`); Dependabot updates them as one group.
- Ruleset `main protection`: changes only through PRs, conversation resolution, required checks `build` and `docker-build-push` (up to date), no force pushes or deletion, empty bypass list.
- Tag ruleset `v*`: creating, updating and deleting tags is limited to repository admins.
- Fork PR workflows require approval for all external contributors.

## Bug: net8.0 app in a runtime:10.0 image

**How it was found.** During the audit: every `.csproj` targeted `net8.0`, while the Dockerfile built on `sdk:10.0` and ran on `runtime:10.0`. Running the published `ghcr.io/alinapavlenk18/gha-ci-lab-dotnet:latest` confirmed it:

```
You must install or update .NET to run this application.
Framework: 'Microsoft.NETCore.App', version '8.0.0' (x64)
The following frameworks were found:
  10.0.12 at [/usr/share/dotnet/shared/Microsoft.NETCore.App]
exit code: 150
```

**Why CI stayed green.** SDK 10 builds a `net8.0` project without complaint, so `docker build` passed. The image was then only scanned (SBOM, Trivy) and pushed, never started. Scanners check packages, not whether the app starts, so an image that cannot run was published to both registries.

**Fix.** The projects now target `net10.0` (the current LTS; .NET 8 has been out of support since November 2026), so `TargetFramework` matches the runtime image.

**How it is caught now.** After the build and before scanning and pushing, a smoke test runs the image with `docker run --rm` and checks real output lines with `grep -F` (`IsPalindrome(racecar) = True`, `App version: <sha>`). If the container exits non-zero or the lines are missing, `docker-build-push` fails; it is a required check, so the PR cannot be merged and the image is never pushed. Verified with a PR that moved the App back to `net8.0`: it failed exactly at the smoke step with the same "You must install or update .NET", and SBOM, Trivy and push were skipped.

To keep Dependabot from reintroducing this, major updates of the `dotnet/*` images are ignored: they have to land together with a `TargetFramework` change
