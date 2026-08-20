Pod::Spec.new do |spec|

  spec.name         = "EmrtdKit"
  spec.version      = "1.0.0"
  spec.summary      = "Reads the chip in ICAO 9303 travel documents over NFC"
  spec.description  = <<-DESC
                        Reads eMRTD chips — ePassports and electronic identity cards — over
                        CoreNFC, covering BAC, PACE, Chip Authentication, Active
                        Authentication and Passive Authentication.

                        Derived from AndyQ/NFCPassportReader 2.3.3 (MIT), with JPEG2000
                        portrait decoding added for the documents ImageIO cannot decode.
                      DESC

  spec.homepage     = "https://github.com/seamfix/NFCPassportReader"
  spec.license      = "MIT"
  spec.author       = { "Andy Qua" => "andy.qua@gmail.com" }
  spec.platform = :ios
  spec.ios.deployment_target = "15.0"

  spec.source       = { :git => "https://github.com/seamfix/NFCPassportReader.git", :tag => "#{spec.version}" }

  spec.source_files  = "Sources/**/*.{swift,c,h}"

  spec.swift_version = "5.4"

  spec.dependency "OpenSSL-Universal", '~> 3.6'
  spec.xcconfig          = { 'OTHER_LDFLAGS' => '-weak_framework CryptoKit -weak_framework CoreNFC -weak_framework CryptoTokenKit' }

end
