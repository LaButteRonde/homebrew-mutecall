cask "mutecall" do
  version "2.23.2"
  sha256 "8ed8240bc19c6ac1e15e0ab1d251975dbd4e045330c59bdc2eac0b0e4ad568dc"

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

  # Pas d'« open » ici : ces étapes tournent dans un bac à sable qui interdit de lancer une app, et leur échec
  # annule toute l'installation (essayé le 23/12/2026, Homebrew 7.0.21).
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/MuteCall.app"]
  end

  zap trash: [
    "~/Library/Application Support/mutecall",
    "~/Library/Preferences/com.lbr.mutecall.plist",
  ]

  caveats <<~EOS
    Pour démarrer MuteCall après une première installation / To start MuteCall after a first install:
      open "#{appdir}/MuteCall.app"
  EOS
end
