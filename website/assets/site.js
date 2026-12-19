/* Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later. */
(function () {
  var root = document.documentElement;
  var toggle = document.querySelector(".theme-toggle");
  if (!toggle) return;
  var media = window.matchMedia("(prefers-color-scheme: dark)");
  var labels = toggle.dataset;

  function storedTheme() {
    try {
      var value = localStorage.getItem("larchcast-theme");
      return value === "light" || value === "dark" ? value : null;
    } catch (error) {
      return null;
    }
  }

  function effectiveTheme() {
    var chosen = storedTheme();
    if (chosen) return chosen;
    return media.matches ? "dark" : "light";
  }

  function update(theme) {
    var isDark = theme === "dark";
    toggle.setAttribute("aria-pressed", String(isDark));
    toggle.setAttribute("aria-label", isDark ? labels.labelLight : labels.labelDark);
    toggle.setAttribute("title", isDark ? labels.labelLight : labels.labelDark);
  }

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
})();
