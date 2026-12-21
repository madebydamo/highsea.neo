# Bazarr service options.
{...}: {
  neoPlugin.modules.bazarr-option = {
    config,
    lib,
    plugin,
    ...
  }:
    with lib;
    with {inherit (lib.neo) mkOption mkEnableOption;}; let
      name = plugin.name "bazarr";
    in {
      options.neo.services.${name} = mkOption {
        type = types.submodule {
          options =
            {
              enabled = mkEnableOption "Subtitles for your films and shows, downloaded automatically${plugin.label}" {rank = 0;};
              # Written into Bazarr's config.yaml by bazarr-setup; the
              # exporter uses the same key. 32 characters: exportarr accepts 20 to 32
              # letters or digits and nothing longer (_lib.nix arrMonitoring).
              apiKey = lib.neo.mkSecretOption {
                type = types.nullOr types.str;
                default = null;
                description = "Key scripts and the monitoring use to talk to Bazarr. Changing it takes effect on the next start of Bazarr.";
                helper = lib.neo.helpers.randomToken32Hex;
                rank = 5;
                ui = lib.neo.ui.mkUi {label = "API key";};
              };
            }
            // lib.neo.mkReverseProxyOptions {
              subdomain = name;
            }
            // lib.neo.mkVpnOptions {
              enabled = true;
              containers = [name];
              networks = [(lib.neo.docker.serviceNetwork name)];
              ports = [6767];
            }
            // lib.neo.mkContainerDefinitions {
              ${name} = "lscr.io/linuxserver/bazarr:latest";
              extraUnits = ["${name}-setup"];
            }
            // lib.neo.mkAppdata "${config.neo.core.volumes.appdata}/${name}"
            // lib.neo.mkServiceMeta {
              category = "Media";
              icon = ./icon.svg;
              tagline = "Subtitles for your films and shows, automatically${plugin.label}";
              description = ''
                Bazarr finds subtitles in the languages you choose for every film and episode in your library, and keeps looking for missing ones.
              '';
              notes = ''
                Bazarr is reached only through the Neo login page; its API key is for the monitoring and scripts.
                When Sonarr and Radarr are on, Neo connects Bazarr to them on every start; subtitle languages and providers are set on Bazarr's own page.
                Neo also sets Bazarr's allowed hosts to its address on this server on every start, so names added there by hand are replaced.
              '';
              privacy = [];
              projectUrl = "https://www.bazarr.media/";
              githubUrl = "https://github.com/morpheus65535/bazarr";
              releaseUrl = "https://github.com/morpheus65535/bazarr/releases";
              license = {
                spdx = "GPL-3.0-only";
                url = "https://github.com/morpheus65535/bazarr/blob/master/LICENSE";
              };
            }
            // lib.neo.mkSkillOptions {};
        };
        default = {};
        description = "Bazarr: downloads subtitles";
      };
    };
}
