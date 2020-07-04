# For ArtixLinux

class desktop::archlinux (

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
  package { 'acpid' :
    ensure => installed,
  }

  service { 'acpid' :
    ensure  => running,
    enable  => true,
    require => Package['acpid'],
  }

#  file { '/usr/local/bin/zzz' :
#    owner  => root,
#    group  => root,
#    mode   => '0755',
#    source => 'puppet:///modules/desktop/Archlinux/zzz',
#  }

#  file { '/usr/local/bin/ZZZ' :
#    owner  => root,
#    group  => root,
#    mode   => '0755',
#    source => 'puppet:///modules/desktop/Archlinux/ZZZ',
#  }

#  file { '/etc/systemd/system/root-resume.service' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/root-resume.service',
#  }

#  file { '/etc/systemd/system/root-suspend.service' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/root-suspend.service',
#  }

#  file { '/etc/systemd/system/resume@.service' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/resume@.service',
#  }

#  file { '/etc/systemd/system/suspend@.service' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/suspend@.service',
#  }
  
#  package { [
#    'lightdm',
#    'lightdm-gtk-greeter',
#    'lightdm-gtk-greeter-settings',
#    'accountsservice',
#    'gnome-backgrounds' ] :
#      ensure => installed,
#  }

#  file { "/var/lib/AccountsService/icons/${local_user}.png" :
#    owner   => root,
#    group   => root,
#    mode    => '0644',
#    source  => 'puppet:///modules/desktop/Archlinux/avatar.png',
#    require => Package['accountsservice'],
#  }
#  ->
#  file { "/var/lib/AccountsService/users/${local_user}" :
#    owner   => root,
#    group   => root,
#    mode    => '0644',
#    content => template('desktop/Archlinux/AccountsService.user.erb'),
#  }
#  ->
#  file { '/etc/lightdm/lightdm-gtk-greeter.conf' :
#    owner   => root,
#    group   => root,
#    mode    => '0644',
#    content => template('desktop/Archlinux/lightdm-gtk-greeter.conf.erb'),
#  }

#  service { 'lightdm' :
#    ensure  => running,
#    enable  => true,
#    require => [ Package['lightdm'],
#                 File['/etc/lightdm/lightdm-gtk-greeter.conf'],
#               ],
#  }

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

#  file { '/etc/netctl/bond0' :
#    owner   => root,
#    group   => root,
#    mode    => '0644',
#    content => template('desktop/Archlinux/bond0.erb'),
#  }

  file { '/etc/wpa_supplicant/wpa_supplicant-interface0.conf' :
    owner  => root,
    group  => root,
    mode   => '0644',
    source => 'puppet:///modules/desktop/Archlinux/wpa_supplicant-interface0.conf',
  }

#  file { "/etc/systemd/system/wpa_supplicant@${arch_wlan}.service.d" :
#    ensure => directory,
#    owner  => root,
#    group  => root,
#    mode   => '0755',
#  }
#  ->
#  file { "/etc/systemd/system/wpa_supplicant@${arch_wlan}.service.d/customdependency.conf" :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/wlan.customdependency.conf',
#  }
  
  # Filesystem

  # Unbound
#  package { 'unbound' :
#    ensure => installed,
#  }

#  file { '/etc/unbound' :
#    ensure  => directory,
#    owner   => unbound,
#    group   => root,
#    mode    => '0755',
#    require => Package['unbound'],
#  }
#  ->
#  file { '/etc/unbound/root.hints' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/root.hints',
#  }
#  ->
#  file { '/etc/unbound/unbound.conf' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/unbound.conf',
#  }

#  service { 'unbound' :
#    ensure  => running,
#    enable  => true,
#    require => File['/etc/unbound/unbound.conf'],
#  }
  
  # Cups
#  service { 'org.cups.cupsd' :
#    ensure  => running,
#    enable  => true,
#    require => Package['cups'],
#  }

#  file { '/usr/local/bin/lpr' :
#    ensure  => link,
#    target  => '/bin/lpr',
#    require => Package['cups'],
#  }

  # SMTP
#  package { 'opensmtpd' :
#    ensure => installed,
#  }

#  service { 'smtpd' :
#    ensure  => running,
#    enable  => true,
#    require => Package['opensmtpd'],
#  }
  
#  file { '/etc/smtpd/smtpd.conf' :
#    owner   => root,
#    group   => root,
#    mode    => '0644',
#    content => template('desktop/Archlinux/smtpd.conf.erb'),
#    require => Package['opensmtpd'],
#    notify  => Service['smtpd'],
#  }
#  ->
#  file { '/etc/smtpd/secrets-sample' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/secrets-sample',
#  }

  # libvirt
#  file { '/etc/polkit-1/rules.d/50-libvirt.rules' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/50-libvirt.rules',
#  }
  
  # Docker
 # package { [ 'docker', 'docker-compose', 'docker-machine' ] :
 #   ensure => installed,
 # }

  package { [ 'kubectl', 'kubectx', 'minikube' ] :
    ensure => installed,
  }
  
 # service { 'docker' :
 #   ensure  => running,
 #   enable  => true,
 #   require => Package['docker'],
 # }

#  file { '/home/docker' :
#    ensure => directory,
#    owner  => root,
#    group  => wheel,
#    mode   => '0775',
#  }

#  file { '/etc/systemd/system/docker.service.d' :
#    ensure => directory,
#    owner  => root,
#    group  => root,
#    mode   => '0755',
#  }
#  ->
#  file { '/etc/systemd/system/docker.service.d/customdependency.conf' :
#    owner  => root,
#    group  => root,
#    mode   => '0644',
#    source => 'puppet:///modules/desktop/Archlinux/docker.customdependency.conf',
#  }

  # NFS home sharing
#  if ( $nfs_share_home ) {
    
#    package { 'nfs-utils' :
#      ensure => installed,
#    }

#    service { 'nfs-server' :
#      ensure  => running,
#      enable  => true,
#      require => Package['nfs-utils'],
#    }

#    file { '/etc/nfs.conf' :
#      owner   => root,
#      group   => root,
#      mode    => '0644',
#      source  => 'puppet:///modules/desktop/Archlinux/nfs.conf',
#      require => Package['nfs-utils'],
#      notify  => Service['nfs-server'],
#    }
    
#    file { "/etc/exports.d/${local_user}.exports" :
#      owner   => root,
#      group   => root,
#      mode    => '0644',
#      content => template('desktop/Archlinux/local_user.exports.erb'),
#      require => Package['nfs-utils'],
#      notify  => Service['nfs-server'],
#    }

#  }

}
