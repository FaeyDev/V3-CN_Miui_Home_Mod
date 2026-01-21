install_files() {
    ui_print ""
    ui_print " READ!!!"
    ui_print " Signature verification must be disabled"
    ui_print " mandatory for MIUI 14 users based on"
    ui_print " Android 13; otherwise, the module will"
    ui_print " not work."
    ui_print ""

    miui_package="com.miui.home"
    poco_package="com.mi.android.globallauncher"
    
    pm uninstall-system-updates "$miui_package"
    miui_path=$(pm path "$miui_package" | sed 's/package://')
    
    pm uninstall-system-updates "$poco_package"
    poco_path=$(pm path "$poco_package" | sed 's/package://')
    
    ui_print ""
    
    if [ -n "$miui_path" ]; then
        launcher_folder=$(dirname "$miui_path" | sed 's/\/system//')
        launcher_name_current=$(basename "$miui_path" | sed 's/.apk//')
    elif [ -n "$poco_path" ]; then
        launcher_folder=$(dirname "$poco_path" | sed 's/\/system//')
        launcher_name_current=$(basename "$poco_path" | sed 's/.apk//')
        sed -i "s/^ro.miui.product.home=.*/ro.miui.product.home=$miui_package/" "/system/build.prop"
    fi

    mkdir -p "$MODPATH/system$launcher_folder"

    mv "$MODPATH/files/launcher/MiuiHomeMod.apk" "$MODPATH/files/launcher/$launcher_name_current.apk"
    cp -f "$MODPATH/files/launcher/$launcher_name_current.apk" "$MODPATH/system$launcher_folder"
    cp -f "$MODPATH/files/MiuiPocoLauncherResOverlay.apk" "$MODPATH/system/product/overlay"
    
    Android=$(getprop ro.build.version.release)

    if [ "$Android" = "12" ] || [ "$Android" = "13" ]; then
        set_monet
    fi
}

set_monet() {
    . "$MODPATH/addon/install.sh"
    ui_print " Do you want Monet colors?"
    ui_print ""
    ui_print " Vol+ = Yes"
    ui_print " Vol- = No"

    if chooseport; then
        ui_print ""
        ui_print " - Monet added"
        ui_print "   Reboot to apply changes"
        cp -f "$MODPATH/files/MonetMiuiHome.apk" "$MODPATH/system/product/overlay"
    fi
}

set_permissions() {
    su -c "pm grant com.miui.home android.permission.READ_MEDIA_IMAGES"
    set_perm_recursive "$MODPATH" 0 0 0755 0644
}

cleanup() {
    rm -rf "$MODPATH/addon" 2>/dev/null
    rm -rf "$MODPATH/files" 2>/dev/null
    rm -rf /data/resource-cache/* /data/system/package_cache/* /cache/* /data/dalvik-cache/*
    touch "$MODPATH/miui_launcher_mod/remove"
}

run_install() {
    unzip -o "$ZIPFILE" -x 'META-INF/*' -d "$MODPATH" >&2
    install_files
    ui_print ""
    ui_print "- Setting permissions"
    set_permissions
    ui_print ""
    ui_print "- Cleaning up"
    ui_print ""
    cleanup
}

run_install
