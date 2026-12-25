# macOS 기본 Ruby의 헤더 경로가 설치된 Xcode SDK와 어긋날 때(universal-darwin25 vs 26)
# gem 빌드가 실패하는 문제를 피한다. scripts/preview.sh 의 설치 단계에서만 쓰인다.
require "rbconfig"
dir = RbConfig::CONFIG["rubyarchhdrdir"].to_s
unless File.exist?(File.join(dir, "ruby/config.h"))
  found = Dir[File.join(RbConfig::CONFIG["rubyhdrdir"].to_s, "*/ruby/config.h")].first
  if found
    real = File.dirname(File.dirname(found))
    RbConfig::CONFIG["rubyarchhdrdir"] = real
    RbConfig::MAKEFILE_CONFIG["rubyarchhdrdir"] = real
  end
end
