FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build

WORKDIR /src

COPY *.sln .
COPY src/GhaCiLab.Core/*.csproj src/GhaCiLab.Core/
COPY src/GhaCiLab.App/*.csproj src/GhaCiLab.App/
COPY test/GhaCiLab.Core.Tests/*.csproj test/GhaCiLab.Core.Tests/

RUN dotnet restore

COPY . .
RUN dotnet publish src/GhaCiLab.App/GhaCiLab.App.csproj -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/runtime:8.0 AS runtime

WORKDIR /app

ARG APP_VERSION=unknown
ENV APP_VERSION=${APP_VERSION}

COPY --from=build /app/publish .

CMD ["dotnet", "GhaCiLab.App.dll"]