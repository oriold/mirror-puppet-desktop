
# For OpenBSD

class desktop::openbsd (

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
    
    
