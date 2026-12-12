# gha-ci-lab-dotnet

Learning repo for GitHub Actions with .NET 10: `src/GhaCiLab.Core` (library), `src/GhaCiLab.App` (console app), `test/GhaCiLab.Core.Tests` (xUnit).

## Pipelines

- **CI** (`ci.yml`): locked restore with NuGet cache → build → test, `.trx` results uploaded as an artifact.
- **Docker Publish** (`docker-publish.yml`): Dockerfile check → single image build → smoke test (`docker run`) → SBOM + Trivy → push the same image to Docker Hub and GHCR (not on PRs).

`main` accepts changes only through pull requests with green `build` and `docker-build-push`.
Details, timings and the net8/runtime 10 bug write-up: [docs/pipeline-hardening.md](docs/pipeline-hardening.md).

## Local

```bash
dotnet restore --locked-mode
dotnet test -c Release
docker build -t gha-ci-lab-dotnet . && docker run --rm gha-ci-lab-dotnet
```

Timing reports: `bash scripts/workflow-timings.sh ci.yml docker-publish.yml`.
