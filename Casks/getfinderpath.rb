cask "getfinderpath" do
  version "0.2.1"
  sha256 "0d258d2775227bbea4ba97eb0cebeccabcc57e53c2b9f22966b8275b389ff3a4"

  url "https://github.com/tkykszk/getfinderpath/releases/download/v#{version}/getfinderpath-#{version}.zip"
  name "getfinderpath"
  desc "Finder context menu items to copy file paths (full or ~/)"
  homepage "https://github.com/tkykszk/getfinderpath"

  depends_on :macos

  service "CopyPath.workflow"
  service "CopyPathTilde.workflow"

  postflight_steps do
    run "/bin/zsh",
        args:           ["-c", <<~'SH'],
          for title in "Copy Path" "Copy Path (~)"; do
            /usr/bin/defaults write pbs NSServicesStatus -dict-add "\"(null) - $title - runWorkflowAsService\"" \
              '{ presentation_modes = { ContextMenu = 1; FinderPreview = 1; ServicesMenu = 1; TouchBar = 1; }; }'
          done
          /System/Library/CoreServices/pbs -update
          true
        SH
        writable_base:  :home,
        writable_paths: ["Library/Preferences"]
  end

  uninstall_postflight_steps do
    run "/System/Library/CoreServices/pbs", args: ["-update"], must_succeed: false
  end
end
