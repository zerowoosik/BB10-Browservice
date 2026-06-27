(function () {
    var collapsedBar = document.getElementById("collapsedBar");
    var activeBar = document.getElementById("activeBar");
    var collapsedUrl = document.getElementById("collapsedUrl");
    var addressPanel = document.getElementById("addressPanel");
    var addressForm = document.getElementById("addressForm");
    var addressFrame = document.getElementById("addressFrame");
    var addressPreview = document.getElementById("addressPreview");
    var addressField = document.getElementById("addressField");
    var currentState = "collapsed";
    var lastAddressValue = "about:blank";
    var altDown = false;
    var suppressSubmitUntil = 0;
    var lastSubmitAt = 0;
    var lastScrollSignalAt = 0;
    var topHoverArmed = false;
    var panelOpenedAt = 0;
    var ignoredPanelMoves = 0;

    function now() {
        return new Date().getTime();
    }

    function post(message) {
        if (window.navigator && navigator.cascades && navigator.cascades.postMessage) {
            navigator.cascades.postMessage(message);
        }
    }

    function normalizeAddressValue(value) {
        var text = typeof value === "string" ? value : "";
        return text.length > 0 ? text : "about:blank";
    }

    function applyAddressValue(value) {
        lastAddressValue = normalizeAddressValue(value);
        collapsedUrl.textContent = lastAddressValue;
        addressPreview.textContent = lastAddressValue;

        if (addressField.value !== lastAddressValue) {
            addressField.value = lastAddressValue;
        }

        addressField.setAttribute("value", lastAddressValue);
    }

    function setState(state, value, shouldFocus, shouldSelect) {
        currentState = state || "collapsed";

        if (typeof value === "string") {
            applyAddressValue(value);
        }

        document.body.setAttribute("data-state", currentState);
        addressField.readOnly = currentState !== "editing";

        if (currentState === "active") {
            activeBar.focus();
        }

        if (currentState === "expanded") {
            panelOpenedAt = now();
            ignoredPanelMoves = 1;
            applyAddressValue(lastAddressValue);
            focusAddressFrame();
        }

        if (currentState === "editing" && shouldFocus) {
            focusAddress(shouldSelect);
        }
    }

    function focusAddressFrame() {
        var applyFocus = function () {
            addressFrame.focus();
        };

        applyFocus();
        setTimeout(applyFocus, 40);
    }

    function focusAddress(shouldSelect) {
        var applyFocus = function () {
            addressField.focus();
            if (shouldSelect) {
                addressField.select();
            }
        };

        applyFocus();
        setTimeout(applyFocus, 40);
        setTimeout(applyFocus, 120);
    }

    function markLanguageSwitch() {
        suppressSubmitUntil = now() + 900;
    }

    function isEnter(event) {
        var key = event.keyCode || event.which;
        return key === 10 || key === 13;
    }

    function isAlt(event) {
        var key = event.keyCode || event.which;
        return key === 18;
    }

    function isLanguageSwitchEnter(event) {
        return isEnter(event) && (event.altKey || altDown);
    }

    function submitAddress() {
        var current = now();
        if (current < suppressSubmitUntil || current - lastSubmitAt < 250) {
            return;
        }

        lastSubmitAt = current;
        post("bbchrome-submit:" + encodeURIComponent(addressField.value || ""));
    }

    function isBottomEdgeEntry(event) {
        if (!event || typeof event.clientY !== "number") {
            return true;
        }

        return event.clientY >= collapsedBar.offsetHeight - 4;
    }

    function armTopHover() {
        topHoverArmed = true;
    }

    function requestActive(event) {
        if (currentState === "collapsed") {
            if (!topHoverArmed && event && event.type !== "touchstart") {
                if (!isBottomEdgeEntry(event)) {
                    return;
                }

                topHoverArmed = true;
            }

            post("bbchrome-active");
        }
    }

    function requestCollapse() {
        if (currentState === "active") {
            post("bbchrome-collapse");
        }
    }

    function requestExpand(event) {
        if (event) {
            event.preventDefault();
            event.stopPropagation();
        }

        if (currentState !== "active") {
            return;
        }

        post("bbchrome-expand");
    }

    function enterEditing(shouldFocus) {
        if (currentState === "expanded") {
            currentState = "editing";
            document.body.setAttribute("data-state", currentState);
            addressField.readOnly = false;
            post("bbchrome-editing");
            if (shouldFocus) {
                focusAddress(true);
                setTimeout(function () {
                    focusAddress(true);
                }, 40);
            }
        }
    }

    function requestEditingLock(event, shouldFocus) {
        if (event) {
            event.preventDefault();
            event.stopPropagation();
        }

        enterEditing(shouldFocus);
    }

    function requestEditingFromField(event) {
        if (event) {
            event.stopPropagation();
        }

        enterEditing(true);
    }

    function requestPanelLeave(event) {
        if (currentState !== "expanded") {
            return;
        }

        if (now() - panelOpenedAt < 120) {
            return;
        }

        if (event && event.type === "mousemove") {
            if (ignoredPanelMoves > 0) {
                ignoredPanelMoves -= 1;
                return;
            }

            if (typeof event.clientY === "number" && event.clientY < addressPanel.offsetHeight - 2) {
                return;
            }
        }

        post("bbchrome-panel-left");
    }

    function requestTopScroll() {
        var current = now();
        if (current - lastScrollSignalAt < 80) {
            return;
        }

        lastScrollSignalAt = current;
        post("bbchrome-scroll-up");
    }

    collapsedBar.addEventListener("mouseleave", armTopHover, false);
    collapsedBar.addEventListener("mouseenter", requestActive, false);
    collapsedBar.addEventListener("mousemove", requestActive, false);
    collapsedBar.addEventListener("mousedown", requestActive, false);
    collapsedBar.addEventListener("touchstart", requestActive, false);

    activeBar.addEventListener("mouseleave", requestCollapse, false);
    activeBar.addEventListener("mousedown", requestExpand, false);
    activeBar.addEventListener("touchstart", requestExpand, false);
    activeBar.addEventListener("mousemove", requestTopScroll, false);

    activeBar.addEventListener("keydown", function (event) {
        var key = event.keyCode || event.which;
        if (key === 38) {
            requestTopScroll();
        } else if (key === 10 || key === 13 || key === 32) {
            requestExpand(event);
        }
    }, false);

    addressPanel.addEventListener("mouseleave", requestPanelLeave, false);
    addressPanel.addEventListener("mousemove", requestPanelLeave, false);

    addressField.addEventListener("keydown", function (event) {
        if (isAlt(event)) {
            altDown = true;
            return;
        }

        if (isLanguageSwitchEnter(event)) {
            markLanguageSwitch();
        }
    }, false);

    addressFrame.addEventListener("mousedown", function (event) {
        requestEditingLock(event, true);
    }, false);

    addressFrame.addEventListener("touchstart", function (event) {
        requestEditingLock(event, true);
    }, false);

    addressFrame.addEventListener("keydown", function (event) {
        var key = event.keyCode || event.which;
        if (key === 10 || key === 13 || key === 32) {
            requestEditingLock(event, true);
        }
    }, false);

    addressField.addEventListener("mousedown", function (event) {
        requestEditingFromField(event);
    }, false);
    addressField.addEventListener("touchstart", function (event) {
        requestEditingFromField(event);
    }, false);

    addressField.addEventListener("keyup", function (event) {
        if (isLanguageSwitchEnter(event) || (isEnter(event) && now() < suppressSubmitUntil)) {
            markLanguageSwitch();
            return;
        }

        if (isEnter(event)) {
            event.preventDefault();
            event.stopPropagation();
            submitAddress();
            return;
        }

        if (isAlt(event)) {
            altDown = false;
            markLanguageSwitch();
        }
    }, false);

    addressForm.addEventListener("submit", function (event) {
        event.preventDefault();
        event.stopPropagation();
        submitAddress();
    }, false);

    document.addEventListener("contextmenu", function (event) {
        event.preventDefault();
    }, false);

    window.BBChrome = {
        setState: setState,
        focusAddress: focusAddress,
        submitAddress: submitAddress
    };
}());
