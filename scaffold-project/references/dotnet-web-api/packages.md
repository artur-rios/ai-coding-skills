# Package Versions

Versions are **discovered at scaffold time**, never carried in this skill. A
pinned list here is stale the week after it is written, and a stale
`Directory.Packages.props` fails restore in a way that looks like the user's
fault.

## Discovering a version

The flat-container index lists every published version of a package, oldest
first:

```bash
curl -s https://api.nuget.org/v3-flatcontainer/arturrios.mediator/index.json
```

The id in the URL is **lower-cased**. The response is `{"versions": [...]}`.

Rules for picking from that list:

1. **Skip prerelease** — anything containing `-` (`1.2.0-beta.1`, `10.0.0-rc.2`).
2. **`Microsoft.*` runtime-versioned packages take the highest stable `10.x`,
   and every one of them takes the *same* version.** This covers all EF Core
   packages, `Microsoft.AspNetCore.DataProtection*`, and every
   `Microsoft.Extensions.*`. Resolve `Microsoft.EntityFrameworkCore` first and
   reuse that exact version for its siblings; if a sibling has not published it,
   stop and report rather than mixing.
3. **Third-party packages that version with the runtime take the highest stable
   version whose major is the target runtime's — `10`.** `EFCore.NamingConventions`,
   `Serilog.AspNetCore`, `Npgsql.EntityFrameworkCore.PostgreSQL`, every
   `Serilog.Extensions.*`, and any other package whose major follows .NET's. Once
   a newer .NET ships, "highest stable" picks its major: `EFCore.NamingConventions`
   11 targets `net11.0` only (NU1202), and `Serilog.AspNetCore` 11 pulls the
   `Microsoft.Extensions.*` 11 abstractions, which collide with the pinned 10.x
   (NU1109).
4. **Everything else takes the highest stable version overall.**
5. **A package that resolves to nothing** — renamed, unlisted, network down —
   is a stop condition. Report which id failed. Never substitute a version you
   remember.

`dotnet package search <id> --exact-match --format json` works too when the SDK
is available; the flat-container URL needs nothing but `curl` (PowerShell:
`(Invoke-RestMethod https://api.nuget.org/v3-flatcontainer/arturrios.mediator/index.json).versions`).

## xUnit v3, not v2

The test framework is **`xunit.v3.mtp-off`** — xUnit v3 on the VSTest runner that
`dotnet test` uses by default. Not `xunit`: that id is v2, and `ArturRios.Util.Test`
(5.x and later) is built on xUnit v3, so a v2 reference puts two `Xunit` assemblies in
the project and every `Assert` / `[Fact]` is ambiguous (CS0433). Not plain `xunit.v3`
either: from 4.0 it installs the Microsoft Testing Platform v2 build
(`xunit.v3.mtp-v2`), and this suite runs through VSTest — `default.runsettings`, the
trx logger, `--filter "Category=…"` and `--collect:"XPlat Code Coverage"`. Check the
xUnit major the resolved `ArturRios.Util.Test` depends on (its `.nuspec` lists
`xunit.v3.extensibility.core`) and take `xunit.v3.mtp-off` at that major's highest
stable. `xunit.runner.visualstudio` (3.x and later run v3) and `Microsoft.NET.Test.Sdk`
stay: they are what VSTest discovers and runs the tests through.

## Why the unreferenced packages are listed

`Microsoft.EntityFrameworkCore.Relational`, `.Abstractions`, and `.Analyzers`
appear in the props file although no project references them directly. They are
exactly the transitive dependencies that would otherwise sit a patch behind
`Microsoft.EntityFrameworkCore`: `ArturRios.Data.Relational.Core` carries its own
EF Core dependency, so a project referencing `Microsoft.EntityFrameworkCore.Design`
directly resolves one version while a project that only gets EF Core through the
library resolves another, and the two assemblies disagree at compile time
(CS1705). With `CentralPackageTransitivePinningEnabled`, the versions below win
over whatever a dependency asked for, so every assembly sees one EF Core.

**Do not remove them because "nothing references them".** That is the reason
they are there.

`ArturRios.Output` is the opposite case and is listed for the opposite reason:
it arrives transitively through `ArturRios.Mediator` and `ArturRios.Util.WebApi`,
so a build succeeds without it — but Command, Query and WebApi all name
`DataOutput<T>` / `ProcessOutput` / `PaginatedOutput<T>` in their own signatures.
It is a real dependency of those projects, not an implementation detail of
another one, and the codebase declares what it uses directly.

## Directory.Packages.props

Written to the repository root. `{{version}}` is what step 1 resolved.

```xml
<Project>
  <!--
    Central package management for every project in the repository — src/, tests/, and tools/.
    A PackageReference names a package; this file alone decides its version.

    Transitive pinning is on, which is what keeps the graph coherent rather than merely tidy: the
    ArturRios.Data.* packages carry their own EntityFrameworkCore dependency, so without it a
    project that references Microsoft.EntityFrameworkCore.Design directly resolves EF Core one patch
    ahead of a project that only gets EF Core through ArturRios.Data.Relational.Core, and the two
    disagree at compile time (CS1705).
  -->
  <PropertyGroup>
    <ManagePackageVersionsCentrally>true</ManagePackageVersionsCentrally>
    <CentralPackageTransitivePinningEnabled>true</CentralPackageTransitivePinningEnabled>
  </PropertyGroup>
  <!-- The libraries the API's patterns are built on. -->
  <ItemGroup>
    <PackageVersion Include="ArturRios.Data.PostgreSql" Version="{{version}}" />
    <PackageVersion Include="ArturRios.Data.Relational.Core" Version="{{version}}" />
    <PackageVersion Include="ArturRios.Mediator" Version="{{version}}" />
    <PackageVersion Include="ArturRios.Output" Version="{{version}}" />
    <PackageVersion Include="ArturRios.Util" Version="{{version}}" />
    <PackageVersion Include="ArturRios.Util.WebApi" Version="{{version}}" />
  </ItemGroup>
  <!--
    EF Core. Relational, Abstractions, and Analyzers are listed although no project references them
    directly: they are exactly the transitive dependencies that would otherwise stay a patch behind
    Microsoft.EntityFrameworkCore and reintroduce the split described above.
  -->
  <ItemGroup>
    <PackageVersion Include="EFCore.NamingConventions" Version="{{version}}" />
    <PackageVersion Include="Microsoft.EntityFrameworkCore" Version="{{version}}" />
    <PackageVersion Include="Microsoft.EntityFrameworkCore.Abstractions" Version="{{version}}" />
    <PackageVersion Include="Microsoft.EntityFrameworkCore.Analyzers" Version="{{version}}" />
    <PackageVersion Include="Microsoft.EntityFrameworkCore.Design" Version="{{version}}" />
    <PackageVersion Include="Microsoft.EntityFrameworkCore.Relational" Version="{{version}}" />
  </ItemGroup>
  <!-- Everything else the product depends on. -->
  <ItemGroup>
    <PackageVersion Include="FluentValidation" Version="{{version}}" />
    <PackageVersion Include="Microsoft.AspNetCore.DataProtection" Version="{{version}}" />
    <PackageVersion Include="Microsoft.AspNetCore.DataProtection.EntityFrameworkCore" Version="{{version}}" />
    <PackageVersion Include="Microsoft.Extensions.DependencyInjection.Abstractions" Version="{{version}}" />
    <PackageVersion Include="Microsoft.Extensions.Logging.Abstractions" Version="{{version}}" />
    <PackageVersion Include="Microsoft.IdentityModel.JsonWebTokens" Version="{{version}}" />
    <PackageVersion Include="Serilog" Version="{{version}}" />
    <PackageVersion Include="Serilog.AspNetCore" Version="{{version}}" />
    <PackageVersion Include="Serilog.Sinks.Map" Version="{{version}}" />
    <PackageVersion Include="Swashbuckle.AspNetCore" Version="{{version}}" />
  </ItemGroup>
  <!-- Test-only packages. -->
  <ItemGroup>
    <PackageVersion Include="ArturRios.Util.Test" Version="{{version}}" />
    <PackageVersion Include="Bogus" Version="{{version}}" />
    <PackageVersion Include="Microsoft.NET.Test.Sdk" Version="{{version}}" />
    <PackageVersion Include="Moq" Version="{{version}}" />
    <PackageVersion Include="Testcontainers.PostgreSql" Version="{{version}}" />
    <PackageVersion Include="coverlet.collector" Version="{{version}}" />
    <PackageVersion Include="xunit.v3.mtp-off" Version="{{version}}" />
    <PackageVersion Include="xunit.runner.visualstudio" Version="{{version}}" />
  </ItemGroup>
</Project>
```

## Restore — the safety net

The rules above cannot foresee every package that starts tracking the runtime. So
after writing `Directory.Packages.props`, restore as soon as there is something to
restore — the solution, once `overview.md` step 3 has created the projects that
reference the packages — and before writing any code against them:

```bash
dotnet restore src/<Prefix>.<Name>.sln
```

On **NU1202** (the package does not support `net10.0`), **NU1109** or **NU1605**
(a dependency needs a higher version than the one pinned, or the pin is a
downgrade), step the package the error names down to the highest stable version
whose major matches the runtime, restore again, and list each package stepped down
in the report. Never fix it by raising the `Microsoft.*` pins past 10.x.

## .config/dotnet-tools.json

`dotnet-ef` is a local tool so the Dockerfile's migrations bundle and
`scripts/migrations.py` use one pinned version. Resolve it the same way
(`dotnet-ef` follows the runtime, so take the same 10.x as EF Core):

```bash
dotnet new tool-manifest -o .config
dotnet tool install dotnet-ef --version <the EF Core version>
```

**`-o .config` is required.** On the .NET 10 SDK, a bare `dotnet new tool-manifest`
writes `./dotnet-tools.json` in the current directory, not `.config/dotnet-tools.json`.
Both work for `dotnet tool restore`, which searches up the tree for either — so
the mistake does not surface locally. It surfaces in `docker build`, where the
Dockerfile copies `.config/dotnet-tools.json` explicitly and fails with
`"/.config/dotnet-tools.json": not found`. Put it where the Dockerfile looks.

## Vulnerability floors

`Directory.Packages.props` is also where a security floor goes — a
`PackageVersion` for a package nothing references directly, pinning it above a
known-vulnerable version a dependency would otherwise resolve. Add one with a
comment naming the advisory when `scripts/vulnerabilities.py` reports it, not
speculatively at scaffold time.
