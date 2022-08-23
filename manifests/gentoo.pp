# For Gentoo

class desktop::gentoo (
  $accept_keywords = undef,
  $displaymanager  = 'lightdm',
  $package_env     = undef,
  $package_license = undef,
  $package_use     = undef,
  $thermald        = false, 

) inherits desktop {

  # Games
  package { [ $pkg_games, $pkg_roguelike ] :
    ensure  => installed,
    require => File['/etc/portage/package.license/puppet-managed'],
  }

  # Browsers
  package { $pkg_browsers :
    ensure => installed,
    require => File['/etc/portage/package.license/puppet-managed'],
  }

  # Tools
  package { $pkg_tools :
    ensure => installed,
    require => File['/etc/portage/package.license/puppet-managed'],
  }

  # Desktop
  package { $pkg_desktop :
    ensure => installed,
    require => File['/etc/portage/package.license/puppet-managed'],
  }

  # Security
  package { $pkg_security :
    ensure => installed,
    require => File['/etc/portage/package.license/puppet-managed'],
  }

  # Package configuration

  file { '/etc/portage/package.accept_keywords/puppet-managed' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/portage.accept_keywords.erb'),
    require => File['/etc/portage/package.accept_keywords']
  }
  -> file { '/etc/portage/package.env/puppet-managed' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/portage.env.erb'),
    require => File['/etc/portage/package.env'],
  }
  -> file { '/etc/portage/package.use/puppet-managed' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/portage.use.erb'),
    require => File['/etc/portage/package.use']
  }
  -> file { '/etc/portage/package.license/puppet-managed' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/portage.license.erb'),
    require => File['/etc/portage/package.license'],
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

  if ( $thermald ) {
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
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Gentoo/displaymanager.erb'),
  }

  file { '/etc/greetd/config.toml' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Gentoo/greetd.config.toml',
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
    file { '/etc/docker/daemon.json' :
      owner   => root,
      group   => root,
      mode    => '0640',
      content => template('desktop/docker.json.erb'),
      require => Package['app-containers/docker'],
      notify  => Service['docker'],
    }

    service { 'docker' :
      ensure  => running,
      enable  => true,
      require => File['/etc/docker/daemon.json'],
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
