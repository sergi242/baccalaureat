Pod::Spec.new do |s|
  s.name             = 'petitbac_mpc'
  s.version          = '0.0.1'
  s.summary          = 'Multipeer Connectivity bridge for Petit Bac.'
  s.description      = 'Phone-to-phone nearby play between iPhones, without a network.'
  s.homepage         = 'https://example.invalid'
  s.license          = { :type => 'MIT' }
  s.author           = { 'Petit Bac' => 'noreply@example.invalid' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '12.0'
  s.swift_version    = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.frameworks       = 'MultipeerConnectivity'
end
