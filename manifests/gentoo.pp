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

  # Power
  package { [
    'sys-power/acpi',
    'sys-power/acpid',
    'sys-power/suspend',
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
  
}
