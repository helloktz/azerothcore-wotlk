$exe = 'D:\Developer\Workspace\MPQEditor-cli\dist\MPQEditor-cli.exe'
$root = 'D:\Game\World of Warcraft 3.3.5 - Gaming'
$icons = Get-ChildItem (Join-Path $root 'Interface\ICONS') -File
$mpqs = Get-ChildItem (Join-Path $root 'Data') -Recurse -Filter *.MPQ -File
$temp = Join-Path $env:TEMP 'wow-icon-check'
New-Item -ItemType Directory -Force $temp | Out-Null
$rows = @()
foreach ($icon in $icons) {
    $internal = 'Interface\Icons\' + $icon.Name
    $found = @()
    foreach ($mpq in $mpqs) {
        $res = & $exe list $mpq.FullName "*$($icon.Name)" 2>$null | Where-Object { $_.Trim() -ieq $internal }
        if ($res) {
            $out = Join-Path $temp ($mpq.BaseName + '_' + $icon.Name)
            Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue
            & $exe extract $mpq.FullName $internal $out 2>$null | Out-Null
            if (Test-Path $out) {
                $found += [pscustomobject]@{ Archive = $mpq.Name; Hash = (Get-FileHash $out -Algorithm SHA256).Hash }
            }
        }
    }
    $loose = (Get-FileHash $icon.FullName -Algorithm SHA256).Hash
    $same = ($found | Where-Object Hash -eq $loose).Count
    $rows += [pscustomobject]@{ Icon = $icon.Name; LooseSize = $icon.Length; MpqCount = $found.Count; SameHash = $same; MpqHashes = (($found | ForEach-Object { $_.Archive + ':' + $_.Hash.Substring(0, 12) }) -join ';') }
}
$rows | Export-Csv -NoTypeInformation -Encoding UTF8 'D:\Developer\Workspace\azerothcore-wotlk\docs_wow_gaming_icons_mpq_compare.csv'
$rows | Group-Object { if ($_.MpqCount -eq 0) { 'No MPQ copy' } elseif ($_.SameHash -gt 0) { 'Same as MPQ' } else { 'Different from MPQ' } } | Select-Object Name, Count
$rows | Format-Table Icon, MpqCount, SameHash -AutoSize
