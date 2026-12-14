# 全量回归：16 套测试逐套执行并汇总
$g = 'E:\Godot\Godot_v4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe'
$suites = @(
    'run_story_walk', 'run_story_walk_late', 'run_stage20_smoke',
    'run_interaction_router', 'run_audio_system', 'run_game_state_reset',
    'run_scene_restore', 'run_stage21', 'run_stage22', 'run_stage23',
    'run_stage26_p1', 'run_stage26_p1b', 'run_stage26_crt',
    'run_stage26_p131', 'run_stage26_p132', 'run_stage26_p133'
)
$summary = @()
foreach ($s in $suites) {
    $out = & $g --headless --path . --script "res://tests/$s.gd" --quit-after 24000 2>&1 | Out-String
    $m = [regex]::Match($out, '=== (\d+) checks, (\d+) failed ===')
    $ok = $out -match 'RESULT OK' -or ($m.Success -and $m.Groups[2].Value -eq '0')
    $summary += [pscustomobject]@{
        Suite  = $s
        Checks = if ($m.Success) { $m.Groups[1].Value } else { '?' }
        Failed = if ($m.Success) { $m.Groups[2].Value } else { '?' }
        OK     = if ($ok) { 'PASS' } else { 'FAIL' }
    }
}
$summary | Format-Table -AutoSize
$total = ($summary | Where-Object { $_.Checks -ne '?' } | Measure-Object -Property Checks -Sum).Sum
$failed = ($summary | Where-Object { $_.Failed -ne '?' } | Measure-Object -Property Failed -Sum).Sum
"TOTAL: $total checks, $failed failed"
git diff --stat project.godot
if (-not (git diff --quiet project.godot)) { 'project.godot MODIFIED!' } else { 'project.godot: clean' }
