cask "connect-tunnel" do
  version "12.50.01108"
  sha256 "5170f5a6e91a5fcbccc0df5034ebd0a389026a74098569f9ef9a4bdc606ea24a"

  url "https://software.sonicwall.com/CT-NX-VPNClients/CT-12.5.0/ConnectTunnel-#{version}.dmg"
  name "SonicWall Connect Tunnel"
  desc "VPN client for SonicWall Secure Mobile Access (SMA 1000) appliances"
  homepage "https://www.sonicwall.com/products/remote-access/vpn-clients"

  # Notarized pkg; its postinstall makes the AvConnect helper setuid root.
  pkg "Connect Tunnel.pkg"

  uninstall pkgutil: "com.aventail.connecttunnel"
end
