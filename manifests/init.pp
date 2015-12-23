
# Este es el módulo desktop, paquetes que quiera instalar, etc.

class desktop (

  $browsers  = undef,
  $games     = undef,
  $roguelike = undef,
  $tools     = undef,

  ) {

  # Games
  package { [ $games, $roguelike ] :
    ensure => installed,
  }

  # Browsers
  package { $browsers :
    ensure => installed,
  }

  # Tools
  packages { $tools :
    ensure => installed,
  }
  
}
  
