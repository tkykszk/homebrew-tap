cask "getfinderpath" do
  version "0.2.0"
  sha256 "bdd6a118abb1ddab2594cb43da8a64083abe44055004b7f8802f29d18021741b"

  url "https://github.com/tkykszk/getfinderpath/releases/download/v#{version}/getfinderpath-#{version}.zip"
  name "getfinderpath"
  desc "Finder context menu items to copy file paths (full or ~/)"
  homepage "https://github.com/tkykszk/getfinderpath"

  depends_on :macos

  service "CopyPath.workflow"
  service "CopyPathTilde.workflow"

  postflight_steps do
    run "/bin/zsh", args: ["-c", <<~'SH']
      for wf in CopyPath CopyPathTilde; do
        /usr/bin/xattr -dr com.apple.quarantine "$HOME/Library/Services/$wf.workflow" 2>/dev/null
      done
      for title in "Copy Path" "Copy Path (~)"; do
        /usr/bin/defaults write pbs NSServicesStatus -dict-add "\"(null) - $title - runWorkflowAsService\"" \
          '{ presentation_modes = { ContextMenu = 1; FinderPreview = 1; ServicesMenu = 1; TouchBar = 1; }; }'
      done
      /System/Library/CoreServices/pbs -update
      true
    SH
  end

  uninstall_postflight_steps do
    run "/System/Library/CoreServices/pbs", args: ["-update"], must_succeed: false
  end
end
