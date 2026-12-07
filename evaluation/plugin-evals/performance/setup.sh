#!/usr/bin/env bash
set -euo pipefail
cat > "Shop.csproj" <<'FIXTURE'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.EntityFrameworkCore" Version="8.0.11" />
  </ItemGroup>
</Project>
FIXTURE
cat > "ReportService.cs" <<'FIXTURE'
namespace Shop;

public sealed class ReportService(AppDb db)
{
    public async Task<string> BuildAsync()
    {
        var text = "";
        var orders = await db.Orders.ToListAsync();
        foreach (var o in orders)
        {
            var customer = await db.Customers.FindAsync(o.CustomerId);
            text += $"{o.Id},{customer!.Name},{o.Total}\n";
        }
        return text;
    }
}
FIXTURE
