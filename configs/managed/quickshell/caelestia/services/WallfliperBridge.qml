pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string statePath: `${home}/.config/wallfliper/state.json`
    readonly property string thumbIndexPath: `${home}/.cache/wallfliper/thumbnails/index.json`
    readonly property string previewIndexPath: `${home}/.cache/wallfliper/previews/index.json`
    readonly property string firstframeIndexPath: `${home}/.cache/wallfliper/firstframes/index.json`
    readonly property string videoFrameFallback: `${home}/.cache/wallfliper/caelestia-video-frame.png`

    property string currentWallpaperPath: ""
    property string currentWallpaperKind: ""
    property bool wallpaperAvailable: false
    property bool isVideoWallpaper: false
    property string currentPreviewPath: ""
    property string statusMessage: ""

    function basename(p: string): string {
        if (!p)
            return "";
        const parts = p.split("/");
        return parts[parts.length - 1] || p;
    }

    function fileUrl(p: string): string {
        if (!p)
            return "";
        if (p.startsWith("file://"))
            return p;
        return "file://" + p;
    }

    function parseIndex(text: string): var {
        try {
            const obj = JSON.parse(text || "{}");
            return obj && typeof obj === "object" ? obj : ({});
        } catch (e) {
            return ({});
        }
    }

    function findBySrc(indexObj: var, src: string, dir: string, ext: string): string {
        if (!src || !indexObj)
            return "";
        for (const digest in indexObj) {
            try {
                if (indexObj[digest] && indexObj[digest].src === src)
                    return `${dir}/${digest}.${ext}`;
            } catch (e) {
            }
        }
        return "";
    }

    function recomputePreview(): void {
        const path = root.currentWallpaperPath;
        const kind = root.currentWallpaperKind;
        let preview = "";

        if (path && kind === "image") {
            preview = path;
        } else if (path && kind === "video") {
            const previews = parseIndex(previewIndexView.text());
            const firstframes = parseIndex(firstframeIndexView.text());
            const thumbs = parseIndex(thumbIndexView.text());
            preview = findBySrc(previews, path, `${home}/.cache/wallfliper/previews`, "webp")
                || findBySrc(firstframes, path, `${home}/.cache/wallfliper/firstframes`, "png")
                || findBySrc(thumbs, path, `${home}/.cache/wallfliper/thumbnails`, "jpg")
                || root.videoFrameFallback;
        } else if (path) {
            const thumbs = parseIndex(thumbIndexView.text());
            preview = findBySrc(thumbs, path, `${home}/.cache/wallfliper/thumbnails`, "jpg") || path;
        }

        root.currentPreviewPath = preview;
        root.wallpaperAvailable = path !== "";
        root.isVideoWallpaper = kind === "video";

        if (!path)
            root.statusMessage = "No Wallfliper wallpaper state";
        else if (kind === "video" && !preview)
            root.statusMessage = "Video wallpaper (no preview available)";
        else if (kind === "video")
            root.statusMessage = "Video wallpaper";
        else
            root.statusMessage = "";
    }

    function applyState(text: string): void {
        try {
            const obj = JSON.parse((text || "").trim() || "{}");
            const path = (obj && obj.path) ? String(obj.path) : "";
            const kind = (obj && obj.kind) ? String(obj.kind) : "";
            root.currentWallpaperPath = path;
            root.currentWallpaperKind = kind;
        } catch (e) {
            root.currentWallpaperPath = "";
            root.currentWallpaperKind = "";
            root.statusMessage = "Failed to read Wallfliper state";
        }
        recomputePreview();
    }

    function openWallfliper(): void {
        Quickshell.execDetached(["python", `${home}/wallfliper/main.py`]);
    }

    function restoreWallfliper(): void {
        Quickshell.execDetached(["python", `${home}/wallfliper/main.py`, "--restore"]);
    }

    FileView {
        id: stateView
        path: root.statePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.applyState(text())
        onLoadFailed: {
            root.currentWallpaperPath = "";
            root.currentWallpaperKind = "";
            root.statusMessage = "Wallfliper state unavailable";
            root.recomputePreview();
        }
    }

    FileView {
        id: thumbIndexView
        path: root.thumbIndexPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.recomputePreview()
        onLoadFailed: root.recomputePreview()
    }

    FileView {
        id: previewIndexView
        path: root.previewIndexPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.recomputePreview()
        onLoadFailed: root.recomputePreview()
    }

    FileView {
        id: firstframeIndexView
        path: root.firstframeIndexPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.recomputePreview()
        onLoadFailed: root.recomputePreview()
    }
}
