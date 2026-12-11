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

    const SEARCH = "#search_form_input";
    const FORM = "#search_form";
    const MENU = "#search-autocomplete-menu";
    const ACTIVE = "data-spectral-active";

    let observedForm = null;

    function syncCursor() {
        const input = observedForm?.querySelector(SEARCH);
        const menu = observedForm?.querySelector(MENU);

        if (!menu) return;

        const active = input?.getAttribute("aria-expanded") === "true"
            ? input.getAttribute("aria-activedescendant")
            : null;

        for (const row of menu.querySelectorAll('[role="option"]')) {
            const matches = Boolean(active) && (
                row.id === active ||
                row.dataset.key === active ||
                row.id.endsWith("-option-" + active)
            );

            row.toggleAttribute(ACTIVE, matches);
        }
    }

    const observer = new MutationObserver(syncCursor);

    function attachObserver() {
        const form = document.querySelector(FORM);

        if (!form || form === observedForm) return;

        observer.disconnect();
        observedForm = form;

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

        const input = document.querySelector(SEARCH);

        if (
            !input ||
            document.activeElement !== input ||
            input.getAttribute("aria-expanded") !== "true"
        ) return;

        const direction = {
            KeyJ: "ArrowDown",
            KeyK: "ArrowUp"
        }[event.code];

        if (!direction) return;

        attachObserver();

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

    document.addEventListener("focusin", attachObserver, true);
    window.addEventListener("pageshow", attachObserver);

    if (document.readyState === "loading") {
        document.addEventListener(
            "DOMContentLoaded",
            attachObserver,
            { once: true }
        );
    } else {
        attachObserver();
    }
})();
