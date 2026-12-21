{
  description = "R Jupyter environment for the HEG data-mining notebooks";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          r = pkgs.rWrapper.override {
            packages = with pkgs.rPackages; [ IRkernel e1071 ];
          };
          jupyter = pkgs.python3.withPackages (packages: with packages; [
            jupyterlab
            notebook
          ]);
          rKernel = pkgs.writeTextDir "share/jupyter/kernels/ir/kernel.json"
            (builtins.toJSON {
              argv = [
                "${r}/bin/R"
                "--slave"
                "-e"
                "IRkernel::main()"
                "--args"
                "{connection_file}"
              ];
              display_name = "R";
              language = "R";
              interrupt_mode = "signal";
            });
        in
        {
          default = pkgs.mkShell {
            packages = [ r jupyter ];
            shellHook = ''
              export JUPYTER_PATH="${rKernel}/share/jupyter"
            '';
          };
        });
    };
}
