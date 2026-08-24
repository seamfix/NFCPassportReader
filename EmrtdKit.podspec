Pod::Spec.new do |spec|

  spec.name         = "EmrtdKit"
  spec.version      = "1.2.0"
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
  # include/ duplicates the two public codec headers for Swift Package Manager's module.
  # CocoaPods compiles the sources directly, so installing both copies would put two files
  # at the same header path and fail the build.
  spec.exclude_files = "Sources/openjp2/include/**/*"
  # Only the codec's public API goes in the umbrella header. The internal headers assume
  # they are included after openjpeg.h and do not compile standalone.
  spec.public_header_files = "Sources/openjp2/{openjpeg,opj_config}.h"

  spec.swift_version = "5.4"

  spec.dependency "OpenSSL-Universal", '~> 3.6'
  spec.xcconfig          = { 'OTHER_LDFLAGS' => '-weak_framework CryptoKit -weak_framework CoreNFC -weak_framework CryptoTokenKit' }

end
