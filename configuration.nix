# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Toronto";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_CA.UTF-8";

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."julian" = {
    isNormalUser = true;
    description = "julian";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
nix.settings.experimental-features = [ "nix-command" "flakes" ];
programs.hyprland.enable = true;
programs.serpantinum.enable = true;
hardware.graphics.enable = true;
hardware.cpu.intel.updateMicrocode = true;
services.pipewire = { enable = true; pulse.enable = true; };
services.tlp = {  
  enable = true;
  settings = {
    START_CHARGE_THRESH_BAT0 = 75;
    STOP_CHARGE_THRESH_BAT0 = 80;

    START_CHARGE_THRESH_BAT1 = 75;
    STOP_CHARGE_THRESH_BAT1 = 80;
  };
};
services.power-profiles-daemon.enable = lib.mkForce false;
services.flatpak.enable = true;
services.open-fprintd.enable = true;
services.python-validity.enable = true;
documentation.nixos.enable = false;
programs.thunar.enable = true;
  services.tumbler.enable = true;
  services.gvfs.enable = true;
services.upower.enable = true;
nixpkgs.overlays = [
  (final: prev: {
    open-fprintd = prev.open-fprintd.overridePythonAttrs (old: {
      dontCheckRuntimeDeps = true;
      nativeCheckInputs = builtins.filter (drv: !(builtins.match ".*metadata-check-hook.*" (drv.name or "") != null)) (old.nativeCheckInputs or []);
      postPatch = (old.postPatch or "") + ''
        substituteInPlace ./*.dist-info/METADATA pyproject.toml --replace-warn "0.6" "0.7" 2>/dev/null || true
      '';
    });
  })
];

  # ... your existing lines between boot.loader and sddm ...
services.displayManager.sddm = {
  enable = true;
  wayland.enable = true;
  package = pkgs.kdePackages.sddm;
  theme = "material-you";
  extraPackages = with pkgs.kdePackages; [ qtsvg qtmultimedia qt5compat ];
};

environment.systemPackages = with pkgs; [ pkgs.hyprpolkitagent  pkgs.ventoy-full-gtk pkgs.wl-clipboard  (runCommand "serpantinum-sddm-theme" {} ''
  mkdir -p $out/share/sddm/themes
  cp -r ${fetchFromGitHub {
    owner = "ilyamiro";
    repo = "serpantinum";
    rev = "e4e48c9ab4cbd5dc789eb8bc8c5746892e21ca24";
    hash = "sha256-x4uV6GtxYaC2iBULYwod4XATWNP+MrXvTU4FPg6f/aw=";
  }}/config/sddm/themes/material-you $out/share/sddm/themes/
    chmod -R u+w $out/share/sddm/themes/material-you
  substituteInPlace $out/share/sddm/themes/material-you/Main.qml --replace-fail 'isBusy || innerInput.text === ""' 'isBusy'
    cp -f ${./sddm-wall.jpg} $out/share/sddm/themes/material-you/bg_dark.jpg
  cp -f ${./sddm-wall.jpg} $out/share/sddm/themes/material-you/bg.jpg
    sed -i \
    -e 's/#EEE3FD/#EEEEEE/g; s/#3A2656/#2B2B2B/g; s/#CBA6F7/#D0D0D0/g; s/#4A2C72/#333333/g' \
    -e 's/#B392E6/#B0B0B0/g; s/#6B4A99/#555555/g; s/#8A67BD/#777777/g; s/#33214F/#2E2E2E/g' \
    -e 's/#E4D4F9/#E0E0E0/g; s/#46306C/#3D3D3D/g; s/#D6BFF8/#CCCCCC/g; s/#241636/#1E1E1E/g' \
    -e 's/#F3EBFC/#F2F2F2/g; s/#1E1233/#181818/g' \
    -e 's/0.125, 0.082, 0.2,/0.11, 0.11, 0.11,/; s/0.953, 0.922, 0.988,/0.95, 0.95, 0.95,/' \
    $out/share/sddm/themes/material-you/Main.qml
'')
pkgs.xorg.xhost
(pkgs.writeShellScriptBin "ventoy-root" "exec env DISPLAY=:0 GTK_THEME=Adwaita:dark /run/current-system/sw/bin/ventoy-gui")
(pkgs.writeShellScriptBin "ventoy-dark" "xhost +SI:localuser:root; pkexec $(readlink -f /run/current-system/sw/bin/ventoy-root); xhost -SI:localuser:root")
(pkgs.lib.hiPrio (pkgs.makeDesktopItem { name = "Ventoy"; desktopName = "Ventoy"; exec = "ventoy-dark"; }))
 (pkgs.writeShellScriptBin "gparted-root" "exec env DISPLAY=:0 GTK_THEME=Adwaita:dark /run/current-system/sw/bin/gparted")
(pkgs.writeShellScriptBin "gparted-dark" "xhost +SI:localuser:root; pkexec $(readlink -f /run/current-system/sw/bin/gparted-root); xhost -SI:localuser:root")
(pkgs.lib.hiPrio (pkgs.makeDesktopItem { name = "gparted"; desktopName = "GParted"; exec = "gparted-dark"; }))
 kitty git firefox fastfetch bibata-cursors gh vlc wine cava btop playerctl pkgs.brightnessctl (pkgs.makeDesktopItem {
    name = "nixos-rebuild-switch";
    icon = "nix-snowflake";
    desktopName = "Rebuild NixOS";
    exec = "kitty --hold sudo nixos-rebuild switch";
  }) loupe papirus-icon-theme pkgs.gparted-full adwaita-icon-theme kdePackages.ark cmatrix peaclock resources (vim-full.customize {
    vimrcConfig.packages.ai.start = [
    (vimUtils.buildVimPlugin {
      pname = "vim-ai";
      version = "2026-10-15";
      src = fetchFromGitHub {
        owner = "madox2";
        repo = "vim-ai";
        rev = "70ee6849c6c8bc667ef43c968ccec2f2f46164ca";
        hash = "sha256-ohALipgi4T3rGJiPIcA8N6Jx45O4banXRqNWicVrOOE=";
      };
    })
  ];
  vimrcConfig.customRC = ''
silent! source ~/.vimrc
    source $VIMRUNTIME/defaults.vim
    set guioptions+=d background=dark
colorscheme habamax
    let g:vim_ai_roles_config_file = '${writeText "ai-roles.ini" ''
      [claude]
      options.endpoint_url = https://api.anthropic.com/v1/chat/completions
      options.model = claude-sonnet-5-6
      options.token_file_path = ~/.config/anthropic.token
      options.temperature = 1

      [gemini]
      options.endpoint_url = https://generativelanguage.googleapis.com/v1beta/openai/chat/completions
      options.model = gemini-flash-latest
      options.token_file_path = ~/.config/gemini.token
    ''}'
  '';
}) ];

  security.pam.services.sddm.text = ''
    auth sufficient /nix/store/m9bj9zgs67hvl0a3q6f272zvrybnkk0b-fprintd-1.94.5/lib/security/pam_fprintd.so
    auth substack login
    account include login
    password substack login
    session include login
  '';
environment.sessionVariables.SUDO_EDITOR = "vim";
security.pam.services.serpantinum.fprintAuth = true;
powerManagement.resumeCommands = "systemctl restart python3-validity open-fprintd";
boot.loader.systemd-boot.configurationLimit = 5;
nixpkgs.config.permittedInsecurePackages = [ "ventoy-gtk3-1.1.18" ];
security.polkit.enable = true; security.polkit.enablePkexecWrapper = true;
security.sudo.extraRules = [{ users = [ "julian" ]; commands = [{ command = "/run/current-system/sw/bin/nixos-rebuild switch"; options = [ "NOPASSWD" ]; }]; }
];
services.actkbd = {
  enable = true;
  bindings = [
    { keys = [ 224 ]; events = [ "key" "rep" ]; command = "${pkgs.brightnessctl}/bin/brightnessctl set 5%-"; }
    { keys = [ 225 ]; events = [ "key" "rep" ]; command = "${pkgs.brightnessctl}/bin/brightnessctl set +5%"; }
   ];
 };
systemd.user.services.config-push = {
  path = [ pkgs.git pkgs.openssh ];
  script = ''
    cd /etc/nixos
    git add -A
    git diff --cached --quiet || git commit -m "auto update"
    git push
  '';
  serviceConfig.Type = "oneshot";
};

systemd.user.timers.config-push = {
  wantedBy = [ "timers.target" ];
  timerConfig = { OnBootSec = "5min"; OnUnitActiveSec = "1h"; };
};
environment.etc."gtk-3.0/settings.ini".text = ''
  [Settings]
  gtk-application-prefer-dark-theme=1
'';

security.polkit.extraConfig = ''
  polkit.addRule(function(action, subject) {
    var program = action.lookup("program") || "";
    var gparted = action.id == "org.gnome.gparted";
    var ventoy = action.id == "org.freedesktop.policykit.exec" &&
      program.indexOf("/nix/store/") == 0 && (program.indexOf("ventoy") != -1 || program.indexOf("gparted-root") != -1);
    if ((gparted || ventoy) && subject.local && subject.active && subject.isInGroup("wheel")) {
      return polkit.Result.YES;
    }
  });
'';
}
