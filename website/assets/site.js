/* Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later. */
(function () {
  var root = document.documentElement;
  var toggle = document.querySelector(".theme-toggle");
  if (toggle) {
    var media = window.matchMedia("(prefers-color-scheme: dark)");
    var labels = toggle.dataset;

    var storedTheme = function () {
      try {
        var value = localStorage.getItem("larchcast-theme");
        return value === "light" || value === "dark" ? value : null;
      } catch (error) {
        return null;
      }
    };

    var effectiveTheme = function () {
      var chosen = storedTheme();
      if (chosen) return chosen;
      return media.matches ? "dark" : "light";
    };

    var update = function (theme) {
      var isDark = theme === "dark";
      toggle.setAttribute("aria-pressed", String(isDark));
      toggle.setAttribute("aria-label", isDark ? labels.labelLight : labels.labelDark);
      toggle.setAttribute("title", isDark ? labels.labelLight : labels.labelDark);
    };

    update(effectiveTheme());

    toggle.addEventListener("click", function () {
      var next = effectiveTheme() === "dark" ? "light" : "dark";
      root.setAttribute("data-theme", next);
      try {
        localStorage.setItem("larchcast-theme", next);
      } catch (error) {
        // The choice still applies for this page view.
      }
      update(next);
    });

    media.addEventListener("change", function () {
      if (!storedTheme()) update(effectiveTheme());
    });
  }

  var english = (root.lang || "de").toLowerCase().indexOf("en") === 0;
  var copyLabel = english ? "Copy" : "Kopieren";
  var copiedLabel = english ? "Copied" : "Kopiert";
  var failedLabel = english ? "Copy failed" : "Kopieren fehlgeschlagen";

  function fallbackCopy(text) {
    var area = document.createElement("textarea");
    area.value = text;
    area.setAttribute("readonly", "");
    area.style.position = "fixed";
    area.style.opacity = "0";
    document.body.appendChild(area);
    area.select();
    var ok = false;
    try {
      ok = document.execCommand("copy");
    } catch (error) {
      ok = false;
    }
    document.body.removeChild(area);
    return ok;
  }

  function copyText(text) {
    if (navigator.clipboard && window.isSecureContext) {
      return navigator.clipboard.writeText(text).then(function () {
        return true;
      }, function () {
        return fallbackCopy(text);
      });
    }
    return Promise.resolve(fallbackCopy(text));
  }

  document.querySelectorAll(".code-block, .command-box").forEach(function (block) {
    var code = block.querySelector("code");
    if (!code || block.querySelector(".copy-btn")) return;
    var button = document.createElement("button");
    button.type = "button";
    button.className = "copy-btn";
    var kind = block.classList.contains("command-box")
      ? (english ? "command" : "Befehl")
      : (english ? "code" : "Code");
    button.textContent = copyLabel;
    button.setAttribute("aria-label", copyLabel + " " + kind);
    var timer = null;
    button.addEventListener("click", function () {
      copyText(code.textContent).then(function (ok) {
        button.textContent = ok ? copiedLabel : failedLabel;
        if (timer) window.clearTimeout(timer);
        timer = window.setTimeout(function () {
          button.textContent = copyLabel;
          timer = null;
        }, 1800);
      });
    });
    block.appendChild(button);
  });
})();
