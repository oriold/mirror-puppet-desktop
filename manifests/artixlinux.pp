# For ArtixLinux

class desktop::archlinux (

) inherits desktop {

  Package { provider => 'pacman' }
  Service { provider => 'openrc' }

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

  # Bonding
  file { '/etc/modules-load.d/bonding.conf' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Archlinux/bonding.conf',
  }

  file { '/etc/modprobe.d/bonding.conf' :
    owner   => root,
    group   => root,
    mode    => '0644',
    content => template('desktop/Archlinux/bonding.modprobe.conf.erb'),
  }

  file { '/etc/wpa_supplicant/wpa_supplicant-interface0.conf' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Archlinux/wpa_supplicant-interface0.conf',
  }

  package { [ 'kubectl', 'kubectx', 'minikube' ] :
    ensure => installed,
  }

}
