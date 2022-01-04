# For Gentoo

class desktop::gentoo (
  $zfs_pool         = 'zroot',
  $zfs_keep_hourly  = '8',
  $zfs_keep_daily   = '7',
  $zfs_keep_weekly  = '4',
  $zfs_keep_monthly = '3',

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

  # ZFS
  file { '/etc/cron.weekly/zfs-scrub' :
    owner   => root,
    group   => root,
    mode    => '0755',
    content => template('desktop/Gentoo/zfs-scrub.erb'),
  }

  file { '/etc/cron.hourly/zfs-auto-snapshot' :
    owner   => root,
    group   => root,
    mode    => '0755',
    content => template('desktop/Gentoo/zfs-autosnapshot-hourly.erb'),
  }

  file { '/etc/cron.daily/zfs-auto-snapshot' :
    owner   => root,
    group   => root,
    mode    => '0755',
    content => template('desktop/Gentoo/zfs-autosnapshot-daily.erb'),
  }

  file { '/etc/cron.weekly/zfs-auto-snapshot' :
    owner   => root,
    group   => root,
    mode    => '0755',
    content => template('desktop/Gentoo/zfs-autosnapshot-weekly.erb'),
  }

  file { '/etc/cron.monthly/zfs-auto-snapshot' :
    owner   => root,
    group   => root,
    mode    => '0755',
    content => template('desktop/Gentoo/zfs-autosnapshot-monthly.erb'),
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

  file { '/etc/security/limits.conf' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/limits.conf',
  }

  # AutoFS
  package { 'net-fs/autofs' :
    ensure => installed,
  }

  file { '/etc/autofs/auto.master' :
    owner   => root,
    group   => root,
    mode    => '0644',
    source  => 'puppet:///modules/desktop/Gentoo/auto.master',
    require => Package['net-fs/autofs'],
  }

  service { 'autofs' :
    ensure  => running,
    enable  => true,
    require => File['/etc/autofs/auto.master'],
  }
  
  # Power
  package { [
    'sys-power/acpi',
    'sys-power/acpid',
    'sys-power/dptfxtract',
    'sys-power/thermald',
    'app-laptop/laptop-mode-tools' ] :
    ensure => installed,
  }

  service { 'acpid' :
    ensure  => running,
    enable  => true,
    require => Package['sys-power/acpid'],
  }

  file { '/etc/thermald/thermal-conf.xml.auto' :
    owner => root,
    group => root,
    mode  => '0644'
  }

  exec { 'create_thermald_conf' :
    command => '/usr/bin/dptfxtract',
    creates => '/etc/thermald/thermal-conf.xml.auto',
    require => Package['sys-power/dptfxtract'],
  }

  service { 'thermald' :
    ensure  => running,
    enable  => true,
    require => [
      Package['sys-power/thermald'],
      File['/etc/thermald/thermal-conf.xml.auto'],
      ],
  }

  if ( $laptop_mode ) {
    service { 'laptop_mode' :
      ensure  => running,
      enable  => true,
      require => Package['app-laptop/laptop-mode-tools'],
    }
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

  file { '/etc/conf.d/display-manager' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/displaymanager',
  }

  package { [ 'gui-libs/display-manager-init', 'x11-misc/lightdm' ] :
    ensure => installed,
  }

  service { 'display-manager' :
    ensure  => running,
    enable  => true,
    require => [
      Package['x11-misc/lightdm'],
      File['/etc/conf.d/display-manager'],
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
  file { '/etc/wpa_supplicant/wpa_supplicant-interface0.conf' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Archlinux/wpa_supplicant-interface0.conf',
  }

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
  package { [ 'app-containers/docker',
              'app-containers/docker-cli',
              'app-containers/docker-compose',
              'app-emulation/docker-machine' ] :
    ensure => installed,
  }

  package { 'sys-cluster/kubectl' :
    ensure => installed,
  }

  if ( $docker_enable ) {
    service { 'docker' :
      ensure  => running,
      enable  => true,
      require => Package['app-containers/docker'],
    }
  }

    # NFS home sharing
  if ( $nfs_share_home ) {
    
    package { 'net-fs/nfs-utils' :
      ensure => installed,
    }

    service { 'nfs' :
      ensure  => running,
      enable  => true,
      require => Package['net-fs/nfs-utils'],
    }

    file { '/etc/conf.d/nfs' :
      owner   => root,
      group   => root,
      mode    => '0644',
      source  => 'puppet:///modules/desktop/Gentoo/nfs',
      require => Package['net-fs/nfs-utils'],
      notify  => Service['nfs'],
    }
    
    file { "/etc/exports.d/${local_user}.exports" :
      owner   => root,
      group   => root,
      mode    => '0644',
      content => template('desktop/Gentoo/local_user.exports.erb'),
      require => Package['net-fs/nfs-utils'],
      notify  => Service['nfs'],
    }

  }
}
