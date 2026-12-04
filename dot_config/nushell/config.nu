# Rust (cargo) binaries. `source` needs its file to exist when the config is
# parsed, so add the folder directly, and only when Rust is installed.
if ('~/.cargo/bin' | path expand | path exists) {
    use std/util "path add"
    path add '~/.cargo/bin'
}

# Homebrew (brew shellenv has no nushell output, so set it up by hand)
if ('/home/linuxbrew/.linuxbrew/bin/brew' | path exists) {
    $env.HOMEBREW_PREFIX = '/home/linuxbrew/.linuxbrew'
    $env.HOMEBREW_CELLAR = '/home/linuxbrew/.linuxbrew/Cellar'
    $env.HOMEBREW_REPOSITORY = '/home/linuxbrew/.linuxbrew/Homebrew'
    $env.PATH = ($env.PATH | split row (char esep) | prepend ['/home/linuxbrew/.linuxbrew/bin' '/home/linuxbrew/.linuxbrew/sbin'] | uniq)
    $env.INFOPATH = ($env.INFOPATH? | default '' | split row (char esep) | where $it != '' | prepend '/home/linuxbrew/.linuxbrew/share/info' | uniq | str join (char esep))
}
