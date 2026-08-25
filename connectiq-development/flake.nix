{
  description = "Garmin Monkey C development environment using FHS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-legacy.url = "github:NixOS/nixpkgs/nixos-24.11";
  };

  outputs = { self, nixpkgs, nixpkgs-legacy }:
    let
      system = "x86_64-linux";
      
      pkgs = import nixpkgs {
        inherit system;
      };

      legacyPkgs = import nixpkgs-legacy {
        inherit system;
        config = {
          permittedInsecurePackages = [
            "libsoup-2.74.3"
            "webkitgtk-4.0.37"
          ];
        };
      };

      garminEnv = (pkgs.buildFHSEnv {
        name = "garmin-monkey-c-env";

        targetPkgs = pkgs: with pkgs; [
          # Java Runtime
          openjdk17

          # VS Codium
          vscodium

          # SDK dependencies
          zlib
          libsecret
          expat

          libxkbcommon
          libX11
          libXext
          libXxf86vm
          libSM

          libpng
          libjpeg8
          freetype
          fontconfig

          glib
          gdk-pixbuf
          cairo
          pango
          gtk3

          atk
          udev
          libusb1

          # Legacy, insecure dependencies from nixos-24.11
          legacyPkgs.libsoup
          legacyPkgs.webkitgtk_4_0
        ];

        profile = ''
          # Point JAVA_HOME to the FHS environment's Java
          export JAVA_HOME=${pkgs.openjdk17}
          
          # Determine the active SDK by checking the config file
          CFG_FILE="$HOME/.Garmin/ConnectIQ/current-sdk.cfg"
          
          if [ -f "$CFG_FILE" ]; then
            CURRENT_SDK=$(cat "$CFG_FILE")
            export PATH="$CURRENT_SDK/bin:$PATH"

            USING_SDK=$(basename "$CURRENT_SDK")
          else
            USING_SDK="NOT FOUND"
            echo "[!] WARNING: current-sdk.cfg not found. Run the Garmin SDK Manager first."
          fi
          
          echo "=========================================================="
          echo " Using SDK: $USING_SDK"
          echo " - Run 'codium .' to launch your editor"
          echo " - Ensure you use the VSCode Monkey C extension"
          echo "=========================================================="
        '';
      });
    in
    {
      devShells.${system}.default = garminEnv.env;
    };
}
