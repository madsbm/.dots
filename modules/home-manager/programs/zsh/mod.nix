{ config, lib, pkgs, ... }:

let
  cfg = config.my.programs.zsh;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.fastfetch ];

    programs.zsh = {
      enable = true;

      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        size = 10000;
        save = 10000;
        ignoreDups = true;
        share = true;
      };

      oh-my-zsh = {
        enable = true;
        theme = "";
        plugins = cfg.plugins;
      };

      initContent = ''
        (( COLUMNS >= 80 && LINES >= 20 )) && fastfetch
        [[ ! -f ~/.config/fzf/serpantinum.sh ]] || source ~/.config/fzf/serpantinum.sh
      '';
    };

    programs.starship = {
      enable = true;
      settings = {
        add_newline = true;
        format = "$directory$git_branch$git_commit$git_state$git_status$character";
        right_format = "$cmd_duration$jobs$python$nix_shell$username$hostname$time";

        directory = {
          format = "[$path]($style)[$read_only]($read_only_style) ";
          style = "31";
          before_repo_root_style = "103";
          repo_root_style = "bold 39";
          truncation_length = 100;
          truncate_to_repo = false;
          truncation_symbol = "";
          fish_style_pwd_dir_length = 1;
          read_only = " ";
        };

        git_branch = {
          format = "on [$branch]($style)";
          style = "76";
          truncation_length = 32;
          truncation_symbol = "…";
        };
        git_commit = {
          format = "[@$hash$tag]($style)";
          style = "76";
          tag_disabled = false;
          tag_symbol = " #";
        };
        git_state = {
          format = " [$state( $progress_current/$progress_total)]($style)";
          style = "196";
        };
        git_status = {
          format = "$ahead_behind$stashed$conflicted$staged$modified$untracked ";
          ahead = "[ ⇡$count](76)";
          behind = "[ ⇣$count](76)";
          diverged = "[ ⇣$behind_count⇡$ahead_count](76)";
          stashed = "[ *$count](76)";
          conflicted = "[ ~$count](196)";
          staged = "[ +$count](178)";
          modified = "[ !$count](178)";
          untracked = "[ ?$count](39)";
          deleted = "";
          renamed = "";
          typechanged = "";
        };

        character = {
          success_symbol = "[❯](76)";
          error_symbol = "[❯](196)";
          vimcmd_symbol = "[❮](76)";
        };

        cmd_duration = {
          format = " took [$duration]($style)";
          style = "101";
          min_time = 3000;
        };
        jobs = {
          format = " [$symbol]($style)";
          style = "70";
          symbol = "";
          number_threshold = 1000;
        };
        python = {
          format = " [$virtualenv]($style)";
          style = "37";
          detect_extensions = [ ];
          detect_files = [ ];
          detect_folders = [ ];
        };
        nix_shell = {
          format = " [$symbol$state]($style)";
          style = "74";
          symbol = " ";
        };
        username = {
          format = " with [$user]($style)";
          style_user = "180";
          style_root = "bold 178";
        };
        hostname = {
          format = "[@$hostname]($style)";
          style = "180";
        };
        time = {
          disabled = false;
          format = " at [$time]($style)";
          style = "66";
          time_format = "%H:%M:%S";
        };
      };
    };
  };
}
