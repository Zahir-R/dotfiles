# XAMPP replacement for coursework: Apache + PHP (mod_php) + MariaDB + phpMyAdmin, local only.
#   http://localhost/            -> ~/htdocs        (put your PHP/HTML projects here)
#   http://localhost/phpmyadmin  -> phpMyAdmin      (user: root, empty password, like XAMPP)
#   ~/sql-imports                -> phpMyAdmin "upload directory" for dumps too big to upload
# Apache runs as the configured user (settings.nix)
# listens on 127.0.0.1 only. This is a dev-laptop setup, not a production one.
{ pkgs, config, settings, ... }:
let
  user = settings.username;
  docroot = "/home/${user}/htdocs";
  uploads = "/home/${user}/sql-imports";

  # phpMyAdmin is not packaged in nixpkgs: pin the official release by hash
  phpmyadminSrc = pkgs.fetchzip {
    url = "https://files.phpmyadmin.net/phpMyAdmin/5.2.3/phpMyAdmin-5.2.3-all-languages.tar.xz";
    hash = "sha256-qmyjvZdcH7iw3A7L0+811d491vgoMDXyPsCgiRE1VQA=";
  };
  phpmyadmin = pkgs.runCommand "phpmyadmin-5.2.3-configured" { } ''
    cp -r ${phpmyadminSrc} $out
    chmod -R u+w $out
    cat > $out/config.inc.php <<'PHP'
    <?php
    // not a real secret: cookie-encryption salt for a localhost-only dev instance
    $cfg['blowfish_secret'] = 'local-dev-only-phpmyadmin-salt!';
    $cfg['Servers'][1]['auth_type'] = 'cookie';
    $cfg['Servers'][1]['host'] = '127.0.0.1';
    $cfg['Servers'][1]['AllowNoPassword'] = true;
    $cfg['UploadDir'] = '${uploads}';
    $cfg['TempDir'] = '/tmp/phpmyadmin';
    $cfg['ExecTimeLimit'] = 0;
    $cfg['VersionCheck'] = false;
    PHP
  '';
in
{
  services.httpd = {
    enable = true;
    user = user;
    group = "users";
    adminAddr = "dev@localhost";
    enablePHP = true;
    mpm = "prefork"; # mod_php is not thread-safe
    # sized for phpMyAdmin imports; development defaults (XAMPP-like). The module sets date.timezone.
    phpOptions = {
      upload_max_filesize = "1024M";
      post_max_size = "1024M";
      memory_limit = "1024M";
      max_execution_time = 0;
      max_input_time = -1;
      display_errors = "On";
      error_reporting = "E_ALL";
    };
    extraModules = [ "rewrite" ];
    virtualHosts."localhost" = {
      listen = [
        {
          ip = "127.0.0.1";
          port = 80;
        }
      ];
      documentRoot = docroot;
      extraConfig = ''
        DirectoryIndex index.php index.html
        <Directory "${docroot}">
          Options Indexes FollowSymLinks
          AllowOverride All
          Require local
        </Directory>
        Alias /phpmyadmin "${phpmyadmin}"
        <Directory "${phpmyadmin}">
          Options FollowSymLinks
          DirectoryIndex index.php
          Require local
        </Directory>
      '';
    };
  };

  services.mysql = {
    enable = true;
    package = pkgs.mariadb;
    settings.mysqld.bind-address = "127.0.0.1";
  };

  # XAMPP default: root with an empty password (kept alongside socket auth). Idempotent; local only.
  systemd.services.mysql-dev-root = {
    description = "Passwordless local root for MariaDB (XAMPP-style, dev only)";
    after = [ "mysql.service" ];
    requires = [ "mysql.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      ${config.services.mysql.package}/bin/mariadb --socket=/run/mysqld/mysqld.sock -u root -e \
        "ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket OR mysql_native_password USING PASSWORD(\"\");"
    '';
  };

  systemd.tmpfiles.rules = [
    "d ${docroot} 0755 ${user} users -"
    "d ${uploads} 0755 ${user} users -"
    "d /tmp/phpmyadmin 0755 ${user} users -"
    "f ${docroot}/index.php 0644 ${user} users - <?php echo '<h1>It works</h1><p><a href=/phpmyadmin>phpMyAdmin</a></p>'; phpinfo();"
  ];

  # `php` on the command line, same build and settings as Apache's
  environment.systemPackages = [ config.services.httpd.phpPackage ];
}
