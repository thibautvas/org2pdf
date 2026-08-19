{
  description = "cv maker";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    org2pdf = {
      url = "github:thibautvas/org2pdf/cv";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      org2pdf,
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      orgFile = "cv_thibautvas";

      mkCmd =
        pkgs.runCommand "${orgFile}.pdf"
          {
            nativeBuildInputs = [ org2pdf.packages.${system}.default ];
          }
          ''
            cp -r ${self}/. .
            mkpdf ${orgFile}.org || cat *.log
            cp ${orgFile}.pdf $out
          '';

    in
    {
      packages.${system}.default = mkCmd;
    };
}
