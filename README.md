# ruff-format-hook

Claude Code가 `.py` 파일을 수정할 때마다 [ruff](https://docs.astral.sh/ruff/)로 자동 포맷하는 **PostToolUse 훅** 플러그인입니다.

```python
# Claude가 이렇게 써도
def add( a,b ):
    return a+b
x=[1,2,   3]

# 저장 직후 자동으로
def add(a, b):
    return a + b


x = [1, 2, 3]
```

## 동작 방식

1. Claude가 `Edit`, `Write`, `MultiEdit` 도구로 파일을 바꾸면 훅이 실행됩니다.
2. 확장자가 `.py`가 아니면 아무것도 하지 않습니다.
3. ruff를 아래 순서로 찾아 `ruff format`을 실행합니다.
   1. `ruff` 명령 (pip, Anaconda, 공식 설치 스크립트 등)
   2. `uvx ruff` (uv만 있으면 첫 실행 때 자동 다운로드)
   3. `python -m ruff`
4. 셋 다 없으면 파일은 그대로 두고, 설치 방법을 담은 경고를 Claude에게 전달합니다(종료 코드 2).

## 요구 사항

- Windows + Windows PowerShell 5.1 (`powershell.exe`)
- Claude Code
- ruff (없으면 아래 중 하나로 설치)

```powershell
powershell -c "irm https://astral.sh/ruff/install.ps1 | iex"   # Python 없이 설치
pip install ruff
uv tool install ruff
```

## 설치

PowerShell에서 **훅을 적용할 프로젝트 폴더로 이동한 뒤** 실행합니다.

```powershell
claude plugin marketplace add wlsdn020416/ruff-format-hook
claude plugin install ruff-format-hook@ruff-format-hook --scope local
```

`--scope` 값에 따라 적용 범위가 달라집니다.

| scope | 적용 범위 | 기록되는 파일 |
|---|---|---|
| `local` | 이 프로젝트, 나만 | `.claude/settings.local.json` (git 제외) |
| `project` | 이 프로젝트, 팀 전체 | `.claude/settings.json` (git 공유) |
| `user` | 내 모든 프로젝트 | `~/.claude/settings.json` |

Claude Code 안에서 `/plugin` 메뉴로 설치해도 됩니다.

## 확인

1. 설치한 프로젝트에서 Claude Code를 새로 실행합니다.
2. `/hooks`를 입력해 PostToolUse에 훅이 보이는지 확인합니다.
3. Claude에게 "test.py에 `def add( a,b ):return a+b` 를 띄어쓰기 그대로 저장해 줘"라고 부탁합니다.
4. `Get-Content test.py`로 열어 `def add(a, b):`처럼 정리되었는지 봅니다. 훅 메시지는 `Ctrl+O`(상세 보기)에서 볼 수 있습니다.

스크립트만 따로 시험하려면:

```powershell
'{"tool_input":{"file_path":"C:/path/to/test.py"}}' | powershell -NoProfile -ExecutionPolicy Bypass -File .\hooks\format-python.ps1
```

## 제거

```powershell
claude plugin uninstall ruff-format-hook@ruff-format-hook --scope local
claude plugin marketplace remove ruff-format-hook
```

잠깐 끄기만 하려면 `claude plugin disable ruff-format-hook@ruff-format-hook --scope local`을 사용합니다.

## 파일 구조

```
.claude-plugin/
  marketplace.json   # 마켓플레이스 정의 (이 레포 하나 = 플러그인 하나)
  plugin.json        # 플러그인 메타데이터
hooks/
  hooks.json         # PostToolUse 훅 등록
  format-python.ps1  # 실제 포맷 스크립트 (UTF-8 BOM으로 저장해야 PowerShell 5.1에서 한글이 안 깨짐)
```

## 라이선스

MIT
