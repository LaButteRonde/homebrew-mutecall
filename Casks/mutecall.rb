cask "mutecall" do
  version "2.24.1"
  sha256 "3b4b84dbc6756544f538ab7bef0ecf6e1c2f51874cb98fb9de014350003467be"

  url "https://github.com/LaButteRonde/homebrew-mutecall/releases/download/v#{version}/MuteCall-darwin-arm64-#{version}.zip"
  name "MuteCall"
  desc "Mute and unmute Microsoft Teams from a global shortcut and the menu bar"
  homepage "https://mutecall.labutteronde.fr"

  depends_on macos: :sonoma
  depends_on arch: :arm64

  app "MuteCall.app"

  # Mise à jour : Homebrew quitte proprement l'instance en cours (TERM en filet), puis la rouvre lui-même.
  uninstall quit:   "com.lbr.mutecall",
            signal: ["TERM", "com.lbr.mutecall"]

  # Homebrew garde le dossier de l'ancienne version, et macOS y a retenu l'ancien signataire : il refuserait
  # d'ouvrir l'app, signée autrement depuis. On la recopie dans un dossier neuf, sans toucher à sa quarantaine :
  # macOS la contrôle toujours (MACC-112, essayé le 28/12/2026).
  postflight_steps do
    run "/bin/sh", args: [
      "-c",
      'cp -pR "$1" "$2/neuf" && mv "$1" "$2/ancien" && { mv "$2/neuf" "$1" || mv "$2/ancien" "$1"; }; ' \
      'for d in neuf ancien; do [ ! -e "$2/$d" ] || rm -r "$2/$d"; done',
      "dossier-neuf", "{{appdir}}/MuteCall.app", "{{staged_path}}"
    ], must_succeed: false
  end

  zap trash: [
    "~/Library/Application Support/mutecall",
    "~/Library/Preferences/com.lbr.mutecall.plist",
  ]

  caveats <<~EOS
    Mise à jour depuis une version d'avant la 2.24.0 : macOS redemande une fois l'autorisation d'accessibilité.
    Updating from a version before 2.24.0: macOS asks for the Accessibility permission again, just once.

    Pour démarrer MuteCall après une première installation / To start MuteCall after a first install:
      open "#{appdir}/MuteCall.app"
  EOS
end
