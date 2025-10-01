# luci-app-mycompany

Custom About Us page for OpenWrt LuCI interface.

## Features
- Adds "About Us" menu item next to logout
- Displays company information
- Customizable content

## Configuration
- Company: شركتي
- Email: info@mycompany.com
- Phone: 0123456789

## Installation
Add this package to your OpenWrt build system in `package/custom/` directory.

## Building
```bash
make menuconfig
# Select LuCI -> Applications -> luci-app-mycompany
make package/luci-app-mycompany/compile
```
