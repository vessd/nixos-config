{
  lib,
  config,
  ...
}:
let
  user = config.preferences.user.name or null;
  daysToHours = days: days * 24;
in
{
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "daily";
      flags = [
        "--all"
        "--filter"
        "until=${toString (daysToHours 21)}h"
      ];
      persistent = true;
      randomizedDelaySec = "15m";
    };
  };

  users.extraGroups.docker.members = lib.optional (user != null) user;
}
