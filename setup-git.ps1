# Script pour initialiser et pousser vers GitHub

# S'assurer qu'on est dans le bon répertoire
Set-Location -Path "c:\src\Projet_immobilier_app"

# Supprimer récursivement tous les dépôts .git imbriqués
Write-Host "Suppression des dépôts git imbriqués..."
Get-ChildItem -Path . -Directory -Recurse -Filter ".git" -Force | Where-Object { $_.FullName -ne "c:\src\Projet_immobilier_app\.git" } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

# Vérifier si git est initialisé
if (-not (Test-Path ".git")) {
    Write-Host "Initialisation du dépôt git..."
    git init
}

# Ajouter le remote origin
Write-Host "Configuration du remote GitHub..."
git remote remove origin 2>$null
git remote add origin https://github.com/kengneouafocabrel/mon-portfolio-js.git

# Ajouter tous les fichiers
Write-Host "Ajout des fichiers..."
git add .

# Créer le commit
Write-Host "Création du commit..."
git commit -m "Initial commit: Projet immobilier app"

# Pousser vers GitHub
Write-Host "Push vers GitHub..."
git push -u origin master

Write-Host "Terminé!"
