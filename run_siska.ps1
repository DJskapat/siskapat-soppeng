$ErrorActionPreference = 'Stop'

$projectRoot = $PSScriptRoot
$envPath = Join-Path $projectRoot '.env'
$examplePath = Join-Path $projectRoot '.env.example'

if (-not (Test-Path $envPath)) {
    if (Test-Path $examplePath) {
        Copy-Item $examplePath $envPath
        Write-Host 'File .env dibuat dari .env.example.' -ForegroundColor Yellow
        Write-Host 'Isi SUPABASE_URL dan SUPABASE_ANON_KEY di file .env, lalu jalankan ulang .\run_siska.ps1.' -ForegroundColor Yellow
        exit 1
    }
    throw 'File .env tidak ditemukan. Buat file .env berisi SUPABASE_URL dan SUPABASE_ANON_KEY.'
}

$settings = @{}
Get-Content $envPath | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith('#')) {
        $parts = $line -split '=', 2
        if ($parts.Count -eq 2) {
            $name = $parts[0].Trim()
            $value = $parts[1].Trim().Trim('"').Trim("'")
            $settings[$name] = $value
        }
    }
}

$url = $settings['SUPABASE_URL']
$key = $settings['SUPABASE_ANON_KEY']
if ([string]::IsNullOrWhiteSpace($url) -or $url -like '*YOUR_PROJECT_REF*') {
    throw 'SUPABASE_URL belum diisi dengan URL proyek Supabase yang benar di file .env.'
}
if ([string]::IsNullOrWhiteSpace($key) -or $key -like '*YOUR_SUPABASE_PUBLISHABLE_KEY*') {
    throw 'SUPABASE_ANON_KEY belum diisi dengan Publishable Key Supabase di file .env.'
}

Push-Location $projectRoot
try {
    & flutter run "--dart-define=SUPABASE_URL=$url" "--dart-define=SUPABASE_ANON_KEY=$key"
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
finally {
    Pop-Location
}
