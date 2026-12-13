param (
    [switch] $pre_install,
    [switch] $install,
    [switch] $pre_uninstall,
    [switch] $uninstall
)

function pre_install {
    if (!(Test-Path "$persist_dir\config") -and (Test-Path "$env:LOCALAPPDATA\Syncthing")) {
        ensure "$dir\config" | Out-Null
        Copy-Item "$env:LOCALAPPDATA\Syncthing\*" "$dir\config" -Exclude 'LOCK' -Recurse -Force
    }
}

function install {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $exe = get-childitem $dir -filter "syncthing.exe"
    rprop $key $exe.basename 'String' ($exe.fullname + ' --no-console --no-browser')

    # all startup registry entries - don't wait to launch on boot
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'
    rprop $key 'WaitForIdleState' 'DWORD' 0
    rprop $key 'StartupDelayInMSec' 'DWORD' 1

    # start syncthing in background
    $arg = @{CommandLine = ($exe.fullname + ' --no-console --no-browser')}
    Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments $arg | out-null
}

function pre_uninstall {
    if ($p = get-process syncthing -ea 0) {
        stop-process $p -force -ea 0
        wait-process -inputobject $p -ea 0
        start-sleep 0.5
    }
}

function uninstall {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    rp $key syncthing
}

function main {
    if ($pre_install) {
        pre_install
    } elseif ($install) {
        import-module chplib -force
        install
    } elseif ($pre_uninstall) {
        pre_uninstall
    }
    elseif ($uninstall) {
        uninstall
    }
}

main
