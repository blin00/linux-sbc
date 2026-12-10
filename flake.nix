{
  inputs.nixpkgs.url = "nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }: {
    packages.aarch64-linux = (let pkgs = nixpkgs.legacyPackages.aarch64-linux; lib = nixpkgs.lib; in {
      linuxPackages_sbc_6_18 = let version = "6.18.67"; in pkgs.linuxPackagesFor ((pkgs.linuxManualConfig {
        inherit version;
        pname = "linux-sbc";
        src = pkgs.fetchurl {
          url = "mirror://kernel/linux/kernel/v${lib.versions.major version}.x/linux-${version}.tar.xz";
          hash = "sha256-UQGuy5GYyBU/aRW19RhjM7jl8Bt/Ga5GXznBTcOgpUw=";
        };
        # enabled (from n):
        # * CONFIG_CRYPTO_DEV_SUN8I_CE_HASH/PRNG/TRNG
        # * CONFIG_SUN50I_IOMMU
        # enabled (from m):
        # * CONFIG_SUN50I_H6_PRCM_PPU
        # * CONFIG_ARM_ALLWINNER_SUN50I_CPUFREQ_NVMEM
        # * CONFIG_ARM_RASPBERRYPI_CPUFREQ
        # changed:
        # * NR_CPUS from 384 to 64
        # disabled: a bunch of random stuff
        configfile = ./sbc.config;
        kernelPatches = [
          pkgs.kernelPatches.bridge_stp_helper
          pkgs.kernelPatches.request_key_helper
        ];
      }).overrideAttrs (finalAttrs: previousAttrs: {
        passthru = previousAttrs.passthru // {
          configEnv = finalAttrs.finalPackage.overrideAttrs (previousAttrs: {
            nativeBuildInputs = previousAttrs.nativeBuildInputs or [ ]
              ++ [
                pkgs.pkg-config
                pkgs.ncurses
              ];
          });
        };
      }));
      default = self.packages.aarch64-linux.linuxPackages_sbc_6_18.kernel;
    });
  };
}
