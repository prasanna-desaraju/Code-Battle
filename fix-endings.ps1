$file = 'c:\Users\asus\CodeGeek\.gitattributes'
$content = [System.IO.File]::ReadAllText($file)
$content = $content -replace "`r`n", "`n"
[System.IO.File]::WriteAllText($file, $content, [System.Text.Encoding]::UTF8)
Write-Host "Fixed line endings in .gitattributes"
