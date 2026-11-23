# FlareSolverr service implementation.
{...}: {
  neoPlugin.modules.flaresolverr = {
    config,
    lib,
    plugin,
    ...
  }:
    with lib; let
      name = plugin.name "flaresolverr";
      cfg = config.neo.services.${name};
    in {
      config = mkIf cfg.enabled {
        # The unit counts as started once the API answers, not when the
        # container runs: Prowlarr and declarr order after it. Probed from
        # inside the container, so it works with the VPN on or off. A slow
        # start only logs: the units after it must still run.
        systemd.services."docker-${name}".postStart = ''
          for _ in $(seq 1 90); do
            if ${config.virtualisation.docker.package}/bin/docker exec ${name} \
                curl -fsS -o /dev/null --max-time 2 http://127.0.0.1:8191/ 2>/dev/null; then
              exit 0
            fi
            sleep 2
          done
          echo "${name}: API not answering after 180 s, going on" >&2
        '';

        virtualisation.oci-containers.containers.${name} = {
          image = cfg.containers.${name};
          environment = {
            TZ = config.neo.core.timeZone;
            LOG_LEVEL = "info";
          };
          networks = [(lib.neo.docker.serviceNetwork name)];
        };
      };
    };
}
