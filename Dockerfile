FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

COPY *.sln .
COPY src/GhaCiLab.Core/*.csproj src/GhaCiLab.Core/
COPY src/GhaCiLab.App/*.csproj src/GhaCiLab.App/
COPY test/GhaCiLab.Core.Tests/*.csproj test/GhaCiLab.Core.Tests/

RUN dotnet restore

COPY . .
RUN dotnet publish src/GhaCiLab.App/GhaCiLab.App.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/runtime:10.0 AS runtime

RUN apt-get update && apt-get install -y --only-upgrade libpcre2-8-0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ARG APP_VERSION=unknown
ENV APP_VERSION=${APP_VERSION}

COPY --from=build /app/publish .

CMD ["dotnet", "GhaCiLab.App.dll"]