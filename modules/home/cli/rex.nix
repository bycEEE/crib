{
  config,
  lib,
  pkgs,
  ...
}:
# Rex itself is installed (and updated) by its own app, so only its settings are managed here.
{
  # Keybindings. Validate with `rex config check`; see effective keys with `rex keymap`.
  xdg.configFile."rex/init.lua" = {
    text = ''
      -- Managed by home-manager (modules/home/cli/rex.nix)

      rex.bind("cmd+down", "session.next")
      rex.bind("cmd+up", "session.previous")
    '';

    # Activation runs with a minimal PATH, so call the app's bundled CLI directly.
    onChange = ''
      rex="${config.home.homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
      if [ -x "$rex" ]; then
        run "$rex" --autostart=false config reload || true
      fi
    '';
  };

  # init.lua can't set the theme, fonts, or layout; the app keeps those in macOS preferences.
  # Restart Rex to pick up changes. Settings changed in the app are reset on the next apply.
  targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    "com.superlogical.rex" = {
      # Theme
      "Workspace.interfaceStyle" = "useTheme";
      "Workspace.darkThemeID" = "custom-0F22C47F-B725-47E7-8AB8-D90C9D26FAE3"; # Catppuccin Macchiato, from rex-themes.json
      "Workspace.lightThemeID" = "merino-light";
      "Workspace.appIcon" = "spook";

      # Font
      "Workspace.terminalFontName" = "MonaspiceNe Nerd Font Mono";
      "Workspace.terminalFontPointSize" = 13.5;
      "Workspace.terminalFontSmoothing" = true;

      # Terminal
      "Workspace.terminalBoldBrightColors" = "always";
      "Workspace.terminalCopyOnSelect" = true;
      "Workspace.terminalImproveTextContrast" = true;
      "Workspace.terminalSmoothScrolling" = false;
      "Workspace.terminalUseThemePalette" = false;
      "Workspace.terminalUsesDisplayP3" = true;

      # Cursor
      "Workspace.cursorShader" = "comet";
      "Workspace.cursorShadersEnabled" = true;
      "Workspace.terminalCursorRounded" = false;
      "Workspace.terminalCursorStyle" = "block";
      "Workspace.terminalCursorThickness" = 1.0;
      "Workspace.terminalSmoothCursorMovement" = false;

      # Panes
      "Workspace.activePaneBorderColor" = "magenta";
      "Workspace.activePaneBorderOpacity" = 1.0;
      "Workspace.inactivePaneFadeMode" = "both";
      "Workspace.paneDensity" = "compact";
      "Workspace.showsActivePaneBorder" = true;
      "Workspace.usesStandardInactiveWindowPaneStyles" = true;

      # Tabs, sidebar, and toolbar
      "Workspace.activityGrouping" = "priority";
      "Workspace.sidebarPosition" = "left";
      "Workspace.sidebarTextPointSize" = 13.0;
      "Workspace.tabBarEdge" = "top";
      "Workspace.tabIconCount" = 3;
      "Workspace.tabIconTintMode" = "off";
      "Workspace.tabStyle" = "vertical";
      "Workspace.tabsFillAvailableSpace" = false;
      "Workspace.toolbarBehavior" = "alwaysShow";
    };
  };

  # Custom themes are stored as binary data, which targets.darwin.defaults can't express.
  # This replaces the whole list, so themes added in the app must be exported to rex-themes.json.
  home.activation.rexThemes = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run /usr/bin/defaults write com.superlogical.rex Workspace.customThemes \
        -data "$(/usr/bin/xxd -p ${./rex-themes.json} | tr -d '\n')"
    ''
  );
}
