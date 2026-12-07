#!/usr/bin/env bash
set -euo pipefail
cat > "Lib.csproj" <<'FIXTURE'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>netstandard2.0</TargetFramework>
  </PropertyGroup>
</Project>
FIXTURE
cat > "Names.cs" <<'FIXTURE'
using System;

namespace Lib
{
    public static class Names
    {
        public static string Normalize(string name)
        {
            if (name == null) throw new ArgumentNullException(nameof(name));
            return name.Trim().ToUpperInvariant();
        }
    }
}
FIXTURE
