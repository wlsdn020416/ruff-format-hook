# PostToolUse 훅: Claude가 .py 파일을 수정하면 ruff format으로 자동 정리한다.
# Claude Code가 표준 입력(stdin)으로 JSON을 넘겨 준다. 예: {"tool_input": {"file_path": "C:\\...\\a.py"}, ...}
# ruff 찾는 순서: ruff -> uvx ruff -> python -m ruff. 셋 다 없으면 경고만 하고 작업은 막지 않는다.

[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$raw = [Console]::In.ReadToEnd()
$data = $raw | ConvertFrom-Json

$file = $data.tool_input.file_path
if (-not $file) { exit 0 }
if ([System.IO.Path]::GetExtension($file) -ne '.py') { exit 0 }
if (-not (Test-Path -LiteralPath $file)) { exit 0 }

# 1) 사용할 ruff 실행 방법 고르기
$exe = $null
$prefix = @()
if (Get-Command ruff -ErrorAction SilentlyContinue) {
    $exe = 'ruff'
}
elseif (Get-Command uvx -ErrorAction SilentlyContinue) {
    $exe = 'uvx'; $prefix = @('ruff')
}
elseif (Get-Command python -ErrorAction SilentlyContinue) {
    python -m ruff --version *> $null
    if ($LASTEXITCODE -eq 0) { $exe = 'python'; $prefix = @('-m', 'ruff') }
}

# 2) 못 찾으면 경고 (exit 2 + stderr 메시지는 Claude에게 전달된다)
if (-not $exe) {
    [Console]::Error.WriteLine("[format-python 훅] ruff가 설치되어 있지 않아 자동 포맷을 건너뜁니다: $file")
    [Console]::Error.WriteLine("설치 방법(택 1): powershell -c `"irm https://astral.sh/ruff/install.ps1 | iex`"  /  pip install ruff  /  uv tool install ruff")
    exit 2
}

# 3) 포맷 실행
& $exe @prefix format --quiet "$file"
if ($LASTEXITCODE -eq 0) {
    Write-Output "ruff format 완료 ($exe): $file"
}
exit 0
