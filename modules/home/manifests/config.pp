class home::config (
    $multiplex_ssh = lookup('multiplex_ssh',undef,undef, false),
    $ssh_canonical_domains = lookup('ssh_canonical_domains',undef,undef,['zxz.li'])
) {
    include home::common
    require home::vars
    $homedir = $home::common::homedir
    user { xani:
        ensure => present,
#        shell  => '/bin/bash',
    }
    File {
        owner => xani,
        group => xani,
    }

    if $dmi.dig('chassis','type') =~ /aptop|otebook|ablet/ {
        ensure_packages(['light','autorandr'])
        home::config::file { 'autorandr-postswitch':
            target => '.config/autorandr/postswitch',
            mode   => '755',
        }
    } else {
        include home::tweaks::disable_maccel
    }
    if $location == 'arte' {
        include home::tweaks::disable_pcspeaker
    }
    home::config::file {
        bash_prompt:;
        bash_functions:;
        bashrc:;
        'conky.lua': target => '.config/conky/conky.conf';
        'conky2.lua': target => '.config/conky/conky2.conf';
        ctags:;
        gitconfig:;
        gitignore_global:;
        htoprc:;
        inputrc:;
        perlconsolerc:;
        screenrc:;
        toprc:;
        "tmux.conf":;
        xsessionrc:;
        xmodmap:;
        zile:;
        zshrc:;
        "Xresources":;
        ssh_config:
            target => '.ssh/config';
        terminator:
            target => ".config/terminator/config";
        tilda:
            target => '.config/tilda/config_0';
#        "i3status.conf":;
        "i3blocks.conf":
            target => '.config/i3blocks/config';
        "i3-config":
            target => '.config/i3/config';
        "gtkrc-2.0":;
        "gtkrc-3.0":
            target => '.config/gtk-3.0/settings.ini';
        "dunstrc":
            target => '.config/dunst/dunstrc';
        "mpv.input":
            target => '.config/mpv/input.conf';
        "rofi.theme":
            target => '.local/share/rofi/themes/xani.rasi';
        "rofi.config":
            target => '.config/rofi/config.rasi';
        "todo.txt":
            target => '.config/todo/config';
    }
    file { 'i3-legacy':
        source => "${homedir}/.config/i3/config",
        path   => "${homedir}/.i3/config",
    }

    home::config::exec {
        git-wtf:;
        ssh-askpass-wrapper:;
        notify-wrapper:;
        puppet-notify:;
        fetch-repos:;
        from-template:;
        testbot:;
        gpg-pinentry:;
        wd:;
        idea:;
        mouse-acc-fix:;
        weekday:;
        fetch-repos-cron:
            target => "/etc/cron.daily/fetch-repos";
        meta:;
        'i3blocks/vpn':
            target => "$homedir/.config/i3blocks/blocks/vpn";
        'i3blocks/tinymon':
            target => "$homedir/.config/i3blocks/blocks/tinymon";
        'i3blocks/network':
            target => "$homedir/.config/i3blocks/blocks/network";
        'ask-k8s-env':
            target => "$homedir/bin/ask-k8s-env";
    }
    home::config::code_tmp {
        erb:;
        pl:;
        pl6:;
        pp:;
        sh:;
        mojo:;
    }
    home::dir {
        '.config':;
        '.config/i3blocks':;
        '.config/i3blocks/blocks':;
        '.config/terminator':;
        '.config/dunst':;
        '.config/mpv':;
        '.config/i3':;
        '.config/autorandr':;
        '.config/autostart':;
        '.config/conky':;
        '.config/rofi':;
        '.config/todo':;
        '.i3':;
        '.tilda':;
        'src':;
        'src/lib':;
        'src/lib/go':;
        '.local':;
        '.local/share':;
        '.local/share/rofi':;
        '.local/share/rofi/themes':;
        '.config/xkb':;
        '.config/xkb/symbols':;
    }
    file { [
        '/usr/share/X11/xkb/symbols/hyper_muhenkan',
        "${homedir}/.config/xkb/symbols/hyper_muhenkan"
    ]:
        content => template('home/config/hyper_muhenkan'),
    }
        

    # disable ssh's own agent, preferring GPG one
    file {'/etc/X11/Xsession.d/90x11-common_ssh-agent':
        ensure => absent,
    }

    home::config::autostart {'tilda': command => 'bash -c "echo $(sleep 20 ; tilda) &"'}
    file {'/home/xani/autostart.sh':
        mode   => "700",
        owner  => xani,
        ensure => present,
    }
    home::config::autostart {'autostart': command => 'bash -c "/home/xani/autostart.sh &"'}
    if ($location == 'arte') {
        home::config::autostart {'shutter': command => 'bash -c "echo $(sleep 60 ; shutter  --min_at_startup) &"'}
    }

    file {'xani-ssh-config-dir':
        path   => "${homedir}/.ssh",
        ensure => directory,
        mode   => "700",
    }
    if $multiplex_ssh {
        file {"${homedir}/.ssh/mux":
            ensure => directory,
        }
    }
    file { '/usr/share/git-core/templates/hooks/post-checkout':
        content => template('home/git/post-checkout'),
        mode    => "755",
    }
    home::mime {
        'inode/directory': app => 'thunar',
    }
}




define home::config::file (
        $source = "home/config/${title}",
        $target = ".${title}",
        $mode   = "644",
    ) {
    require home::vars
    $xrandr_left          = $home::vars::xrandr_left
    $xrandr_right         = $home::vars::xrandr_right
    $xrandr_fallback      = $home::vars::xrandr_fallback
    $i3_composite         = $home::vars::i3_composite
    $i3_composite_backend = $home::vars::i3_composite_backend
    $git                  = $home::vars::git
    $gpgid                = $home::vars::gpgid
    $homedir              = $home::vars::homedir
    $perl5lib             = $home::vars::perl5lib
    $http_proxy           = $home::vars::http_proxy
    $https_proxy          = $home::vars::https_proxy
    $socks_proxy          = $home::vars::socks_proxy
    $no_proxy             = $home::vars::no_proxy
    $conky_xinerama_head  = $home::vars::conky_xinerama_head
    $goprivate            = $home::vars::goprivate
    $vsync                = $home::vars::vsync
#    $     = $home::vars::
    file { "${homedir}/$target":
        content => template($source),
        owner   => xani,
        mode    => $mode,
    }
}


define home::config::code_tmp (
    $source = "home/code_tmp/${title}.erb",
    $target = "/tmp/1.${title}",
    ) {
    file { $target:
        content => template($source),
        mode    => "755",
        owner   => xani,
        replace => no,
    }
}

define home::config::exec (
    $source = $title,
    $target = "/usr/local/bin/${title}",
    ) {
    file { $target:
        content => template("home/exec/${source}"),
        mode    => "755",
        owner   => xani,
    }
}

class home::config::svn {
    home::config::exec { svn-commit:; }

    package { 'subversion':
        ensure => installed,
    }
}
define home::config::autostart (
    $command,
    $description = $title,
    $comment = "Comment not defined",
    $icon = "",
    $terminal = false,
) {
    require home::vars
    $homedir = $home::vars::homedir
    file {"${homedir}/.config/autostart/${title}.desktop":
        content => template('home/autostart.desktop'),
        mode    => "644",
        owner   => xani,
        group   => xani,
    }
}
