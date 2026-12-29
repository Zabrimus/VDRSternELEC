#!/bin/sh

PROGNAME=$0

PREFIX="/usr/local"
CONF_DIR="${PREFIX}/config"
BIN_DIR="${PREFIX}/bin"
# downloads, deleted and created again by each install_* function
TMP_DIR="/storage/.cache/install.tmp"

usage() {
  cat << EOF >&2
Usage: $PROGNAME [-i] [-C] [-b kodi|vdr] [-T] [-w] [-v] [-c (url)] [-R (url)] [-p (url)] [-l (url)] [-a (url|file)] [-j] [-P (url|file)] [-L joyn|prime]

-i       : Extracts the default configuration into directory /storage/.config/vdropt-sample and copy the sample folder to /storage/.config/vdropt if it does not exists.
-C       : Use with care! All configuration entries of vdropt will be copied to vdropt-sample. And then all entries of vdropt-sample will be copied to vdropt.
-b kodi  : Kodi will be started after booting
-b vdr   : VDR will be started after booting
-T       : install all necessary files and samples for triggerhappy (A lightweight hotkey daemon)
-w       : install/update web components (remotetranscode, cefbrowser)
-v       : install vtuner-ng (change /storage/.config/start_vtuner.sh accordingly, otherwise it will not start)
-c (url) : install/update cefbrowser binary (located at url or in /storage/.update/addon-cefbrowser.zip)
-R (url) : install/update CEF runtime for cefbrowser (located at url or in /storage/.update/addon-cefruntime.zip)
-p (url) : install/update private configs (located at url or in /storage/.update/ve-private-conf.zip)
-l (url) : install/update channel logos (located at url or in /storage/.update/channellogos.tar.gz)
-a (url|file) : install/update and enable a Kodi addon (zip located at url or file, or all zips in /storage/.update/kodi-addons). Kodi is started if necessary, VDR is interrupted meanwhile.
-j       : install the Kodi repository of Kodinerds, the Joyn addon and Widevine (plays Joyn for some seconds). Kodi is started if necessary, VDR is interrupted meanwhile.
-P (url|file) : install the Kodi repository of Sandmann79, the addon Amazon VOD (Prime Video) and Widevine. With url or file this version of the addon is installed afterwards, e.g. a beta. Kodi is started if necessary, VDR is interrupted meanwhile.
-L joyn  : sign in to the Joyn addon, asks for email and password. Kodi is started if necessary, VDR is interrupted meanwhile.
-L prime : sign in to the addon Amazon VOD (beta) with a browser, e.g. of a smartphone. Kodi is started if necessary, VDR is interrupted meanwhile.
EOF
  exit 1
}

install() {
  # delete old sample configuration if it exists and extract the new one
  rm -Rf /storage/.config/vdropt-sample

  cd /
  for i in `ls ${CONF_DIR}/*-sample-config.zip`; do
     unzip -o $i
  done

  # copy samples to final directory
  if [ ! -d /storage/.config/vdropt ]; then
    cp -a /storage/.config/vdropt-sample /storage/.config/vdropt
  fi

  for i in `ls /usr/local/system.d/*`; do
     FILENAME=$(basename $i)
     if [ ! -e /storage/.config/system.d/${FILENAME} ]; then
        cp -a /usr/local/system.d/${FILENAME} /storage/.config/system.d/${FILENAME}
     fi
  done

  systemctl daemon-reload

  # disable some services. This is important and shall not be changed!
  # use a whitelist
  systemctl disable switch_kodi_vdr.service
  systemctl disable vdropt.service
  systemctl disable vdropt.target

  # enable some services
  systemctl enable switch_kodi_vdr.path
  systemctl start switch_kodi_vdr.path

  systemctl enable VDRCoreELEC.service
  systemctl start VDRCoreELEC.service

  # copy sysctl.d files
  for i in `ls /usr/local/sysctl.d/*`; do
     FILENAME=$(basename $i)
     if [ ! -e /storage/.config/sysctl.d/${FILENAME} ]; then
        cp -a /usr/local/sysctl.d/${FILENAME} /storage/.config/sysctl.d/${FILENAME}
     fi
  done

  if [ -f /storage/.config/autostart.sh ]; then
      sed -i -e 's#/storage/.opt/vdr/bin/autostart.sh##' /storage/.config/autostart.sh
  fi

  # copy default skin and add VDR menu entry in the power menu
  if [ ! -d  /storage/.kodi/addons/skin.estuary ]; then
      cp -a /usr/share/kodi/addons/skin.estuary /storage/.kodi/addons
      cp ${CONF_DIR}/DialogButtonMenu.xml /storage/.kodi/addons/skin.estuary/xml
  else
      echo "Skin already exists. Modification of DialogButtonMenu.xml will not be copied."
      echo "Please add VDR entry manually. Sample: ${CONF_DIR}/DialogButtonMenu.xml"
  fi
}

install_triggerhappy() {
  # create all directories if they currently not exists
  mkdir -p /storage/.config/system.d
  mkdir -p /storage/.config/udev.rules.d
  mkdir -p /storage/.config/triggers.d

  # copy files
  cp /usr/local/config/triggerhappy/system.d/* /storage/.config/system.d
  cp /usr/local/config/triggerhappy/udev.rules.d/* /storage/.config/udev.rules.d
  cp /usr/local/config/triggerhappy/triggers.d/* /storage/.config/triggers.d

  systemctl daemon-reload

  systemctl enable triggerhappy.socket
  systemctl enable triggerhappy.service

  systemctl start triggerhappy.socket
  systemctl start triggerhappy.service
}

# Install the systemd unit $1 into /storage/.config/system.d. A different
# existing unit is saved as <unit>.bak before. Own changes belong into a
# drop-in /storage/.config/system.d/<unit>.d/*.conf, which is never touched.
install_unit() {
  dest="/storage/.config/system.d/$(basename "$1")"

  mkdir -p /storage/.config/system.d
  if [ -f "$dest" ] && ! cmp -s "$1" "$dest"; then
    cp -a "$dest" "$dest.bak"
    echo "$dest has been updated, the previous version is saved as $dest.bak"
    echo "   Own changes are kept on updates in $dest.d/override.conf"
  fi
  cp "$1" "$dest"
}

# Update user_agent.ini, some applications check the user agent (e.g. Joyn wants a TV
# of 2020 or newer). Own changes are kept: only a file which is still one of the
# delivered versions is replaced. user_agent.ini.dist is the last delivered version.
update_user_agent() {
  new="/storage/browser/addon.cefbrowser/data/database/user_agent.ini"
  cur="/storage/browser/database/user_agent.ini"

  # without the directory install_web copies all files
  if [ ! -f "$new" ] || [ ! -d /storage/browser/database ]; then
    return 0
  fi

  if [ -f "$cur" ] && ! cmp -s "$new" "$cur"; then
    # the versions delivered before user_agent.ini.dist existed
    case "$(md5sum < "$cur" | cut -d ' ' -f 1)" in
      77042531937526677282d99eb53fb7c7|407a219155e205df8cfdb8b2b2995259|07944d381e605288b76a6a1483844178)
        unchanged=1;;
      *)
        unchanged=0
        cmp -s "$cur" "$cur.dist" && unchanged=1;;
    esac

    if [ "$unchanged" = "0" ]; then
      echo "$cur has own changes and is not updated."
      echo "   Please compare it with $new"
      return 0
    fi

    cp -a "$cur" "$cur.bak"
    echo "$cur has been updated, the previous version is saved as $cur.bak"
  fi

  cp "$new" "$cur"
  cp "$new" "$cur.dist"
}

install_web() {
  if [ ! -f "/storage/browser/addon.cefbrowser/bin/cefbrowser" ]; then
    echo "cefbrowser is missing, install cefbrowser first!"
    echo "   -> install.sh -c [url]"
    exit 1
  fi

  check_cefruntime || exit 1

  # copy data directory
  if [ ! -d /storage/browser/database ]; then
      mkdir -p /storage/browser/database
      cp -a /storage/browser/addon.cefbrowser/data/database /storage/browser

      # copy possibly existing database files
      if [ -d /storage/cefbrowser/data/database ]; then
         cp -a /storage/cefbrowser/data/database/* /storage/browser/database
      fi
  fi
  update_user_agent

  # install system.d units
  install_unit /storage/browser/addon.cefbrowser/system.d/cefbrowser.service
  install_unit /usr/local/system.d/remotetranscode.service

  systemctl daemon-reload
  systemctl enable cefbrowser.service
  systemctl enable remotetranscode.service
}

install_vtuner() {
  if [ ! -f /storage/.config/start_vtuner.sh ]; then
      cp -a /usr/local/bin/sample_start_vtuner.sh /storage/.config/start_vtuner.sh
  fi

  if [ ! -f /storage/.config/stop_vtuner.sh ]; then
      cp -a /usr/local/bin/stop_vtuner.sh /storage/.config/stop_vtuner.sh
  fi

  # -i copies the unit already, so enable it in any case
  if [ ! -f /storage/.config/system.d/vtuner-ng.service ]; then
      cp -a /usr/local/system.d/vtuner-ng.service /storage/.config/system.d/vtuner-ng.service
  fi

  systemctl daemon-reload
  systemctl enable vtuner-ng.service

  echo "Info:"
  echo "  Please check and adapt the script /storage/.config/start_vtuner.sh accordingly."
  echo "  Otherwise vtuner-ng will not work as expected."
}

# cefbrowser needs the CEF runtime of the version it has been built with.
# The link addon.cefbrowser/cef points to it, the service uses only the link.
check_cefruntime() {
  if [ ! -f /storage/browser/addon.cefbrowser/etc/cef-version ]; then
    # no cefbrowser yet, or an older one with included runtime
    return 0
  fi

  CEF_VERSION="$(cat /storage/browser/addon.cefbrowser/etc/cef-version)"
  ln -sfn "../addon.cefruntime/${CEF_VERSION}" /storage/browser/addon.cefbrowser/cef

  if [ ! -f "/storage/browser/addon.cefruntime/${CEF_VERSION}/lib/libcef.so" ]; then
    echo "CEF runtime ${CEF_VERSION} is missing, install it first!"
    echo "   -> install.sh -R [url]"
    return 1
  fi

  return 0
}

# Stop a running cefbrowser, its files can't be replaced while it is used.
stop_cefbrowser() {
  # activating: systemd tries to start it again and again, e.g. without runtime
  case "$(systemctl is-active cefbrowser.service)" in
    active|activating)
      echo "Stop cefbrowser"
      systemctl stop cefbrowser.service
      CEFBROWSER_STOPPED=1;;
  esac
}

# Start cefbrowser again, if it has been stopped by stop_cefbrowser. Without the matching
# runtime it stays stopped until install_cefruntime.
start_cefbrowser() {
  check_cefruntime || return 1

  if [ -n "${CEFBROWSER_STOPPED}" ]; then
    echo "Start cefbrowser"
    systemctl start cefbrowser.service
    CEFBROWSER_STOPPED=""
  fi
}

install_cefruntime() {
  rm -Rf "${TMP_DIR}"
  mkdir -p "${TMP_DIR}"
  mkdir -p /storage/browser
  cd "${TMP_DIR}"

  # Get zip file
  # 1. try downloading
  if [ -n "$1" ]; then
    echo "Download cefruntime from $1"
    if wget -q "$1" -O addon-cefruntime.zip; then
      sync
      echo "$1 saved to ${TMP_DIR}"
    else
      echo "Error downloading $1"
      exit 1
    fi
  # 2. read from /storage/.update/addon-cefruntime.zip
  elif [ -e "/storage/.update/addon-cefruntime.zip" ]; then
    echo "Move /storage/.update/addon-cefruntime.zip"
    mv "/storage/.update/addon-cefruntime.zip" "${TMP_DIR}/addon-cefruntime.zip"
  else
    echo "No addon-cefruntime file found, exiting"
    exit 1
  fi

  # unzip addon-cefruntime.zip, each CEF version has its own directory
  cd /storage/browser
  echo "Unzip addon-cefruntime.zip"
  unzip -o "${TMP_DIR}/addon-cefruntime.zip"

  start_cefbrowser
}

install_cefbrowser() {
  rm -Rf "${TMP_DIR}"
  mkdir -p "${TMP_DIR}"
  mkdir -p /storage/browser
  cd "${TMP_DIR}"

  # Get zip file
  # 1. try downloading
  if [ -n "$1" ]; then
    echo "Download cefbrowser from $1"
    if wget -q "$1" -O addon-cefbrowser.zip; then
      sync
      echo "$1 saved to ${TMP_DIR}"
    else
      echo "Error downloading $1"
      exit 1
    fi
  # 2. read from /storage/.update/addon-cefbrowser.zip
  elif [ -e "/storage/.update/addon-cefbrowser.zip" ]; then
    echo "Move /storage/.update/addon-cefbrowser.zip"
    mv "/storage/.update/addon-cefbrowser.zip" "${TMP_DIR}/addon-cefbrowser.zip"
  else
    echo "No addon-cefbrowser file found, exiting"
    exit 1
  fi

  # unzip addon-cefbrowser.zip
  if [ -e "${TMP_DIR}/addon-cefbrowser.zip" ]; then
    stop_cefbrowser
    cd /storage/browser
    echo "Unzip addon-cefbrowser.zip"
    unzip -o "${TMP_DIR}/addon-cefbrowser.zip"
  else
    echo "No addon-cefbrowser zip found, exiting"
    exit 1
  fi

  # the old runtime inside the addon is not used anymore
  if [ -f /storage/browser/addon.cefbrowser/etc/cef-version ]; then
    rm -Rf /storage/browser/addon.cefbrowser/lib
  fi

  update_user_agent

  # keep an installed service up to date with the new cefbrowser
  if [ -f /storage/.config/system.d/cefbrowser.service ]; then
    install_unit /storage/browser/addon.cefbrowser/system.d/cefbrowser.service
    systemctl daemon-reload
  fi

  start_cefbrowser
}

install_channellogos() {
  rm -Rf "${TMP_DIR}"
  mkdir -p "${TMP_DIR}"
  cd "${TMP_DIR}"

  # Get zip file
  # 1. try downloading
  if [ -n "$1" ]; then
    echo "Download channellogos from $1"
    if wget -q "$1" -O channellogos.tar.gz; then
      sync
      echo "$1 saved to ${TMP_DIR}"
    else
      echo "Error downloading $1"
      exit 1
    fi
  # 2. read from /storage/.update/channellogos.tar.gz
  elif [ -e "/storage/.update/channellogos.tar.gz" ]; then
    echo "Move /storage/.update/channellogos.tar.gz"
    mv "/storage/.update/channellogos.tar.gz" "${TMP_DIR}/channellogos.tar.gz"
  else
    echo "No channellogos file found, exiting"
    exit 1
  fi

  # unzip channellogos.tar.gz
  if [ -e "${TMP_DIR}/channellogos.tar.gz" ]; then
    cd /storage
    echo "Unzip channellogos.tar.gz"
    tar -xf "${TMP_DIR}/channellogos.tar.gz"
  else
    echo "No channellogos tar.gz found, exiting"
    exit 1
  fi
}

install_private() {
  rm -Rf "${TMP_DIR}"
  mkdir -p "${TMP_DIR}"
  cd "${TMP_DIR}"

  # Get zip file
  # 1. try downloading
  if [ -n "$1" ]; then
    echo "Download private confs from $1"
    if wget -q "$1" -O ve-private-conf.zip; then
      sync
      echo "$1 saved to ${TMP_DIR}"
    else
      echo "Error downloading $1"
      exit 1
    fi
  # 2. read from /storage/.update/ve-private-conf.zip
  elif [ -e "/storage/.update/ve-private-conf.zip" ]; then
    echo "Move /storage/.update/ve-private-conf.zip"
    mv "/storage/.update/ve-private-conf.zip" "${TMP_DIR}/ve-private-conf.zip"
  else
    echo "No private conf file found, exiting"
    exit 1
  fi

  # unzip ve-private-conf.zip
  if [ -e "${TMP_DIR}/ve-private-conf.zip" ]; then
    cd /
    echo "Unzip ve-private-conf.zip"
    unzip -o "${TMP_DIR}/ve-private-conf.zip"
  else
    echo "No private conf zip found, exiting"
    exit 1
  fi
}

# Helper for install_kodi_addons, install_joyn, install_prime and login, talks to the JSON-RPC interface of the running Kodi.
#   ping                 : check that Kodi can be reached and its user interface is ready
#   info DIR             : print "id version" of the unpacked addon in DIR
#   missing DIR          : print the required addons of the addon in DIR, which are not installed
#   disable ID           : disable the addon, if it is installed and enabled
#   scan                 : let Kodi search for new addons in its directory
#   activate ID VERSION  : wait until Kodi knows this version of the addon and enable it
#   install ID           : install the addon and its dependencies from the repositories known by Kodi
#   widevine yes|no      : play a live channel of Joyn until Widevine is installed. With "yes" the
#                          questions of the Widevine installer are answered with yes.
#   cdm yes|no           : the same with the installer of Widevine alone, without a video
#   login joyn|prime     : fill the dialogs of the addon to sign in
kodi_addon() {
  python3 - "$@" << 'EOF'
import getpass, json, os, re, socket, struct, sys, time
import xml.etree.ElementTree as ET

def rpc(method, **params):
    # Kodi sends notifications on the same connection, wait for the answer with our id
    with socket.create_connection(("127.0.0.1", 9090), timeout=60) as s:
        s.sendall(json.dumps({"jsonrpc": "2.0", "id": 1, "method": method, "params": params}).encode())
        data = b""
        while True:
            chunk = s.recv(65536)
            if not chunk:
                raise OSError("connection closed by Kodi")
            data += chunk
            text = data.decode("utf-8", "ignore").lstrip()
            while text:
                try:
                    msg, end = json.JSONDecoder().raw_decode(text)
                except ValueError:
                    break
                if msg.get("id") == 1:
                    return msg
                text = text[end:].lstrip()

def details(addon):
    answer = rpc("Addons.GetAddonDetails", addonid=addon, properties=["version", "enabled"])
    return answer.get("result", {}).get("addon")

def enable(addon, enabled):
    return rpc("Addons.SetAddonEnabled", addonid=addon, enabled=enabled).get("result") == "OK"

def enabled(addon):
    addon = details(addon)
    return bool(addon and addon["enabled"])

def builtin(action):
    # The same as kodi-send, which can't be used on all systems: its Python module may be missing.
    # Packets of the EventServer: HELO, ACTION (1: built-in function) and BYE
    uid = int(time.time())
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.connect(("127.0.0.1", 9777))
        for kind, data in ((1, b"install.sh\0\0" + bytes(10)), (10, b"\1" + action.encode() + b"\0"), (2, b"")):
            s.send(b"XBMC\2\0" + struct.pack(">HIIHI", kind, 1, 1, len(data), uid) + bytes(10) + data)
            time.sleep(0.1)

YESNO, OK, PROGRESS = 10100, 12002, 10101

def plain(text):
    # without formatting like [B], [CR] and [COLOR red]
    return " ".join(re.sub(r"\[/?[A-Z]+( \w+)?\]", " ", text).split())

def dialog():
    """Return id and text of the current window, the text is only set for a yes/no or ok dialog"""
    window = rpc("GUI.GetProperties", properties=["currentwindow"])["result"]["currentwindow"]["id"]
    if window not in (YESNO, OK):
        return window, ""
    labels = ["Control.GetLabel(1)", "Control.GetLabel(9)"]
    answer = rpc("XBMC.GetInfoLabels", labels=labels)["result"]
    return window, plain(": ".join(answer.get(i, "") for i in labels))

def answer(expected, seen):
    """Answer a yes/no dialog with yes, if its text contains expected. Show all others once."""
    window, text = dialog()
    if window == YESNO and expected and expected in text:
        builtin("SendClick(%d,11)" % YESNO)
    elif text and text not in seen:
        seen.add(text)
        print("Kodi shows: " + text[:300])
        if window == YESNO:
            print("   Please answer this question in Kodi")
        sys.stdout.flush()
    return window, text

def install(addon):
    if not details(addon):
        # a new repository has to be read first
        builtin("UpdateAddonRepos")
        name = None
        for _ in range(60):
            found = rpc("Addons.GetAddons", installed=False, properties=["name"]).get("result", {})
            name = next((i["name"] for i in found.get("addons") or [] if i["addonid"] == addon), None)
            if name:
                break
            time.sleep(2)
        else:
            print(addon + " not found in the repositories")
            return False

        # Kodi asks always, even if it is called by a script
        builtin("InstallAddon(%s)" % addon)
        seen = set()
        end = time.monotonic() + 600
        while not details(addon):
            if time.monotonic() > end:
                print(addon + " can't be installed, see the log of Kodi")
                return False
            answer(name, seen)
            time.sleep(1)

    return enabled(addon) or (enable(addon, True) and enabled(addon))

CDM = "/storage/.kodi/cdm/libwidevinecdm.so"
JOYN = "plugin://plugin.video.joyn/"

def needed():
    # otherwise the addon only shows a message, that they are disabled
    for i in ("inputstream.adaptive", "script.module.inputstreamhelper"):
        if not enabled(i) and not enable(i, True):
            print(i + " is missing")
            return False
    return True

def cdm(accept):
    if not needed():
        return False

    builtin("RunScript(script.module.inputstreamhelper,widevine_install)")

    # The installer has no result. It has ended, if it doesn't show a question or its progress anymore.
    seen = set()
    end = time.monotonic() + 3600
    active = time.monotonic()
    while time.monotonic() < end:
        window, _ = answer("Widevine" if accept else "", seen)
        if window == OK:
            # each error is shown in such a dialog
            return False
        if window in (YESNO, PROGRESS):
            active = time.monotonic()
        elif time.monotonic() - active > (5 if os.path.isfile(CDM) else 60):
            break
        time.sleep(1)

    if not os.path.isfile(CDM):
        return False
    print("Widevine has been installed")
    return True

def widevine(accept):
    if not needed():
        return False

    if rpc("Player.GetActivePlayers")["result"]:
        print("Kodi is playing, stop it first")
        return False

    # the first call loads the configuration of Joyn, this could fail
    for _ in range(3):
        files = rpc("Files.GetDirectory", directory=JOYN + "?mode=channels&stream_type=LIVE",
                    media="video").get("result", {}).get("files")
        if files:
            break
        time.sleep(5)
    else:
        print("No live channel of Joyn found, it is only available in Germany, Austria and Switzerland")
        return False

    print("Play " + plain(files[0]["label"]))
    sys.stdout.flush()
    rpc("Player.Open", item={"file": files[0]["file"]})

    # without a build for this CPU a complete image of Chrome OS has to be downloaded
    seen = set()
    end = time.monotonic() + 3600
    installed = False
    while time.monotonic() < end:
        window, _ = answer("Widevine" if accept else "", seen)
        if window == OK:
            # each error is shown in such a dialog
            return False
        if not installed and os.path.isfile(CDM):
            installed = True
            print("Widevine has been installed")
            sys.stdout.flush()
            end = time.monotonic() + 120
        for player in rpc("Player.GetActivePlayers")["result"]:
            pos = rpc("Player.GetProperties", playerid=player["playerid"], properties=["speed", "time"])
            if installed and pos.get("result", {}).get("speed"):
                time.sleep(10)
                still = rpc("Player.GetActivePlayers")["result"]
                rpc("Player.Stop", playerid=player["playerid"])
                if still:
                    print("Joyn has been played successfully")
                    return True
        time.sleep(1)

    print("Joyn can't be played, see the log of Kodi")
    return False

KEYBOARD, SELECT, ADDON = 10103, 12000, 13000

def is_open(window):
    # a dialog of an addon, the own windows of the addons start with ADDON
    return window in (KEYBOARD, SELECT, YESNO, OK, PROGRESS) or ADDON <= window < ADDON + 100

def wait(condition, seconds):
    """Return the first true result of condition or None"""
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        result = condition()
        if result:
            return result
        time.sleep(0.5)

def wait_window(windows, seconds):
    return wait(lambda: next((w for w in [dialog()[0]] if w in windows), None), seconds)

def close(window):
    if window == OK:
        builtin("SendClick(%d,11)" % OK)
    elif window == YESNO:
        builtin("SendClick(%d,10)" % YESNO)
    else:
        rpc("Input.Back")

def close_all():
    # closing a dialog may open the next one, e.g. "continue without an account?"
    for _ in range(5):
        window = wait(lambda: next((w for w in [dialog()[0]] if is_open(w)), None), 3)
        if not window:
            break
        close(window)
        time.sleep(1)

def ask(prompt, function, valid, hint):
    while True:
        text = function(prompt)
        if valid(text):
            return text
        print(hint)

def ask_text(prompt):
    # stdin is this program
    with open("/dev/tty") as tty:
        print(prompt, end="", flush=True)
        line = tty.readline()
    if not line:
        raise EOFError
    return line.strip()

def login_joyn():
    builtin("RunPlugin(%s?mode=login)" % JOYN)
    window = wait_window((KEYBOARD, OK), 60)
    if window == OK:
        print("Already signed in: " + dialog()[1])
        return True
    if not window:
        print("The addon doesn't ask for the account, see Kodi")
        return False

    def heading():
        return rpc("XBMC.GetInfoLabels", labels=["Control.GetLabel(311)"])["result"]["Control.GetLabel(311)"]

    # The addon asks again and again, if it doesn't accept the input: the same checks
    email = ask("Email address of the Joyn account: ", ask_text,
                lambda t: re.fullmatch(r"[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9.-]+", t), "This is not an email address")
    password = ask("Password (not shown): ", getpass.getpass,
                   lambda t: len(t) >= 6, "The password has at least 6 characters")

    # Send it only to the question it belongs to
    first = heading()
    if dialog()[0] != KEYBOARD:
        print("The dialog in Kodi has been closed")
        return False
    rpc("Input.SendText", text=email, done=True)
    if not wait(lambda: dialog()[0] == KEYBOARD and heading() not in ("", first), 20):
        print("The addon doesn't ask for the password")
        return False
    rpc("Input.SendText", text=password, done=True)

    print("Sign in ...", flush=True)
    window = wait_window((OK, YESNO), 120)
    if window:
        print("Kodi shows: " + dialog()[1])
    else:
        print("The addon doesn't answer, see the log of Kodi")
    return window == OK

AMAZON = "/storage/.kodi/userdata/addon_data/plugin.video.amazon-test/config/accounts.lst"

def login_prime():
    if not os.path.isfile("/storage/.kodi/addons/plugin.video.amazon-test/resources/lib/qrcode.py"):
        print("This version of the addon can't sign in with a browser. Install the beta version, see README,")
        print("or start Amazon VOD in Kodi and sign in there.")
        return False

    def accounts():
        try:
            with open(AMAZON) as f:
                return f.read().strip()
        except FileNotFoundError:
            return ""

    before = accounts()
    if before not in ("", "[]"):
        print("Already signed in. Use the settings of Amazon VOD in Kodi to sign out.")
        return True

    def url():
        # the numbers of the controls are not fixed
        labels = ["Control.GetLabel(%d)" % i for i in range(3000, 3030)]
        text = " ".join(rpc("XBMC.GetInfoLabels", labels=labels)["result"].values())
        found = re.search(r"http://[^\s\[\]]+", text)
        return found and found.group()

    builtin("RunPlugin(plugin://plugin.video.amazon-test/?mode=LogIn)")
    window = wait_window((SELECT, OK), 60)
    if window == SELECT:
        # the first entry: QR code / web browser
        rpc("Input.Select")
        address = wait(url, 30)
    if window != SELECT or not address:
        print("The addon doesn't show the QR code. " + dialog()[1])
        return False

    print()
    print("Open this address in a browser in the same network, e.g. of a smartphone or a PC:")
    print("   " + address)
    print("or scan the QR code on the TV. Sign in there and follow the instructions of the page.")
    print("Waiting for at most 15 minutes, Ctrl-C cancels it ...", flush=True)

    # The addon has ended, if nothing is shown anymore. It needs some time to register the device.
    end = time.monotonic() + 900
    active = time.monotonic()
    while time.monotonic() < end and time.monotonic() - active < 45:
        window, text = dialog()
        if window == OK:
            print("Kodi shows: " + text)
            close(OK)
            # the account is saved afterwards
            if wait(lambda: accounts() not in ("", "[]", before), 10):
                return True
            # an error, but after a wrong code the addon asks for it again
            if not is_open(dialog()[0]):
                return False
            active = time.monotonic()
        elif is_open(window):
            active = time.monotonic()
        elif accounts() not in ("", "[]", before):
            return True
        time.sleep(1)
    return False

def login(name):
    addon = {"joyn": "plugin.video.joyn", "prime": "plugin.video.amazon-test"}[name]
    if not enabled(addon):
        print("The addon is not installed, use install.sh %s first" % {"joyn": "-j", "prime": "-P"}[name])
        return False
    if rpc("Player.GetActivePlayers")["result"]:
        print("Kodi is playing, stop it first")
        return False
    # an open dialog would get the input
    if is_open(dialog()[0]):
        print("A dialog is open in Kodi, close it first")
        return False

    try:
        return {"joyn": login_joyn, "prime": login_prime}[name]()
    except (KeyboardInterrupt, EOFError):
        print("\nCancelled")
        return False
    finally:
        close_all()

def main(cmd, *args):
    if cmd == "ping":
        # not before the user interface is there, 0: no window
        return dialog()[0] != 0

    if cmd == "info":
        root = ET.parse(os.path.join(args[0], "addon.xml")).getroot()
        addon, version = root.get("id", ""), root.get("version", "")
        # the id is used as directory name
        if root.tag != "addon" or not re.fullmatch(r"[A-Za-z0-9_-][A-Za-z0-9._+-]*", addon) \
           or not re.fullmatch(r"\S+", version):
            return False
        print(addon, version)
        return True

    if cmd == "missing":
        for i in ET.parse(os.path.join(args[0], "addon.xml")).getroot().iterfind("requires/import"):
            dep = i.get("addon", "")
            if i.get("optional") != "true" and not any(
                    os.path.isdir(os.path.join(d, dep))
                    for d in ("/storage/.kodi/addons", "/usr/share/kodi/addons", "/usr/lib/kodi/addons")):
                print(dep)
        return True

    if cmd == "disable":
        addon = details(args[0])
        return not addon or not addon["enabled"] or enable(args[0], False)

    if cmd == "scan":
        builtin("UpdateLocalAddons")
        return True

    if cmd == "activate":
        for _ in range(30):
            addon = details(args[0])
            if addon and addon["version"] == args[1]:
                # Kodi answers OK even if the addon is incompatible, so check the result
                return enable(args[0], True) and details(args[0])["enabled"]
            time.sleep(1)

    if cmd == "install":
        return install(args[0])

    if cmd == "cdm":
        return cdm(args[0] == "yes")

    if cmd == "widevine":
        return widevine(args[0] == "yes")

    if cmd == "login":
        return login(args[0])
    return False

try:
    sys.exit(0 if main(*sys.argv[1:]) else 1)
except (OSError, KeyError, ET.ParseError) as e:
    print(e, file=sys.stderr)
    sys.exit(1)
EOF
}

# Start Kodi, if it is not running. A running VDR is stopped, or only detached if
# SWITCH_VDR_SCRIPT is set, and gets the device back at the end of this script.
start_kodi() {
  if [ -n "${KODI_READY}" ] || kodi_addon ping 2>/dev/null; then
    KODI_READY=1
    return 0
  fi

  if ! pgrep "kodi.bin" > /dev/null; then
    if pgrep -x "vdr" > /dev/null; then
      SWITCH_VDR_SCRIPT="$([ -f /storage/.profile ] && . /storage/.profile > /dev/null 2>&1; echo "${SWITCH_VDR_SCRIPT}")"

      # also if the script is interrupted or fails
      trap restore_vdr EXIT
      trap 'exit 1' HUP INT TERM

      if [ -n "${SWITCH_VDR_SCRIPT}" ]; then
        echo "Detach VDR"
        eval "${SWITCH_VDR_SCRIPT} detach"
      else
        echo "Stop VDR"
        systemctl stop vdropt
      fi
      /usr/local/bin/ClearOSD.sh || true
    fi

    echo "Start Kodi"
    # masked, if VDR is started after booting
    systemctl unmask kodi
    if ! systemctl start kodi; then
      echo "Kodi can't be started"
      exit 1
    fi
  fi

  # the first start needs more time
  tries=0
  while ! kodi_addon ping 2>/dev/null; do
    tries=$((tries + 1))
    if [ "${tries}" -gt 90 ]; then
      echo "Kodi can't be reached. Check that the setting"
      echo "   Services -> Control -> Allow remote control from applications on this system is enabled."
      exit 1
    fi
    sleep 1
  done
  KODI_READY=1
}

# Give the device back to VDR, see start_kodi
restore_vdr() {
  status=$?
  # nothing may interrupt the way back
  trap '' HUP INT TERM
  trap - EXIT

  echo "Stop Kodi and switch back to VDR"
  systemctl stop kodi
  /usr/local/bin/ClearOSD.sh || true
  if [ -n "${SWITCH_VDR_SCRIPT}" ]; then
    eval "${SWITCH_VDR_SCRIPT} attach"
  else
    systemctl start vdropt
  fi
  exit "${status}"
}

# Unpack the addon zip $1 into /storage/.kodi/addons and add its id to ADDON_IDS.
unpack_kodi_addon() {
  # Kodi has to enable the addons, new ones are disabled by default
  start_kodi

  rm -Rf "${TMP_DIR}/unpack" "${TMP_DIR}/old"
  mkdir -p "${TMP_DIR}/unpack"

  echo "Unzip $1"
  if ! unzip -q -o "$1" -d "${TMP_DIR}/unpack"; then
    echo "Error unpacking $1"
    return 1
  fi

  # a Kodi addon zip contains exactly one directory with an addon.xml
  set -- "$1" "${TMP_DIR}"/unpack/*
  if [ "$#" != "2" ] || [ ! -f "$2/addon.xml" ] || ! info="$(kodi_addon info "$2")"; then
    echo "$1 is not a valid Kodi addon"
    return 1
  fi
  id="${info%% *}"
  dest="/storage/.kodi/addons/${id}"

  # stops the service of an already installed version
  if ! kodi_addon disable "${id}"; then
    echo "${id} is in use and can't be updated"
    return 1
  fi

  # Kodi does the same, if it installs an addon
  if [ -d "$2/bin" ]; then
    chmod -R a+x "$2/bin"
  fi

  mkdir -p /storage/.kodi/addons
  if [ -d "${dest}" ]; then
    mv "${dest}" "${TMP_DIR}/old"
  fi
  if ! mv "$2" "${dest}"; then
    echo "Error installing ${id}"
    rm -Rf "${dest}"
    if [ -d "${TMP_DIR}/old" ]; then
      mv "${TMP_DIR}/old" "${dest}"
      kodi_addon activate "${id}" "$(kodi_addon info "${dest}" | cut -d ' ' -f 2)"
    fi
    return 1
  fi

  ADDON_IDS="${ADDON_IDS} ${id}"
}

install_kodi_addons() {
  rm -Rf "${TMP_DIR}"
  mkdir -p "${TMP_DIR}"

  ADDON_IDS=""
  addon_error=0

  case "$1" in
    "")
      # all zip files in /storage/.update/kodi-addons
      found=0
      for zip in /storage/.update/kodi-addons/*.zip; do
        [ -f "$zip" ] || continue
        found=1
        if unpack_kodi_addon "$zip"; then
          rm -f "$zip"
        else
          addon_error=1
        fi
      done
      if [ "$found" = "0" ]; then
        echo "No addon found in /storage/.update/kodi-addons, exiting"
        exit 1
      fi
      ;;
    *://*)
      echo "Download addon from $1"
      if ! wget -q "$1" -O "${TMP_DIR}/addon.zip"; then
        echo "Error downloading $1"
        exit 1
      fi
      unpack_kodi_addon "${TMP_DIR}/addon.zip" || addon_error=1
      ;;
    *)
      if [ ! -f "$1" ]; then
        echo "$1 not found, exiting"
        exit 1
      fi
      unpack_kodi_addon "$1" || addon_error=1
      ;;
  esac

  # let Kodi search for new addons and enable them. This is done after all
  # addons are unpacked, because they could depend on each other.
  if [ -n "${ADDON_IDS}" ]; then
    kodi_addon scan
  fi

  for id in ${ADDON_IDS}; do
    dest="/storage/.kodi/addons/${id}"
    version="$(kodi_addon info "${dest}" | cut -d ' ' -f 2)"

    if kodi_addon activate "${id}" "${version}"; then
      echo "${id} ${version} has been installed and enabled"
    else
      echo "${id} ${version} has been copied, but can't be enabled. Maybe it doesn't fit the Kodi version."
      addon_error=1
    fi

    for dep in $(kodi_addon missing "${dest}"); do
      echo "   ${id} needs the addon ${dep}, please install it as well"
      addon_error=1
    done
  done

  rm -Rf "${TMP_DIR}"
  if [ "${addon_error}" != "0" ]; then
    exit 1
  fi
}

# Install and enable the addon repository $1. $2 is the directory, which contains its addons.xml.
install_repository() {
  # Kodi updates the repository itself after the first installation
  if [ -d "/storage/.kodi/addons/$1" ]; then
    if ! kodi_addon install "$1"; then
      echo "$1 can't be enabled"
      exit 1
    fi
  else
    version="$(wget -q -O - "$2/addons.xml" | sed -n "s/.*<addon id=\"$1\".* version=\"\([^\"]*\)\".*/\1/p")"
    if [ -z "$version" ]; then
      echo "Error reading $2/addons.xml"
      exit 1
    fi
    install_kodi_addons "$2/$1/$1-${version}.zip"
  fi
}

# Widevine is proprietary, so its license is not accepted without asking. $1 is the addon, which
# needs it. The answer is stored in ACCEPT_WIDEVINE.
ask_widevine() {
  ACCEPT_WIDEVINE="no"
  if [ ! -f /storage/.kodi/cdm/libwidevinecdm.so ]; then
    echo "$1 needs Widevine, a proprietary software of Google with its own license (EULA)."
    printf "Accept the license and install Widevine without questions in Kodi? Otherwise Kodi shows the license and asks. [y/N] "
    read -r reply
    echo
    case "$reply" in
      [yYjJ]*) ACCEPT_WIDEVINE="yes";;
    esac
  fi
}

# Install the repository of Kodinerds, the addon Joyn and Widevine. Finished steps are skipped.
install_joyn() {
  ask_widevine "Joyn"
  start_kodi
  install_repository repository.kodinerds "https://repo.kodinerds.net/addons"

  echo "Install Joyn"
  if ! kodi_addon install plugin.video.joyn; then
    echo "Joyn can't be installed"
    exit 1
  fi
  echo "Joyn has been installed and enabled"

  if [ -f /storage/.kodi/cdm/libwidevinecdm.so ]; then
    echo "Widevine is already installed"
    return 0
  fi

  echo "Install Widevine, this could take a while"
  if ! kodi_addon widevine "$ACCEPT_WIDEVINE"; then
    echo "Joyn could not be tested. Play a video with Joyn in Kodi, this installs Widevine if it is still missing."
    exit 1
  fi
}

# Install the repository of Sandmann79, the addon Amazon VOD and Widevine. Finished steps are
# skipped. $1 is the url or file of another version of the addon, it is installed afterwards.
install_prime() {
  ask_widevine "Amazon VOD"
  start_kodi

  # the same repository exists with two names
  if [ -d /storage/.kodi/addons/repository.sandmann79-py3.plugins ]; then
    repo="repository.sandmann79-py3.plugins"
  else
    repo="repository.sandmann79.plugins"
  fi
  install_repository "$repo" "https://raw.githubusercontent.com/Sandmann79/xbmc/master/packages"

  # the addon needs inputstream.adaptive, but doesn't require it
  echo "Install Amazon VOD"
  for id in inputstream.adaptive plugin.video.amazon-test; do
    if ! kodi_addon install "$id"; then
      echo "Amazon VOD can't be installed"
      exit 1
    fi
  done
  echo "Amazon VOD has been installed and enabled"

  # the dependencies are there now
  if [ -n "$1" ]; then
    install_kodi_addons "$1"
  fi

  if [ -f /storage/.kodi/cdm/libwidevinecdm.so ]; then
    echo "Widevine is already installed"
  else
    echo "Install Widevine, this could take a while"
    if ! kodi_addon cdm "$ACCEPT_WIDEVINE"; then
      echo "Widevine is not installed. Play a video with Amazon VOD in Kodi, this installs it."
      exit 1
    fi
  fi

  echo "Sign in with your Amazon account in Kodi or with install.sh -L prime, if you haven't done this yet."
}

# Sign in to an addon, $1 is joyn or prime. Email and password are neither parameters nor saved here.
login_addon() {
  case $1 in
    joyn) name="Joyn";;
    prime) name="Amazon VOD";;
    *) usage;;
  esac

  # sh would exit without the parentheses
  if ! ( : < /dev/tty ) 2>/dev/null; then
    echo "A terminal is needed to sign in, e.g. ssh -t"
    exit 1
  fi

  start_kodi
  if ! kodi_addon login "$1"; then
    echo "Not signed in to ${name}"
    exit 1
  fi
  echo "Signed in to ${name}"
}

install_copy() {
  install

  cp -a /storage/.config/vdropt/* /storage/.config/vdropt-sample/
  cp -a /storage/.config/vdropt-sample/* /storage/.config/vdropt/
}


boot() {
  if [ "$1" = "kodi" ]; then
      echo "Boot Kodi"

      if [ -f /storage/.profile ]; then
          sed -i -e "/^START_PRG.*$/d" /storage/.profile
      fi
      echo "START_PRG=kodi" >> /storage/.profile
  elif [ "$1" = "vdr" ]; then
      echo "Boot VDR"

      if [ -f /storage/.profile ]; then
          sed -i -e "/^START_PRG.*$/d" /storage/.profile
      fi
      echo "START_PRG=vdr" >> /storage/.profile

      systemctl daemon-reload
      systemctl enable setup_bl301
  else
      echo "Unknown Boot parameter"
      exit 1
  fi
}

KODI_READY=""
CEFBROWSER_STOPPED=""

if [ "$#" = "0" ]; then
    usage
fi

# Options are handled in the given order. The url of -c, -R, -p, -l, -a and -P is
# optional, an argument starting with "-" is the next option.
while [ "$#" -gt 0 ]; do
  case $1 in
    -i) install;;
    -C) install_copy;;
    -b) shift
        boot "$1";;
    -T) install_triggerhappy;;
    -w) install_web;;
    -v) install_vtuner;;
    -j) install_joyn;;
    -L) shift
        login_addon "$1";;
    -c|-R|-p|-l|-a|-P)
        opt=$1
        url=""
        case $2 in
          ""|-*) ;;
          *) url=$2
             shift;;
        esac
        case $opt in
          -c) install_cefbrowser "$url";;
          -R) install_cefruntime "$url";;
          -p) install_private "$url";;
          -l) install_channellogos "$url";;
          -a) install_kodi_addons "$url";;
          -P) install_prime "$url";;
        esac
        ;;
    *) usage;;
  esac
  shift
done

# create default directories
mkdir -p /storage/.cache/vdr/markad
