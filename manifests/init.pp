
# Este es el módulo desktop, paquetes que quiera instalar, etc.

class desktop (

  $roguelike = undef,
  $games     = undef,

  ) {

  # Games

  package { [ $games, $roguelike ] :
    ensure => installed,
  }

}
  
