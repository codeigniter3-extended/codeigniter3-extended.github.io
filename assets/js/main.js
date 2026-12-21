(function () {
  'use strict';

  var navToggle = document.querySelector('.navbar-toggler');
  var navbarNav = document.getElementById('navbarNav');

  if (!navToggle || !navbarNav) {
    return;
  }

  var closeNav = function () {
    navToggle.setAttribute('aria-expanded', 'false');
    navbarNav.classList.remove('is-open');
  };

  navToggle.addEventListener('click', function () {
    var isOpen = navToggle.getAttribute('aria-expanded') === 'true';
    navToggle.setAttribute('aria-expanded', String(!isOpen));
    navbarNav.classList.toggle('is-open', !isOpen);
  });

  navbarNav.querySelectorAll('a').forEach(function (link) {
    link.addEventListener('click', closeNav);
  });

  document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape') {
      closeNav();
    }
  });

  document.addEventListener('click', function (event) {
    if (
      navbarNav.classList.contains('is-open') &&
      !navbarNav.contains(event.target) &&
      !navToggle.contains(event.target)
    ) {
      closeNav();
    }
  });

  window.addEventListener('resize', function () {
    if (window.innerWidth > 860) {
      closeNav();
    }
  });
})();
