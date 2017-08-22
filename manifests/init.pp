# Desktop module

class desktop (

  $local_user    = undef,
  $pkg_browsers  = undef,
  $pkg_desktop   = undef,
  $pkg_games     = undef,
  $pkg_roguelike = undef,
  $pkg_security  = undef,
  $pkg_tools     = undef,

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
    command => "~/bin/fix-permissions.sh",
    user    => "${local_user}",
    minute  => 0,
    hour    => 7,
  }
  
}

