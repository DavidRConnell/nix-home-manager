{ ... }:

let
  mountpoint = "/backup";
  device = "/dev/disk/by-label/backup-internal";
in
{
  fileSystems."${mountpoint}" = {
    device = "${device}";
    fsType = "ext4";
    options = [
      "x-systemd.automount"
      "noauto"
      "x-systemd.idle-timeout=5m"
    ];
  };

  services.restic.backups.local = {
    paths = [ "/data" ];
    repository = "${mountpoint}/olympus";
    passwordFile = "/etc/nixos/keys/restic-password";
    initialize = true;
    extraBackupArgs = [ "--no-scan" ]; # Can't see progress anyway
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 12"
      "--keep-yearly 100"
    ];
    timerConfig = {
      OnCalendar = "Mon *-*-* 00:11:00";
    };
  };
}
