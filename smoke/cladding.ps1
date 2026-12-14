# Smoke of Direct cladding in Windows Sandbox, run by the ENCY Extension Store's smoke runner beside its own scenarios:
#   sandbox_run.py cladding --scenarios <this folder> --timeout 60
# The runner brings the night ENCY, its licence, a signed-in test account and the store to install from, and the
# library common.ps1 this script dot-sources; nothing here names a host, an account or a machine of its own.
# The road: the store installs the extension with its smart hints, ENCY offers the operation after a restart, and the
# operation of an example project of this repository calculates a toolpath.
. (Join-Path $PSScriptRoot 'common.ps1')

$packageId = 'EncySoftware.DirectCladdingOperation'
$slug = 'encysoftware-directcladdingoperation'
$operationType = 'TDirectCladdingOP'
$operationName = 'cladding'

# a project of examples/ at a commit of every release branch: the runner takes only scripts into the guest
$exampleUrl = 'https://raw.githubusercontent.com/EncySoftware/DirectCladdingOperation/acd83e19f4aa87019ddfe52e84620f4323fc9ada/examples/Example2.stcp'

$installSeconds = 300
$calculateSeconds = 600
$exampleSeconds = 300

# what the store lays into the extension folder: the module, ENCY's files, and the smart hints with their pictures
$expectedFiles = @(
    'DirectCladdingOperationExtension.dll', 'DirectCladdingOperationExtension.settings.json',
    'DirectCladdingOperation_ExtOp.xml', 'DirectCladdingOperation.smarthint', 'package.info.json',
    'SmartHintImages\printing-strategy.png', 'SmartHintImages\start-point.png')

$launcher = Join-Path $bin64 'ency.exe'

function Write-CamcliSettings {
    @{ LaunchCamTimeoutInSeconds = $camcliSeconds; OpenProjectTimeoutInSeconds = $camcliSeconds } | ConvertTo-Json |
        Set-Content $camcliSettings -Encoding UTF8
}

# One camcli command against the running ENCY: its output and why it failed, if it did.
function Invoke-Cam([string]$name, [string]$command, [string[]]$arguments = @(), $seconds = $camcliSeconds) {
    $run = Start-Camcli (@($command, '--cam-path', $launcher, '--settings', $camcliSettings) + $arguments) $name
    $failure = Wait-Camcli $run $name $seconds
    $out = "$(Get-Content (Join-Path $results "camcli-$name-out.txt") -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)"
    [pscustomobject]@{ Failure = $failure; Out = $out; Process = $run }
}

# The JSON camcli prints between its own log lines, which open with a "[hh:mm:ss]" stamp.
function Get-CamJson([string]$text) {
    $lines = @($text -split "`r?`n")
    $first = [Array]::FindIndex($lines, [Predicate[string]] { param($l) $l -match '^\s*(\{|\[\s*([\[{"\]]|$))' })
    if ($first -lt 0) { return $null }
    $close = if ($lines[$first].Trim().StartsWith('[')) { '^\s*\]' } else { '^\s*\}' }
    $last = [Array]::FindLastIndex($lines, [Predicate[string]] { param($l) $l -match $close })
    if ($last -lt $first) { return $null }
    try { ($lines[$first..$last] -join "`n") | ConvertFrom-Json } catch { $null }
}

function Wait-ProductReady {
    Write-CamcliSettings
    try {
        $null = Get-ProductUtilities
        $true
    } catch {
        Save-Screenshot 'ency-not-ready'
        Write-Summary "INFO ENCY does not answer camcli: $($_.Exception.Message)"
        $false
    }
}

function Install-FromStore {
    Step "installing $packageId from the store's link"
    Open-StoreLink "install/$slug"
    $received = Wait-StartPageLog "deep-link pipe: received 'install/$slug" 90
    Check 'the start page receives the install link' ([bool]$received) "no 'deep-link pipe: received' for $slug"
    $outcome = Wait-InstallOutcome $packageId $installSeconds
    Save-Screenshot 'install-outcome'
    if ($outcome) {
        Write-Summary "INFO install outcome $($outcome | ConvertTo-Json -Compress)"
    }
    Check 'the store installs the extension' ($outcome -and "$($outcome.state)" -match 'Registered|^0$') `
        "outcome: $(if ($outcome) { $outcome | ConvertTo-Json -Compress } else { "none within $installSeconds s" })"
}

function Test-ExtensionFolder {
    Step 'reading the extension folder'
    $folder = Get-ExtensionFolder $packageId
    $laid = @(Get-ChildItem $folder -Recurse -File -ErrorAction SilentlyContinue |
        ForEach-Object { $_.FullName.Substring($folder.Length + 1) })
    Write-Summary "INFO $folder holds: $($laid -join ', ')"
    $missing = @($expectedFiles | Where-Object { -not (Test-Path (Join-Path $folder $_)) })
    Check 'the extension folder holds every file of the build, the smart hint pictures in SmartHintImages' ($missing.Count -eq 0) `
        "missing: $($missing -join ', ')"
    $flat = @('printing-strategy.png', 'start-point.png' | Where-Object { Test-Path (Join-Path $folder $_) })
    Check 'no smart hint picture lies flat next to the dll' ($flat.Count -eq 0) "flat: $($flat -join ', ')"
    $info = Get-Content (Join-Path $folder 'package.info.json') -Raw -ErrorAction SilentlyContinue | ConvertFrom-Json
    Write-Summary "INFO installed version $($info.version), SDK $($info.sdkVersion)"
}

function Get-Example {
    Step "downloading $exampleUrl"
    $project = Join-Path $env:TEMP 'DirectCladdingExample.stcp'
    $ProgressPreference = 'SilentlyContinue'
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $exampleUrl -OutFile $project -TimeoutSec $exampleSeconds
    } catch {
        Stop-Environment "the example project did not download: $($_.Exception.Message)"
    }
    $project
}

# The operations of the status tree whose name says Direct cladding: camcli's status leaves the operation type empty.
function Find-CladdingOperations($node) {
    if ($null -eq $node) { return }
    if ("$($node.Name)" -match $operationName -and $node.Id) { $node }
    foreach ($child in @($node.Children)) { Find-CladdingOperations $child }
}

Invoke-Scenario {
    Initialize-Sandbox
    Install-Product
    Use-TestContour
    Set-Persona
    Use-NetworkLicence
    Check 'the start page comes up' (Start-Product) "no CAMStartPage within $launchSeconds s"
    Test-ProductLicensed

    Install-FromStore
    Test-ExtensionFolder

    # ENCY takes a new operation in at its start
    Stop-Product
    Check 'the start page comes up after the install' (Start-Product) "no CAMStartPage within $launchSeconds s"
    if (-not (Wait-ProductReady)) {
        Check 'ENCY answers camcli' $false 'see ency-not-ready.png'
        return
    }

    $project = Get-Example
    Step 'opening the example project'
    $opened = Invoke-Cam 'open-example' 'open-project' @('--project', $project)
    Check 'the example project opens' (-not $opened.Failure) "$($opened.Failure)"
    if ($opened.Failure) { return }

    $types = Invoke-Cam 'types' 'list-operation-types' @('--format', 'json')
    Check 'ENCY offers Direct cladding' ("$($types.Out)" -match [regex]::Escape($operationType)) "no $operationType among the operation types"

    Step 'calculating the example project'
    $calculated = Invoke-Cam 'calculate' 'calculate' @('--format', 'json') $calculateSeconds
    Save-Screenshot 'calculated'
    Write-Summary "INFO calculate: $($calculated.Failure) $((Get-CamJson $calculated.Out) | ConvertTo-Json -Compress -Depth 8)"
    $status = Invoke-Cam 'status' 'status' @('--format', 'json', '--stats')
    $tree = Get-CamJson $status.Out
    $operations = @(Find-CladdingOperations $tree)
    Write-Summary "INFO Direct cladding operations: $(($operations | ForEach-Object { "$($_.Name) $($_.Id) calculated $($_.IsCalculated) error $($_.IsError) work $($_.Length.Work)" }) -join '; ')"
    Check 'the example project has a Direct cladding operation' ($operations.Count -gt 0) "no operation named like '$operationName' in the status tree"
    $worked = @($operations | Where-Object { $_.IsCalculated -and -not $_.IsError -and [double]$_.Length.Work -gt 0 })
    Check 'Direct cladding calculates a toolpath' ((-not $calculated.Failure) -and $worked.Count -gt 0) `
        "calculate: $($calculated.Failure); calculated without error and with work length: $($worked.Count) of $($operations.Count)"
    Save-Screenshot 'toolpath'
    Stop-Product
}
