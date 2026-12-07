#!/usr/bin/env bash
set -euo pipefail
cat > "Shop.csproj" <<'FIXTURE'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
FIXTURE
cat > "Paging.cs" <<'FIXTURE'
namespace Shop;

public static class Paging
{
    /// <summary>Returns one page. pageNumber starts at 1.</summary>
    public static IReadOnlyList<T> Page<T>(IEnumerable<T> items, int pageNumber, int pageSize) =>
        items.Skip(pageNumber * pageSize).Take(pageSize).ToList();
}
FIXTURE
