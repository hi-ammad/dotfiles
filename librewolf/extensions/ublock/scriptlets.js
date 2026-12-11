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
        // Leave unmodified keys to Vimium.
        if (!ctrlKey && !altKey) return;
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

/// duckduckgo-vim-controls.js
(function () {
    "use strict";
    if (window.top !== window.self) return;
    const FORM = "#search_form";
    const INPUT = "#search_form_input";
    const ROW = '#search-autocomplete-menu [role="option"]';
    const ACTIVE = "data-spectral-active";
    let form = null;
    function syncCursor() {
        if (!form) return;
        const input = form.querySelector(INPUT);
        const active = input?.getAttribute("aria-activedescendant");
        for (const row of form.querySelectorAll(ROW)) {
            const selected = Boolean(active) && (
                row.dataset.key === active ||
                row.id === active ||
                row.id.endsWith("-option-" + active)
            );
            row.toggleAttribute(ACTIVE, selected);
        }
    }
    const observer = new MutationObserver(syncCursor);
    function initialize() {
        const next = document.querySelector(FORM);
        if (next === form) return;
        observer.disconnect();
        form = next;
        if (!form) return;
        observer.observe(form, {
            subtree: true,
            childList: true,
            attributes: true,
            attributeFilter: [
                "aria-activedescendant",
                "aria-expanded"
            ]
        });
        syncCursor();
    }
    window.addEventListener("keydown", event => {
        if (
            !event.isTrusted ||
            event.isComposing ||
            !event.ctrlKey ||
            event.altKey ||
            event.shiftKey ||
            event.metaKey
        ) return;
        const input = document.querySelector(INPUT);
        if (!input || document.activeElement !== input) return;
        const direction = {
            KeyJ: "ArrowDown",
            KeyK: "ArrowUp"
        }[event.code];
        if (!direction) return;
        initialize();
        event.preventDefault();
        event.stopImmediatePropagation();
        input.dispatchEvent(new KeyboardEvent("keydown", {
            key: direction,
            code: direction,
            bubbles: true,
            cancelable: true,
            composed: true
        }));
    }, true);
    document.addEventListener("focusin", initialize, true);
    window.addEventListener("pageshow", initialize);
    if (document.readyState === "loading") {
        document.addEventListener(
            "DOMContentLoaded",
            initialize,
            { once: true }
        );
    } else {
        initialize();
    }
})();
