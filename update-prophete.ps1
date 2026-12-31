# ─────────────────────────────────────────────────────────────
# Agent "Prophète 2027" — met à jour le dépôt GitHub Pages
# Usage :  .\update-prophete.ps1            (recherche le dernier
#          prophete-2027*.html dans Téléchargements)
#          .\update-prophete.ps1 -Fichier C:\chemin\jeu.html
# ─────────────────────────────────────────────────────────────
param(
    [string]$Fichier = "",
    [string]$Message = ""
)

$ErrorActionPreference = "Stop"

# ── Configuration ───────────────────────────────────────────
$Repo = "C:\Users\bertr\OneDrive\workspace_bg\propheties2027"
$Downloads = [Environment]::GetFolderPath("UserProfile") + "\Downloads"

# ── 1. Trouver le fichier source ─────────────────────────────
if (-not $Fichier) {
    $candidats = Get-ChildItem -Path $Downloads -Filter "prophete-2027*.html" -File -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending
    if ($candidats.Count -eq 0) {
        Write-Host "❌ Aucun fichier prophete-2027*.html trouvé dans $Downloads" -ForegroundColor Red
        Write-Host "   Téléchargez d'abord le jeu, ou passez le chemin : .\update-prophete.ps1 -Fichier <chemin>"
        exit 1
    }
    $Fichier = $candidats[0].FullName
}

if (-not (Test-Path $Fichier)) {
    Write-Host "❌ Fichier introuvable : $Fichier" -ForegroundColor Red
    exit 1
}

Write-Host "📦 Source     : $Fichier"
Write-Host "🗂  Dépôt       : $Repo"

# ── 2. Vérifier que le nouveau fichier diffère ────────────────
$cible = Join-Path $Repo "index.html"
$identique = (Test-Path $cible) -and
    ((Get-FileHash $Fichier).Hash -eq (Get-FileHash $cible).Hash)

if ($identique) {
    Write-Host "✅ index.html est déjà à jour, rien à faire." -ForegroundColor Green
    exit 0
}

# ── 3. Mettre à jour le dépôt ────────────────────────────────
Set-Location $Repo

git pull --quiet 2>$null
if ($LASTEXITCODE -ne 0) { Write-Host "⚠  git pull a échoué (connexion ?), on continue quand même." -ForegroundColor Yellow }

Copy-Item $Fichier $cible -Force

if (-not $Message) { $Message = "Mise à jour du jeu ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))" }

git add index.html
git commit -m $Message
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Commit impossible. Vérifiez git." -ForegroundColor Red
    exit 1
}

git push
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Push échoué. Vérifiez votre authentification GitHub (gh auth login)." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "🎉 Terminé ! Le jeu est poussé sur GitHub." -ForegroundColor Green
Write-Host "   En ligne dans 1-2 minutes : https://bertrand82.github.io/propheties2027/"
