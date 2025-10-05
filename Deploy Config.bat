@echo off
:: .NET SDK version
set DOTNET_VERSION=9.0

:: Project name from current folder
for %%I in ("%CD%") do set PROJECT_NAME=%%~nxI

:: Step 1: go to project folder
cd /d "%USERPROFILE%\Desktop\%PROJECT_NAME%"

:: Step 2: Dockerfile (create if missing)
if exist "Dockerfile" (
    echo Dockerfile already exists, skipping creation...
) else (
    echo Creating Dockerfile...
    > Dockerfile (
	  echo # Build stage: SDK image
        echo FROM mcr.microsoft.com/dotnet/sdk:%DOTNET_VERSION% AS build
        echo WORKDIR /src
	  echo.
	  echo # Restore deps with layer caching
        echo COPY %PROJECT_NAME%.sln ./
        echo COPY ./%PROJECT_NAME%/%PROJECT_NAME%/*.csproj ./%PROJECT_NAME%/%PROJECT_NAME%/
		echo COPY ./%PROJECT_NAME%/%PROJECT_NAME%.Client/*.csproj ./%PROJECT_NAME%/%PROJECT_NAME%.Client/
        echo RUN dotnet restore
	  echo.
	  echo # Copy source and publish Release to /app/publish
        echo COPY . .
        echo WORKDIR /src/%PROJECT_NAME%/%PROJECT_NAME%
        echo RUN dotnet publish -c Release -o /app/publish
	  echo.
	  echo # Runtime stage: ASP.NET Core runtime + published app
        echo FROM mcr.microsoft.com/dotnet/aspnet:%DOTNET_VERSION% AS final
        echo WORKDIR /app
        echo COPY --from=build /app/publish .
	  echo.
	  echo # Network/entry: expose 8080, bind Kestrel, start app
        echo EXPOSE 8080
        echo ENV ASPNETCORE_URLS=http://+:8080
        echo ENTRYPOINT ["dotnet", "%PROJECT_NAME%.dll"]
    )
    echo Dockerfile created successfully!
)

:: Step 3: .dockerignore (create if missing)
if exist ".dockerignore" (
    echo .dockerignore already exists, skipping creation...
) else (
    echo Creating .dockerignore...
	> .dockerignore (
        echo # Ignore IDE and tool-generated configs and temp files
        echo **/.classpath
        echo **/.dockerignore
        echo **/.env
        echo **/.git
        echo **/.gitignore
        echo **/.project
        echo **/.settings
        echo **/.toolstarget
        echo **/.vs
        echo **/.vscode
        echo **/*.*proj.user
        echo **/*.dbmdl
        echo **/*.jfm
        echo **/azds.yaml
        echo.
        echo # Ignore build artifacts
        echo **/bin
        echo **/obj
        echo.
        echo # Ignore Docker-related config files
        echo **/docker-compose*
        echo **/Dockerfile*
        echo.
        echo # Ignore Node.js dependencies and logs
        echo **/node_modules
        echo **/npm-debug.log
        echo.
        echo # Ignore local development environment configs
        echo **/secrets.dev.yaml
        echo **/values.dev.yaml
        echo.
        echo # Ignore docs and other non-essential files
        echo LICENSE
        echo README.md
    )
    echo .dockerignore created successfully!
)

:: Step 4: GitHub Actions workflow (advanced cleanup + deploy) — create if missing (fly-deploy.yml)
if exist ".github\workflows\fly-deploy.yml" (
    echo fly-deploy.yml already exists, skipping creation...
) else (
    echo Creating fly-deploy.yml...
    mkdir .github\workflows 2>nul
	> .github\workflows\fly-deploy.yml (
        echo name: Fly Deploy with Cleanup
        echo.
        echo on:
        echo   push:
        echo     branches: [master]
        echo.
        echo jobs:
        echo   deploy:
        echo     name: Deploy app
        echo     runs-on: ubuntu-latest
        echo     concurrency: deploy-group
        echo     steps:
        echo       - name: Checkout code
        echo         uses: actions/checkout@v4
        echo.
        echo       - name: Setup flyctl
        echo         uses: superfly/flyctl-actions/setup-flyctl@master
        echo.
        echo       - name: Deploy
        echo         run: flyctl deploy --strategy immediate --remote-only
        echo         env:
        echo           FLY_API_TOKEN: ${{ secrets.FLY_API_TOKEN }}
    )
    echo fly-deploy.yml created successfully!
)

:: Step 5: First-time deploy logic (create app if missing; otherwise rely on GitHub Actions)
if exist "fly.toml" (
    echo fly.toml already exists, execute deploy directly...
) else (
    echo fly.toml does not exist, execute flyctl launch...
    flyctl launch
)

echo Fly.io deployment config completed !
pause
