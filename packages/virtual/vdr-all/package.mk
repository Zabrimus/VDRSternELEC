# SPDX-License-Identifier: GPL-2.0-or-later

PKG_NAME="vdr-all"
PKG_VERSION=""
PKG_LICENSE="GPL"
PKG_SITE="http://www.tvdr.de"
PKG_URL=""
PKG_DEPENDS_TARGET="toolchain"
PKG_SECTION="virtual"
PKG_LONGDESC="A DVB TV server application."

PKG_DEPENDS_TARGET+=" _config _vdr"

if [ "${VDR_OUTPUTDEVICE}" = "softhdodroid" ]; then
   PKG_DEPENDS_TARGET+=" _vdr-plugin-softhdodroid"
elif [ "${VDR_OUTPUTDEVICE}" = "softhddevice-drm" ] || [ "${VDR_OUTPUTDEVICE}" = "softhddevice-drm-gles" ] || [ "${VDR_OUTPUTDEVICE}" = "drmdevice" ]; then
   PKG_DEPENDS_TARGET+=" _vdr-plugin-softhddevice-drm _vdr-plugin-softhddevice-drm-gles _vdr-plugin-drmdevice"
fi

if [ "${ARCH}" = "x86_64" ] && [ "${PROJECT}" = "Generic" ] && ([ "${DEVICE}" = "x11" ] || [ "${DEVICE}" = "Generic-legacy" ]); then
    #PKG_DEPENDS_TARGET+=" _vdr-plugin-softhddrm"
	PKG_DEPENDS_TARGET+=" _vdr-plugin-softhdcuvid"
	PKG_DEPENDS_TARGET+=" _vdr-plugin-softhdvaapi"
	PKG_DEPENDS_TARGET+=" _vdr-plugin-softhddevice"

	# compile problems with LE 13
	if [ "${DISTRO}" = "LibreELEC" ] && [ "${OS_VERSION:0:2}" = "12" ]; then
		PKG_DEPENDS_TARGET+=" _vdr-plugin-xineliboutput"
	fi
fi

if [ "${ARCH}" = "x86_64" ] && [ "${PROJECT}" = "Generic" ] && [ "${DEVICE}" = "Generic" ]; then
	#PKG_DEPENDS_TARGET+=" _vdr-plugin-softhddrm"
	PKG_DEPENDS_TARGET+=" _vdr-plugin-softhddevice-drm"
	PKG_DEPENDS_TARGET+=" _vdr-plugin-softhddevice-drm-gles"
	PKG_DEPENDS_TARGET+=" _vdr-plugin-drmdevice"
fi

if [ "${DISTRO}" = "LibreELEC" ] && [ "${OS_VERSION:0:2}" = "13" ] && [ "${ARCH}" = "x86_64" ] && [ "${PROJECT}" = "Generic" ] && [ "${DEVICE}" = "Generic" ]; then
    PKG_DEPENDS_TARGET+=" _vdr-plugin-vaapivideo"
fi

PKG_DEPENDS_TARGET+=" _vdr-plugin-satip"
PKG_DEPENDS_TARGET+=" _vdr-plugin-ddci2"
PKG_DEPENDS_TARGET+=" _vdr-plugin-dummydevice"
PKG_DEPENDS_TARGET+=" _vdr-plugin-dvbapi"
PKG_DEPENDS_TARGET+=" _vdr-plugin-eepg"
PKG_DEPENDS_TARGET+=" _vdr-plugin-epgfixer"
PKG_DEPENDS_TARGET+=" _vdr-plugin-epgsearch"
PKG_DEPENDS_TARGET+=" _vdr-plugin-iptv"
PKG_DEPENDS_TARGET+=" _vdr-plugin-live"
PKG_DEPENDS_TARGET+=" _vdr-plugin-restfulapi"
PKG_DEPENDS_TARGET+=" _vdr-plugin-robotv"
PKG_DEPENDS_TARGET+=" _vdr-plugin-streamdev"
PKG_DEPENDS_TARGET+=" _vdr-plugin-vnsiserver"
PKG_DEPENDS_TARGET+=" _vdr-plugin-wirbelscan"
PKG_DEPENDS_TARGET+=" _vdr-plugin-wirbelscancontrol"
PKG_DEPENDS_TARGET+=" _vdr-plugin-osdteletext"
PKG_DEPENDS_TARGET+=" _vdr-plugin-zaphistory"
PKG_DEPENDS_TARGET+=" _vdr-plugin-epg2vdr"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skindesigner"
PKG_DEPENDS_TARGET+=" _vdr-plugin-scraper2vdr"
PKG_DEPENDS_TARGET+=" _vdr-plugin-ac3mode"
PKG_DEPENDS_TARGET+=" _vdr-plugin-chanman"
PKG_DEPENDS_TARGET+=" _vdr-plugin-channellists"
PKG_DEPENDS_TARGET+=" _vdr-plugin-control"
PKG_DEPENDS_TARGET+=" _vdr-plugin-filebrowser"
PKG_DEPENDS_TARGET+=" _vdr-plugin-markad"
PKG_DEPENDS_TARGET+=" _vdr-plugin-osd2web"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinenigmang"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinflat"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinlcarsng"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinnopacity"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinsoppalusikka"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinflatplus"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinelchihd"
PKG_DEPENDS_TARGET+=" _vdr-plugin-skinsimple"
PKG_DEPENDS_TARGET+=" _vdr-plugin-tvguide"
PKG_DEPENDS_TARGET+=" _vdr-plugin-tvguideng"
PKG_DEPENDS_TARGET+=" _vdr-plugin-weatherforecast"
PKG_DEPENDS_TARGET+=" _vdr-plugin-systeminfo"
PKG_DEPENDS_TARGET+=" _vdr-plugin-radio"
PKG_DEPENDS_TARGET+=" _vdr-plugin-fritzbox"
PKG_DEPENDS_TARGET+=" _vdr-plugin-devstatus"
PKG_DEPENDS_TARGET+=" _vdr-plugin-tvscraper"
PKG_DEPENDS_TARGET+=" _vdr-plugin-targavfd"
PKG_DEPENDS_TARGET+=" _vdr-plugin-externalplayer"
PKG_DEPENDS_TARGET+=" _vdr-plugin-femon"
PKG_DEPENDS_TARGET+=" _vdr-plugin-svdrpservice"
PKG_DEPENDS_TARGET+=" _vdr-plugin-remoteosd"
PKG_DEPENDS_TARGET+=" _vdr-plugin-zappilot"
PKG_DEPENDS_TARGET+=" _vdr-plugin-dvd"
PKG_DEPENDS_TARGET+=" _vdr-plugin-mp3"
PKG_DEPENDS_TARGET+=" _vdr-plugin-cecremote"
PKG_DEPENDS_TARGET+=" _vdr-plugin-remote"

# does not compile without patch and the
# patch is obselete because of VDR enhancements
# PKG_DEPENDS_TARGET+=" _vdr-plugin-menuorg"

PKG_DEPENDS_TARGET+=" _vdr-plugin-dbus2vdr"
PKG_DEPENDS_TARGET+=" _vdr-plugin-suspendoutput"
PKG_DEPENDS_TARGET+=" _vdr-plugin-favorites"
PKG_DEPENDS_TARGET+=" _vdr-plugin-epgsync"
PKG_DEPENDS_TARGET+=" _vdr-plugin-seduatmo"
PKG_DEPENDS_TARGET+=" _vdr-plugin-boblight"
PKG_DEPENDS_TARGET+=" _vdr-plugin-hyperion"
PKG_DEPENDS_TARGET+=" _vdr-plugin-screenshot"
PKG_DEPENDS_TARGET+=" _vdr-plugin-recsearch"
PKG_DEPENDS_TARGET+=" _vdr-plugin-duplicates"
PKG_DEPENDS_TARGET+=" _vdr-plugin-nordlichtsepg"
PKG_DEPENDS_TARGET+=" _vdr-plugin-extrecmenung"
PKG_DEPENDS_TARGET+=" _vdr-plugin-pvrinput"
#PKG_DEPENDS_TARGET+=" _vdr-plugin-cdplayer"
PKG_DEPENDS_TARGET+=" _vdr-plugin-bgprocess"
PKG_DEPENDS_TARGET+=" _vdr-plugin-usbkbd"
PKG_DEPENDS_TARGET+=" _vdr-plugin-vtsatip"
PKG_DEPENDS_TARGET+=" _vdr-plugin-vdrsternelec"
PKG_DEPENDS_TARGET+=" _vdr-plugin-zapcache"

# disabled because repository is not available
#PKG_DEPENDS_TARGET+=" _vdr-plugin-vompserver"

PKG_DEPENDS_TARGET+=" _vdr-plugin-web"
PKG_DEPENDS_TARGET+=" _vdr-plugin-webapp"
PKG_DEPENDS_TARGET+=" _vdr-plugin-epgborder"
PKG_DEPENDS_TARGET+=" _vdr-plugin-xmltv4vdr"
PKG_DEPENDS_TARGET+=" _vdr-plugin-webbridge"
PKG_DEPENDS_TARGET+=" _vdr-plugin-statusleds"
PKG_DEPENDS_TARGET+=" _vdr-plugin-cinebars"
PKG_DEPENDS_TARGET+=" _vdr-plugin-eventpub"
PKG_DEPENDS_TARGET+=" _vdr-plugin-irmp"
PKG_DEPENDS_TARGET+=" _vdr-plugin-statusleds2irmp"
PKG_DEPENDS_TARGET+=" _vdr-plugin-irmp4kbd"

PKG_DEPENDS_TARGET+=" _vdr-plugin-neutrinoepg"
PKG_DEPENDS_TARGET+=" _vdr-plugin-actionmenu"
PKG_DEPENDS_TARGET+=" _vdr-plugin-text2skin"
PKG_DEPENDS_TARGET+=" _vdr-skin-pearlhd"
# PKG_DEPENDS_TARGET+=" _vdr-skin-anthra-fst"

# Plugin is currently disabled,
# because the server counterpart is not yet released
# PKG_DEPENDS_TARGET+=" _vdr-plugin-extepg"

PKG_DEPENDS_TARGET+=" dash2ts"
PKG_DEPENDS_TARGET+=" _preloader"


if [ "${EXTRA_EASYVDR}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _vdr-plugin-easyvdr"
fi

if [ "${EXTRA_DYNAMITE}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _vdr-plugin-dynamite"
fi

if [ "${EXTRA_PERMASHIFT}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _vdr-plugin-permashift"
fi

# DirectFB2
if [ "${EXTRA_DIRECTFB2}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _DirectFB-LiTE"
	#PKG_DEPENDS_TARGET+=" _DirectFB2-media"
fi

# DirectFB2 Samples
if [ "${EXTRA_DIRECTFB2SAMPLES}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _DirectFB-examples"
	PKG_DEPENDS_TARGET+=" _DirectFB2-term"
	PKG_DEPENDS_TARGET+=" _DirectFB-LiTE-examples"
	#PKG_DEPENDS_TARGET+=" _DirectFB2-media-samples"
fi

if [ "${EXTRA_CHANNELLOGOS}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _MP_Logos"
fi

if [ "${EXTRA_REMOTETRANSCODE}" = "y" ]; then
	PKG_DEPENDS_TARGET+=" _remotetranscode"
fi

post_install() {
  if [ "${PROJECT} = "Amlogic-ce" ] || [ "${PROJECT} = "Amlogic" ]; then
     # Fix some links
     cd ${INSTALL}/usr/lib/

     if [ -f libEGL.so.1.1.0 ]; then
        rm libEGL.so.1.1.0
        ln -s /usr/lib/libMali.so libEGL.so.1.1.0
     fi

     if [ -f libGLESv2.so.2.1.0 ]; then
        rm libGLESv2.so.2.1.0
        ln -s /usr/lib/libMali.so libGLESv2.so.2.1.0
     fi

     if [ -f libGLESv1_CM.so.1.2.0 ]; then
        rm libGLESv1_CM.so.1.2.0
        ln -s /usr/lib/libMali.so libGLESv1_CM.so.1.2.0
     fi
  fi
}
