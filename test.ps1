<#
.SYNOPSIS
    Bootstrap a dagger-helpers repo with Python and Go module folders.

.DESCRIPTION
    • Creates the directory tree
    • Adds minimal boiler-plate files so `dagger call …` works immediately
    • Does NOT overwrite existing files unless -Force is supplied

.PARAMETER Path
    Target folder to create the repo in (default = current directory)

.PARAMETER Force
    Overwrite existing files
#>

param(
    [string]$Path = ".",
    [switch]$Force
)

function New-Dir { param($p) if (-not (Test-Path $p)) { New-Item -ItemType Directory -Path $p | Out-Null } }

# 1) Root folders
$root = Join-Path $Path "dagger-helpers"
New-Dir $root
New-Dir "$root\go"
New-Dir "$root\python\src\helpers_py"
New-Dir "$root\examples"
New-Dir "$root\tests"

# 2) Helper to write a file
function Write-File {
    param($FilePath, [string]$Content)
    if (-not (Test-Path $FilePath) -or $Force) {
        $dir = Split-Path $FilePath
        New-Dir $dir
        $Content | Set-Content -Path $FilePath -NoNewline
        Write-Host "Created $FilePath"
    } else {
        Write-Host "Skipped  $FilePath (exists — use -Force to overwrite)"
    }
}

# 3) Root-level files
Write-File "$root\.gitignore" @"
# generated caches
.venv/
__pycache__/
build/
*.plan
"@

Write-File "$root\README.md" @"
# dagger-helpers
Native Dagger modules (=re-implementation of LibreDevOpsHelpers).

* Python helpers: \`github.com/libre-devops/dagger-helpers/python@<tag>\`
* Go helpers:     \`github.com/libre-devops/dagger-helpers/go@<tag>\`
"@

# 4) Python module
Write-File "$root\python\dagger.json" @"
{
  "name": "dagger-helpers-python",
  "description": "Python implementation of LibreDevOps helpers",
  "sdk": "python"
}
"@

Write-File "$root\python\pyproject.toml" @"
[project]
name = "dagger-helpers-python"
version = "0.1.0"
dependencies = ["dagger-io>=0.10.0"]
"@

Write-File "$root\python\src\helpers_py\__init__.py" ""

Write-File "$root\python\src\helpers_py\main.py" @"
import dagger

@dagger.object_type
class Tf:
    \"\"\"Terraform helpers (Python impl)\"\"\"

    @dagger.function
    async def hello(self) -> str:
        return "hello from Python!"
"@

# 5) Go module
Write-File "$root\go\dagger.json" @"
{
  "name": "dagger-helpers-go",
  "description": "Go implementation of LibreDevOps helpers",
  "sdk": "go"
}
"@

Write-File "$root\go\go.mod" @"
module github.com/libre-devops/dagger-helpers/go

go 1.22

require dagger.io/dagger v0.10.0
"@

Write-File "$root\go\main.go" @'
package main

import (
    "dagger.io/dagger"
)

type Tf struct{} // object namespace

// +dagger:function
func (Tf) Hello() (string, error) {
    return "hello from Go!", nil
}
'@

# 6) Example script
Write-File "$root\examples\hello.py" @"
import dagger, asyncio

async def main():
    async with dagger.Connection() as client:
        mod = await client.module().from_directory(\"$root/python\")
        msg = await mod.Tf().hello()
        print(msg)

if __name__ == \"__main__\":
    asyncio.run(main())
"@

Write-Host "`nScaffold complete. Next steps:"
Write-Host "  cd $root"
Write-Host "  dagger call python/Tf.hello"
Write-Host "  dagger call go/Tf.hello"
