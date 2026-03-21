class Colonsh < Formula
  desc "A command-line alias manager and utility tool written in Go."
  homepage "https://github.com/stephenbaidu/colonsh" 
  
  url "https://github.com/stephenbaidu/colonsh/archive/refs/tags/v0.0.5.tar.gz"
  sha256 "119dc62ecaa0cfc8fe922d4bc5c788074924dd84ffc9252e2ec2c2153a8732e3" 

  license "MIT"
  
  depends_on "go" => :build

  def install
    system "go", "build", 
           "-mod=mod", 
           "-o", bin/"colonsh", 
           "."                  
  end

  test do
    assert_match "Welcome to colonsh!", shell_output("#{bin}/colonsh")
  end
end