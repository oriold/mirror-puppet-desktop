# For Gentoo

class desktop::gentoo (

) inherits desktop {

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

  # Change umask
  file_line { 'change_umask' :
    path  => '/etc/profile',
    line  => 'umask 027',
    match => '^umask',
  }

  file { '/usr/share/dbus-1/services/org.freedesktop.Notifications.service' :
    owner  => root,
    group  => root,
    mode   => '0755',
    source => 'puppet:///modules/desktop/Gentoo/org.freedesktop.Notifications.service',
  }

  # Power
  package { [
    'sys-power/acpi',
    'sys-power/acpid',
    'app-laptop/laptop-mode-tools' ] :
    ensure => installed,
  }

  service { 'acpid' :
    ensure  => running,
    enable  => true,
    require => Package['sys-power/acpid'],
  }

  service { 'laptop_mode' :
    ensure  => running,
    enable  => true,
    require => Package['app-laptop/laptop-mode-tools'],
  }

  file { '/usr/local/bin/zzz' :
    owner  => root,
    group  => root,
    mode   => '0755',
    source => 'puppet:///modules/desktop/Gentoo/zzz',
  }

  file { '/usr/local/bin/ZZZ' :
    owner  => root,
    group  => root,
    mode   => '0755',
    source => 'puppet:///modules/desktop/Gentoo/ZZZ',
  }

  file { '/lib64/elogind/system-sleep/hook-sample' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/hook-sample',
  }

  file { '/lib64/elogind/system-sleep/hook.sh' :
    owner  => root,
    group  => root,
    mode   => '0755',
    source => 'puppet:///modules/desktop/Gentoo/hook.sh',
  }

  file { '/lib64/elogind/system-sleep/hook-user.sh' :
    owner   => root,
    group   => root,
    mode    => '0755',
    content => template('desktop/Gentoo/hook-user.sh.erb'),
  }

  file { '/etc/conf.d/xdm' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/xdm',
  }

  package { 'x11-misc/lightdm' :
    ensure => installed,
  }

  service { 'xdm' :
    ensure  => running,
    enable  => true,
    require => [
      Package['x11-misc/lightdm'],
      File['/etc/conf.d/xdm'],
    ],
  }

  file { "/var/lib/AccountsService/icons/${local_user}.png" :
    owner   => root,
    group   => root,
    mode    => '0644',
    source  => 'puppet:///modules/desktop/Gentoo/avatar.png',
  }
  ->
  file { "/var/lib/AccountsService/users/${local_user}" :
    owner   => root,
    group   => root,
    mode    => '0600',
    content => template('desktop/Gentoo/AccountsService.user.erb'),
  }
  ->
  file { '/etc/lightdm/lightdm-gtk-greeter.conf' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/lightdm-gtk-greeter.conf.erb'),
  }

  # Bonding
  #file { '/etc/modules-load.d/bonding.conf' :
  #  owner  => root,
  #  group  => root,
  #  mode   => '0644',
  #  source => 'puppet:///modules/desktop/Gentoo/bonding.conf',
  #}

  file { '/etc/modprobe.d/bonding.conf' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/bonding.modprobe.conf.erb'),
  }

  #file { '/etc/wpa_supplicant/wpa_supplicant-interface0.conf' :
  #  owner  => root,
  #  group  => root,
  #  mode   => '0644',
  #  source => 'puppet:///modules/desktop/Archlinux/wpa_supplicant-interface0.conf',
  #}

  # Unbound
  package { 'net-dns/unbound' :
    ensure => installed,
  }

  file { '/etc/unbound' :
    ensure  => directory,
    owner   => unbound,
    group   => root,
    mode    => '0755',
    require => Package['net-dns/unbound'],
  }
  ->
  file { '/etc/unbound/root.hints' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/root.hints',
  }
  ->
  file { '/etc/unbound/unbound.conf' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/unbound.conf',
  }

  service { 'unbound' :
    ensure  => running,
    enable  => true,
    require => File['/etc/unbound/unbound.conf'],
  }

  # Cups
  service { 'cupsd' :
    ensure  => running,
    enable  => true,
    require => Package['net-print/cups'],
  }

  file { '/usr/local/bin/lpr' :
    ensure  => link,
    target  => '/usr/bin/lpr',
    require => Package['net-print/cups'],
  }

  # Docker
  package { [ 'app-emulation/docker',
              'app-emulation/docker-compose',
              'app-emulation/docker-machine' ] :
    ensure => installed,
  }

  package { [ 'kubectl', 'kubectx', 'minikube' ] :
    ensure => installed,
  }
  
  service { 'docker' :
    ensure  => running,
    enable  => true,
    require => Package['app-emulation/docker'],
  }

    # NFS home sharing
  #if ( $nfs_share_home ) {
    
    #package { 'nfs-utils' :
    #  ensure => installed,
    #}

    #service { 'nfs-server' :
    #  ensure  => running,
    #  enable  => true,
    #  require => Package['nfs-utils'],
    #}

    #file { '/etc/nfs.conf' :
    #  owner   => root,
    #  group   => root,
    #  mode    => '0644',
    #  source  => 'puppet:///modules/desktop/Archlinux/nfs.conf',
    #  require => Package['nfs-utils'],
    #  notify  => Service['nfs-server'],
    #}
    
    #file { "/etc/exports.d/${local_user}.exports" :
    #  owner   => root,
    #  group   => root,
    #  mode    => '0644',
    #  content => template('desktop/Archlinux/local_user.exports.erb'),
    #  require => Package['nfs-utils'],
    #  notify  => Service['nfs-server'],
    #}

  #}
}
