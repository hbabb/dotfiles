source "~/.cargo/env.nu"

# Homebrew (brew shellenv has no nushell output, so set it up by hand)
if ('/home/linuxbrew/.linuxbrew/bin/brew' | path exists) {
    $env.HOMEBREW_PREFIX = '/home/linuxbrew/.linuxbrew'
    $env.HOMEBREW_CELLAR = '/home/linuxbrew/.linuxbrew/Cellar'
    $env.HOMEBREW_REPOSITORY = '/home/linuxbrew/.linuxbrew/Homebrew'
    $env.PATH = ($env.PATH | split row (char esep) | prepend ['/home/linuxbrew/.linuxbrew/bin' '/home/linuxbrew/.linuxbrew/sbin'] | uniq)
    $env.INFOPATH = ($env.INFOPATH? | default '' | split row (char esep) | where $it != '' | prepend '/home/linuxbrew/.linuxbrew/share/info' | uniq | str join (char esep))
}
