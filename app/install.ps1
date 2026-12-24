# 논문 뷰어 설치 (윈도우). 이미 있는 것은 건너뛰므로 여러 번 실행해도 된다.
param([switch]$NoLaunch)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$app  = $PSScriptRoot
$venv = Join-Path $env:LOCALAPPDATA 'paper-viewer\venv'
$vpy  = Join-Path $venv 'Scripts\python.exe'

function Write-Step($t) { Write-Host "`n$t" -ForegroundColor Cyan }

# 실제로 실행되는 3.10 이상 파이썬만 고른다 (이름만 있는 스토어 바로가기는 걸러진다)
function Find-Python {
    $c = @("$env:USERPROFILE\anaconda3\python.exe", "$env:USERPROFILE\miniconda3\python.exe", "$env:ProgramData\anaconda3\python.exe")
    $c += @(Get-ChildItem "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe", "$env:ProgramFiles\Python3*\python.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object { $_.FullName })
    $c += @(Get-Command python -All -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })
    foreach ($p in $c) {
        if (-not $p -or -not (Test-Path $p)) { continue }
        try {
            & $p -c "import sys, venv; sys.exit(0 if (3,10) <= sys.version_info[:2] <= (3,14) and sys.maxsize > 2**32 else 1)" 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { return $p }
        } catch { }
    }
}

function Find-Claude {
    $local = "$env:USERPROFILE\.local\bin\claude.exe"
    if (Test-Path $local) { return $local }
    $c = Get-Command claude -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { return $c.Source }
}

try {
    Write-Step '[1/4] 파이썬 확인'
    $py = Find-Python
    if (-not $py) {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            throw '파이썬이 없고 자동 설치 도구(winget)도 없습니다. https://www.python.org/downloads/ 에서 파이썬을 설치한 뒤 다시 실행해 주세요.'
        }
        Write-Host '파이썬이 없어서 설치합니다. 몇 분 걸릴 수 있습니다.'
        winget install --id Python.Python.3.13 -e --source winget --scope user --accept-package-agreements --accept-source-agreements
        $py = Find-Python
        if (-not $py) { throw '파이썬 설치가 끝나지 않았습니다. https://www.python.org/downloads/ 에서 직접 설치한 뒤 다시 실행해 주세요.' }
    }
    Write-Host "사용: $py"

    Write-Step '[2/4] PDF 부품(PyMuPDF) 설치'
    if (-not (Test-Path $vpy)) {
        & $py -m venv $venv
        if ($LASTEXITCODE -ne 0) { throw '뷰어 전용 파이썬 공간을 만들지 못했습니다.' }
    }
    & $vpy -m pip install --disable-pip-version-check --quiet 'pymupdf==1.27.2.2'
    if ($LASTEXITCODE -ne 0) { throw 'PDF 부품을 받지 못했습니다. 인터넷 연결을 확인하고 다시 실행해 주세요.' }
    & $vpy -c 'import fitz'
    if ($LASTEXITCODE -ne 0) { throw 'PDF 부품이 이 컴퓨터에서 실행되지 않습니다.' }
    Write-Host '완료'

    Write-Step '[3/4] Claude Code 확인'
    $claude = Find-Claude
    if (-not $claude) {
        Write-Host 'Claude Code를 공식 주소에서 설치합니다.'
        # 별도 창 없이 따로 실행한다: 설치 스크립트가 끝나면서 이 창까지 닫는 일을 막는다
        powershell -NoProfile -ExecutionPolicy Bypass -Command 'irm https://claude.ai/install.ps1 | iex'
        $claude = Find-Claude
        if (-not $claude) { throw 'Claude Code 설치가 끝나지 않았습니다. 인터넷 연결을 확인하고 다시 실행해 주세요.' }
    }
    Write-Host "사용: $claude"

    Write-Step '[4/4] Claude 로그인 확인'
    & $claude auth status | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host '아직 로그인되어 있지 않습니다. 새 PowerShell 창에서 아래 명령을 한 번 실행해 주세요.' -ForegroundColor Yellow
        Write-Host '    claude auth login'
        Write-Host '로그인하지 않아도 논문은 볼 수 있고, 번역과 설명만 안 됩니다.'
    } else { Write-Host '완료' }

    Write-Host "`n설치가 끝났습니다. 다음부터는 paper-viewer.bat만 더블클릭하면 됩니다." -ForegroundColor Green
    if (-not $NoLaunch) { Start-Process (Join-Path (Split-Path $app) 'paper-viewer.bat') }
    exit 0
} catch {
    Write-Host "`n멈췄습니다: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
