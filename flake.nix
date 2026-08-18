{
  description = "org2pdf";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      inherit (nixpkgs) lib;
      forAllSystems = lib.genAttrs lib.systems.flakeExposed;

      perSystem =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          texPackages = pkgs.texlive.withPackages (
            ps: with ps; [
              scheme-basic
              beamer
              booktabs
            ]
          );

          shellApp = pkgs.writeShellApplication {
            name = "mkpdf";
            runtimeInputs = [
              pkgs.emacs-nox
              texPackages
            ];
            text = ''
              file="''${1:?usage: mkpdf FILE.org}"
              emacs -Q --batch -l ox-beamer \
                --eval '(setq org-latex-default-packages-alist
                             (quote
                              (("T1" "fontenc" t)
                               ("" "graphicx" t)
                               ("" "amsmath" t))))' \
                --visit "$file" -f org-beamer-export-to-pdf
            '';
          };

        in
        {
          packages.default = shellApp;
          apps.default = {
            type = "app";
            program = "${shellApp}/bin/${shellApp.name}";
          };
          devShells.default = pkgs.mkShell {
            packages = [ shellApp ];
          };
        };

    in
    lib.genAttrs [ "packages" "apps" "devShells" ] (
      output: forAllSystems (system: (perSystem system).${output})
    );
}
