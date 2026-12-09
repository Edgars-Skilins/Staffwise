ARG DOTNET_VERSION=10.0

FROM mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION} AS development

WORKDIR /src

COPY *.csproj ./
RUN dotnet restore

COPY . .

EXPOSE 8080

ENV ASPNETCORE_URLS=http://+:8080

ENTRYPOINT ["dotnet", "watch", "run", "--no-launch-profile"]

FROM mcr.microsoft.com/dotnet/sdk:${DOTNET_VERSION} AS build

WORKDIR /src

# Restore first so this layer is cached until the .csproj changes.
COPY *.csproj ./
RUN dotnet restore

COPY . .
RUN dotnet publish -c Release -o /app/publish --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:${DOTNET_VERSION} AS final

WORKDIR /app
COPY --from=build /app/publish .

# Run as the non-root user built into the .NET images.
USER $APP_UID

# .NET images listen on 8080 by default.
EXPOSE 8080
ENTRYPOINT ["dotnet", "Staffwise.Api.dll"]
