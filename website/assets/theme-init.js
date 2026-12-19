/* Copyright (C) 2026 Alexander Willner and contributors. AGPL-3.0-or-later. */
(function () {
  var root = document.documentElement;
  root.classList.add("js");
  try {
    var choice = localStorage.getItem("larchcast-theme");
    if (choice === "light" || choice === "dark") {
      root.setAttribute("data-theme", choice);
    }
  } catch (error) {
    // Storage can be unavailable in private browsing; the system theme still applies.
  }
})();
