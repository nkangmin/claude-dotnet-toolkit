#!/usr/bin/env bash
set -euo pipefail
cat > "Api.csproj" <<'FIXTURE'
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
FIXTURE
cat > "Program.cs" <<'FIXTURE'
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddScoped<OrderStore>();
builder.Services.AddSingleton<OrderCache>();
builder.Services.AddAuthentication().AddCookie();
builder.Services.AddAuthorization();
var app = builder.Build();
app.UseAuthentication();
app.UseAuthorization();
app.MapDelete("/orders/{id}", (int id, OrderStore store) => store.Delete(id));
app.Run();

public class OrderStore { public void Delete(int id) { } }
public class OrderCache(OrderStore store) { public OrderStore Store => store; }
FIXTURE
