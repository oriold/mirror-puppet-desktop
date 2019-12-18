# Desktop module

class desktop (

  $arch_eth              = undef,
  $arch_wlan             = undef,
  $dhcp_hostname         = 'as-36871',
  $dhcp_nameservers      = undef,
  $dhcp_domain_search    = undef,
  $icon_theme            = undef,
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
  $screensaver_text      = '/usr/bin/fortune',
  $smtp_relay_url        = 'smtp+tls://secret@coms.the-grid.xyz:587',
  $trim_enable           = undef,
  $vm_network_c          = '192.168.20.',
  $xhosts                = undef,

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

  # Crons
  cron { 'fix_permissions' :
    ensure  => present,
    command => "/home/${local_user}/bin/fix_permissions.sh",
    user    => $local_user,
    minute  => 0,
    hour    => [ 10, 17 ],
  }

  cron { 'organize_downloads' :
    ensure  => present,
    command => "/home/${local_user}/bin/organize-downloads.sh",
    user    => $local_user,
    minute  => 10,
    hour    => [ 10, 17 ],
  }

  cron { 'install_hooks' :
    ensure  => present,
    command => "/home/${local_user}/bin/install-puppet-hooks.sh",
    user    => $local_user,
    minute  => 15,
    hour    => [ 10, 17 ],
  }
  
  # Desktop configuration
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
  ->
  file { "/home/${local_user}/.config/user-dirs.dirs" :
    owner  => $local_user,
    group  => $local_user,
    mode   => '0640',
    source => 'puppet:///modules/desktop/user-dirs.dirs',
  }

  file { '/etc/dhclient.conf' :
    owner   => root,
    group   => 0,
    mode    => '0644',
    content => template('desktop/dhclient.conf.erb'),
  }
    
  # Screensaver
  file { "/home/${local_user}/.xscreensaver" :
    owner   => $local_user,
    group   => $local_user,
    mode    => '0640',
    content => template('desktop/xscreensaver.erb'),
  }

  # Specific changes
  case $facts['os']['family'] {

    'OpenBSD' : {
      
      file { '/etc/X11/xenodm/Xsetup_0' :
        owner  => root,
        group  => wheel,
        mode   => '0755',
        source => 'puppet:///modules/desktop/OpenBSD/Xsetup_0',
      }

      file { '/etc/X11/xenodm/Xservers' :
        owner  => root,
        group  => wheel,
        mode   => '0444',
        source => 'puppet:///modules/desktop/OpenBSD/Xservers',
      }

      file { '/etc/X0.hosts' :
        owner   => root,
        group   => wheel,
        mode    => '0644',
        content => template('desktop/OpenBSD/X0.hosts.erb'),
      }

      file { '/etc/X11/xenodm/Xsession' :
        owner  => root,
        group  => wheel,
        mode   => '0755',
        source => 'puppet:///modules/desktop/OpenBSD/Xsession',
      }

      file { '/usr/local/bin/markdown' :
        ensure  => link,
        target  => '/usr/local/bin/markdown_py-3',
        require => Package['py3-markdown'],
      }
      
      # Fix privoxy
      file { '/etc/monitrc' :
        owner  => root,
        group  => wheel,
        mode   => '0600',
        source => 'puppet:///modules/desktop/OpenBSD/monitrc',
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
        mode   => '0600',
        source => 'puppet:///modules/desktop/OpenBSD/monit.privoxy',
        notify => Service['monit'],
      }

      service { 'monit' :
        ensure => running,
        enable => true,
      }

      # Hotplugd
      file { [ '/mnt/external',
               '/mnt/kingston',
               '/mnt/transcend',
               '/mnt/olympus',
             ] :
               ensure => directory,
               owner  => root,
               group  => wheel,
               mode   => '0755',
      }

      file { '/etc/hotplug' :
        ensure => directory,
        owner  => root,
        group  => wheel,
        mode   => '0755',
      }

      file { '/etc/hotplug/attach' :
        owner   => root,
        group   => wheel,
        mode    => '0755',
        source  => 'puppet:///modules/desktop/OpenBSD/attach',
        require => File['/etc/hotplug'],
      }

      # Virtual machines
      file { '/etc/hostname.vether0' :
        owner   => root,
        group   => wheel,
        mode    => '0640',
        content => template('desktop/OpenBSD/vm.hostname.vether0.erb'),
      }

      file { '/etc/dhcpd.conf' :
        owner   => root,
        group   => wheel,
        mode    => '0640',
        content => template('desktop/OpenBSD/vm.dhcpd.conf.erb'),
      }

      # SMTP
      service { 'smtpd' :
        ensure  => running,
        enable  => true,
      }
      
      file { '/etc/mail/smtpd.conf' :
        owner   => root,
        group   => wheel,
        mode    => '0644',
        content => template('desktop/OpenBSD/smtpd.conf.erb'),
        notify  => Service['smtpd'],
      }
      ->
      file { '/etc/mail/secrets-sample' :
        owner  => root,
        group  => wheel,
        mode   => '0644',
        source => 'puppet:///modules/desktop/OpenBSD/secrets-sample',
      }

      # Unwind
      file { '/usr/local/bin/unwind-block-hosts.pl' :
        owner   => root,
        group   => 0,
        mode    => '0755',
        content => template('desktop/OpenBSD/unwind-block-hosts.pl.erb'),
      }

      cron { 'unwind-block' :
        ensure  => present,
        command => "/usr/local/bin/unwind-block-hosts.pl > /dev/null 2>&1",
        user    => root,
        minute  => 11,
        hour    => 11,
      }
    }

    'Archlinux' : {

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

      file { '/usr/local/bin/zzz' :
        owner  => root,
        group  => root,
        mode   => '0755',
        source => 'puppet:///modules/desktop/Archlinux/zzz',
      }

      file { '/usr/local/bin/ZZZ' :
        owner  => root,
        group  => root,
        mode   => '0755',
        source => 'puppet:///modules/desktop/Archlinux/ZZZ',
      }

      file { '/etc/systemd/system/root-resume.service' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/root-resume.service',
      }

      file { '/etc/systemd/system/root-suspend.service' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/root-suspend.service',
      }

      file { '/etc/systemd/system/resume@.service' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/resume@.service',
      }

      file { '/etc/systemd/system/suspend@.service' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/suspend@.service',
      }
      
      package { [
        'lightdm',
        'lightdm-gtk-greeter',
        'lightdm-gtk-greeter-settings',
        'accountsservice',
        'gnome-backgrounds' ] :
        ensure => installed,
      }

      file { "/var/lib/AccountsService/icons/${local_user}.png" :
        owner   => root,
        group   => root,
        mode    => '0644',
        source  => 'puppet:///modules/desktop/Archlinux/avatar.png',
        require => Package['accountsservice'],
      }
      ->
      file { "/var/lib/AccountsService/users/${local_user}" :
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template('desktop/Archlinux/AccountsService.user.erb'),
      }
      ->
      file { '/etc/lightdm/lightdm-gtk-greeter.conf' :
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template('desktop/Archlinux/lightdm-gtk-greeter.conf.erb'),
      }

      service { 'lightdm' :
        ensure  => running,
        enable  => true,
        require => [ Package['lightdm'],
                     File['/etc/lightdm/lightdm-gtk-greeter.conf'],
                   ],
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

      file { '/etc/netctl/bond0' :
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template('desktop/Archlinux/bond0.erb'),
      }

      file { '/etc/wpa_supplicant/wpa_supplicant-interface0.conf' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/wpa_supplicant-interface0.conf',
      }

      file { "/etc/systemd/system/wpa_supplicant@${arch_wlan}.service.d" :
        ensure => directory,
        owner  => root,
        group  => root,
        mode   => '0755',
      }
      ->
      file { "/etc/systemd/system/wpa_supplicant@${arch_wlan}.service.d/customdependency.conf" :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/wlan.customdependency.conf',
      }

      file { '/etc/systemd/system/shorewall.service.d' :
        ensure => directory,
        owner  => root,
        group  => root,
        mode   => '0755',
      }
      ->
      file { '/etc/systemd/system/shorewall.service.d/customdependency.conf' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/shorewall.customdependency.conf',
      }
      
      # Filesystem
      if $trim_enable == true {

        service { 'fstrim.timer' :
          enable => true,
        }
        
      }
      
      service { 'xfs_scrub_all.timer' :
        enable => true,
      }

      # Unbound
      package { 'unbound' :
        ensure => installed,
      }

      file { '/etc/unbound' :
        ensure  => directory,
        owner   => unbound,
        group   => root,
        mode    => '0755',
        require => Package['unbound'],
      }
      ->
      file { '/etc/unbound/root.hints' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/root.hints',
      }
      ->
      file { '/etc/unbound/unbound.conf' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/unbound.conf',
      }

      service { 'unbound' :
        ensure  => running,
        enable  => true,
        require => File['/etc/unbound/unbound.conf'],
      }
      
      # Cups
      service { 'org.cups.cupsd' :
        ensure  => running,
        enable  => true,
        require => Package['cups'],
      }

      file { '/usr/local/bin/lpr' :
        ensure  => link,
        target  => '/bin/lpr',
        require => Package['cups'],
      }

      # SMTP
      package { 'opensmtpd' :
        ensure => installed,
      }

      service { 'smtpd' :
        ensure  => running,
        enable  => true,
        require => Package['opensmtpd'],
      }
      
      file { '/etc/smtpd/smtpd.conf' :
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template('desktop/Archlinux/smtpd.conf.erb'),
        require => Package['opensmtpd'],
        notify  => Service['smtpd'],
      }
      ->
      file { '/etc/smtpd/secrets-sample' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/secrets-sample',
      }

      # libvirt
      file { '/etc/polkit-1/rules.d/50-libvirt.rules' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/50-libvirt.rules',
      }
      
      # Docker
      package { [ 'docker', 'docker-compose', 'docker-machine' ] :
        ensure => installed,
      }

      package { [ 'kubectl', 'kubectx', 'minikube' ] :
        ensure => installed,
      }
      
      service { 'docker' :
        ensure  => running,
        enable  => true,
        require => Package['docker'],
      }

      file { '/home/docker' :
        ensure => directory,
        owner  => root,
        group  => wheel,
        mode   => '0775',
      }

      file { '/etc/systemd/system/docker.service.d' :
        ensure => directory,
        owner  => root,
        group  => root,
        mode   => '0755',
      }
      ->
      file { '/etc/systemd/system/docker.service.d/customdependency.conf' :
        owner  => root,
        group  => root,
        mode   => '0644',
        source => 'puppet:///modules/desktop/Archlinux/docker.customdependency.conf',
      }

      # NFS home sharing
      if ( $nfs_share_home ) {
        
        package { 'nfs-utils' :
          ensure => installed,
        }

        service { 'nfs-server' :
          ensure  => running,
          enable  => true,
          require => Package['nfs-utils'],
        }

        file { '/export' :
          ensure => directory,
          owner  => root,
          group  => root,
          mode   => '0755',
        }
        ->
        file { '/export/home' :
          ensure => directory,
          owner  => root,
          group  => root,
          mode   => '0755',
        }

        file { '/etc/nfs.conf' :
          owner   => root,
          group   => root,
          mode    => '0644',
          source  => 'puppet:///modules/desktop/Archlinux/nfs.conf',
          require => Package['nfs-utils'],
          notify  => Service['nfs-server'],
        }
        
        file { "/etc/exports.d/${local_user}.exports" :
          owner   => root,
          group   => root,
          mode    => '0644',
          content => template('desktop/Archlinux/local_user.exports.erb'),
          require => Package['nfs-utils'],
          notify  => Service['nfs-server'],
        }
        
        file_line { 'fstab_bind_home' :
          path    => '/etc/fstab',
          line    => '/home    /export/home   none    bind  0  0',
          match   => '^*/export/home*',
          require => File['/export/home'],
        }
      }
      
    }

    default : {
      fail("Not supported on $facts['os']['family']")
    }
  }
  
}

