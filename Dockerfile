FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

COPY Directory.Build.props ./
COPY src/GhaCiLab.Core/GhaCiLab.Core.csproj src/GhaCiLab.Core/packages.lock.json src/GhaCiLab.Core/
COPY src/GhaCiLab.App/GhaCiLab.App.csproj src/GhaCiLab.App/packages.lock.json src/GhaCiLab.App/

RUN dotnet restore src/GhaCiLab.App/GhaCiLab.App.csproj --locked-mode

COPY src/ src/
RUN dotnet publish src/GhaCiLab.App/GhaCiLab.App.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/runtime:11.0 AS runtime

# Kept for the libpcre2 CVE fix flagged by Trivy
RUN apt-get update && apt-get install -y --only-upgrade libpcre2-8-0 libc6 libc-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ARG APP_VERSION=unknown
ENV APP_VERSION=${APP_VERSION}

COPY --from=build /app/publish .

CMD ["dotnet", "GhaCiLab.App.dll"]