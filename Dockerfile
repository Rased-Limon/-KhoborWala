# Use the official .NET 9.0 SDK image to build the app
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy the project file and restore dependencies
COPY ["MediumClone.csproj", "./"]
RUN dotnet restore "MediumClone.csproj"

# Copy the rest of the source code
COPY . .

# Build the application
RUN dotnet build "MediumClone.csproj" -c Release -o /app/build

# Publish the application
FROM build AS publish
RUN dotnet publish "MediumClone.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Use the official .NET 9.0 runtime image for the final stage
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
COPY --from=publish /app/publish .

# Expose the port the app runs on
EXPOSE 8080

# Set the entry point
ENTRYPOINT ["dotnet", "MediumClone.dll"]