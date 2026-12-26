# Read the CV, then let Excel fill in a copy of the original workbook.
param([string]$Template, [string]$Output)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$workspace = Split-Path -Parent $repo
$source = Join-Path $repo '_CV'
if (!$Output) { $Output = Join-Path $workspace 'Publication_Counts_Generated.xlsx' }
# Use the last saved report for formatting when a separate template is absent.
$refreshExisting = $false
if (!$Template) {
    $Template = Join-Path $workspace 'Publication_Counts.xlsx'
    if (!(Test-Path -LiteralPath $Template -PathType Leaf)) {
        $Template = Join-Path $workspace 'Publication_Counts_Generated.xlsx'
        $refreshExisting = $true
    }
}
& "$PSScriptRoot\bat_print.bat" file "Excel destination" "$Output"
$Template = (Resolve-Path -LiteralPath $Template).Path
$Output = [IO.Path]::GetFullPath($Output)
if (!$refreshExisting -and $Template -eq $Output) { throw 'Choose a different file for the output and the template.' }

function Read-CV($filename) {
    $text = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $source $filename)
    return ($text -replace '(?m)(?<!\\)%[^\r\n]*','')
}
function Read-Sections($filename) {
    $sections = [ordered]@{}
    $parts = [regex]::Split((Read-CV $filename), '\\section\*?\{([^}]+)\}')
    for ($i = 1; $i -lt $parts.Count; $i += 2) {
        $sections.Add($parts[$i], $parts[$i+1])
    }
    return $sections
}

# The list in publications.tex decides which records count. The BibTeX key supplies the year.
$categories = [ordered]@{
    'Refereed Journal Publications' = 'Journal'
    'Book / Book Chapter' = 'Book'
    'Prestigious Peer-Reviewed Conference and Workshop Publications' = 'Conf Prestigious'
    'Additional Peer-Reviewed Conference and Workshop Publications' = 'Conf Regular'
    'Peer-Reviewed Short/Abstract Publications' = 'Conf Abstract'
    'Thesis' = 'Thesis'
}
$bib = @{}
foreach ($entry in [regex]::Matches((Read-CV 'chang.bib'), '(?ms)^\s*@\w+\s*\{\s*([^,\s]+)\s*,(.*?)(?=^\s*@\w+\s*\{|\z)')) {
    $bib.Add($entry.Groups[1].Value, $entry.Groups[2].Value)
}
$sections = Read-Sections 'publications.tex'
$counts = @{}
$years = @{}
$seen = @{}
$arxiv = 0
foreach ($section in $sections.Keys) {
    $citations = [regex]::Matches($sections[$section], '\\cvpaper\s*\{\s*([^}\s]+)\s*\}')
    if ($section -ne 'Tech Reports and Preprints' -and !$categories.Contains($section)) {
        if ($citations.Count) { throw "Add the new CV category to the script: $section" }
        continue
    }
    $counts[$section] = $citations.Count
    foreach ($citation in $citations) {
        $key = $citation.Groups[1].Value
        if (!$bib.ContainsKey($key)) { throw "Missing bibliography entry: $key" }
        if ($seen.ContainsKey($key)) { throw "CV lists the same key twice: $key" }
        $seen[$key] = $true
        $fields = $bib[$key]
        if ($section -eq 'Tech Reports and Preprints') {
            if ($fields -match '(?im)^\s*(howpublished|archiveprefix|journal|booktitle|note|url)\s*=.*arxiv') { $arxiv++ }
            continue
        }
        $yearField = [regex]::Match($fields, '(?im)^\s*year\s*=\s*(?:\{([^}]*)\}|"([^"]*)"|(\d{4}))')
        $year = ($yearField.Groups[1].Value + $yearField.Groups[2].Value + $yearField.Groups[3].Value).Trim()
        if ($year -eq '') { $year = 'Year unspecified' }
        elseif ($year -ieq 'to appear') { $year = 'To appear' }
        elseif ($year -notmatch '^\d{4}$') { throw "Check the year of $key ($year)." }
        $years[$year]++
    }
}
foreach ($section in @($categories.Keys) + 'Tech Reports and Preprints') {
    if (!$counts.ContainsKey($section)) { throw "Missing CV section: $section" }
}
$other = Read-Sections 'cv_after_publications.tex'
$extras = [ordered]@{'Patents'='Patents'; 'Disclosure'='Patent Disclosures'; 'Talks'='Public Talks, Poster Sessions, Demos'}
$yearLabels = @($years.Keys | Sort-Object)

# Keep the template's fonts, borders, formulas, column widths and print settings.
# Work on a temporary copy so errors leave the previous output intact.
$tempFile = Join-Path ([IO.Path]::GetTempPath()) ("counts-" + [guid]::NewGuid() + ".xlsx")
Copy-Item -LiteralPath $Template -Destination $tempFile
$excel = $null
$book = $null
$saved = $false
try {
    $excel = New-Object -ComObject Excel.Application
    $excel.DisplayAlerts = $false
    $book = $excel.Workbooks.Open($tempFile, 0, $false)
    $sheet = $book.Worksheets.Item(1)
    function LabelCell($column, $label) {
        $cell = $sheet.Columns.Item($column).Find($label, [Type]::Missing, -4163, 1)
        if ($null -eq $cell) { throw "Template label missing: $label" }
        return $cell
    }
    foreach ($section in $categories.Keys) {
        (LabelCell 2 $categories[$section]).Offset(0,1).Formula = [string]$counts[$section]
    }
    (LabelCell 5 'arXiv').Offset(0,1).Formula = [string]$arxiv
    foreach ($label in $extras.Keys) {
        $heading = $extras[$label]
        if (!$other.Contains($heading)) { throw "Missing CV section: $heading" }
        (LabelCell 5 $label).Offset(0,1).Formula = [string]([regex]::Matches($other[$heading], '(?m)^\s*\\item\b').Count)
    }
    if (!$refreshExisting) {
        foreach ($label in 'Journal under review','Conference under review') {
            (LabelCell 5 $label).Offset(0,1).Formula = '?'  # No submission-status register in the CV.
        }
    }
    $first = (LabelCell 2 'Publication by Years').Row + 1
    $last = $first
    while ($sheet.Range("B$last").Text -ne 'Total') {
        if ($last -gt $sheet.UsedRange.Rows.Count + $sheet.UsedRange.Row) { throw 'Year total is missing in the template.' }
        $last++
    }
    while ($last - $first -lt $yearLabels.Count) {
        $sheet.Rows.Item($last-1).Insert() | Out-Null
        $last++
    }
    $sheet.Range("B$first" + ":C" + ($last-1)).ClearContents() | Out-Null
    $row = $first
    foreach ($year in $yearLabels) {
        $sheet.Range("B$row").Formula = [string]$year
        $sheet.Range("C$row").Formula = [string]$years[$year]
        $row++
    }
    $sheet.Range("C$last").Formula = "=SUM(C" + $first + ":C" + ($last-1) + ")"
    $excel.Calculate()
    $total = ($categories.Keys | ForEach-Object { $counts[$_] } | Measure-Object -Sum).Sum
    if ($sheet.Range("C$last").Value2 -ne $total -or (LabelCell 2 'Thesis').Offset(1,1).Value2 -ne $total) {
        throw 'The category and year totals do not match the CV.'
    }
    $sheet.Range('B2').Select() | Out-Null
    $excel.ActiveWindow.ScrollRow = 1
    $book.Save()
    $saved = $true

} finally {
    if ($book) { $book.Close($false) }
    if ($excel) { $excel.Quit() }
    if (!$saved) { Remove-Item -LiteralPath $tempFile -ErrorAction SilentlyContinue }
}
try {
    if (Test-Path -LiteralPath $Output -PathType Container) { throw 'Expected an output workbook, not a folder.' }
    Move-Item -LiteralPath $tempFile -Destination $Output -Force -ErrorAction Stop
} finally {
    if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -ErrorAction SilentlyContinue }
}
& "$PSScriptRoot\bat_print.bat" pass COUNTS "Excel saved - $total publications, $arxiv arXiv entries."
& "$PSScriptRoot\bat_print.bat" file "Saved workbook" "$Output"
