FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["AirlineBooking.API/AirlineBooking.API.csproj", "AirlineBooking.API/"]
COPY ["AirlineBooking.Application/AirlineBooking.Application.csproj", "AirlineBooking.Application/"]
COPY ["AirlineBooking.Domain/AirlineBooking.Domain.csproj", "AirlineBooking.Domain/"]
COPY ["AirlineBooking.Infrastructure/AirlineBooking.Infrastructure.csproj", "AirlineBooking.Infrastructure/"]
RUN dotnet restore "AirlineBooking.API/AirlineBooking.API.csproj"
COPY . .
WORKDIR "/src/AirlineBooking.API"
RUN dotnet build "AirlineBooking.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "AirlineBooking.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "AirlineBooking.API.dll"]
