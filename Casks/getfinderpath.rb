cask "getfinderpath" do
  version "0.2.0"
  sha256 "bdd6a118abb1ddab2594cb43da8a64083abe44055004b7f8802f29d18021741b"

  url "https://github.com/tkykszk/getfinderpath/releases/download/v#{version}/getfinderpath-#{version}.zip"
  name "getfinderpath"
  desc "Finder context menu items to copy file paths (full or ~/)"
  homepage "https://github.com/tkykszk/getfinderpath"

  service "CopyPath.workflow"
  service "CopyPathTilde.workflow"

  postflight do
    { "CopyPath.workflow" => "Copy Path", "CopyPathTilde.workflow" => "Copy Path (~)" }.each do |wf, title|
      system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "#{Dir.home}/Library/Services/#{wf}"],
                                       must_succeed: false
      system_command "/usr/bin/defaults",
                     args: ["write", "pbs", "NSServicesStatus", "-dict-add",
                            "\"(null) - #{title} - runWorkflowAsService\"",
                            "{ presentation_modes = { ContextMenu = 1; FinderPreview = 1; ServicesMenu = 1; TouchBar = 1; }; }"]
    end
    system_command "/System/Library/CoreServices/pbs", args: ["-update"], must_succeed: false
  end

  uninstall_postflight do
    system_command "/System/Library/CoreServices/pbs", args: ["-update"], must_succeed: false
  end
end
