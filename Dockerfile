# Build stage: SDK image
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Restore deps with layer caching
COPY BioNavigator_NASA_Hackathon.sln ./
COPY ./BioNavigator_NASA_Hackathon/BioNavigator_NASA_Hackathon/*.csproj ./BioNavigator_NASA_Hackathon/BioNavigator_NASA_Hackathon/
COPY ./BioNavigator_NASA_Hackathon/BioNavigator_NASA_Hackathon.Client/*.csproj ./BioNavigator_NASA_Hackathon/BioNavigator_NASA_Hackathon.Client/
RUN dotnet restore

# Copy source and publish Release to /app/publish
COPY . .
WORKDIR /src/BioNavigator_NASA_Hackathon/BioNavigator_NASA_Hackathon
RUN dotnet publish -c Release -o /app/publish

# Runtime stage: ASP.NET Core runtime + published app
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

# Network/entry: expose 8080, bind Kestrel, start app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
ENTRYPOINT ["dotnet", "BioNavigator_NASA_Hackathon.dll"]
