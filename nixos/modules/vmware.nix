{
  lib,
  pkgs,
  ...
}:
let
  patchVmware =
    kernelPackages:
    kernelPackages.extend (
      final: prev: {
        vmware = prev.vmware.overrideAttrs {
          installPhase = ''
            runHook preInstall

            for module in vmmon-only vmnet-only; do
              make -C "${final.kernel.dev}/lib/modules/${final.kernel.modDirVersion}/build" \
                M="$PWD/$module" INSTALL_MOD_PATH="$out" INSTALL_MOD_DIR=misc \
                ${lib.escapeShellArgs final.kernelModuleMakeFlags} modules_install
            done

            runHook postInstall
          '';
        };
      }
    );
in
{
  # https://support.broadcom.com/group/ecx/productdownloads?subfamily=VMware%20Workstation%20Pro&freeDownloads=true
  # nix-store --add-fixed sha256 ~/Downloads/VMware-Workstation-Full-17.6.4-24832109.x86_64.bundle
  virtualisation.vmware.host.enable = true;
  virtualisation.vmware.host.package = pkgs.vmware-workstation;

  # Temporary workaround for nixpkgs#575192: Kbuild generates the module certificates.
  nixpkgs.overlays = [
    (_final: prev: {
      linuxPackages = patchVmware prev.linuxPackages;
      linuxPackages_6_18 = patchVmware prev.linuxPackages_6_18;
    })
  ];
}
