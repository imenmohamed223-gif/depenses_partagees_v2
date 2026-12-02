param([string]$Path = "RAPPORT_FINAL.docx")
$ErrorActionPreference = 'SilentlyContinue'
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$doc = $word.Documents.Open((Resolve-Path $Path).Path, $false, $true)
$doc.Repaginate()
$pages = $doc.ComputeStatistics(2)
Write-Output "Word pages: $pages"
$doc.Close($false)
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
