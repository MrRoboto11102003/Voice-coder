param(
  [string]$RepoPath = "C:\Users\adity\Coding\Agent testing\test repo",
  [string]$AllowedRoot = "C:\Users\adity\Coding\Agent testing",
  [string]$TaskFile = ".\demo\structured\fizzbuzz-task.json"
)

$ErrorActionPreference = "Stop"

function Resolve-ExistingPath([string]$PathValue) {
  return [System.IO.Path]::GetFullPath((Resolve-Path -LiteralPath $PathValue).Path)
}

function Resolve-NewPath([string]$PathValue) {
  return [System.IO.Path]::GetFullPath($PathValue)
}

function Assert-UnderRoot([string]$PathValue, [string]$RootValue, [string]$Label) {
  $rootWithSlash = $RootValue.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
  $comparison = [System.StringComparison]::OrdinalIgnoreCase

  if (-not ($PathValue.Equals($RootValue, $comparison) -or $PathValue.StartsWith($rootWithSlash, $comparison))) {
    throw "$Label must stay under '$RootValue'. Got '$PathValue'."
  }
}

function Assert-GitRepo([string]$PathValue) {
  git -C $PathValue rev-parse --is-inside-work-tree | Out-Null
}

$allowedRootFull = Resolve-ExistingPath $AllowedRoot
$repoFull = Resolve-ExistingPath $RepoPath
$taskFull = Resolve-ExistingPath $TaskFile

Assert-UnderRoot $repoFull $allowedRootFull "Repo path"
Assert-GitRepo $repoFull

$task = Get-Content -LiteralPath $taskFull -Raw | ConvertFrom-Json
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$branchName = "codex/voice-fizzbuzz-$timestamp"
$worktreesRoot = Join-Path $allowedRootFull "voice-coder-worktrees"
$codexHome = Join-Path $allowedRootFull "voice-coder-codex-home"
$repoName = Split-Path -Leaf $repoFull
$worktreePath = Join-Path $worktreesRoot "$repoName-fizzbuzz-$timestamp"
$worktreeFull = Resolve-NewPath $worktreePath
$codexHomeFull = Resolve-NewPath $codexHome

Assert-UnderRoot $worktreeFull $allowedRootFull "Worktree path"
Assert-UnderRoot $codexHomeFull $allowedRootFull "Codex home path"

New-Item -ItemType Directory -Force -Path $worktreesRoot | Out-Null
New-Item -ItemType Directory -Force -Path $codexHomeFull | Out-Null

Write-Host "Repo: $repoFull"
Write-Host "Allowed root: $allowedRootFull"
Write-Host "Worktree: $worktreeFull"
Write-Host "Branch: $branchName"
Write-Host "Codex home: $codexHomeFull"

git -C $repoFull worktree add -b $branchName $worktreeFull HEAD

$prompt = @"
You are running inside an isolated git worktree created by the voice-coder wrapper.

Hard safety rules:
- Work only inside this repository/worktree.
- Do not read or write files outside this worktree.
- Do not switch branches.
- Do not push, merge, rebase, or reset.
- Do not install dependencies unless absolutely necessary.

Structured task:
$($task | ConvertTo-Json -Depth 10)

Codex prompt:
$($task.codexPrompt)
"@

try {
  $previousCodexHome = $env:CODEX_HOME
  $env:CODEX_HOME = $codexHomeFull
  $prompt | codex exec --cd $worktreeFull --sandbox workspace-write -
} finally {
  $env:CODEX_HOME = $previousCodexHome

  Write-Host ""
  Write-Host "Post-run status:"
  git -C $worktreeFull status --short

  Write-Host ""
  Write-Host "Changed files:"
  git -C $worktreeFull diff --name-only
  git -C $worktreeFull diff --cached --name-only
  git -C $worktreeFull ls-files --others --exclude-standard
}
