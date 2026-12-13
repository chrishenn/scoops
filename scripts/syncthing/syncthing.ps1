param (
    [switch] $install,
    [switch] $uninstall
)

function install {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $exe = get-childitem $dir -filter "syncthing.exe"
    rprop $key $exe.basename 'String' $exe.fullname

    # all startup registry entries - don't wait to launch on boot
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'
    rprop $key 'WaitForIdleState' 'DWORD' 0
    rprop $key 'StartupDelayInMSec' 'DWORD' 1
}

function uninstall {
    $exe = get-childitem $dir -filter "syncthing.exe"
    if (get-process -name $exe.basename -ea 0) {
        stop-process -name $exe.basename -ea 0
        wait-process -name $exe.basename -ea 0
        start-sleep 0.5
    }
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    rp $key $exe.basename
}

function main {
    import-module chplib -force

    if ($install) {
        install
    } elseif ($uninstall) {
        uninstall
    }
}
main