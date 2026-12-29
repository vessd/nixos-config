{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  jellyfinUid = 970;
  jellyfinGid = jellyfinUid;
  qbtUser = config.services.qbittorrent.user;
  qbtGroup = config.services.qbittorrent.group;
  libraryRoot = "/storage/jellyfin/anime";
  proxy = "socks5h://192.168.1.100:1080";
in
{
  services.jellyfin = {
    enable = true;
    openFirewall = true;
    # TODO: для qsv конфиг формируется неверно
    # фикс есть, но он не в stable
    # https://github.com/NixOS/nixpkgs/pull/562643
    forceEncodingConfig = false;

    hardwareAcceleration = {
      enable = true;
      type = "qsv";
      device = "/dev/dri/renderD128";
    };

    transcoding = {
      enableHardwareEncoding = true;
      enableIntelLowPowerEncoding = true;
      hardwareDecodingCodecs = {
        h264 = true;
        hevc = true;
        hevc10bit = true;
        av1 = true;
      };
      hardwareEncodingCodecs = {
        hevc = true;
      };
    };
  };

  hardware.graphics = {
    enable = true;
    extraPackages = [
      pkgs.intel-media-driver
      pkgs.vpl-gpu-rt
    ];
  };

  users.users.jellyfin = {
    uid = jellyfinUid;
    extraGroups = [
      "render"
      "video"
    ];
  };

  users.groups.jellyfin.gid = jellyfinGid;

  fileSystems."/var/cache/jellyfin/transcodes" = {
    fsType = "tmpfs";
    options = [
      "mode=0700"
      "uid=${toString jellyfinUid}"
      "gid=${toString jellyfinGid}"
    ];
  };

  systemd.services.jellyfin.unitConfig.RequiresMountsFor = [
    "/var/cache/jellyfin/transcodes"
    "/storage"
  ];

  systemd.services.jellyfin.environment = {
    HTTP_PROXY = proxy;
    HTTPS_PROXY = proxy;
    NO_PROXY = config.networking.proxy.noProxy;
  };

  systemd.tmpfiles.rules = [
    "d /storage/jellyfin 0755 jellyfin jellyfin -"
    "d ${libraryRoot} 0755 ${qbtUser} ${qbtGroup} -"
    "d ${libraryRoot}/movie 0755 ${qbtUser} ${qbtGroup} -"
    "d ${libraryRoot}/tv 0755 ${qbtUser} ${qbtGroup} -"
  ];

  systemd.services.jellyfin-link-web = {
    description = "Web UI for linking qBittorrent downloads into Jellyfin";
    wantedBy = [ "multi-user.target" ];
    unitConfig.RequiresMountsFor = [ "/storage" ];
    serviceConfig = {
      # Пользователь qbt владеет файлами раздач: иначе fs.protected_hardlinks
      # запрещает создавать жёсткие ссылки.
      User = qbtUser;
      ExecStart = utils.escapeSystemdExecArgs [
        (lib.getExe pkgs.jellyfin-link-web)
        "--library-root"
        libraryRoot
        "--shikimori-url"
        "https://shikimori.io/"
        "--proxy"
        proxy
      ];
      Restart = "on-failure";
    };
  };
}
