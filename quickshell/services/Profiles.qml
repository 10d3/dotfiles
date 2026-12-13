pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Profiles — discovers look/shape profiles under ~/.config/wallust/profiles,
// tracks the active palette/shape cache markers, and runs profile-apply.sh.
Singleton {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/wallust"
    readonly property string profilesDir: configDir + "/profiles"
    readonly property string applyScript: configDir + "/profile-apply.sh"
    readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/wallust"

    property var profiles: []
    property string activeProfile: ""
    property string activeShape: ""
    property string currentWallpaper: ""
    property bool shapeOnly: true
    property string applyingName: ""
    property string lastError: ""

    readonly property string _scanScript: [
        "import glob, json, os, sys",
        "root = sys.argv[1]",
        "order = {'halo': 0, 'obsidian': 1, 'mac': 2, 'vesper': 3, 'aurora': 4, 'strata': 5}",
        "subtitles = {",
        "    'halo': 'Golden ratio φ · Matte',",
        "    'obsidian': 'DIN √2 · Sharp matte',",
        "    'mac': '8-pt Squircles · Liquid Glass',",
        "    'vesper': 'Harmonic 3:2 + 5:4 · Matte',",
        "    'aurora': 'Octave 2:1 capsules · Matte',",
        "    'strata': 'Original 4 px baseline · Frosted',",
        "}",
        "out = []",
        "for path in glob.glob(os.path.join(root, '*')):",
        "    if not os.path.isdir(path):",
        "        continue",
        "    name = os.path.basename(path)",
        "    shape_path = os.path.join(path, 'shape.json')",
        "    conf_path = os.path.join(path, 'profile.conf')",
        "    if not os.path.isfile(shape_path):",
        "        continue",
        "    try:",
        "        with open(shape_path, 'r', encoding='utf-8') as f:",
        "            s = json.load(f)",
        "    except Exception:",
        "        continue",
        "    palette = 'image'",
        "    if os.path.isfile(conf_path):",
        "        with open(conf_path, 'r', encoding='utf-8') as f:",
        "            for line in f:",
        "                line = line.strip()",
        "                if line.startswith('PALETTE='):",
        "                    palette = line.split('=', 1)[1].strip().strip('\"').strip(\"'\") or 'image'",
        "                    break",
        "    title = s.get('title') or name.capitalize()",
        "    short_title = title.split(' (', 1)[0]",
        "    qml = s.get('qml', {})",
        "    hyp = s.get('hypr', {})",
        "    r = s.get('radius', {})",
        "    blur = bool(qml.get('blur', True))",
        "    sub = subtitles.get(name) or ((palette if palette != 'image' else 'Wallpaper') + (' · Frosted' if blur else ' · Matte'))",
        "    out.append({",
        "        'name': name,",
        "        'title': title,",
        "        'shortTitle': short_title,",
        "        'subtitle': sub,",
        "        'description': s.get('description') or '',",
        "        'palette': palette,",
        "        'qmlBlur': blur,",
        "        'qmlSurfaceAlpha': float(qml.get('surfaceAlpha', 0.75)),",
        "        'radiusPill': int(r.get('pill', 24)),",
        "        'rounding': int(hyp.get('rounding', 12)),",
        "    })",
        "out.sort(key=lambda item: (order.get(item['name'], 100), item['name']))",
        "print(json.dumps(out))"
    ].join("\n")

    function refresh(): void {
        if (!scanProc.running) {
            scanProc.running = true;
        }
        reloadMarkers();
    }

    function reloadMarkers(): void {
        shapeMarker.reload();
        profileMarker.reload();
        wallpaperMarker.reload();
    }

    function apply(name: string): void {
        if (!name || root.applyingName !== "" || applyProc.running) {
            return;
        }
        root.lastError = "";
        root.applyingName = name;
        const args = [root.applyScript, name];
        if (root.shapeOnly) {
            args.push("--shape-only");
        } else if (root.currentWallpaper !== "") {
            args.push(root.currentWallpaper);
        }
        applyProc.command = args;
        applyProc.running = true;
    }

    FileView {
        id: shapeMarker
        path: root.cacheDir + "/current-shape"
        watchChanges: true
        onFileChanged: shapeReload.restart()
        onTextChanged: root.activeShape = shapeMarker.text().trim()
    }

    Timer {
        id: shapeReload
        interval: 120
        onTriggered: shapeMarker.reload()
    }

    FileView {
        id: profileMarker
        path: root.cacheDir + "/current-profile"
        watchChanges: true
        onFileChanged: profileReload.restart()
        onTextChanged: root.activeProfile = profileMarker.text().trim()
    }

    Timer {
        id: profileReload
        interval: 120
        onTriggered: profileMarker.reload()
    }

    FileView {
        id: wallpaperMarker
        path: root.cacheDir + "/current-wallpaper"
        watchChanges: true
        onFileChanged: wallpaperReload.restart()
        onTextChanged: root.currentWallpaper = wallpaperMarker.text().trim()
    }

    Timer {
        id: wallpaperReload
        interval: 120
        onTriggered: wallpaperMarker.reload()
    }

    Process {
        id: scanProc
        command: ["python3", "-c", root._scanScript, root.profilesDir]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(this.text);
                    if (Array.isArray(parsed)) {
                        root.profiles = parsed;
                    }
                } catch (e) {
                    console.warn("Profiles: failed to parse profile scan:", e);
                }
            }
        }
    }

    Process {
        id: applyProc
        property string errBuf: ""
        stderr: StdioCollector {
            onStreamFinished: applyProc.errBuf = this.text.trim()
        }
        onExited: (exitCode, exitStatus) => {
            const target = root.applyingName;
            root.applyingName = "";
            if (exitCode !== 0) {
                root.lastError = applyProc.errBuf || ("Failed to apply " + target);
            } else {
                root.lastError = "";
            }
            applyProc.errBuf = "";
            root.reloadMarkers();
        }
    }

    Component.onCompleted: root.refresh()
}
