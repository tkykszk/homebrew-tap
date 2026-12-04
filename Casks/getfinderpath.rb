cask "getfinderpath" do
  version "0.1.0"
  sha256 "13664906a50ce17826a390f7a72abca1f5b66d90b51f0802847a48df8f663513"

  url "https://github.com/tkykszk/getfinderpath/releases/download/v#{version}/getfinderpath-#{version}.zip"
  name "getfinderpath"
  desc "Finder context menu items to copy file paths (full or ~/)"
  homepage "https://github.com/tkykszk/getfinderpath"

  service "CopyPath.workflow"
  service "CopyPathTilde.workflow"

  postflight do
    { "CopyPath.workflow" => "パスをコピー", "CopyPathTilde.workflow" => "パスをコピー（~ 形式）" }.each do |wf, title|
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
