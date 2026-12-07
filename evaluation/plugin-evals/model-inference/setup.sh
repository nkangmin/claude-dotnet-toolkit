#!/usr/bin/env bash
set -euo pipefail
cat > "Support.csproj" <<'FIXTURE'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net8.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
FIXTURE
cat > "TicketService.cs" <<'FIXTURE'
namespace Support;
public sealed class TicketService { }
FIXTURE
