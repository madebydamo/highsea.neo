# Prowlarr service implementation.
{...}: {
  neoPlugin.modules.prowlarr = {
    config,
    lib,
    plugin,
    ...
  }:
    with lib; let
      name = plugin.name "prowlarr";
      cfg = config.neo.services.${name};
      appdata = "${config.neo.core.volumes.appdata}/${name}";
      flaresolverr = plugin.name "flaresolverr";
      flaresolverrOn = config.neo.services.${flaresolverr}.enabled or false;
    in {
      config = mkIf cfg.enabled {
        assertions = lib.neo.requireSecrets name cfg ["apiKey"];

        systemd.services."docker-${name}" = {
          preStart = lib.neo.mkEnsureDirs config [
            appdata
            "${appdata}/config"
          ];
          # Start after FlareSolverr answers (its postStart waits for that),
          # so the first proxy test does not hit a closed port.
          after = optional flaresolverrOn "docker-${flaresolverr}.service";
          wants = optional flaresolverrOn "docker-${flaresolverr}.service";
        };

        # The API key reaches the container through a rendered env file.
        neo.core.secrets.containerEnv.${name}.PROWLARR__AUTH__APIKEY = cfg.apiKey;

        virtualisation.oci-containers.containers.${name} = {
          image = cfg.containers.${name};
          environment =
            lib.neo.linuxserverEnv config
            // {
              PROWLARR__LOG__LEVEL = "info";
            };
          volumes = [
            "${appdata}/config:/config"
          ];
          networks = [(lib.neo.docker.serviceNetwork name)];
        };
      };
    };
}
