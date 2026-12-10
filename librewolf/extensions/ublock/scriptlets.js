/// youtube-vim-controls.js
(function () {
    "use strict";
    if (window.top !== window.self) return;
    const SEARCH = 'input#search, input[name="search_query"]';
    const EDITABLE = 'input, textarea, select, [role="textbox"]';
    function consume(event) {
        event.preventDefault();
        event.stopImmediatePropagation();
    }
    function dispatchKey(target, key, code, keyCode) {
        target.dispatchEvent(new KeyboardEvent("keydown", {
            key,
            code,
            keyCode,
            which: keyCode,
            bubbles: true,
            cancelable: true
        }));
    }
    window.addEventListener("keydown", event => {
        if (!event.isTrusted || event.isComposing ||
            event.shiftKey || event.metaKey) return;
        const target = event.composedPath()[0];
        if (!(target instanceof Element)) return;
        const { code, ctrlKey, altKey } = event;
        if (ctrlKey && !altKey && target.matches(SEARCH)) {
            if (code === "KeyJ" || code === "KeyK") {
                consume(event);
                const down = code === "KeyJ";
                const key = down ? "ArrowDown" : "ArrowUp";
                dispatchKey(target, key, key, down ? 40 : 38);
            }
            return;
        }
        if (target.isContentEditable || target.closest(EDITABLE)) return;
        if (!ctrlKey && !altKey) {
            if (code === "KeyJ" || code === "KeyK") {
                event.stopImmediatePropagation();
            }
            return;
        }
        if (ctrlKey || !altKey || location.pathname !== "/watch") return;
        const player = document.querySelector("#movie_player");
        if (!player?.querySelector("video")) return;
        switch (code) {
            case "KeyH":
                consume(event);
                dispatchKey(player, "j", "KeyJ", 74);
                break;
            case "KeyL":
                consume(event);
                dispatchKey(player, "l", "KeyL", 76);
                break;
            case "KeyJ":
                consume(event);
                player.setVolume(Math.max(0, player.getVolume() - 5));
                break;
            case "KeyK":
                consume(event);
                player.setVolume(Math.min(100, player.getVolume() + 5));
                break;
        }
    }, true);
})();
