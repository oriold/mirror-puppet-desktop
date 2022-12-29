# Desktop module

class desktop (

  $arch_eth              = undef,
  $arch_wlan             = undef,
  $dhcp_hostname         = 'as-36871',
  $dhcp_nameservers      = undef,
  $dhcp_domain_search    = undef,
  $docker_enable         = undef,
  $docker_storage        = 'vfs',
  $hidpi_hacks           = undef,
  $icon_theme            = undef,
  $laptop_mode           = undef,
  $lightdm_background    = '/usr/share/backgrounds/gnome/Fabric.jpg',
  $local_user            = undef,
  $nfs_share_home        = undef,
  $pkg_browsers          = undef,
  $pkg_desktop           = undef,
  $pkg_games             = undef,
  $pkg_roguelike         = undef,
  $pkg_security          = undef,
  $pkg_tools             = undef,
  $screensaver_directory = '/Repos/imagen/fondos',
  $screensaver_mode      = 'random',
  $screensaver_text      = '/usr/bin/fortune',
  $trim_enable           = undef,
  $usr_dir               = '/usr',
  $vm_network_c          = '192.168.20.',
  $xhosts                = undef,

) {

  # Crons
  cron { 'fix_permissions' :
    ensure  => present,
    command => "/home/${local_user}/bin/hskp/fix_permissions.sh > /dev/null 2>&1",
    user    => $local_user,
    minute  => 0,
    hour    => [ 10, 17 ],
  }

  cron { 'organize_downloads' :
    ensure  => present,
    command => "/home/${local_user}/bin/hskp/organize-downloads.sh",
    user    => $local_user,
    minute  => 10,
    hour    => [ 10, 17 ],
  }

  cron { 'install_hooks' :
    ensure  => present,
    command => "/home/${local_user}/bin/hskp/install-hooks.sh > /dev/null 2>&1",
    user    => $local_user,
    minute  => 15,
    hour    => [ 10, 17 ],
  }

  cron { 'clean_maildirs' :
    ensure  => present,
    command => "/home/${local_user}/bin/hskp/clean-maildirs.sh > /dev/null 2>&1",
    user    => $local_user,
    minute  => 20,
    hour    => [ 10, 17 ],
  }
  
  # Desktop configuration
  file { "/home/${local_user}/.config" :
    ensure  => directory,
    owner   => $local_user,
    group   => $local_user,
    mode    => '0700',
  }
  ->
  file { "/home/${local_user}/.config/dunst" :
    ensure  => directory,
    owner   => $local_user,
    group   => $local_user,
    mode    => '0700',
  }
  ->
  file { "/home/${local_user}/.config/dunst/dunstrc" :
    owner   => $local_user,
    group   => $local_user,
    mode    => '0700',
    content => template('desktop/dunstrc.erb'),
  }
  ->
  file { "/home/${local_user}/.config/user-dirs.dirs" :
    owner  => $local_user,
    group  => $local_user,
    mode   => '0600',
    source => 'puppet:///modules/desktop/user-dirs.dirs',
  }

  file { '/etc/dhclient.conf' :
    owner   => root,
    group   => 0,
    mode    => '0644',
    content => template('desktop/dhclient.conf.erb'),
  }

  file { '/etc/dhcpcd.conf' :
    owner   => root,
    group   => 0,
    mode    => '0644',
    content => template('desktop/dhcpcd.conf.erb'),
  }

  file { '/usr/local/bin/sway-run' :
    owner  => root,
    group  => 0,
    mode   => '0755',
    source => 'puppet:///modules/desktop/sway-run',
  }

  file { '/usr/local/bin/passmenu-otp' :
    owner  => root,
    group  => 0,
    mode   => '0755',
    source => 'puppet:///modules/desktop/passmenu-otp',
  }

  file { '/usr/local/bin/passmenuw-otp' :
    owner  => root,
    group  => 0,
    mode   => '0755',
    source => 'puppet:///modules/desktop/passmenuw-otp',
  }

  if $facts['kernel'] == 'Linux' {
    file { '/etc/modprobe.d/keychron.conf' :
      owner  => root,
      group  => 0,
      mode   => '0644',
      source => 'puppet:///modules/desktop/keychron.conf',
    }

    file { '/etc/modprobe.d/zfs.conf' :
      owner  => root,
      group  => 0,
      mode   => '0644',
      source => 'puppet:///modules/desktop/zfs.conf',
    }
  }
  
  # Screensaver
  file { "/home/${local_user}/.xscreensaver" :
    owner   => $local_user,
    group   => $local_user,
    mode    => '0640',
    content => template('desktop/xscreensaver.erb'),
  }

  file { "/home/${local_user}/.pip":
    ensure => directory,
    owner  => $local_user,
    group  => $local_user,
    mode   => '0750',
  }
  -> file { "/home/${local_user}/.pip/pip.conf":
    owner  => $local_user,
    group  => $local_user,
    mode   => '0640',
    source => 'puppet:///modules/desktop/pip.conf',
  }
  
}

