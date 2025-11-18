# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# copy csproj and restore first (helps layer caching)
COPY *.csproj ./
RUN dotnet restore

# copy remaining files and publish
COPY . .
RUN dotnet publish -c Release -o /app/publish --no-restore

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

COPY --from=build /app/publish .

# Expose a port (Render provides PORT at runtime; default fallback 8080)
EXPOSE 8080

ENV DOTNET_RUNNING_IN_CONTAINER=true
ENV PORT=8080

# Start app, binding to the $PORT Render provides.
# Using sh -c so ${PORT} expands at container runtime.
CMD ["sh", "-c", "ASPNETCORE_URLS=http://*:${PORT} dotnet SimpleAspNetWebApp.dll"]
