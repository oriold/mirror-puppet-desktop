
# Este es el módulo desktop, paquetes que quiera instalar, etc.

class desktop (

  $pkg_browsers  = undef,
  $pkg_desktop   = undef,
  $pkg_games     = undef,
  $pkg_roguelike = undef,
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
  
}
  
