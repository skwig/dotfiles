{
  pkgs,
  ...
}:
{
  # https://support.broadcom.com/group/ecx/productdownloads?subfamily=VMware%20Workstation%20Pro&freeDownloads=true
  # nix-store --add-fixed sha256 ~/Downloads/VMware-Workstation-Full-17.6.4-24832109.x86_64.bundle
  virtualisation.vmware.host.enable = true;
  virtualisation.vmware.host.package = pkgs.vmware-workstation;
}
