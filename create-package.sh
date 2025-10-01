#!/bin/bash

# ألوان للoutput
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# دالة لعرض المساعدة
show_help() {
    echo -e "${GREEN}Usage: $0 [OPTIONS]"
    echo "Create OpenWrt custom package structure for About Us page"
    echo ""
    echo "Options:"
    echo "  -d, --directory DIR    Base directory (default: current directory)"
    echo "  -n, --name NAME        Package name (default: luci-app-aboutus)"
    echo "  -c, --company COMPANY  Company name (default: Our Company)"
    echo "  -e, --email EMAIL      Contact email (default: info@company.com)"
    echo "  -p, --phone PHONE      Contact phone (default: +1234567890)"
    echo "  -h, --help            Show this help message"
    echo -e "${NC}"
}

# قيم افتراضية
BASE_DIR="."
PACKAGE_NAME="luci-app-aboutus"
COMPANY_NAME="Our Company"
CONTACT_EMAIL="info@company.com"
CONTACT_PHONE="+1234567890"

# معالجة parameters
while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--directory)
            BASE_DIR="$2"
            shift 2
            ;;
        -n|--name)
            PACKAGE_NAME="$2"
            shift 2
            ;;
        -c|--company)
            COMPANY_NAME="$2"
            shift 2
            ;;
        -e|--email)
            CONTACT_EMAIL="$2"
            shift 2
            ;;
        -p|--phone)
            CONTACT_PHONE="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

# المسار الكامل للحزمة
PACKAGE_DIR="$BASE_DIR/package/custom/$PACKAGE_NAME"

echo -e "${YELLOW}Creating OpenWrt custom package...${NC}"
echo -e "Package name: ${GREEN}$PACKAGE_NAME${NC}"
echo -e "Company: ${GREEN}$COMPANY_NAME${NC}"
echo -e "Directory: ${GREEN}$PACKAGE_DIR${NC}"

# إنشاء المجلدات
create_directories() {
    echo -e "${YELLOW}Creating directory structure...${NC}"
    
    mkdir -p "$PACKAGE_DIR/root/usr/share/luci/menu.d"
    mkdir -p "$PACKAGE_DIR/htdocs/luci-static/resources/view/aboutus"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Directory structure created successfully${NC}"
    else
        echo -e "${RED}✗ Failed to create directories${NC}"
        exit 1
    fi
}

# إنشاء Makefile
create_makefile() {
    cat > "$PACKAGE_DIR/Makefile" << EOF
include \$(TOPDIR)/rules.mk

LUCI_TITLE:=About Us Page
LUCI_DEPENDS:=
PKG_NAME:=$PACKAGE_NAME
PKG_VERSION:=1.0
PKG_RELEASE:=1

include \$(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
EOF
    echo -e "${GREEN}✓ Makefile created${NC}"
}

# إنشاء menu configuration
create_menu_config() {
    cat > "$PACKAGE_DIR/root/usr/share/luci/menu.d/$PACKAGE_NAME.json" << EOF
{
    "admin": {
        "children": {
            "aboutus": {
                "title": "About Us",
                "order": 100,
                "action": {
                    "type": "firstchild"
                },
                "depends": {
                    "acl": ["$PACKAGE_NAME"]
                }
            }
        }
    },
    "admin/aboutus": {
        "children": {
            "info": {
                "title": "About $COMPANY_NAME",
                "order": 10,
                "action": {
                    "type": "view",
                    "path": "aboutus/info"
                }
            }
        }
    }
}
EOF
    echo -e "${GREEN}✓ Menu configuration created${NC}"
}

# إنشاء JavaScript page
create_js_page() {
    cat > "$PACKAGE_DIR/htdocs/luci-static/resources/view/aboutus/info.js" << EOF
'use strict';
return L.view.extend({
	load: function() {
		return L.resolveDefault(fs.read('/www/aboutus.html'), '');
	},
	render: function(content) {
		var view = E('div', {
			'class': 'cbi-section'
		}, [
			E('div', {
				'class': 'cbi-section-descr'
			}, _('About $COMPANY_NAME')),
			E('div', {
				'style': 'padding: 20px; text-align: center;'
			}, [
				E('h2', _('Welcome to $COMPANY_NAME')),
				E('p', _('We are a leading provider of networking solutions.')),
				E('p', _('Contact us: $CONTACT_EMAIL')),
				E('p', _('Phone: $CONTACT_PHONE')),
				E('p', _('Thank you for using our custom firmware!'))
			])
		]);
		return view;
	},
	handleSave: null,
	handleReset: null
});
EOF
    echo -e "${GREEN}✓ JavaScript page created${NC}"
}

# إنشاء control file
create_control_file() {
    cat > "$PACKAGE_DIR/control" << EOF
Package: $PACKAGE_NAME
Version: 1.0
Depends: libc, luci
Source: custom
Section: luci
Architecture: all
Installed-Size: 2048
Description: Custom About Us page for $COMPANY_NAME
 This package adds an About Us page to the LuCI web interface.
EOF
    echo -e "${GREEN}✓ Control file created${NC}"
}

# إنشاء script التثبيت
create_install_script() {
    cat > "$PACKAGE_DIR/postinst" << EOF
#!/bin/sh
[ -n "\$IPKG_INSTROOT" ] || {
    # Apply menu changes in running system
    uci -q batch << EOL
    set luci.\$PKG_NAME=module
    set luci.\$PKG_NAME.name='$COMPANY_NAME Info'
    set luci.\$PKG_NAME.description='About $COMPANY_NAME'
    commit luci
EOL
    echo "About Us page installed successfully!"
}
exit 0
EOF

    chmod +x "$PACKAGE_DIR/postinst"
    echo -e "${GREEN}✓ Install script created${NC}"
}

# إنشاء README
create_readme() {
    cat > "$PACKAGE_DIR/README.md" << EOF
# $PACKAGE_NAME

Custom About Us page for OpenWrt LuCI interface.

## Features
- Adds "About Us" menu item next to logout
- Displays company information
- Customizable content

## Configuration
- Company: $COMPANY_NAME
- Email: $CONTACT_EMAIL
- Phone: $CONTACT_PHONE

## Installation
Add this package to your OpenWrt build system in \`package/custom/\` directory.

## Building
\`\`\`bash
make menuconfig
# Select LuCI -> Applications -> $PACKAGE_NAME
make package/$PACKAGE_NAME/compile
\`\`\`
EOF
    echo -e "${GREEN}✓ README file created${NC}"
}

# الدالة الرئيسية
main() {
    echo -e "${YELLOW}Starting package creation...${NC}"
    
    # التحقق من existence المجلد
    if [ -d "$PACKAGE_DIR" ]; then
        echo -e "${RED}Package directory already exists: $PACKAGE_DIR${NC}"
        read -p "Do you want to overwrite? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}Operation cancelled.${NC}"
            exit 1
        fi
        rm -rf "$PACKAGE_DIR"
    fi
    
    create_directories
    create_makefile
    create_menu_config
    create_js_page
    create_control_file
    create_install_script
    create_readme
    
    echo -e "${GREEN}✅ Package created successfully!${NC}"
    echo -e "${YELLOW}Package location: $PACKAGE_DIR${NC}"
    echo ""
    echo -e "${YELLOW}Next steps:${NC}"
    echo -e "1. Add package to OpenWrt build system"
    echo -e "2. Run: ${GREEN}make menuconfig${NC}"
    echo -e "3. Select ${GREEN}LuCI → Applications → $PACKAGE_NAME${NC}"
    echo -e "4. Build with: ${GREEN}make package/$PACKAGE_NAME/compile${NC}"
}

# تنفيذ البرنامج
main
