# Desktop module

class desktop (

  $icon_theme            = undef,
  $local_user            = undef,
  $pkg_browsers          = undef,
  $pkg_desktop           = undef,
  $pkg_games             = undef,
  $pkg_roguelike         = undef,
  $pkg_security          = undef,
  $pkg_tools             = undef,
  $screensaver_directory = '/Repos/imagen/fondos',
  $screensaver_text      = '/usr/games/fortune -o',
  $vm_network_c          = '192.168.20.',
  $xhosts                = undef,

) {

  # Services
  #service { 'wsmoused' :
  #  ensure => running,
  #  enable => true,
  #}
    
  # Games
  package { [ $pkg_games, $pkg_roguelike ] :
    ensure => installed,
  }

  # Browsers
  package { $pkg_browsers :
    ensure => installed,
  }

  # Tools
  package { $pkg_tools :
    ensure => installed,
  }

  # Desktop
  package { $pkg_desktop :
    ensure => installed,
  }

  # Security
  package { $pkg_security :
    ensure => installed,
  }

  # Files permissions and so on
  cron { 'fix_permissions' :
    ensure  => present,
    command => "/home/${local_user}/bin/fix_permissions.sh",
    user    => $local_user,
    minute  => 0,
    hour    => [ 10, 17 ],
  }

  cron { 'organize_downloads' :
    ensure  => present,
    command => "/home/${local_user}/bin/organize-downloads.sh",
    user    => $local_user,
    minute  => 10,
    hour    => [ 10, 17 ],
  }

  cron { 'install_hooks' :
    ensure  => present,
    command => "/home/${local_user}/bin/install-puppet-hooks.sh",
    user    => $local_user,
    minute  => 15,
    hour    => [ 10, 17 ],
  }
  
  # Desktop configuration
  
  # Desktop configuration
  file { "/home/${local_user}/.config/user-dirs.dirs" :
    owner  => $local_user,
    group  => $local_user,
    mode   => '0640',
    source => 'puppet:///modules/desktop/user-dirs.dirs',
  }

  # dunst
  file { "/home/${local_user}/.config" :
    ensure  => directory,
    owner   => $local_user,
    group   => $local_user,
    mode    => '0750',
  }
  ->
  file { "/home/${local_user}/.config/dunst" :
    ensure  => directory,
    owner   => $local_user,
    group   => $local_user,
    mode    => '0750',
  }
  ->
  file { "/home/${local_user}/.config/dunst/dunstrc" :
    owner   => $local_user,
    group   => $local_user,
    mode    => '0750',
    content => template('desktop/dunstrc.erb'),
  }
  
  # Screensaver
  file { "/home/${local_user}/.xscreensaver" :
    owner   => $local_user,
    group   => $local_user,
    mode    => '0640',
    content => template('desktop/xscreensaver.erb'),
  }


  # Xenodm
  case $facts['os']['family'] {

    'OpenBSD' : {
      
      file { '/etc/X11/xenodm/Xsetup_0' :
        owner  => root,
        group  => wheel,
        mode   => '0755',
        source => 'puppet:///modules/desktop/Xsetup_0',
      }

      file { '/etc/X11/xenodm/Xservers' :
        owner  => root,
        group  => wheel,
        mode   => '0444',
        source => 'puppet:///modules/desktop/Xservers',
      }

      file { '/etc/X0.hosts' :
        owner   => root,
        group   => wheel,
        mode    => '0644',
        content => template('desktop/X0.hosts.erb'),
      }

      file { '/etc/X11/xenodm/Xsession' :
        owner  => root,
        group  => wheel,
        mode   => '0755',
        source => 'puppet:///modules/desktop/Xsession',
      }

      file { '/usr/local/bin/markdown' :
        ensure  => link,
        target  => '/usr/local/bin/markdown_py-3',
        require => Package['py3-markdown'],
      }
      
      # Fix privoxy
      file { '/etc/monitrc' :
        owner  => root,
        group  => wheel,
        mode   => '0600',
        source => 'puppet:///modules/desktop/monitrc',
        notify => Service['monit'],
      }

      file { '/etc/monit.d' :
        ensure => directory,
        owner  => root,
        group  => wheel,
        mode   => '0750',
      }
      -> file { '/etc/monit.d/privoxy' :
        owner  => root,
        group  => wheel,
        mode   => '0600',
        source => 'puppet:///modules/desktop/monit.privoxy',
        notify => Service['monit'],
      }

      service { 'monit' :
        ensure => running,
        enable => true,
      }

      # Hotplugd
      file { [ '/mnt/external',
               '/mnt/kingston',
               '/mnt/transcend',
               '/mnt/olympus',
             ] :
               ensure => directory,
               owner  => root,
               group  => wheel,
               mode   => '0755',
      }

      file { '/etc/hotplug' :
        ensure => directory,
        owner  => root,
        group  => wheel,
        mode   => '0755',
      }

      file { '/etc/hotplug/attach' :
        owner   => root,
        group   => wheel,
        mode    => '0755',
        source  => 'puppet:///modules/desktop/attach',
        require => File['/etc/hotplug'],
      }

      # Virtual machines
      file { '/etc/hostname.vether0' :
        owner   => root,
        group   => wheel,
        mode    => '0640',
        content => template('desktop/vm.hostname.vether0.erb'),
      }

      file { '/etc/dhcpd.conf' :
        owner   => root,
        group   => wheel,
        mode    => '0640',
        content => template('desktop/vm.dhcpd.conf.erb'),
      }

      # Unwind
      file { '/usr/local/bin/unwind-block-hosts.pl' :
        owner   => root,
        group   => 0,
        mode    => '0755',
        content => template('desktop/unwind-block-hosts.pl.erb'),
      }

      cron { 'unwind-block' :
        ensure  => present,
        command => "/usr/local/bin/unwind-block-hosts.pl > /dev/null 2>&1",
        user    => root,
        minute  => 11,
        hour    => 11,
      }
    }

    'Archlinux' : {
    }

    default : {
      fail("Not supported on $facts['os']['family']")
    }
  }
  
}

