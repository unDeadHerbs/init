{
  config,
  pkgs,
  lib,
  ...
}: let
  unstable = import <nixos-unstable> {config = {allowUnfree = true;};};
  tex = (pkgs.texlive.withPackages (
    ps: with ps; [
      dvisvgm dvipng # for preview and export as html
      wrapfig amsmath ulem hyperref capt-of
      scheme-basic pgf
      #(setq org-latex-compiler "lualatex")
      #(setq org-preview-latex-default-process 'dvisvgm)
    ]));
in
  lib.mkMerge [
    {
      programs.zsh.enable = true;
      users.users.udh = {
        isNormalUser = true;
        description = "udh";
        extraGroups = ["networkmanager" "wheel" "disk" "audio" "dialout" "video" "input"];
        shell = pkgs.zsh;
        packages = with pkgs; [
          alejandra # nix code formatter
          i3status # tmux bar
          mc
          progress
          sshfs
          wdiff # better git diffs
          zsh
          zsh-autosuggestions
        ];
      };
    }
    (lib.mkIf (config.per_system_config.full_udh_account) {
      nixpkgs.config.allowUnfreePredicate = pkg:
        builtins.elem (lib.getName pkg) (
          if (config.per_system_config.gui_system != "tui")
          then [
            "google-chrome"
            # Only enabled on sia; but, allowing everywhere is fine
            "steam"
            "steam-unwrapped"
          ]
          else []
        );

      services.emacs.enable = true;
      
      services.picom.enable = true; # for transparency

      # This will probably switch to only X in the future
      programs.xfconf.enable = config.per_system_config.gui_system != "tui";
      programs.foot.enable = config.per_system_config.gui_system == "wayland";

      users.users.udh.packages = with pkgs;
        [
          alsa-utils # for volume control interface
          (aspellWithDicts
            (dicts: with dicts; [en-computers])) # en-science]))
          bat # cat replacement
          clang
          clang-tools
          cbonsai # tmux screensaver
          cowsay # for MOTD
          ed # Semi Preferred Editor
          emacs
          eza # ls replacement
          feh # Image Viewer
          ffmpeg # Video Manipulation
          figlet # Cursive in Terminal
          fzf # Fuzzy matching in terminal
          gnumake
          hunspell
          hunspellDicts.en_US
          hunspellDicts.en_GB-ise
          hunspellDicts.en_GB-ize
          imagemagick # Image Manipulation
          libnotify
          links2
          lynx # Terminal Web-Browser
          pandoc # Document Format Converter
          python3
          #unstable.R
          #unstable.rstudio
          sl
          texliveFull
          tex
          uv # Python Live Environments
          #youtube-dl
          zstd
          
          # libstdc++.so.6 for Numpy and others
          # stdenv.cc.cc.lib
          (pkgs.python3.withPackages (python-pkgs: with python-pkgs; [
            # Python packages that require system changes to work
            #pandas
            numpy
          ]))
        ]
        ++ (
          if (config.per_system_config.gui_system != "tui")
          then [
            dmenu # Program Launcher
            flameshot # Screenshot tool
            google-chrome
            mattermost-desktop
            mpv # Video Player
            scrot # Screenshots
            telegram-desktop
            xfce.xfce4-terminal
          ]
          else []
        );
    })
  ]
