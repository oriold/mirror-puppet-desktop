# Desktop module

class desktop (

  $icon_theme    = undef,
  $local_user    = undef,
  $pkg_browsers  = undef,
  $pkg_desktop   = undef,
  $pkg_games     = undef,
  $pkg_roguelike = undef,
  $pkg_security  = undef,
  $pkg_tools     = undef,
  $vm_network_c  = '192.168.20.',

  ) {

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
    command => "~/bin/fix_permissions.sh",
    user    => "${local_user}",
    minute  => 0,
    hour    => 7,
  }

  # Fix privoxy
  file { '/etc/monitrc' :
    owner  => root,
    group  => wheel,
    mode   => '0644',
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
    mode   => '0644',
    source => 'puppet:///modules/desktop/monit.privoxy',
    notify => Service['monit'],
  }

  service { 'monit' :
    enable => true,
    ensure => running,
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
  
}

